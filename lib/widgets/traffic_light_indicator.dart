import 'package:flutter/material.dart';

/// Traffic light indicator using UK FSA (Food Standards Agency) thresholds.
///
/// IMPORTANT: Thresholds are applied to PER-100G values, NOT per-package.
/// The FSA standard is defined per 100g so the colour is consistent regardless
/// of how big or small the package is.
///
/// Call this widget with product.sugar100g / product.fat100g / product.sodium100g
/// — NOT sugarPerPackage / fatPerPackage / sodiumPerPackage.
///
/// Thresholds (UK FSA nutrient profiling):
///   Sugar:         Low ≤5 g   | Medium ≤22.5 g | High >22.5 g
///   Total Fat:     Low ≤3 g   | Medium ≤17.5 g | High >17.5 g
///   Saturated Fat: Low ≤1.5 g | Medium ≤5 g    | High >5 g
///   Sodium:        Low ≤0.1 g | Medium ≤0.6 g  | High >0.6 g  (≡ salt ≤1.5 g)
class TrafficLightIndicator extends StatelessWidget {
  /// Nutrient label shown to the user (e.g. "Sugar", "Fat", "Sodium").
  final String title;

  /// Value PER 100G — not per package, not per serving.
  final double valuePer100g;

  /// Display unit (e.g. "g").
  final String unit;

  const TrafficLightIndicator({
    super.key,
    required this.title,
    required this.valuePer100g,
    required this.unit,
  });

  // ── Threshold lookup ───────────────────────────────────────────────────────

  /// Returns the traffic-light colour based on FSA per-100g thresholds.
  Color get _color {
    final key = title.toLowerCase();

    if (key.contains('sugar')) {
      if (valuePer100g <= 5.0) return Colors.green;
      if (valuePer100g <= 22.5) return Colors.orange;
      return Colors.red;
    }

    if (key.contains('saturated') || key.contains('sat fat')) {
      if (valuePer100g <= 1.5) return Colors.green;
      if (valuePer100g <= 5.0) return Colors.orange;
      return Colors.red;
    }

    if (key.contains('fat')) {
      if (valuePer100g <= 3.0) return Colors.green;
      if (valuePer100g <= 17.5) return Colors.orange;
      return Colors.red;
    }

    if (key.contains('sodium')) {
      // Sodium per 100g: low ≤0.1 g, medium ≤0.6 g, high >0.6 g
      if (valuePer100g <= 0.1) return Colors.green;
      if (valuePer100g <= 0.6) return Colors.orange;
      return Colors.red;
    }

    if (key.contains('salt')) {
      // Salt per 100g: low ≤0.3 g, medium ≤1.5 g, high >1.5 g
      if (valuePer100g <= 0.3) return Colors.green;
      if (valuePer100g <= 1.5) return Colors.orange;
      return Colors.red;
    }

    return Colors.grey; // Unknown nutrient — no rating
  }

  String get _statusLabel {
    final c = _color;
    if (c == Colors.green) return 'Low';
    if (c == Colors.orange) return 'Moderate';
    if (c == Colors.red) return 'High';
    return 'N/A';
  }

  // ── UI ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final color = _color;
    final status = _statusLabel;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Colour circle
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),

            const SizedBox(width: 14),

            // Label + status
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$status  (per 100 g)',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            // Value
            Text(
              '${valuePer100g.toStringAsFixed(1)} $unit',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
