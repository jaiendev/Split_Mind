import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

/// Vật nguy hiểm (spike, trap). Player chạm vào = chết, restart level.
class HazardComponent extends PositionComponent with CollisionCallbacks {
  bool isHidden = false;
  RectangleHitbox? _hitbox;

  HazardComponent({required Vector2 position, required Vector2 size})
      : super(position: position, size: size);

  @override
  Future<void> onLoad() async {
    _hitbox = RectangleHitbox(isSolid: true);
    add(_hitbox!);
  }

  void hide() {
    isHidden = true;
    if (_hitbox != null && _hitbox!.isMounted) {
      _hitbox!.removeFromParent();
    }
  }

  void show() {
    isHidden = false;
    if (_hitbox != null && !_hitbox!.isMounted) {
      add(_hitbox!);
    }
  }

  @override
  void render(Canvas canvas) {
    if (isHidden) return;
    final paint = Paint()..color = const Color(0xFFFF0000);

    // Vẽ hình tam giác spike
    final path = Path()
      ..moveTo(0, size.y)
      ..lineTo(size.x / 2, 0)
      ..lineTo(size.x, size.y)
      ..close();
    canvas.drawPath(path, paint);
  }
}
