import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../components/player_component.dart';
import '../components/platform_component.dart';
import '../components/goal_component.dart';
import '../components/hazard_component.dart';
import '../components/switch_component.dart';
import '../components/door_component.dart';
import '../components/hidden_platform_component.dart';
import '../components/pushable_block_component.dart';
import '../components/moving_obstacle_component.dart';
import '../models/level_data.dart';
import '../logic/game_rule_engine.dart';

/// Game chính - quản lý game loop, input, load level.
class MyGame extends FlameGame with KeyboardEvents, HasCollisionDetection {
  late PlayerComponent playerA;
  late PlayerComponent playerB;
  final List<GoalComponent> goals = [];
  final List<SwitchComponent> _leftSwitches = []; // Switch bên trái (A đạp)
  final List<SwitchComponent> _rightSwitches = []; // Switch bên phải (B đạp)

  int currentLevelIndex = 0;
  bool isLevelComplete = false;
  bool isGameOver = false;
  double restartTimer = 0;
  double winTimer = 0;

  /// Gọi lại khi level thay đổi (để Flutter widget cập nhật UI)
  VoidCallback? onLevelChanged;

  // Thông báo trước khi bắt đầu level
  bool _showLevelNotice = false;
  double _noticeTimer = 0;
  static const double _noticeDuration = 3.5;
  List<String> _noticeLines = [];

  // Trạng thái nút di chuyển (cho on-screen buttons)
  bool leftPressed = false;
  bool rightPressed = false;

  @override
  Future<void> onLoad() async {
    // Camera setup - hiển thị toàn bộ 800x400 game world
    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.visibleGameSize = Vector2(800, 400);

    await loadLevel(currentLevelIndex);
  }

