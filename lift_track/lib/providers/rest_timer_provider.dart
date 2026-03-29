// lib/providers/rest_timer_provider.dart

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class RestTimerProvider extends ChangeNotifier {
  Timer? _timer;
  int _remaining = 0;
  int _duration = 90;
  bool _finished = false;

  bool get isRunning => _timer != null && _remaining > 0;
  bool get finished => _finished;
  int get remaining => _remaining;
  int get duration => _duration;

  String get displayTime {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  double get progress => _duration > 0 ? (_duration - _remaining) / _duration : 0;

  void setDuration(int seconds) {
    _duration = seconds;
  }

  void start({int? customDuration}) {
    _remaining = customDuration ?? _duration;
    _finished = false;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _remaining--;
      if (_remaining <= 0) {
        _remaining = 0;
        _finished = true;
        _timer?.cancel();
        _timer = null;
        HapticFeedback.heavyImpact();
      }
      notifyListeners();
    });
    notifyListeners();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _remaining = 0;
    _finished = false;
    notifyListeners();
  }

  void addTime(int seconds) {
    _remaining += seconds;
    if (_timer == null && _remaining > 0) {
      _finished = false;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        _remaining--;
        if (_remaining <= 0) {
          _remaining = 0;
          _finished = true;
          _timer?.cancel();
          _timer = null;
          HapticFeedback.heavyImpact();
        }
        notifyListeners();
      });
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
