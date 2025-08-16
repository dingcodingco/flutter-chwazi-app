import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';

class IconGenerator {
  static Future<void> generateIcons() async {
    // Generate app icon (1024x1024)
    final appIcon = await _generateAppIcon();
    await _saveImage(appIcon, 'assets/icon/app_icon.png', 1024, 1024);
    
    // Generate foreground icon for adaptive icon
    final foregroundIcon = await _generateForegroundIcon();
    await _saveImage(foregroundIcon, 'assets/icon/app_icon_foreground.png', 512, 512);
    
    // Generate splash logo
    final splashLogo = await _generateSplashLogo();
    await _saveImage(splashLogo, 'assets/icon/splash_logo.png', 512, 512);
    
    print('Icons generated successfully!');
  }
  
  static Future<ui.Image> _generateAppIcon() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 1024, 1024));
    
    // Background gradient
    final gradient = ui.Gradient.radial(
      const Offset(512, 512),
      512,
      [
        const Color(0xFF7C4DFF),
        const Color(0xFF5C3DC4),
      ],
    );
    
    final bgPaint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(const Offset(512, 512), 512, bgPaint);
    
    // Draw multiple touch points
    final touchPoints = [
      const Offset(400, 350),
      const Offset(600, 400),
      const Offset(450, 550),
      const Offset(550, 600),
    ];
    
    final colors = [
      Colors.red.shade300,
      Colors.blue.shade300,
      Colors.green.shade300,
      Colors.orange.shade300,
    ];
    
    for (int i = 0; i < touchPoints.length; i++) {
      final paint = Paint()
        ..color = colors[i].withOpacity(0.9)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(touchPoints[i], 80, paint);
      
      // White border
      final borderPaint = Paint()
        ..color = Colors.white.withOpacity(0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8;
      
      canvas.drawCircle(touchPoints[i], 80, borderPaint);
    }
    
    // Add star to one touch point
    _drawStar(canvas, touchPoints[1], 40, Colors.white);
    
    final picture = recorder.endRecording();
    return picture.toImage(1024, 1024);
  }
  
  static Future<ui.Image> _generateForegroundIcon() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 512, 512));
    
    // Draw touch points only
    final touchPoints = [
      const Offset(200, 175),
      const Offset(300, 200),
      const Offset(225, 275),
      const Offset(275, 300),
    ];
    
    final colors = [
      Colors.red.shade400,
      Colors.blue.shade400,
      Colors.green.shade400,
      Colors.orange.shade400,
    ];
    
    for (int i = 0; i < touchPoints.length; i++) {
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(touchPoints[i], 40, paint);
      
      // White border
      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4;
      
      canvas.drawCircle(touchPoints[i], 40, borderPaint);
    }
    
    // Add star to one touch point
    _drawStar(canvas, touchPoints[1], 20, Colors.white);
    
    final picture = recorder.endRecording();
    return picture.toImage(512, 512);
  }
  
  static Future<ui.Image> _generateSplashLogo() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 512, 512));
    
    // Draw simple logo
    final touchPoints = [
      const Offset(200, 200),
      const Offset(300, 220),
      const Offset(250, 300),
    ];
    
    final colors = [
      Colors.white.withOpacity(0.9),
      Colors.white.withOpacity(0.8),
      Colors.white.withOpacity(0.7),
    ];
    
    for (int i = 0; i < touchPoints.length; i++) {
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(touchPoints[i], 50, paint);
    }
    
    final picture = recorder.endRecording();
    return picture.toImage(512, 512);
  }
  
  static void _drawStar(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    final path = Path();
    final angle = -90 * (3.14159 / 180);
    
    for (int i = 0; i < 5; i++) {
      final x = center.dx + radius * ui.lerpDouble(1, 0.5, i.isEven ? 0 : 1)! * 
          ui.lerpDouble(1, 1, 0)! * ui.lerpDouble(1, 1, 0)! *
          (i.isEven ? 1 : 0.5) * 
          ui.lerpDouble(
            1,
            0,
            (angle + (i * 72 * 3.14159 / 180)).abs() / 3.14159
          )!;
      final y = center.dy + radius * ui.lerpDouble(1, 0.5, i.isEven ? 0 : 1)! * 
          ui.lerpDouble(1, 1, 0)! * ui.lerpDouble(1, 1, 0)! *
          (i.isEven ? 1 : 0.5) * 
          ui.lerpDouble(
            0,
            1,
            (angle + (i * 72 * 3.14159 / 180)).abs() / 3.14159
          )!;
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    
    path.close();
    canvas.drawPath(path, paint);
  }
  
  static Future<void> _saveImage(ui.Image image, String path, int width, int height) async {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData != null) {
      final file = File(path);
      await file.writeAsBytes(byteData.buffer.asUint8List());
    }
  }
}