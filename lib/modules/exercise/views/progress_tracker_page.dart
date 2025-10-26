import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // ✅ Import Supabase

class ProgressTrackerPage extends StatefulWidget {
  const ProgressTrackerPage({super.key});

  @override
  State<ProgressTrackerPage> createState() => _ProgressTrackerPageState();
}

class _ProgressTrackerPageState extends State<ProgressTrackerPage> {
  // This list will now be populated from Supabase
  List<Map<String, dynamic>> _progressEntries = [];
  final TextEditingController _weightController = TextEditingController();
  bool _isLoading = true; // For loading indicator

  // Get a reference to the Supabase client
  final _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    // Fetch initial data when the page loads
    _fetchProgress();
  }

  /// Fetches progress entries from Supabase for the current user
  Future<void> _fetchProgress() async {
    // Ensure the page is still mounted before setting state
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        throw Exception("User not logged in");
      }

      // Select data from the table, filtered by user_id
      // Order by 'created_at' to show newest entries first
      final data = await _supabase
          .from('progress_entries')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      // Convert the list of maps (dynamic) to our state list
      // and parse the date string from the database
      _progressEntries = data.map((entry) {
        return {
          'id': entry['id'], // We need the ID for deleting
          'weight': entry['weight'],
          'date': DateTime.parse(entry['created_at']),
        };
      }).toList();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error fetching data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Adds a new progress entry to the Supabase table
  Future<void> _addProgress() async {
    if (_weightController.text.isEmpty) return;

    final weight = double.tryParse(_weightController.text);
    final userId = _supabase.auth.currentUser?.id;

    if (weight == null || userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid weight or user not found'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Create the new entry map to insert
      final newEntry = {
        'user_id': userId,
        'weight': weight,
      };

      // Insert the data into the 'progress_entries' table
      await _supabase.from('progress_entries').insert(newEntry);

      // Clear the text field
      _weightController.clear();
      // Unfocus the keyboard
      FocusScope.of(context).unfocus();
      // Refresh the list from the database
      _fetchProgress();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving progress: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Deletes a progress entry from the Supabase table
  Future<void> _deleteProgress(String entryId) async {
    try {
      // Delete the row from Supabase where the 'id' matches
      await _supabase.from('progress_entries').delete().eq('id', entryId);
      // Refresh the list
      _fetchProgress();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting entry: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('📊 Progress Tracker'),
        backgroundColor: colorScheme.primaryContainer,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color: colorScheme.surfaceVariant,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _weightController,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Enter Weight (kg)',
                          prefixIcon: Icon(Icons.monitor_weight_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _addProgress, // Use the new async function
                      icon: const Icon(Icons.add_chart),
                      label: const Text('Add'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Show loading spinner or the list
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _progressEntries.isEmpty
                      ? const Center(
                          child: Text('No progress data yet 📉'),
                        )
                      : ListView.builder(
                          itemCount: _progressEntries.length,
                          itemBuilder: (context, index) {
                            final entry = _progressEntries[index];
                            return Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: Icon(Icons.show_chart,
                                    color: colorScheme.primary),
                                title: Text('${entry['weight']} kg',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle: Text(
                                  '${entry['date'].day}/${entry['date'].month}/${entry['date'].year}',
                                ),
                                // ✅ Add delete button
                                trailing: IconButton(
                                  icon: Icon(Icons.delete_outline,
                                      color: colorScheme.error),
                                  onPressed: () =>
                                      _deleteProgress(entry['id']),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
