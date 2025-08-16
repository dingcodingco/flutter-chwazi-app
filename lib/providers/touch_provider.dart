import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import '../models/touch_point.dart';
import '../models/fingerprint_data.dart';
import '../utils/sound_helper.dart';
import '../utils/error_handler.dart';
import '../services/fingerprint_service.dart';

class TouchProvider extends ChangeNotifier {
  final Map<int, TouchPoint> _touchPoints = {};
  final Map<int, FingerprintData?> _touchFingerprints = {}; // 각 터치의 지문 정보
  List<TouchPoint> _selectedTouches = [];
  bool _isSelectionInProgress = false;
  bool _canSelect = false;
  DateTime? _lastSelectionTime;
  final Duration _selectionCooldown = const Duration(seconds: 2);
  
  // Multi-selection settings
  int _selectionCount = 1;
  String _selectedAnimationType = 'random';
  
  // Settings
  bool _soundEnabled = true;
  bool _hapticEnabled = true;
  double _animationSpeed = 1.0;
  
  // Selection history
  final List<int> _selectionHistory = [];
  static const int _maxHistorySize = 5;
  
  // Auto-start timer
  Timer? _autoStartTimer;
  int _lastTouchCount = 0;
  DateTime? _lastTouchCountChange;
  static const Duration _autoStartDelay = Duration(seconds: 3);