  /// Load một level từ dữ liệu.
  Future<void> loadLevel(int index) async {
    // Xóa tất cả component cũ
    world.removeAll(world.children);
    goals.clear();
    _leftSwitches.clear();
    _rightSwitches.clear();

    isLevelComplete = false;
    isGameOver = false;
    restartTimer = 0;
    winTimer = 0;
    _showLevelNotice = false;
    _noticeTimer = 0;
    _noticeLines = [];

    final levels = LevelRepository.levels;
    if (index >= levels.length) {
      index = 0;
      currentLevelIndex = 0;
    }
    final data = levels[index];

    // Background
    world.add(_Background());

    // Tạo platforms
    for (final p in data.platforms) {
      world.add(PlatformComponent(
        position: p.position.clone(),
        size: p.size.clone(),
      ));
    }

    // Tạo hazards
    for (final h in data.hazards) {
      world.add(HazardComponent(
        position: h.position.clone(),
        size: h.size.clone(),
      ));
    }

    // Tạo switch + door pairs
    for (final pair in data.switchDoorPairs) {
      final door = DoorComponent(
        position: pair.doorPosition.clone(),
        size: pair.doorSize.clone(),
      );
      final sw = SwitchComponent(position: pair.switchPosition.clone());
      sw.linkedDoor = door;
      // Level 8: vách dọc mặc định đóng, chỉ block đẩy vào switch mới mở.
      if (currentLevelIndex == 7) {
        sw.canActivateByPlayer = false;
        sw.openDoorOnActivate = true;
        door.show();
      }
      world.add(door);
      world.add(sw);
      // Phân loại switch theo bên
      if (pair.switchPosition.x < 400) {
        _leftSwitches.add(sw);
      } else {
        _rightSwitches.add(sw);
      }
    }

    // Tạo switch + hidden platform pairs (có thể kèm door)
    for (final pair in data.switchPlatformPairs) {
      final hiddenPlatform = HiddenPlatformComponent(
        position: pair.platformPosition.clone(),
        size: pair.platformSize.clone(),
      );
      final sw = SwitchComponent(position: pair.switchPosition.clone());
      sw.linkedPlatform = hiddenPlatform;
      // Level 7: switch nền ẩn chỉ kích hoạt bằng block, player không bấm trực tiếp.
      if (currentLevelIndex == 6) {
        sw.canActivateByPlayer = false;
      }
      world.add(hiddenPlatform);

      // Nếu có door đi kèm → switch cũng mở door
      if (pair.doorPosition != null && pair.doorSize != null) {
        final door = DoorComponent(
          position: pair.doorPosition!.clone(),
          size: pair.doorSize!.clone(),
        );
        sw.linkedDoor = door;
        world.add(door);
      }

      // Nếu có hazard đi kèm → switch cũng ẩn hazard
      if (pair.hazardPosition != null && pair.hazardSize != null) {
        final hazard = HazardComponent(
          position: pair.hazardPosition!.clone(),
          size: pair.hazardSize!.clone(),
        );
        sw.linkedHazard = hazard;
        world.add(hazard);
      }

      world.add(sw);
      // Phân loại switch theo bên
      if (pair.switchPosition.x < 400) {
        _leftSwitches.add(sw);
      } else {
        _rightSwitches.add(sw);
      }
    }

    // Tạo switch + hazard pairs (switch ẩn hazard)
    for (final pair in data.switchHazardPairs) {
      final hazard = HazardComponent(
        position: pair.hazardPosition.clone(),
        size: pair.hazardSize.clone(),
      );
      final sw = SwitchComponent(position: pair.switchPosition.clone());
      sw.linkedHazard = hazard;
      world.add(hazard);
      world.add(sw);
      if (pair.switchPosition.x < 400) {
        _leftSwitches.add(sw);
      } else {
        _rightSwitches.add(sw);
      }
    }

    // Tạo pushable blocks
    for (final b in data.blocks) {
      final block = PushableBlockComponent(
        position: b.position.clone(),
        size: b.size.clone(),
      );
      // Block cùng vùng với player tương ứng
      if (b.position.x < 400) {
        block.boundMinX = 0;
        block.boundMaxX = 400;
      } else {
        block.boundMinX = 400;
        block.boundMaxX = 800;
      }
      world.add(block);
    }

    // Tạo moving obstacles
    for (final mo in data.movingObstacles) {
      world.add(MovingObstacleComponent(
        position: mo.position.clone(),
        size: mo.size.clone(),
        pointA: mo.pointA.clone(),
        pointB: mo.pointB.clone(),
        speed: mo.speed,
      ));
    }

    // Tạo goals
    final goalA =
        GoalComponent(position: data.goalAPosition.clone(), label: 'A');
    final goalB =
        GoalComponent(position: data.goalBPosition.clone(), label: 'B');
    goals.addAll([goalA, goalB]);
    world.add(goalA);
    world.add(goalB);

    // Tạo 2 players
    playerA = PlayerComponent(
      position: data.playerASpawn.clone(),
      label: 'A',
      color: const Color(0xFF4488FF), // Xanh dương
    );
    playerA.moveSpeed = data.playerASpeed;
    // Player A chỉ được ở bên trái (0 - 400)
    playerA.boundMinX = 0;
    playerA.boundMaxX = 400;

    playerB = PlayerComponent(
      position: data.playerBSpawn.clone(),
      label: 'B',
      color: const Color(0xFFFF4488), // Hồng
    );
    playerB.moveSpeed = data.playerBSpeed;
    // Player B chỉ được ở bên phải (400 - 800)
    playerB.boundMinX = 400;
    playerB.boundMaxX = 800;

    world.add(playerA);
    world.add(playerB);

    // Hiện thông báo đặc biệt nếu level có thông tin cần biết trước
    if (index == 3) {
      // Màn 4: 2 nhân vật đi ngược hướng nhau
      _noticeLines = [
        '⚠  ĐIỀU KHIỂN ĐẢO NGƯỢC!',
        '',
        '🔵  Nhân vật 1  →  trái / phải thường',
        '🔴  Nhân vật 2  →  trái / phải ĐẢO NGƯỢC',
        '',
        'Chú ý khi điều khiển đồng thời!',
      ];
      _showLevelNotice = true;
      _noticeTimer = 0;
    } else if (data.playerASpeed != data.playerBSpeed) {
      _noticeLines = [
        '⚠  TỐC ĐỘ NHÂN VẬT KHÁC NHAU!',
        '',
        '🔵  Nhân vật 1  →  ${data.playerASpeed.toInt()} tốc độ',
        '🔴  Nhân vật 2  →  ${data.playerBSpeed.toInt()} tốc độ',
        '',
        'Hãy điều chỉnh thao tác cho phù hợp!',
      ];
      _showLevelNotice = true;
      _noticeTimer = 0;
    }

    // Vẽ đường phân cách 2 bên
    world.add(_Divider());

    // HUD hiển thị level
    world.add(_LevelHud(levelIndex: index));
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_showLevelNotice) {
      _noticeTimer += dt;
      if (_noticeTimer >= _noticeDuration) {
        _showLevelNotice = false;
      }
      return; // Khóa toàn bộ game logic và input trong lúc hiện thông báo
    }

