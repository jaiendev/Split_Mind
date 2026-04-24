/// Barrel file — export tất cả model từ 1 import duy nhất.
library level_data;

export 'platform_data.dart';
export 'hazard_data.dart';
export 'switch_door_pair.dart';
export 'block_data.dart';
export 'switch_platform_pair.dart';
export 'switch_hazard_pair.dart';
export 'moving_obstacle_data.dart';
export 'level_repository.dart';

import 'package:flame/components.dart';
import 'platform_data.dart';
import 'hazard_data.dart';
import 'switch_door_pair.dart';
import 'block_data.dart';
import 'switch_platform_pair.dart';
import 'switch_hazard_pair.dart';
import 'moving_obstacle_data.dart';

/// Dữ liệu mô tả một level trong game.
class LevelData {
  final Vector2 playerASpawn;
  final Vector2 playerBSpawn;
  final Vector2 goalAPosition;
  final Vector2 goalBPosition;
  final List<PlatformData> platforms;
  final List<HazardData> hazards;
  final List<SwitchDoorPair> switchDoorPairs;
  final List<SwitchPlatformPair> switchPlatformPairs;
  final List<BlockData> blocks;
  final List<SwitchHazardPair> switchHazardPairs;
  final List<MovingObstacleData> movingObstacles;
  final bool invertB;
  final double playerASpeed;
  final double playerBSpeed;

  const LevelData({
    required this.playerASpawn,
    required this.playerBSpawn,
    required this.goalAPosition,
    required this.goalBPosition,
    required this.platforms,
    this.hazards = const [],
    this.switchDoorPairs = const [],
    this.switchPlatformPairs = const [],
    this.blocks = const [],
    this.switchHazardPairs = const [],
    this.movingObstacles = const [],
    this.invertB = false,
    this.playerASpeed = 150.0,
    this.playerBSpeed = 150.0,
  });
}
