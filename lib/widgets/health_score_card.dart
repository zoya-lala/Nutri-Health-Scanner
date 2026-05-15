import 'package:flutter/material.dart';

class HealthScoreCard extends StatelessWidget {
  final double score;

  const HealthScoreCard({
    super.key,
    required this.score,
  });

  Color getScoreColor() {
    if (score >= 80) {
      return Colors.green;
    } else if (score >= 50) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  String getLabel() {
    if (score >= 80) {
      return "Healthy";
    } else if (score >= 50) {
      return "Moderate";
    } else {
      return "Unhealthy";
    }
  }

  String getDescription() {
    if (score >= 80) {
      return "This product is generally healthy.";
    } else if (score >= 50) {
      return "Consume this product in moderation.";
    } else {
      return "This product may be unhealthy if consumed frequently.";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Overall Health Score",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: getScoreColor().withOpacity(0.15),
              ),
              child: Center(
                child: Text(
                  score.toStringAsFixed(0),
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: getScoreColor(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              getLabel(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: getScoreColor(),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              getDescription(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
