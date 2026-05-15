import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/open_food_facts_service.dart';
import '../utils/health_score_calculator.dart';

class ProductProvider extends ChangeNotifier {
  Product? _product;
  bool _isLoading = false;
  String _error = '';

  Product? get product => _product;
  bool get isLoading => _isLoading;
  String get error => _error;

  Future<void> fetchByBarcode(String barcode) async {
    _setLoading(true);

    try {
      _product = null;
      _error = '';

      final result = await OpenFoodFactsService.searchByBarcode(
        barcode,
      );

      if (result != null) {
        _product = HealthScoreCalculator.calculate(
          result,
        );
      } else {
        _error = 'Product not found';
      }
    } catch (e) {
      _product = null;

      _error = 'Something went wrong';
    }

    _setLoading(false);
  }

  Future<void> fetchByName(String name) async {
    _setLoading(true);

    try {
      _product = null;
      _error = '';

      final result = await OpenFoodFactsService.searchByName(
        name,
      );

      if (result != null) {
        _product = HealthScoreCalculator.calculate(
          result,
        );
      } else {
        _error = 'Product not found';
      }
    } catch (e) {
      _product = null;

      _error = 'Something went wrong';
    }

    _setLoading(false);
  }

  void clear() {
    _product = null;
    _error = '';

    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;

    notifyListeners();
  }
}
