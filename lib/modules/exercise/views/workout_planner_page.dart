import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WorkoutPlannerPage extends StatefulWidget {
  const WorkoutPlannerPage({super.key});

  @override
  State<WorkoutPlannerPage> createState() => _WorkoutPlannerPageState();
}

class _WorkoutPlannerPageState extends State<WorkoutPlannerPage> {
  final Map<String, List<Map<String, dynamic>>> _workoutsByDate = {};
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _setsController = TextEditingController();
  final TextEditingController _repsController = TextEditingController();

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadWorkouts();
  }

  Future<void> _loadWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('workoutsByDate');
    if (data != null) {
      setState(() {
        final decoded = jsonDecode(data);
        decoded.forEach((key, value) {
          _workoutsByDate[key] = List<Map<String, dynamic>>.from(value);
        });
      });
    }
  }

  Future<void> _saveWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('workoutsByDate', jsonEncode(_workoutsByDate));
  }

  void _addWorkout() {
    if (_nameController.text.isEmpty ||
        _setsController.text.isEmpty ||
        _repsController.text.isEmpty) return;

    final dateKey = _selectedDate.toIso8601String().split('T').first;
    setState(() {
      _workoutsByDate.putIfAbsent(dateKey, () => []);
      _workoutsByDate[dateKey]!.add({
        'name': _nameController.text,
        'sets': _setsController.text,
        'reps': _repsController.text,
        'completed': false,
      });
      _nameController.clear();
      _setsController.clear();
      _repsController.clear();
    });
    _saveWorkouts();
  }

  void _deleteWorkout(String date, int index) {
    setState(() {
      _workoutsByDate[date]!.removeAt(index);
      if (_workoutsByDate[date]!.isEmpty) _workoutsByDate.remove(date);
    });
    _saveWorkouts();
  }

  void _toggleComplete(String date, int index) {
    setState(() {
      final workout = _workoutsByDate[date]![index];
      workout['completed'] = !workout['completed'];
    });
    _saveWorkouts();
  }

  void _editWorkout(String date, int index) {
    final workout = _workoutsByDate[date]![index];
    _nameController.text = workout['name'];
    _setsController.text = workout['sets'];
    _repsController.text = workout['reps'];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Workout'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Exercise Name')),
            TextField(controller: _setsController, decoration: const InputDecoration(labelText: 'Sets')),
            TextField(controller: _repsController, decoration: const InputDecoration(labelText: 'Reps')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _workoutsByDate[date]![index] = {
                  'name': _nameController.text,
                  'sets': _setsController.text,
                  'reps': _repsController.text,
                  'completed': workout['completed'],
                };
              });
              _nameController.clear();
              _setsController.clear();
              _repsController.clear();
              Navigator.pop(context);
              _saveWorkouts();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dateKey = _selectedDate.toIso8601String().split('T').first;
    final todaysWorkouts = _workoutsByDate[dateKey] ?? [];
    final total = todaysWorkouts.length;
    final completed = todaysWorkouts.where((w) => w['completed']).length;
    final progress = total == 0 ? 0.0 : completed / total;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🏋️ Workout Planner'),
        backgroundColor: colorScheme.primaryContainer,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- Date Selector ---
            ElevatedButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2030),
                );
                if (picked != null) setState(() => _selectedDate = picked);
              },
              icon: const Icon(Icons.calendar_today),
              label: Text('Selected Date: ${_selectedDate.toString().split(' ')[0]}'),
            ),
            const SizedBox(height: 12),

            // --- Add Workout Form ---
            Card(
              color: colorScheme.surfaceVariant,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Exercise Name',
                        prefixIcon: Icon(Icons.fitness_center),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _setsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Sets'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _repsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Reps'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _addWorkout,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Workout'),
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

            // --- Progress Bar ---
            if (total > 0) ...[
              LinearProgressIndicator(
                value: progress,
                color: colorScheme.primary,
                backgroundColor: Colors.grey.shade300,
              ),
              const SizedBox(height: 4),
              Text('Progress: $completed / $total completed'),
              const SizedBox(height: 12),
            ],

            // --- Workout List ---
            Expanded(
              child: todaysWorkouts.isEmpty
                  ? const Center(child: Text('No workouts for this day 🏋️‍♂️'))
                  : ListView.builder(
                      itemCount: todaysWorkouts.length,
                      itemBuilder: (context, index) {
                        final workout = todaysWorkouts[index];
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            leading: IconButton(
                              icon: Icon(
                                workout['completed'] ? Icons.check_circle : Icons.circle_outlined,
                                color: workout['completed'] ? Colors.green : colorScheme.primary,
                              ),
                              onPressed: () => _toggleComplete(dateKey, index),
                            ),
                            title: Text(workout['name']),
                            subtitle: Text('${workout['sets']} sets × ${workout['reps']} reps'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blueAccent),
                                  onPressed: () => _editWorkout(dateKey, index),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                                  onPressed: () => _deleteWorkout(dateKey, index),
                                ),
                              ],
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
