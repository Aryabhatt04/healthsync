import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/health_data.dart';

class ReportService {
  Future<File> generateHealthReport(List<HealthData> healthData) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text('HealthSync Report', style: pw.TextStyle(fontSize: 24)),
          ),
          pw.SizedBox(height: 20),
          _buildSummarySection(healthData),
          pw.SizedBox(height: 20),
          _buildDetailedStats(healthData),
          pw.SizedBox(height: 20),
          _buildWeeklyAnalysis(healthData),
        ],
      ),
    );

    final output = await getTemporaryDirectory();
    final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final file = File('${output.path}/health_report_$date.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  pw.Widget _buildSummarySection(List<HealthData> healthData) {
    final latest = healthData.first;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Daily Summary', style: pw.TextStyle(fontSize: 18)),
        pw.SizedBox(height: 10),
        pw.Table.fromTextArray(
          context: null,
          data: <List<String>>[
            <String>['Metric', 'Value', 'Status'],
            ['Steps', '${latest.steps}', _getStatusText(latest.steps, 10000)],
            ['Heart Rate', '${latest.heartRate} BPM', _getHeartRateStatus(latest.heartRate)],
            ['Sleep', '${latest.sleepMinutes ~/ 60}h ${latest.sleepMinutes % 60}m', _getStatusText(latest.sleepMinutes ~/ 60, 8)],
            ['Hydration', '${latest.hydrationLevel}L', _getStatusText(latest.hydrationLevel, 2.5)],
          ],
        ),
      ],
    );
  }

  pw.Widget _buildDetailedStats(List<HealthData> healthData) {
    final averageSteps = healthData.map((e) => e.steps).reduce((a, b) => a + b) / healthData.length;
    final averageSleep = healthData.map((e) => e.sleepMinutes).reduce((a, b) => a + b) / healthData.length / 60;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Weekly Statistics', style: pw.TextStyle(fontSize: 18)),
        pw.SizedBox(height: 10),
        pw.Paragraph(text: 'Average Steps: ${averageSteps.toStringAsFixed(0)}'),
        pw.Paragraph(text: 'Average Sleep: ${averageSleep.toStringAsFixed(1)} hours'),
      ],
    );
  }

  pw.Widget _buildWeeklyAnalysis(List<HealthData> healthData) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Recommendations', style: pw.TextStyle(fontSize: 18)),
        pw.SizedBox(height: 10),
        pw.Bullet(text: _generateStepsRecommendation(healthData)),
        pw.Bullet(text: _generateSleepRecommendation(healthData)),
        pw.Bullet(text: _generateHydrationRecommendation(healthData)),
      ],
    );
  }

  String _getStatusText(num value, num target) {
    final percentage = (value / target * 100).round();
    if (percentage >= 100) return 'Target Achieved';
    if (percentage >= 75) return 'On Track';
    return 'Needs Improvement';
  }

  String _getHeartRateStatus(double heartRate) {
    if (heartRate < 60) return 'Below Normal';
    if (heartRate > 100) return 'Above Normal';
    return 'Normal Range';
  }

  String _generateStepsRecommendation(List<HealthData> healthData) {
    final averageSteps = healthData.map((e) => e.steps).reduce((a, b) => a + b) / healthData.length;
    if (averageSteps < 5000) {
      return 'Try to increase your daily steps gradually. Start with a goal of 6,000 steps per day.';
    }
    if (averageSteps < 10000) {
      return 'You\'re doing well! Aim for 10,000 steps by adding a 15-minute walk to your routine.';
    }
    return 'Excellent step count! Maintain your current activity level.';
  }

  String _generateSleepRecommendation(List<HealthData> healthData) {
    final averageSleep = healthData.map((e) => e.sleepMinutes).reduce((a, b) => a + b) / healthData.length / 60;
    if (averageSleep < 6) {
      return 'Your sleep duration is below recommended levels. Aim for at least 7 hours of sleep.';
    }
    if (averageSleep < 7) {
      return 'Try to get an extra 30-60 minutes of sleep for optimal health.';
    }
    return 'You\'re getting good sleep duration. Maintain your sleep schedule.';
  }

  String _generateHydrationRecommendation(List<HealthData> healthData) {
    final averageHydration = healthData.map((e) => e.hydrationLevel).reduce((a, b) => a + b) / healthData.length;
    if (averageHydration < 2) {
      return 'Increase your water intake. Try setting reminders throughout the day.';
    }
    if (averageHydration < 2.5) {
      return 'You\'re almost at the recommended water intake. Add one more glass to your daily routine.';
    }
    return 'Great job staying hydrated! Keep up the good work.';
  }
}
