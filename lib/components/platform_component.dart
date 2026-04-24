import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

/// Platform (nền đất / sàn) mà player có thể đứng trên.
class PlatformComponent extends PositionComponent with CollisionCallbacks {
  PlatformComponent({required Vector2 position, required Vector2 size})
      : super(position: position, size: size);

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  @override
  void render(Canvas canvas) {
    // Thân platform - đất nâu
    final bodyPaint = Paint()..color = const Color(0xFF7A5C3A);
    canvas.drawRect(Rect.fromLTWH(0, 4, size.x, size.y - 4), bodyPaint);

    // Vẽ đường vân đất
    final linePaint = Paint()
      ..color = const Color(0xFF5A3E22)
      ..strokeWidth = 1;
    for (double y = 12; y < size.y; y += 10) {
      canvas.drawLine(Offset(0, y), Offset(size.x, y), linePaint);
    }

    // Lớp cỏ xanh trên đỉnh
    final grassPaint = Paint()..color = const Color(0xFF4CAF50);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, 5), grassPaint);

    // Hiệu ứng sáng nhẹ cạnh trên
    final highlightPaint = Paint()..color = const Color(0x6680C868);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, 2), highlightPaint);
  }
}
