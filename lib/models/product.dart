class Product {
  final String barcode;
  final String productName;
  final String? brand;
  final double? nutritionGrade; // Nutri-Score (a-e converted to 1-5)
  final int servingSize; // in grams
  final double packageSize; // in grams (from label)

  // Nutrition per 100g
  final double energyKcal100g;
  final double fat100g;
  final double saturatedFat100g;
  final double carbohydrates100g;
  final double sugar100g;
  final double fiber100g;
  final double protein100g;
  final double salt100g;
  final double sodium100g;

  // Calculated per package
  final double sugarPerPackage;
  final double fatPerPackage;
  final double sodiumPerPackage;
  final double caloriesPerPackage;
  final double healthScore; // 0-100

  Product({
    required this.barcode,
    required this.productName,
    this.brand,
    this.nutritionGrade,
    required this.servingSize,
    required this.packageSize,
    required this.energyKcal100g,
    required this.fat100g,
    required this.saturatedFat100g,
    required this.carbohydrates100g,
    required this.sugar100g,
    required this.fiber100g,
    required this.protein100g,
    required this.salt100g,
    required this.sodium100g,
    required this.sugarPerPackage,
    required this.fatPerPackage,
    required this.sodiumPerPackage,
    required this.caloriesPerPackage,
    required this.healthScore,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Multiplier to convert per 100g to per package
    double multiplier = (json['package_size'] ?? 100) / 100;

    return Product(
      barcode: json['barcode'] ?? '',
      productName: json['product_name'] ?? 'Unknown Product',
      brand: json['brands'] ?? '',
      nutritionGrade: json['nutrition_grade']?.toDouble(),
      servingSize:
          int.tryParse(json['serving_size']?.replaceAll('g', '') ?? '100') ??
              100,
      packageSize: (json['package_size']?.toDouble() ?? 100),
      energyKcal100g: (json['energy_kcal_100g'] ?? 0).toDouble(),
      fat100g: (json['fat_100g'] ?? 0).toDouble(),
      saturatedFat100g: (json['saturated_fat_100g'] ?? 0).toDouble(),
      carbohydrates100g: (json['carbohydrates_100g'] ?? 0).toDouble(),
      sugar100g: (json['sugars_100g'] ?? 0).toDouble(),
      fiber100g: (json['fiber_100g'] ?? 0).toDouble(),
      protein100g: (json['proteins_100g'] ?? 0).toDouble(),
      salt100g: (json['salt_100g'] ?? 0).toDouble(),
      sodium100g: (json['sodium_100g'] ?? 0).toDouble(),
      sugarPerPackage: ((json['sugars_100g'] ?? 0) * multiplier).toDouble(),
      fatPerPackage: ((json['fat_100g'] ?? 0) * multiplier).toDouble(),
      sodiumPerPackage: ((json['sodium_100g'] ?? 0) * multiplier).toDouble(),
      caloriesPerPackage:
          ((json['energy_kcal_100g'] ?? 0) * multiplier).toDouble(),
      healthScore: 0.0, // Will be calculated
    );
  }
}
