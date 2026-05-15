import 'package:openfoodfacts/openfoodfacts.dart' as off;

import '../models/product.dart';

class OpenFoodFactsService {
  static void initialize() {
    off.OpenFoodAPIConfiguration.userAgent = off.UserAgent(
      name: 'NutriHealth Scanner',
    );

    off.OpenFoodAPIConfiguration.globalLanguages = [
      off.OpenFoodFactsLanguage.ENGLISH
    ];

    off.OpenFoodAPIConfiguration.globalCountry = off.OpenFoodFactsCountry.INDIA;
  }

  // SEARCH BY BARCODE
  static Future<Product?> searchByBarcode(String barcode) async {
    try {
      final config = off.ProductQueryConfiguration(
        barcode,
        language: off.OpenFoodFactsLanguage.ENGLISH,
        fields: [
          off.ProductField.ALL,
        ],
        version: off.ProductQueryVersion.v3,
      );

      final result = await off.OpenFoodAPIClient.getProductV3(config);

      if (result.product == null) {
        return null;
      }

      final product = result.product!;

      return _mapProduct(
        product,
        barcode,
      );
    } catch (e) {
      print(e);

      return null;
    }
  }

  // SEARCH BY NAME
  static Future<Product?> searchByName(String name) async {
    try {
      final configuration = off.ProductSearchQueryConfiguration(
        parametersList: [
          off.SearchTerms(
            terms: [name],
          ),
        ],
        language: off.OpenFoodFactsLanguage.ENGLISH,
        version: off.ProductQueryVersion.v3,
      );

      final result = await off.OpenFoodAPIClient.searchProducts(
        null,
        configuration,
      );

      if (result.products == null || result.products!.isEmpty) {
        return null;
      }

      final product = result.products!.first;

      return _mapProduct(
        product,
        product.barcode ?? '',
      );
    } catch (e) {
      print(e);

      return null;
    }
  }

  // MAP API DATA TO LOCAL MODEL
  static Product _mapProduct(
    off.Product product,
    String barcode,
  ) {
    final packageSize = _extractPackageSize(
      product.quantity,
    );

    return Product(
      barcode: barcode,
      productName: product.productName ?? 'Unknown Product',
      brand: product.brands,
      nutritionGrade: _convertNutriGrade(
        product.nutriscore,
      ),
      servingSize: _extractServingSize(
        product.servingSize,
      ),
      packageSize: packageSize,
      energyKcal100g: product.nutriments?.getValue(
            off.Nutrient.energyKCal,
            off.PerSize.oneHundredGrams,
          ) ??
          0,
      fat100g: product.nutriments?.getValue(
            off.Nutrient.fat,
            off.PerSize.oneHundredGrams,
          ) ??
          0,
      saturatedFat100g: product.nutriments?.getValue(
            off.Nutrient.saturatedFat,
            off.PerSize.oneHundredGrams,
          ) ??
          0,
      carbohydrates100g: product.nutriments?.getValue(
            off.Nutrient.carbohydrates,
            off.PerSize.oneHundredGrams,
          ) ??
          0,
      sugar100g: product.nutriments?.getValue(
            off.Nutrient.sugars,
            off.PerSize.oneHundredGrams,
          ) ??
          0,
      fiber100g: product.nutriments?.getValue(
            off.Nutrient.fiber,
            off.PerSize.oneHundredGrams,
          ) ??
          0,
      protein100g: product.nutriments?.getValue(
            off.Nutrient.proteins,
            off.PerSize.oneHundredGrams,
          ) ??
          0,
      salt100g: product.nutriments?.getValue(
            off.Nutrient.salt,
            off.PerSize.oneHundredGrams,
          ) ??
          0,
      sodium100g: product.nutriments?.getValue(
            off.Nutrient.sodium,
            off.PerSize.oneHundredGrams,
          ) ??
          0,
      sugarPerPackage: _calculatePerPackage(
        product.nutriments?.getValue(
              off.Nutrient.sugars,
              off.PerSize.oneHundredGrams,
            ) ??
            0,
        packageSize,
      ),
      fatPerPackage: _calculatePerPackage(
        product.nutriments?.getValue(
              off.Nutrient.fat,
              off.PerSize.oneHundredGrams,
            ) ??
            0,
        packageSize,
      ),
      sodiumPerPackage: _calculatePerPackage(
        product.nutriments?.getValue(
              off.Nutrient.sodium,
              off.PerSize.oneHundredGrams,
            ) ??
            0,
        packageSize,
      ),
      caloriesPerPackage: _calculatePerPackage(
        product.nutriments?.getValue(
              off.Nutrient.energyKCal,
              off.PerSize.oneHundredGrams,
            ) ??
            0,
        packageSize,
      ),
      healthScore: 0,
    );
  }

  // CONVERT NUTRI SCORE
  static double _convertNutriGrade(dynamic grade) {
    switch (grade?.toString().toLowerCase()) {
      case 'a':
        return 5;

      case 'b':
        return 4;

      case 'c':
        return 3;

      case 'd':
        return 2;

      case 'e':
        return 1;

      default:
        return 0;
    }
  }

  static double _extractPackageSize(String? quantity) {
    if (quantity == null) {
      return 100;
    }

    final regex = RegExp(r'(\d+)');

    final match = regex.firstMatch(quantity);

    if (match != null) {
      return double.tryParse(
            match.group(1)!,
          ) ??
          100;
    }

    return 100;
  }

  static int _extractServingSize(String? serving) {
    if (serving == null) {
      return 100;
    }

    final regex = RegExp(r'(\d+)');

    final match = regex.firstMatch(serving);

    if (match != null) {
      return int.tryParse(
            match.group(1)!,
          ) ??
          100;
    }

    return 100;
  }

  static double _calculatePerPackage(
    double per100g,
    double packageSize,
  ) {
    return (per100g * packageSize) / 100;
  }
}
