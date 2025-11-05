import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 全局阅读器偏好，持久化后可放 SharedPreferences
class ReaderConfig extends ChangeNotifier {
  final SharedPreferences _prefs;
  ReaderConfig(this._prefs);
  // 默认值
  Axis _axis = Axis.horizontal;
  double _brightness = 0.5; // 系统亮度记忆
  bool _darkMode = false;

  /* -------------------- getter -------------------- */
  Axis get axis => _axis;
  double get brightness => _brightness;
  bool get darkMode => _darkMode;

  /* -------------------- setter -------------------- */
  set axis(Axis v) {
    _axis = v;
    _prefs.setString('reader_axis', v.name);  
    notifyListeners();
  }

  set brightness(double v) {
    _brightness = v;
    _prefs.setDouble('reader_brightness', v);
    notifyListeners();
  }

  set darkMode(bool v) {
    _darkMode = v;
    _prefs.setBool('reader_darkMode', v);
    notifyListeners();
  }
  
  List<bool> get axisToggleStatus =>
    [axis == Axis.horizontal, axis == Axis.vertical];

  static Future<ReaderConfig> load() async{
    final pref = await SharedPreferences.getInstance();
    return ReaderConfig(pref)
            .._load();
  }
  
  void _load(){
    _axis = Axis.values.byName(_prefs.getString('reader_axis') ?? 'horizontal');
    _brightness = _prefs.getDouble('reader_brightness') ?? 0.5;
    _darkMode = _prefs.getBool('reader_darkMode') ?? false;
  }
}