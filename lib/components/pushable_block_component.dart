import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'platform_component.dart';
import 'switch_component.dart';

/// Cục gạch có thể đẩy. Player đẩy nó bằng cách đi vào.
/// Khi gạch đè lên switch → kích hoạt switch (giữ vĩnh viễn).
class PushableBlockComponent extends PositionComponent with CollisionCallbacks {
  Vector2 velocity = Vector2.zero();
  static const double gravity = 600.0;
  static const double maxFallSpeed = 500.0;
  static const double pushSpeed = 80.0;

  bool isOnGround = false;
  int pushDirection = 0; // -1: đẩy trái, 0: đứng yên, 1: đẩy phải

  // Giới hạn vùng
  double boundMinX = 0;
  double boundMaxX = 800;

  // Theo dõi collision
  final Set<PositionComponent> _activeCollisions = {};

  PushableBlockComponent({required Vector2 position, required Vector2 size})
      : super(position: position, size: size);

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Di chuyển ngang khi bị đẩy
    if (pushDirection != 0) {
      position.x += pushDirection * pushSpeed * dt;
      pushDirection = 0; // Reset, chỉ đẩy 1 frame mỗi lần va chạm
    }

    // Trọng lực
    velocity.y += gravity * dt;
    if (velocity.y > maxFallSpeed) {
      velocity.y = maxFallSpeed;
    }
    position.y += velocity.y * dt;

    // Giới hạn vùng
    if (position.x < boundMinX) {
      position.x = boundMinX;
    } else if (position.x + size.x > boundMaxX) {
      position.x = boundMaxX - size.x;
    }
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    _activeCollisions.add(other);

    if (other is PlatformComponent) {
      _handlePlatformCollision(other);
    } else if (other is SwitchComponent) {
      // Gạch đè lên switch → kích hoạt vĩnh viễn
      other.activate();
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is PlatformComponent) {
      _handlePlatformCollision(other);
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    _activeCollisions.remove(other);

    // Kiểm tra còn trên ground không
    bool onAny = false;
    for (final c in _activeCollisions) {
      if (c is PlatformComponent) {
        onAny = true;
        break;
      }
    }
    if (!onAny) isOnGround = false;
  }

  void _handlePlatformCollision(PlatformComponent other) {
    final blockCenter = position + size / 2;
    final otherCenter = other.position + other.size / 2;
    final diff = blockCenter - otherCenter;

    final overlapX = (size.x / 2 + other.size.x / 2) - diff.x.abs();
    final overlapY = (size.y / 2 + other.size.y / 2) - diff.y.abs();

    if (overlapX <= 0 || overlapY <= 0) return;

    if (overlapY < overlapX) {
      if (diff.y < 0) {
        position.y = other.position.y - size.y;
        velocity.y = 0;
        isOnGround = true;
      } else {
        position.y = other.position.y + other.size.y;
        velocity.y = 0;
      }
    } else {
      if (diff.x < 0) {
        position.x = other.position.x - size.x;
      } else {
        position.x = other.position.x + other.size.x;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    // Vẽ cục gạch màu nâu đậm
    final paint = Paint()..color = const Color(0xFFCC6633);
    canvas.drawRect(size.toRect(), paint);

    // Vẽ vân gạch
    final linePaint = Paint()
      ..color = const Color(0xFF994422)
      ..strokeWidth = 1;
    // Ngang giữa
    canvas.drawLine(
      Offset(0, size.y / 2),
      Offset(size.x, size.y / 2),
      linePaint,
    );
    // Dọc trên
    canvas.drawLine(
      Offset(size.x / 3, 0),
      Offset(size.x / 3, size.y / 2),
      linePaint,
    );
    canvas.drawLine(
      Offset(size.x * 2 / 3, 0),
      Offset(size.x * 2 / 3, size.y / 2),
      linePaint,
    );
    // Dọc dưới (lệch)
    canvas.drawLine(
      Offset(size.x / 2, size.y / 2),
      Offset(size.x / 2, size.y),
      linePaint,
    );

    // Viền
    final borderPaint = Paint()
      ..color = const Color(0xFF663311)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(size.toRect(), borderPaint);
  }
}
