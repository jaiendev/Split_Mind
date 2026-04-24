import 'dart:ui';
import 'dart:math' as math;
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Cánh cửa đích — đóng khi chưa đến, mở ra khi player chạm vào.
class GoalComponent extends PositionComponent with CollisionCallbacks {
  final String label;
  bool isReached = false;

  // Tiến trình mở cửa (0 = đóng, 1 = mở hoàn toàn)
  double _openProgress = 0.0;
  double _glowTime = 0;

  GoalComponent({
    required Vector2 position,
    required this.label,
  }) : super(position: position, size: Vector2(24, 52));

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox(isSolid: true));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _glowTime += dt;
    if (isReached && _openProgress < 1.0) {
      _openProgress = (_openProgress + dt * 1.8).clamp(0.0, 1.0);
    }
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;

    final Color frameColor =
        label == 'A' ? const Color(0xFF4488FF) : const Color(0xFFFF4488);
    final Color doorColor =
        label == 'A' ? const Color(0xFF1A3A6E) : const Color(0xFF6E1A3A);
    final Color glowColor =
        label == 'A' ? const Color(0xFF88CCFF) : const Color(0xFFFF88CC);

    // --- Nền bên trong cửa ---
    canvas.drawRect(
      Rect.fromLTWH(2, 2, w - 4, h - 2),
      Paint()..color = const Color(0xFF0A0A1A),
    );

    // --- Ánh sáng bên trong (sáng lên khi mở) ---
    if (_openProgress > 0) {
      final glowAlpha =
          (0.5 + 0.4 * math.sin(_glowTime * 4)).clamp(0.0, 1.0) * _openProgress;
      canvas.drawRect(
        Rect.fromLTWH(2, 2, w - 4, h - 2),
        Paint()
          ..color = glowColor.withOpacity(glowAlpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      // Tia sáng
      final cx = w / 2;
      final cy = h * 0.4;
      final rayPaint = Paint()
        ..color = glowColor.withOpacity(0.2 * _openProgress)
        ..strokeWidth = 2;
      for (int i = 0; i < 6; i++) {
        final angle = (i / 6) * math.pi * 2 + _glowTime * 0.6;
        canvas.drawLine(
          Offset(cx, cy),
          Offset(cx + math.cos(angle) * 14, cy + math.sin(angle) * 18),
          rayPaint,
        );
      }
    }

    // --- Cánh cửa (thu hẹp theo perspective khi xoay ra) ---
    final doorWidth = (w - 4) * (1.0 - _openProgress * 0.95);
    if (doorWidth > 0.5) {
      // Thân cửa
      canvas.drawRect(
        Rect.fromLTWH(2, 2, doorWidth, h - 4),
        Paint()..color = doorColor,
      );

      // Ô cửa sổ nhỏ
      if (doorWidth > 8) {
        final winW = doorWidth * 0.55;
        final winH = h * 0.22;
        final winX = 2 + (doorWidth - winW) / 2;
        final winY = h * 0.18;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(winX, winY, winW, winH),
            const Radius.circular(2),
          ),
          Paint()..color = glowColor.withOpacity(0.3 + 0.2 * _openProgress),
        );
        canvas.drawLine(
          Offset(winX, winY + winH / 2),
          Offset(winX + winW, winY + winH / 2),
          Paint()
            ..color = frameColor.withOpacity(0.4)
            ..strokeWidth = 1,
        );
      }

      // Tay nắm cửa
      if (doorWidth > 5) {
        canvas.drawCircle(
          Offset(2 + doorWidth - 5.0, h * 0.54),
          2.5,
          Paint()..color = const Color(0xFFFFD700),
        );
      }

      // Đổ bóng mép cửa (hiệu ứng 3D)
      canvas.drawRect(
        Rect.fromLTWH(2 + doorWidth - 3, 2, 3, h - 4),
        Paint()
          ..color = const Color(0x55000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }

    // --- Khung cửa ---
    canvas.drawRect(
      Rect.fromLTWH(1, 0, w - 2, h),
      Paint()
        ..color = frameColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    // Ngưỡng cửa
    canvas.drawLine(
      Offset(0, h),
      Offset(w, h),
      Paint()
        ..color = frameColor
        ..strokeWidth = 3,
    );

    // Chữ label A / B
    final labelPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: isReached ? const Color(0xFFFFFFFF) : frameColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    labelPainter.layout();
    labelPainter.paint(
      canvas,
      Offset((w - labelPainter.width) / 2, h * 0.72),
    );

    // Dấu check khi cửa đã mở hoàn toàn
    if (_openProgress > 0.9) {
      final opacity = ((_openProgress - 0.9) * 10).clamp(0.0, 1.0);
      final checkPaint = Paint()
        ..color = const Color(0xFF00E676).withOpacity(opacity)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final cx = w / 2;
      final cy = h * 0.4;
      canvas.drawPath(
        Path()
          ..moveTo(cx - 5, cy)
          ..lineTo(cx - 1, cy + 5)
          ..lineTo(cx + 6, cy - 5),
        checkPaint,
      );
    }
  }
}
