import '../models/product.dart';

/// Calculates a 0–100 health score for a product.
///
/// STRATEGY (in priority order):
///   1. If the API returned a Nutri-Score grade (a–e), map it directly.
///      Nutri-Score is a scientifically validated European scoring system —
///      far more reliable than any manual threshold we could write.
///   2. If no Nutri-Score is available, fall back to a WHO-guideline-based
///      calculation using per-100g nutrient values.
///
/// WHY WE REMOVED THE KEYWORD LIST:
///   Checking the product *name* for words like "chips" or "cola" is
///   unreliable. "Dark Chocolate 85%" is healthy but would have been
///   penalised. A zero-sugar "Cola Flavored Water" would also be penalised
///   unfairly. Nutrition values are the only trustworthy signal.
class HealthScoreCalculator {
  // ─── Nutri-Score → Health Score mapping ────────────────────────────────────
  // nutritionGrade is already converted in OpenFoodFactsService:
  //   a=5, b=4, c=3, d=2, e=1, unknown=0
  static Map<double, double> _nutriScoreMap = {
    5: 95, // A – excellent
    4: 78, // B – good
    3: 58, // C – moderate
    2: 35, // D – poor
    1: 15, // E – very poor
  };

  // ─── WHO / scientific daily reference values (per 100 g) ──────────────────
  // Sources: WHO guidelines, UK FSA nutrient profiling model.
  static const double _sugarRedPer100g = 22.5; // >22.5 g = high
  static const double _sugarAmberPer100g = 5.0; // >5 g = medium

  static const double _fatRedPer100g = 17.5; // >17.5 g = high
  static const double _fatAmberPer100g = 3.0; // >3 g = medium

  static const double _satFatRedPer100g = 5.0; // >5 g = high
  static const double _satFatAmberPer100g = 1.5; // >1.5 g = medium

  static const double _sodiumRedPer100g = 0.6; // >0.6 g = high (=1.5 g salt)
  static const double _sodiumAmberPer100g = 0.1; // >0.1 g = medium

  static const double _fiberBonusPer100g = 3.0; // ≥3 g = good fibre
  static const double _proteinBonusPer100g = 5.0; // ≥5 g = good protein

  // ──────────────────────────────────────────────────────────────────────────

  static Product calculate(Product product) {
    double score;

    if (product.nutritionGrade != null &&
        product.nutritionGrade! > 0 &&
        _nutriScoreMap.containsKey(product.nutritionGrade)) {
      // ── Path 1: Use Nutri-Score directly ──────────────────────────────────
      score = _nutriScoreMap[product.nutritionGrade]!;
    } else {
      // ── Path 2: Fallback – WHO-based per-100g calculation ─────────────────
      score = _calculateFromNutrients(product);
    }

    return Product(
      barcode: product.barcode,
      productName: product.productName,
      brand: product.brand,
      nutritionGrade: product.nutritionGrade,
      servingSize: product.servingSize,
      packageSize: product.packageSize,
      energyKcal100g: product.energyKcal100g,
      fat100g: product.fat100g,
      saturatedFat100g: product.saturatedFat100g,
      carbohydrates100g: product.carbohydrates100g,
      sugar100g: product.sugar100g,
      fiber100g: product.fiber100g,
      protein100g: product.protein100g,
      salt100g: product.salt100g,
      sodium100g: product.sodium100g,
      sugarPerPackage: product.sugarPerPackage,
      fatPerPackage: product.fatPerPackage,
      sodiumPerPackage: product.sodiumPerPackage,
      caloriesPerPackage: product.caloriesPerPackage,
      healthScore: score.clamp(0.0, 100.0),
    );
  }

  /// Fallback scorer used when no Nutri-Score is available.
  /// All thresholds are applied to per-100g values so the score is
  /// independent of package size.
  static double _calculateFromNutrients(Product p) {
    double score = 100;

    // ── Sugar (per 100g) ────────────────────────────────────────────────────
    if (p.sugar100g > _sugarRedPer100g) {
      score -= 30;
    } else if (p.sugar100g > _sugarAmberPer100g) {
      score -= 15;
    }

    // ── Total Fat (per 100g) ────────────────────────────────────────────────
    if (p.fat100g > _fatRedPer100g) {
      score -= 25;
    } else if (p.fat100g > _fatAmberPer100g) {
      score -= 12;
    }

    // ── Saturated Fat (per 100g) ────────────────────────────────────────────
    if (p.saturatedFat100g > _satFatRedPer100g) {
      score -= 15;
    } else if (p.saturatedFat100g > _satFatAmberPer100g) {
      score -= 7;
    }

    // ── Sodium (per 100g) ───────────────────────────────────────────────────
    if (p.sodium100g > _sodiumRedPer100g) {
      score -= 20;
    } else if (p.sodium100g > _sodiumAmberPer100g) {
      score -= 10;
    }

    // ── Fibre bonus (per 100g) ──────────────────────────────────────────────
    if (p.fiber100g >= _fiberBonusPer100g) {
      score += 10;
    }

    // ── Protein bonus (per 100g) ────────────────────────────────────────────
    if (p.protein100g >= _proteinBonusPer100g) {
      score += 5;
    }

    return score;
  }
}
