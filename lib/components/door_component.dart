import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

/// Cánh cửa chặn đường. Mặc định ẩn, hiện lên khi switch kích hoạt.
class DoorComponent extends PositionComponent with CollisionCallbacks {
  bool isVisible = false;
  RectangleHitbox? _hitbox;

  DoorComponent({required Vector2 position, required Vector2 size})
      : super(position: position, size: size);

  @override
  Future<void> onLoad() async {
    _hitbox = RectangleHitbox();
  }

  void show() {
    isVisible = true;
    if (_hitbox != null && !_hitbox!.isMounted) {
      add(_hitbox!);
    }
  }

  void hide() {
    isVisible = false;
    if (_hitbox != null && _hitbox!.isMounted) {
      _hitbox!.removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    if (isVisible) {
      final paint = Paint()..color = const Color(0xFF8B4513);
      canvas.drawRect(size.toRect(), paint);
    }
  }
}
