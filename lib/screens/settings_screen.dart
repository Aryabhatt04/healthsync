import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _stepsGoalController;
  late TextEditingController _sleepGoalController;
  late TextEditingController _waterGoalController;
  bool _enableNotifications = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _stepsGoalController = TextEditingController();
    _sleepGoalController = TextEditingController();
    _waterGoalController = TextEditingController();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _stepsGoalController.text = (prefs.getInt('steps_goal') ?? 10000).toString();
      _sleepGoalController.text = (prefs.getInt('sleep_goal') ?? 8).toString();
      _waterGoalController.text = (prefs.getDouble('water_goal') ?? 2.5).toString();
      _enableNotifications = prefs.getBool('enable_notifications') ?? true;
      _isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('steps_goal', int.parse(_stepsGoalController.text));
    await prefs.setInt('sleep_goal', int.parse(_sleepGoalController.text));
    await prefs.setDouble('water_goal', double.parse(_waterGoalController.text));
    await prefs.setBool('enable_notifications', _enableNotifications);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Daily Goals',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _stepsGoalController,
                decoration: const InputDecoration(
                  labelText: 'Daily Steps Goal',
                  border: OutlineInputBorder(),
                  suffixText: 'steps',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a steps goal';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _sleepGoalController,
                decoration: const InputDecoration(
                  labelText: 'Daily Sleep Goal',
                  border: OutlineInputBorder(),
                  suffixText: 'hours',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a sleep goal';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _waterGoalController,
                decoration: const InputDecoration(
                  labelText: 'Daily Water Intake Goal',
                  border: OutlineInputBorder(),
                  suffixText: 'liters',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a water intake goal';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Notifications',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SwitchListTile(
                title: const Text('Enable Notifications'),
                subtitle: const Text('Receive reminders and updates'),
                value: _enableNotifications,
                onChanged: (bool value) {
                  setState(() {
                    _enableNotifications = value;
                  });
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      await _saveSettings();
                    }
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('Save Settings'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _stepsGoalController.dispose();
    _sleepGoalController.dispose();
    _waterGoalController.dispose();
    super.dispose();
  }
}
