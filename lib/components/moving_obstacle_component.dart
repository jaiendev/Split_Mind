import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

/// Vật cản di chuyển qua lại theo đường cố định.
/// Player chạm vào = chết.
class MovingObstacleComponent extends PositionComponent
    with CollisionCallbacks {
  final Vector2 pointA; // Điểm đầu
  final Vector2 pointB; // Điểm cuối
  final double speed;
  bool _movingToB = true;

  MovingObstacleComponent({
    required Vector2 position,
    required Vector2 size,
    required this.pointA,
    required this.pointB,
    this.speed = 60.0,
  }) : super(position: position, size: size);

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox(isSolid: true));
  }

  @override
  void update(double dt) {
    super.update(dt);

    final target = _movingToB ? pointB : pointA;
    final diff = target - position;
    final dist = diff.length;

    if (dist < speed * dt) {
      position.setFrom(target);
      _movingToB = !_movingToB;
    } else {
      final move = diff.normalized() * speed * dt;
      position.add(move);
    }
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = const Color(0xFFFF4400);
    canvas.drawRect(size.toRect(), paint);

    // Vẽ viền đậm
    final borderPaint = Paint()
      ..color = const Color(0xFFAA2200)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(size.toRect(), borderPaint);

    // Vẽ dấu X cảnh báo
    final xPaint = Paint()
      ..color = const Color(0xFFFFFF00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawLine(Offset(4, 4), Offset(size.x - 4, size.y - 4), xPaint);
    canvas.drawLine(Offset(size.x - 4, 4), Offset(4, size.y - 4), xPaint);
  }
}
