import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../widgets/health_score_card.dart';
import '../widgets/nutrition_chart.dart';
import '../widgets/traffic_light_indicator.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final product = Provider.of<ProductProvider>(context).product;

    if (product == null) {
      return const Scaffold(
        body: Center(child: Text('No Product Found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          product.productName,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Health Score ─────────────────────────────────────────────────
            Container(
                width: double.infinity,
                child: HealthScoreCard(score: product.healthScore)),

            const SizedBox(height: 20),

            // ── Nutri-Score badge (if available) ─────────────────────────────
            if (product.nutritionGrade != null && product.nutritionGrade! > 0)
              _buildNutriScoreBadge(product.nutritionGrade!),

            // ── Warnings (per-100g thresholds — FSA standard) ────────────────
            // Using per-100g so a large healthy pack isn't wrongly flagged.
            if (product.sugar100g > 22.5)
              _buildWarningCard(
                icon: Icons.warning_amber_rounded,
                color: Colors.red,
                text:
                    'High Sugar  (${product.sugar100g.toStringAsFixed(1)} g per 100 g)',
              ),
            if (product.sodium100g > 0.6)
              _buildWarningCard(
                icon: Icons.warning_amber_rounded,
                color: Colors.orange,
                text:
                    'High Sodium  (${product.sodium100g.toStringAsFixed(2)} g per 100 g)',
              ),
            if (product.saturatedFat100g > 5.0)
              _buildWarningCard(
                icon: Icons.warning_amber_rounded,
                color: Colors.deepOrange,
                text:
                    'High Saturated Fat  (${product.saturatedFat100g.toStringAsFixed(1)} g per 100 g)',
              ),

            const SizedBox(height: 20),

            // ── Chart ────────────────────────────────────────────────────────
            NutritionChart(product: product),

            const SizedBox(height: 20),

            // ── Traffic lights ───────────────────────────────────────────────
            // NOTE: passing per-100g values so FSA thresholds are correctly applied.
            const Text(
              'Nutrition Traffic Indicators',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Based on UK FSA guidelines (per 100 g)',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 10),

            TrafficLightIndicator(
              title: 'Sugar',
              valuePer100g: product.sugar100g,
              unit: 'g',
            ),
            TrafficLightIndicator(
              title: 'Fat',
              valuePer100g: product.fat100g,
              unit: 'g',
            ),
            TrafficLightIndicator(
              title: 'Saturated Fat',
              valuePer100g: product.saturatedFat100g,
              unit: 'g',
            ),
            TrafficLightIndicator(
              title: 'Sodium',
              valuePer100g: product.sodium100g,
              unit: 'g',
            ),

            const SizedBox(height: 20),

            // ── Full analysis table ──────────────────────────────────────────
            const Text(
              'Complete Product Analysis',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Package totals section
                    const _SectionHeader(title: 'Whole Package Totals'),
                    _buildRow('Package Size',
                        '${product.packageSize.toStringAsFixed(0)} g'),
                    _buildRow('Calories',
                        '${product.caloriesPerPackage.toStringAsFixed(0)} kcal'),
                    _buildRow('Sugar',
                        '${product.sugarPerPackage.toStringAsFixed(1)} g'),
                    _buildRow(
                        'Fat', '${product.fatPerPackage.toStringAsFixed(1)} g'),
                    _buildRow('Sodium',
                        '${product.sodiumPerPackage.toStringAsFixed(2)} g'),

                    const Divider(height: 24),

                    // Per-100g section
                    const _SectionHeader(title: 'Per 100 g'),
                    _buildRow('Calories',
                        '${product.energyKcal100g.toStringAsFixed(0)} kcal'),
                    _buildRow('Carbohydrates',
                        '${product.carbohydrates100g.toStringAsFixed(1)} g'),
                    _buildRow(
                        'Sugar', '${product.sugar100g.toStringAsFixed(1)} g'),
                    _buildRow('Fat', '${product.fat100g.toStringAsFixed(1)} g'),
                    _buildRow('Saturated Fat',
                        '${product.saturatedFat100g.toStringAsFixed(1)} g'),
                    _buildRow(
                        'Fiber', '${product.fiber100g.toStringAsFixed(1)} g'),
                    _buildRow('Protein',
                        '${product.protein100g.toStringAsFixed(1)} g'),
                    _buildRow(
                        'Salt', '${product.salt100g.toStringAsFixed(2)} g'),
                    _buildRow(
                        'Sodium', '${product.sodium100g.toStringAsFixed(2)} g'),

                    const Divider(height: 24),

                    // Brand
                    _buildRow('Brand', product.brand ?? 'N/A'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ── Nutri-Score badge ──────────────────────────────────────────────────────

  Widget _buildNutriScoreBadge(double grade) {
    const grades = {5: 'A', 4: 'B', 3: 'C', 2: 'D', 1: 'E'};
    const colors = {
      5: Color(0xFF1E8F4E), // dark green
      4: Color(0xFF86BB2B), // light green
      3: Color(0xFFF5CD00), // yellow
      2: Color(0xFFEF8200), // orange
      1: Color(0xFFE63312), // red
    };

    final letter = grades[grade.toInt()] ?? '?';
    final color = colors[grade.toInt()] ?? Colors.grey;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          const Text(
            'Nutri-Score: ',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              letter,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Warning card ───────────────────────────────────────────────────────────

  Widget _buildWarningCard({
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Table row ──────────────────────────────────────────────────────────────

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section header helper ──────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
