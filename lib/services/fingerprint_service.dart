import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/fingerprint_data.dart';
import '../models/touch_point.dart';

class FingerprintService {
  static const String _storageKey = 'registered_fingerprints';
  static const double _matchThreshold = 0.85; // 85% 유사도
  
  // 등록된 지문 목록 가져오기
  static Future<List<FingerprintData>> getRegisteredFingerprints() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> fingerprintStrings = prefs.getStringList(_storageKey) ?? [];
      return fingerprintStrings
          .map((str) => FingerprintData.fromJsonString(str))
          .toList();
    } catch (e) {
      return [];
    }
  }
  
  // 지문 등록
  static Future<bool> registerFingerprint(String name, List<double> touchPattern) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existingFingerprints = await getRegisteredFingerprints();
      
      final newFingerprint = FingerprintData(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        touchPattern: touchPattern,
        createdAt: DateTime.now(),
      );
      
      existingFingerprints.add(newFingerprint);
      
      final fingerprintStrings = existingFingerprints
          .map((fp) => fp.toJsonString())
          .toList();
      
      return await prefs.setStringList(_storageKey, fingerprintStrings);
    } catch (e) {
      return false;
    }
  }
  
  // 지문 삭제
  static Future<bool> removeFingerprint(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existingFingerprints = await getRegisteredFingerprints();
      
      existingFingerprints.removeWhere((fp) => fp.id == id);
      
      final fingerprintStrings = existingFingerprints
          .map((fp) => fp.toJsonString())
          .toList();
      
      return await prefs.setStringList(_storageKey, fingerprintStrings);
    } catch (e) {
      return false;
    }
  }
  
  // 터치가 등록된 지문과 일치하는지 확인
  static Future<FingerprintData?> matchFingerprint(TouchPoint touchPoint) async {
    final registeredFingerprints = await getRegisteredFingerprints();
    final touchPattern = _createTouchPattern(touchPoint);
    
    for (final fingerprint in registeredFingerprints) {
      final similarity = _calculateSimilarity(touchPattern, fingerprint.touchPattern);
      if (similarity >= _matchThreshold) {
        return fingerprint;
      }
    }
    
    return null;
  }
  
  // 터치 포인트에서 패턴 생성
  static List<double> _createTouchPattern(TouchPoint touchPoint) {
    // 실제로는 더 복잡한 패턴을 생성해야 하지만, 
    // 여기서는 간단하게 압력과 위치 정보를 사용
    return [
      touchPoint.pressure,
      touchPoint.position.dx / 1000, // 정규화
      touchPoint.position.dy / 1000, // 정규화
      // 더 많은 특징을 추가할 수 있음
    ];
  }
  
  // 두 패턴 간의 유사도 계산
  static double _calculateSimilarity(List<double> pattern1, List<double> pattern2) {
    if (pattern1.length != pattern2.length) return 0.0;
    
    double sumSquaredDiff = 0.0;
    for (int i = 0; i < pattern1.length; i++) {
      sumSquaredDiff += pow(pattern1[i] - pattern2[i], 2);
    }
    
    // 유클리드 거리를 유사도로 변환 (0-1 범위)
    final distance = sqrt(sumSquaredDiff);
    return max(0.0, 1.0 - distance);
  }
}