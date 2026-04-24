import 'package:flame/components.dart';

/// Switch chỉ liên kết với hazard (hazard biến mất khi switch kích hoạt)
class SwitchHazardPair {
  final Vector2 switchPosition;
  final Vector2 hazardPosition;
  final Vector2 hazardSize;

  const SwitchHazardPair({
    required this.switchPosition,
    required this.hazardPosition,
    required this.hazardSize,
  });
}
