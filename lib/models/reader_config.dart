import 'package:flutter/material.dart';

class ReaderConfig extends ChangeNotifier {
  Axis _axis = Axis.horizontal; // 默认横向

  Axis get axis => _axis;

  set axis(Axis v) {
    _axis = v;
    notifyListeners();
  }
}