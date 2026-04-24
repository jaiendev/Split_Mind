import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

/// Platform ẩn - chỉ xuất hiện khi được kích hoạt bởi switch.
/// Khi ẩn: không có hitbox, vẽ mờ.
/// Khi hiện: có hitbox, player đứng được.
class HiddenPlatformComponent extends PositionComponent
    with CollisionCallbacks {
  bool isVisible = false;
  RectangleHitbox? _hitbox;

  HiddenPlatformComponent({required Vector2 position, required Vector2 size})
      : super(position: position, size: size);

  @override
  Future<void> onLoad() async {
    // Bắt đầu ở trạng thái ẩn — không có hitbox
  }

  void show() {
    if (!isVisible) {
      isVisible = true;
      _hitbox = RectangleHitbox();
      add(_hitbox!);
    }
  }

  void hide() {
    if (isVisible) {
      isVisible = false;
      if (_hitbox != null && _hitbox!.isMounted) {
        _hitbox!.removeFromParent();
        _hitbox = null;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (isVisible) {
      // Platform hiện: màu xanh lục sáng
      final paint = Paint()..color = const Color(0xFF00CC88);
      canvas.drawRect(size.toRect(), paint);
      // Viền nhấp nháy
      final borderPaint = Paint()
        ..color = const Color(0xFF00FFAA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRect(size.toRect(), borderPaint);
    } else {
      // Platform ẩn: vẽ mờ để người chơi biết vị trí
      final paint = Paint()..color = const Color(0x2200CC88);
      canvas.drawRect(size.toRect(), paint);
      // Viền đứt nét
      final borderPaint = Paint()
        ..color = const Color(0x4400FFAA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawRect(size.toRect(), borderPaint);
    }
  }
}