    if (isLevelComplete) {
      winTimer += dt;
      if (winTimer > 1.5) {
        // Chuyển level tiếp
        currentLevelIndex++;
        if (currentLevelIndex >= LevelRepository.levels.length) {
          currentLevelIndex = 0; // Quay lại level đầu
        }
        loadLevel(currentLevelIndex);
        onLevelChanged?.call();
      }
      return;
    }

    if (isGameOver) {
      restartTimer += dt;
      if (restartTimer > 1.0) {
        loadLevel(currentLevelIndex);
      }
      return;
    }

    // Áp dụng input chung cho cả 2 player (chỉ player chưa tới đích)
    int dir = 0;
    if (leftPressed) dir -= 1;
    if (rightPressed) dir += 1;
    playerA.moveDirection = playerA.reachedGoal ? 0 : dir;

    // Nếu level có invertB, Player B đi ngược hướng
    final data = LevelRepository.levels[currentLevelIndex];
    playerB.moveDirection =
        playerB.reachedGoal ? 0 : (data.invertB ? -dir : dir);

    // Khi player tới đích → tự động kích hoạt tất cả switch bên đó
    if (playerA.reachedGoal) {
      for (final sw in _leftSwitches) {
        sw.activate();
      }
    }
    if (playerB.reachedGoal) {
      for (final sw in _rightSwitches) {
        sw.activate();
      }
    }

    // Kiểm tra thắng
    if (GameRuleEngine.checkWin(playerA, playerB)) {
      isLevelComplete = true;
    }

    // Kiểm tra thua
    if (GameRuleEngine.checkLose(playerA, playerB)) {
      isGameOver = true;
    }
  }

  /// Nhảy - được gọi từ input
  void triggerJump() {
    if (isLevelComplete || isGameOver) return;
    if (!playerA.reachedGoal) playerA.wantsToJump = true;
    if (!playerB.reachedGoal) playerB.wantsToJump = true;
  }

  /// Xử lý input từ bàn phím
  @override
  KeyEventResult onKeyEvent(
      KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    // Di chuyển trái/phải
    leftPressed = keysPressed.contains(LogicalKeyboardKey.arrowLeft) ||
        keysPressed.contains(LogicalKeyboardKey.keyA);
    rightPressed = keysPressed.contains(LogicalKeyboardKey.arrowRight) ||
        keysPressed.contains(LogicalKeyboardKey.keyD);

    // Nhảy
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowUp ||
          event.logicalKey == LogicalKeyboardKey.keyW ||
          event.logicalKey == LogicalKeyboardKey.space) {
        triggerJump();
      }

      // Restart level bằng R
      if (event.logicalKey == LogicalKeyboardKey.keyR) {
        loadLevel(currentLevelIndex);
      }
    }

    return KeyEventResult.handled;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Overlay text
    if (_showLevelNotice) {
      _drawNotice(canvas);
    } else if (isLevelComplete) {
      _drawOverlayText(canvas, 'LEVEL COMPLETE!', const Color(0xFF00FF00));
    } else if (isGameOver) {
      _drawOverlayText(
          canvas, 'GAME OVER - Restarting...', const Color(0xFFFF0000));
    }
  }

  void _drawNotice(Canvas canvas) {
    // Nền mờ phủ toàn màn
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..color = const Color(0xCC000000),
    );

    // Khung thông báo
    const boxW = 440.0;
    const boxH = 200.0;
    final boxX = (size.x - boxW) / 2;
    final boxY = (size.y - boxH) / 2;
    final boxRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(boxX, boxY, boxW, boxH),
      const Radius.circular(16),
    );
    canvas.drawRRect(
      boxRect,
      Paint()..color = const Color(0xFF0D1B3E),
    );
    canvas.drawRRect(
      boxRect,
      Paint()
        ..color = const Color(0xFFFFAA00)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Timer bar ở đáy khung
    final progress = (_noticeDuration - _noticeTimer) / _noticeDuration;
    final barW = (boxW - 32) * progress.clamp(0.0, 1.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(boxX + 16, boxY + boxH - 14, boxW - 32, 8),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF222244),
    );
    if (barW > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(boxX + 16, boxY + boxH - 14, barW, 8),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFFFFAA00),
      );
    }

    // Vẽ từng dòng text
    double y = boxY + 18;
    for (final line in _noticeLines) {
      if (line.isEmpty) {
        y += 10;
        continue;
      }
      final isHeader = line.startsWith('⚠');
      final isFooter = line.startsWith('Hãy');
      final painter = TextPainter(
        text: TextSpan(
          text: line,
          style: TextStyle(
            color: isHeader
                ? const Color(0xFFFFAA00)
                : isFooter
                    ? const Color(0xFF88CCFF)
                    : const Color(0xFFFFFFFF),
            fontSize: isHeader ? 17 : 15,
            fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      painter.layout(maxWidth: boxW - 32);
      painter.paint(canvas, Offset(boxX + (boxW - painter.width) / 2, y));
      y += painter.height + (isHeader ? 10 : 6);
    }
  }

  void _drawOverlayText(Canvas canvas, String text, Color color) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.x - textPainter.width) / 2,
        size.y / 3,
      ),
    );
  }
}

