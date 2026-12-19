import 'package:flutter/material.dart';

class ContainerDimensionController extends ChangeNotifier {
  double _radius = 50.0;
  String? _errorMessage;

  double get radius => _radius;
  String? get errorMessage => _errorMessage;

  void updateRadius(String input) {
    if (input.isEmpty) {
      _errorMessage = 'Vui lòng nhập bán kính (từ 10 đến 200)';
      notifyListeners();
      return;
    }

    final double? newValue = double.tryParse(input);
    if (newValue == null || newValue < 10 || newValue > 200) {
      _errorMessage = 'Bán kính phải nằm trong khoảng từ 10 đến 200 pixel!';
    } else {
      _radius = newValue;
      _errorMessage = null;
    }
    notifyListeners();
  }
}