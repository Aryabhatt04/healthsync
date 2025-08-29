import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate data loading
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('HealthSync Dashboard'),
        elevation: 2,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Mock refresh
          await Future.delayed(const Duration(seconds: 1));
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Data refreshed')),
            );
          }
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, User',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              _buildHealthCard(
                'Steps Today',
                '8,456',
                Icons.directions_walk,
                Colors.blue,
                () => _showProgressDialog('Steps', 8456, 10000),
              ),
              _buildHealthCard(
                'Heart Rate',
                '72 BPM',
                Icons.favorite,
                Colors.red,
                null,
              ),
              _buildHealthCard(
                'Sleep',
                '7h 30m',
                Icons.bedtime,
                Colors.indigo,
                () => _showProgressDialog('Sleep', 7.5, 8),
              ),
              _buildHealthCard(
                'Hydration',
                '2.1L',
                Icons.water_drop,
                Colors.cyan,
                () => _showHydrationInput(context, 2.1),
              ),
              const SizedBox(height: 20),
              _buildWeeklyChart(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Syncing data...')),
          );
        },
        child: const Icon(Icons.sync),
      ),
    );
  }

  Widget _buildHealthCard(
    String title,
    String value,
    IconData icon,
    Color color,
    VoidCallback? onTap,
  ) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16)),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null) const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyChart() {
    try {
      return SizedBox(
        height: 200,
        child: LineChart(
          LineChartData(
            gridData: const FlGridData(show: false),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    switch (value.toInt()) {
                      case 0:
                        return const Text('Mon');
                      case 1:
                        return const Text('Tue');
                      case 2:
                        return const Text('Wed');
                      case 3:
                        return const Text('Thu');
                      case 4:
                        return const Text('Fri');
                      case 5:
                        return const Text('Sat');
                      case 6:
                        return const Text('Sun');
                      default:
                        return const Text('');
                    }
                  },
                  reservedSize: 22,
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 45,
                  getTitlesWidget: (value, meta) {
                    return Text('${(value / 1000).toInt()}k');
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: true),
            lineBarsData: [
              LineChartBarData(
                spots: [
                  const FlSpot(0, 6000),
                  const FlSpot(1, 7500),
                  const FlSpot(2, 8200),
                  const FlSpot(3, 7800),
                  const FlSpot(4, 8500),
                  const FlSpot(5, 9100),
                  const FlSpot(6, 8456),
                ],
                isCurved: true,
                color: Colors.blue,
                barWidth: 3,
                dotData: const FlDotData(show: false),
              ),
            ],
            minY: 0,
            maxY: 12000,
          ),
        ),
      );
    } catch (e) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: Text('Unable to load chart'),
        ),
      );
    }
  }

  Future<void> _showProgressDialog(String metric, double current, double goal) {
    final progress = current / goal;
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$metric Progress'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 16),
            Text('${(progress * 100).toStringAsFixed(1)}% of daily goal'),
            Text('$current / $goal'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showHydrationInput(BuildContext context, double currentLevel) async {
    final controller = TextEditingController(text: currentLevel.toString());
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Hydration Level'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Liters of water',
            suffixText: 'L',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final newLevel = double.tryParse(controller.text);
              if (newLevel != null) {
                // Mock update
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Hydration level updated')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
