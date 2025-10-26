import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dart:math';
import '../../models/games/views/choose_exercise_page.dart';

class ExercisePage extends StatefulWidget {
  const ExercisePage({super.key});

  @override
  State<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends State<ExercisePage> {
  // BMI Inputs
  final TextEditingController _heightCmController = TextEditingController();
  final TextEditingController _heightFeetController = TextEditingController();
  final TextEditingController _heightInchController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  String _heightUnit = 'cm';
  double? _bmi;
  String _bmiResult = '';

  void _calculateBMI() {
    final double? weight = double.tryParse(_weightController.text);
    double? heightCm;

    if (weight == null || weight <= 0) {
      setState(() => _bmiResult = 'Please enter a valid weight');
      return;
    }

    if (_heightUnit == 'cm') {
      heightCm = double.tryParse(_heightCmController.text);
      if (heightCm == null || heightCm <= 0) {
        setState(() => _bmiResult = 'Please enter a valid height in cm');
        return;
      }
    } else {
      final double? feet = double.tryParse(_heightFeetController.text);
      final double? inches = double.tryParse(_heightInchController.text);
      if (feet == null || feet < 0 || inches == null || inches < 0) {
        setState(() => _bmiResult = 'Please enter valid feet and inches');
        return;
      }
      heightCm = (feet * 30.48) + (inches * 2.54);
    }

    final bmi = weight / pow(heightCm / 100, 2);
    String result;
    if (bmi < 18.5) {
      result = 'Underweight';
    } else if (bmi < 24.9) {
      result = 'Normal';
    } else if (bmi < 29.9) {
      result = 'Overweight';
    } else {
      result = 'Obese';
    }

    setState(() {
      _bmi = bmi;
      _bmiResult = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('Fitness Hub'),
      //   backgroundColor: colorScheme.primary,
      // ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- BMI Card ---
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 6,
              color: colorScheme.surfaceVariant,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BMI Calculator',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ChoiceChip(
                          label: const Text('cm'),
                          selected: _heightUnit == 'cm',
                          onSelected: (_) => setState(() => _heightUnit = 'cm'),
                        ),
                        const SizedBox(width: 12),
                        ChoiceChip(
                          label: const Text('ft + in'),
                          selected: _heightUnit == 'ft',
                          onSelected: (_) => setState(() => _heightUnit = 'ft'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_heightUnit == 'cm')
                      TextField(
                        controller: _heightCmController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Height (cm)',
                          border: OutlineInputBorder(),
                        ),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _heightFeetController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Feet',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _heightInchController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Inches',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _weightController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Weight (kg)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _calculateBMI,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        minimumSize: const Size(double.infinity, 48),
                      ),
                      child: const Text('Calculate BMI'),
                    ),
                    if (_bmi != null) ...[
                      const SizedBox(height: 16),
                      Center(
                        child: Column(
                          children: [
                            Text(
                              'Your BMI: ${_bmi!.toStringAsFixed(1)}',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              _bmiResult,
                              style: TextStyle(
                                fontSize: 18,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // --- Calorie Calculator Card ---
           // --- Calorie Calculator Card ---
Card(
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  elevation: 6,
  color: colorScheme.surfaceVariant,
  child: ListTile(
    contentPadding: const EdgeInsets.all(16),
    leading: Icon(
      Icons.local_fire_department,
      size: 40,
      color: colorScheme.primary,
    ),
    title: const Text(
      'Calorie Calculator',
      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
    ),
    subtitle: const Text('Estimate your daily calorie needs'),
    trailing: const Icon(Icons.arrow_forward_ios),
    onTap: () {
      context.push('/calorie-calculator'); // ✅ push instead of go
    },
  ),
),

const SizedBox(height: 16),

// --- Workout Planner Card ---
Card(
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  elevation: 6,
  color: colorScheme.surfaceVariant,
  child: ListTile(
    contentPadding: const EdgeInsets.all(16),
    leading: Icon(
      Icons.fitness_center,
      size: 40,
      color: colorScheme.primary,
    ),
    title: const Text(
      'Workout Planner',
      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
    ),
    subtitle: const Text('Create and manage custom routines'),
    trailing: const Icon(Icons.arrow_forward_ios),
    onTap: () {
      context.push('/workout-planner'); // ✅ push instead of go
    },
  ),
),

const SizedBox(height: 16),

// --- Progress Tracker Card ---
Card(
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  elevation: 6,
  color: colorScheme.surfaceVariant,
  child: ListTile(
    contentPadding: const EdgeInsets.all(16),
    leading: Icon(
      Icons.show_chart,
      size: 40,
      color: colorScheme.primary,
    ),
    title: const Text(
      'Progress Tracker',
      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
    ),
    subtitle: const Text('Track your weight and BMI progress'),
    trailing: const Icon(Icons.arrow_forward_ios),
    onTap: () {
      context.push('/progress-tracker'); // ✅ push instead of go
    },
  ),
),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