  // Color palette for touch points
  final List<Color> _colorPalette = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.pink,
    Colors.teal,
    Colors.amber,
    Colors.indigo,
    Colors.lime,
  ];

  Map<int, TouchPoint> get touchPoints => _touchPoints;
  Map<int, FingerprintData?> get touchFingerprints => _touchFingerprints;
  TouchPoint? get selectedTouch => _selectedTouches.isNotEmpty ? _selectedTouches.first : null;
  List<TouchPoint> get selectedTouches => _selectedTouches;
  bool get isSelectionInProgress => _isSelectionInProgress;
  bool get canSelect => _canSelect && !_isSelectionInProgress && !_isOnCooldown;
  bool get soundEnabled => _soundEnabled;
  bool get hapticEnabled => _hapticEnabled;
  double get animationSpeed => _animationSpeed;
  List<int> get selectionHistory => List.unmodifiable(_selectionHistory);
  int get selectionCount => _selectionCount;
  String get selectedAnimationType => _selectedAnimationType;

  bool get _isOnCooldown {
    if (_lastSelectionTime == null) return false;
    return DateTime.now().difference(_lastSelectionTime!) < _selectionCooldown;
  }

  TouchProvider() {
    _loadSettings();
  }
  
  @override
  void dispose() {
    _autoStartTimer?.cancel();
    _touchPoints.clear();
    _selectionHistory.clear();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _soundEnabled = prefs.getBool('soundEnabled') ?? true;
      _hapticEnabled = prefs.getBool('hapticEnabled') ?? true;
      _animationSpeed = prefs.getDouble('animationSpeed') ?? 1.0;
      notifyListeners();
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace);
      // Use default values on error
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('soundEnabled', _soundEnabled);
      await prefs.setBool('hapticEnabled', _hapticEnabled);
      await prefs.setDouble('animationSpeed', _animationSpeed);
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace);
    }
  }

  void addTouchPoint(int pointerId, Offset position, {double pressure = 1.0}) async {
    try {
      // Prevent duplicate touches from the same pointer
      if (_touchPoints.containsKey(pointerId)) return;
      
      // Limit maximum touches to prevent memory issues
      if (_touchPoints.length >= 10) return;

      final color = _colorPalette[_touchPoints.length % _colorPalette.length];
      final touchPoint = TouchPoint(
        id: pointerId,
        position: position,
        color: color,
        timestamp: DateTime.now(),
        pressure: pressure.clamp(0.1, 1.0),
      );
      
      _touchPoints[pointerId] = touchPoint;
      
      // 지문 체크
      final matchedFingerprint = await FingerprintService.matchFingerprint(touchPoint);
      _touchFingerprints[pointerId] = matchedFingerprint;

      _updateCanSelect();
      _checkAutoStart();
      _provideHapticFeedback();
      if (_soundEnabled) {
        SoundHelper.playTouchSound();
      }
      notifyListeners();
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace);
    }
  }

  void updateTouchPoint(int pointerId, Offset position, {double? pressure}) {
    final touchPoint = _touchPoints[pointerId];
    if (touchPoint != null) {
      _touchPoints[pointerId] = touchPoint.copyWith(
        position: position,
        pressure: pressure,
      );
      notifyListeners();
    }
  }

  void removeTouchPoint(int pointerId) {
    _touchPoints.remove(pointerId);
    _touchFingerprints.remove(pointerId);
    _updateCanSelect();
    _checkAutoStart();
    
    // Clear selection if any selected touch was removed
    _selectedTouches.removeWhere((touch) => touch.id == pointerId);
    
    notifyListeners();
  }

  void _updateCanSelect() {
    _canSelect = _touchPoints.length >= 2;
  }
  
  void _checkAutoStart() {
    final currentTouchCount = getEligibleTouchCount();
    
    // 터치 수가 변경되었는지 확인
    if (currentTouchCount != _lastTouchCount) {
      _lastTouchCount = currentTouchCount;
      _lastTouchCountChange = DateTime.now();
      
      // 기존 타이머 취소
      _autoStartTimer?.cancel();
      
      // 선택 가능한 조건이면 타이머 시작
      if (currentTouchCount >= 2 && !_isSelectionInProgress && !_isOnCooldown) {
        _autoStartTimer = Timer(_autoStartDelay, () {
          // 3초 동안 터치 수가 변하지 않았으면 자동 시작
          if (getEligibleTouchCount() == currentTouchCount && 
              currentTouchCount >= 2 && 
              !_isSelectionInProgress && 
              !_isOnCooldown) {
            selectRandomTouch();
          }
        });
      }
    }
  }

  Future<void> selectRandomTouch() async {
    try {
      if (!canSelect || _touchPoints.isEmpty) return;

      _isSelectionInProgress = true;
      _selectedTouches.clear();
      notifyListeners();
      
      // Log selection started event
      final eligibleCount = getEligibleTouchCount();
      FirebaseAnalytics.instance.logEvent(
        name: 'selection_started',
        parameters: {
          'touch_count': eligibleCount,
          'winner_count': _selectionCount.clamp(1, eligibleCount),
          'animation_type': _selectedAnimationType,
          'auto_start': _autoStartTimer != null,
        },
      );

      // Simulate selection animation duration
      await Future.delayed(Duration(milliseconds: (2000 / _animationSpeed).round()));

      // Double-check touches still exist after animation
      if (_touchPoints.isEmpty) {
        _isSelectionInProgress = false;
        notifyListeners();
        return;
      }

      // 등록된 지문이 없는 터치 포인트만 필터링
      final eligibleTouchIds = _touchPoints.keys.where((id) {
        return _touchFingerprints[id] == null; // 지문이 등록되지 않은 터치만
      }).toList();
      
      if (eligibleTouchIds.isEmpty) {
        // 모든 터치가 등록된 지문인 경우
        _isSelectionInProgress = false;
        notifyListeners();
        return;
      }
      
      // Ensure selection count doesn't exceed eligible touches
      final actualSelectionCount = _selectionCount.clamp(1, eligibleTouchIds.length);
      
      // Shuffle and select multiple touch points
      final shuffled = List<int>.from(eligibleTouchIds)..shuffle();
      final selectedIds = shuffled.take(actualSelectionCount).toList();
      
      for (final selectedId in selectedIds) {
        final touchPoint = _touchPoints[selectedId];
        if (touchPoint != null) {
          touchPoint.isSelected = true;
          _selectedTouches.add(touchPoint);
          _addToHistory(selectedId);
        }
      }

      _isSelectionInProgress = false;
      _lastSelectionTime = DateTime.now();
      _provideHapticFeedback(intense: true);
      if (_soundEnabled) {
        SoundHelper.playSelectionSound();
      }
      
      // Log selection completed event
      FirebaseAnalytics.instance.logEvent(
        name: 'selection_completed',
        parameters: {
          'touch_count': eligibleTouchIds.length,
          'winner_count': actualSelectionCount,
          'selected_count': _selectedTouches.length,
        },
      );
      
      notifyListeners();
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace);
      _isSelectionInProgress = false;
      notifyListeners();
    }
  }

  void _addToHistory(int touchId) {
    _selectionHistory.insert(0, touchId);
    if (_selectionHistory.length > _maxHistorySize) {
      _selectionHistory.removeLast();
    }
  }

  void clearAllTouches() {
    _touchPoints.clear();
    _touchFingerprints.clear();
    _selectedTouches.clear();
    _canSelect = false;
    _autoStartTimer?.cancel();
    _lastTouchCount = 0;
    notifyListeners();
  }

  void resetSelection() {
    _selectedTouches.clear();
    for (var touch in _touchPoints.values) {
      touch.isSelected = false;
    }
    notifyListeners();
  }

  Future<void> _provideHapticFeedback({bool intense = false}) async {
    if (!_hapticEnabled) return;
    
    try {
      if (await Vibration.hasVibrator() ?? false) {
        if (intense) {
          await Vibration.vibrate(duration: 50);
        } else {
          await Vibration.vibrate(duration: 10);
        }
      }
    } catch (e) {
      // Haptic feedback not available
    }
  }

  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
    _saveSettings();
    notifyListeners();
  }

  void setHapticEnabled(bool enabled) {
    _hapticEnabled = enabled;
    _saveSettings();
    notifyListeners();
  }

  void setAnimationSpeed(double speed) {
    _animationSpeed = speed;
    _saveSettings();
    notifyListeners();
  }
  
  void setSelectionCount(int count) {
    _selectionCount = count.clamp(1, 10);
    notifyListeners();
  }
  
  void setSelectedAnimationType(String type) {
    _selectedAnimationType = type;
    notifyListeners();
  }
  
  int getEligibleTouchCount() {
    return _touchPoints.keys.where((id) => _touchFingerprints[id] == null).length;
  }
  
  String getRandomAnimationType() {
    final types = ['shark', 'explosion', 'blackhole', 'lightning', 'heart', 'confetti'];
    return types[Random().nextInt(types.length)];
  }
}