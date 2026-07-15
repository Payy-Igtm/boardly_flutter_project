import 'dart:math';
import 'package:flutter/material.dart';

class ProjectOverviewScreen extends StatelessWidget {
  const ProjectOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  const Text('Progress Project', style: TextStyle(color: Colors.grey, fontSize: 14)),
                  const SizedBox(height: 8),
                  const Text('80%', style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFF4F46E5))),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: const LinearProgressIndicator(value: 0.8, minHeight: 8, backgroundColor: Color(0xFFE2E8F0), valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4F46E5))),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Statistik Task', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CustomPaint(
                    painter: DonutChartPainter(),
                  ),
                ),
                const SizedBox(width: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLegend('Done', '16 (80%)', Colors.cyan),
                    _buildLegend('In Progress', '2 (10%)', Colors.orange),
                    _buildLegend('To Do', '2 (10%)', Colors.indigo),
                  ],
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(String label, String countStr, Color color) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: 4),
        Text(countStr, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}

class DonutChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16;

    // Sektor Done: 80% (288 derajat)
    paint.color = Colors.cyan;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -pi / 2, 2 * pi * 0.8, false, paint);

    // Sektor In Progress: 10% (36 derajat)
    paint.color = Colors.orange;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -pi / 2 + (2 * pi * 0.8), 2 * pi * 0.1, false, paint);

    // Sektor To Do: 10% (36 derajat)
    paint.color = Colors.indigo;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -pi / 2 + (2 * pi * 0.9), 2 * pi * 0.1, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}