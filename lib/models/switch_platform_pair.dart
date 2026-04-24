import 'package:flame/components.dart';

/// Switch kích hoạt platform ẩn (xuất hiện khi đạp), có thể đồng thời mở door
class SwitchPlatformPair {
  final Vector2 switchPosition;
  final Vector2 platformPosition;
  final Vector2 platformSize;
  // Tùy chọn: door được mở đồng thời khi switch kích hoạt
  final Vector2? doorPosition;
  final Vector2? doorSize;
  // Tùy chọn: hazard biến mất khi switch kích hoạt
  final Vector2? hazardPosition;
  final Vector2? hazardSize;

  const SwitchPlatformPair({
    required this.switchPosition,
    required this.platformPosition,
    required this.platformSize,
    this.doorPosition,
    this.doorSize,
    this.hazardPosition,
    this.hazardSize,
  });
}
