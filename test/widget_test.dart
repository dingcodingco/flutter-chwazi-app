import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/providers/touch_provider.dart';
import 'package:flutter_application_1/models/touch_point.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('TouchProvider Tests', () {
    test('TouchProvider should initialize with empty state', () {
      final provider = TouchProvider();
      
      expect(provider.touchPoints.isEmpty, true);
      expect(provider.selectedTouches.isEmpty, true);
      expect(provider.canSelect, false);
      expect(provider.selectionCount, 1);
      expect(provider.selectedAnimationType, 'random');
    });

    test('TouchProvider should add and remove touch points', () {
      final provider = TouchProvider();
      
      // Add touch point
      provider.addTouchPoint(1, const Offset(100, 100));
      expect(provider.touchPoints.length, 1);
      expect(provider.touchPoints.containsKey(1), true);
      
      // Add another touch point
      provider.addTouchPoint(2, const Offset(200, 200));
      expect(provider.touchPoints.length, 2);
      
      // Remove touch point
      provider.removeTouchPoint(1);
      expect(provider.touchPoints.length, 1);
      expect(provider.touchPoints.containsKey(1), false);
      expect(provider.touchPoints.containsKey(2), true);
    });

    test('TouchProvider should enable selection with 2+ touches', () {
      final provider = TouchProvider();
      
      // Initially cannot select
      expect(provider.canSelect, false);
      
      // Add one touch - still cannot select
      provider.addTouchPoint(1, const Offset(100, 100));
      expect(provider.canSelect, false);
      
      // Add second touch - now can select
      provider.addTouchPoint(2, const Offset(200, 200));
      expect(provider.canSelect, true);
    });

    test('TouchProvider should limit to 10 touches', () {
      final provider = TouchProvider();
      
      // Add 11 touches
      for (int i = 0; i < 11; i++) {
        provider.addTouchPoint(i, Offset(i * 50.0, i * 50.0));
      }
      
      // Should only have 10 touches
      expect(provider.touchPoints.length, 10);
    });

    test('TouchProvider should update selection count', () {
      final provider = TouchProvider();
      
      expect(provider.selectionCount, 1);
      
      provider.setSelectionCount(3);
      expect(provider.selectionCount, 3);
      
      // Should clamp to valid range
      provider.setSelectionCount(15);
      expect(provider.selectionCount, 10);
      
      provider.setSelectionCount(0);
      expect(provider.selectionCount, 1);
    });

    test('TouchProvider should change animation type', () {
      final provider = TouchProvider();
      
      expect(provider.selectedAnimationType, 'random');
      
      provider.setSelectedAnimationType('shark');
      expect(provider.selectedAnimationType, 'shark');
      
      provider.setSelectedAnimationType('explosion');
      expect(provider.selectedAnimationType, 'explosion');
    });

    test('TouchProvider should clear all touches', () {
      final provider = TouchProvider();
      
      // Add multiple touches
      provider.addTouchPoint(1, const Offset(100, 100));
      provider.addTouchPoint(2, const Offset(200, 200));
      provider.addTouchPoint(3, const Offset(300, 300));
      
      expect(provider.touchPoints.length, 3);
      
      // Clear all
      provider.clearAllTouches();
      
      expect(provider.touchPoints.isEmpty, true);
      expect(provider.selectedTouches.isEmpty, true);
      expect(provider.canSelect, false);
    });

    test('TouchProvider should get random animation type', () {
      final provider = TouchProvider();
      
      final animationTypes = ['shark', 'explosion', 'blackhole', 'lightning', 'heart', 'confetti'];
      final randomType = provider.getRandomAnimationType();
      
      expect(animationTypes.contains(randomType), true);
    });

    test('TouchProvider should count eligible touches', () {
      final provider = TouchProvider();
      
      // Initially no eligible touches
      expect(provider.getEligibleTouchCount(), 0);
      
      // Add touches (all are eligible since no fingerprints registered)
      provider.addTouchPoint(1, const Offset(100, 100));
      provider.addTouchPoint(2, const Offset(200, 200));
      
      expect(provider.getEligibleTouchCount(), 2);
    });
  });

  group('TouchPoint Model Tests', () {
    test('TouchPoint should create with correct properties', () {
      final touchPoint = TouchPoint(
        id: 1,
        position: const Offset(100, 200),
        color: Colors.red,
        timestamp: DateTime.now(),
        pressure: 0.8,
      );
      
      expect(touchPoint.id, 1);
      expect(touchPoint.position, const Offset(100, 200));
      expect(touchPoint.color, Colors.red);
      expect(touchPoint.pressure, 0.8);
      expect(touchPoint.isSelected, false);
    });

    test('TouchPoint should copy with new values', () {
      final original = TouchPoint(
        id: 1,
        position: const Offset(100, 200),
        color: Colors.red,
        timestamp: DateTime.now(),
        pressure: 0.8,
      );
      
      final copied = original.copyWith(
        position: const Offset(150, 250),
        pressure: 0.9,
      );
      
      expect(copied.id, original.id);
      expect(copied.position, const Offset(150, 250));
      expect(copied.color, original.color);
      expect(copied.timestamp, original.timestamp);
      expect(copied.pressure, 0.9);
    });
  });
}