/// Component nền
class _Background extends Component {
  @override
  void render(Canvas canvas) {
    // Sky gradient (tối nhưng đẹp hơn)
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0D1B3E), Color(0xFF1A2D5A), Color(0xFF162544)],
        stops: [0.0, 0.6, 1.0],
      ).createShader(const Rect.fromLTWH(0, 0, 800, 400));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 800, 400), skyPaint);

    // Sao nhỏ
    final starPaint = Paint()..color = const Color(0xCCFFFFFF);
    const stars = [
      Offset(40, 20),
      Offset(120, 35),
      Offset(200, 15),
      Offset(310, 50),
      Offset(370, 25),
      Offset(60, 70),
      Offset(160, 80),
      Offset(260, 60),
      Offset(500, 20),
      Offset(560, 45),
      Offset(620, 18),
      Offset(700, 55),
      Offset(760, 30),
      Offset(450, 70),
      Offset(680, 80),
      Offset(730, 60),
    ];
    for (final s in stars) {
      canvas.drawCircle(s, 1.2, starPaint);
    }

    // Lưới nền nhẹ
    final gridPaint = Paint()
      ..color = const Color(0x08FFFFFF)
      ..strokeWidth = 0.5;
    for (double x = 0; x <= 800; x += 50) {
      canvas.drawLine(Offset(x, 0), Offset(x, 400), gridPaint);
    }
    for (double y = 0; y <= 400; y += 50) {
      canvas.drawLine(Offset(0, y), Offset(800, y), gridPaint);
    }
  }
}

/// Đường phân cách 2 bên
class _Divider extends Component {
  @override
  void render(Canvas canvas) {
    // Đường đứt quãng
    final paint = Paint()
      ..color = const Color(0x33FFFFFF)
      ..strokeWidth = 1;
    const dashH = 8.0;
    const gap = 6.0;
    for (double y = 0; y < 400; y += dashH + gap) {
      canvas.drawLine(Offset(400, y), Offset(400, y + dashH), paint);
    }
  }
}

/// HUD hiển thị thông tin level
class _LevelHud extends Component {
  final int levelIndex;
  _LevelHud({required this.levelIndex});

  @override
  void render(Canvas canvas) {
    // Background HUD
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          const Rect.fromLTWH(6, 4, 230, 18), const Radius.circular(4)),
      Paint()..color = const Color(0xAA000000),
    );
    final textPainter = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'LV ${levelIndex + 1}',
            style: const TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 11,
                fontWeight: FontWeight.bold),
          ),
          const TextSpan(
            text: '  ←→ Move  ↑ Jump  R Restart',
            style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 10),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, const Offset(12, 7));
  }
}
