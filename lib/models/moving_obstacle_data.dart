import 'package:flame/components.dart';

/// Vật cản di chuyển qua lại giữa 2 điểm
class MovingObstacleData {
  final Vector2 position;
  final Vector2 size;
  final Vector2 pointA; // Điểm đầu
  final Vector2 pointB; // Điểm cuối
  final double speed;

  const MovingObstacleData({
    required this.position,
    required this.size,
    required this.pointA,
    required this.pointB,
    this.speed = 60.0,
  });
}
