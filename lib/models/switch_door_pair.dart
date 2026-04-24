import 'package:flame/components.dart';

class SwitchDoorPair {
  final Vector2 switchPosition;
  final Vector2 doorPosition;
  final Vector2 doorSize;

  const SwitchDoorPair({
    required this.switchPosition,
    required this.doorPosition,
    required this.doorSize,
  });
}
