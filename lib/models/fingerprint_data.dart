import 'dart:convert';

class FingerprintData {
  final String id;
  final String name;
  final List<double> touchPattern; // 터치 패턴 데이터 (압력, 크기 등)
  final DateTime createdAt;
  
  FingerprintData({
    required this.id,
    required this.name,
    required this.touchPattern,
    required this.createdAt,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'touchPattern': touchPattern,
      'createdAt': createdAt.toIso8601String(),
    };
  }
  
  factory FingerprintData.fromJson(Map<String, dynamic> json) {
    return FingerprintData(
      id: json['id'],
      name: json['name'],
      touchPattern: List<double>.from(json['touchPattern']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
  
  String toJsonString() => jsonEncode(toJson());
  
  factory FingerprintData.fromJsonString(String jsonString) {
    return FingerprintData.fromJson(jsonDecode(jsonString));
  }
}