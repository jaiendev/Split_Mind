import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';
import 'platform_component.dart';
import 'hidden_platform_component.dart';
import 'goal_component.dart';
import 'hazard_component.dart';
import 'switch_component.dart';
import 'door_component.dart';
import 'pushable_block_component.dart';
import 'moving_obstacle_component.dart';

/// Nhân vật người chơi. Cả 2 player (A, B) đều dùng class này.
/// Input được gửi từ game, không xử lý trực tiếp ở đây.
class PlayerComponent extends PositionComponent with CollisionCallbacks {
  final String label; // "A" hoặc "B"
  final Color color;

  // Physics
  Vector2 velocity = Vector2.zero();
  double moveSpeed = 150.0;
  static const double jumpForce = -320.0;
  static const double gravity = 600.0;
  static const double maxFallSpeed = 500.0;

  bool isOnGround = false;
  bool isDead = false;
  bool reachedGoal = false;

  // Input state (được set từ bên ngoài)
  int moveDirection = 0; // -1: trái, 0: đứng yên, 1: phải
  bool wantsToJump = false;

  // Giới hạn vùng di chuyển (minX, maxX)
  double boundMinX = 0;
  double boundMaxX = 800;

  // Theo dõi collision
  final Set<PositionComponent> _activeCollisions = {};

  // Sprite
  SpriteAnimationComponent? _spriteComp;
  SpriteAnimation? _walkAnim;
  SpriteAnimation? _idleAnim;
  bool _facingLeft = false;
  bool _wasMoving = false;

  PlayerComponent({
    required Vector2 position,
    required this.label,
    required this.color,
  }) : super(position: position, size: Vector2(24, 32));

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());

    try {
      // Sprite sheet 4x4, mỗi frame 84x110px
      // Hàng 0: walk A, Hàng 1: idle A
      // Hàng 2: walk B, Hàng 3: idle B
      final image = await Flame.images.load('sp_player.png');
      const frameW = 84.0;
      const frameH = 110.0;
      final sheet = SpriteSheet(image: image, srcSize: Vector2(frameW, frameH));

      final walkRow = label == 'A' ? 3 : 2;
      final idleRow = label == 'A' ? 2 : 3;

      final walkFrames =
          List.generate(4, (col) => sheet.getSprite(walkRow, col));
      final idleFrames =
          List.generate(4, (col) => sheet.getSprite(idleRow, col));

      _walkAnim = SpriteAnimation.spriteList(walkFrames, stepTime: 0.12);
      _idleAnim =
          SpriteAnimation.spriteList(idleFrames, stepTime: 0.25, loop: true);

      final spriteSize = Vector2(size.x * 1.7, size.y * 1.7);
      _spriteComp = SpriteAnimationComponent(
        animation: _idleAnim,
        size: spriteSize,
        anchor: Anchor.center,
        position: Vector2(size.x / 2, size.y / 2 - 2),
      );
      // A và B có hướng gốc sprite khác nhau, nên đặt scale mặc định riêng.
      // Cả hai đều bắt đầu nhìn phải.
      _spriteComp!.scale.x = label == 'A' ? 1 : -1;
      add(_spriteComp!);
    } catch (_) {
      // Fallback: dùng hình chữ nhật nếu load sprite thất bại
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isDead || reachedGoal) return;

    // Lật sprite + switch idle/walk theo trạng thái
    final isMoving = moveDirection != 0;
    if (_spriteComp != null) {
      // Switch animation khi trạng thái thay đổi
      if (isMoving != _wasMoving) {
        _spriteComp!.animation = isMoving ? _walkAnim : _idleAnim;
        _wasMoving = isMoving;
      }
      // Lật theo hướng di chuyển.
      // Player A: trái=-1, phải=1 (sprite gốc nhìn phải)
      // Player B: trái=1, phải=-1 (sprite gốc nhìn trái)
      if (moveDirection != 0) {
        final shouldFaceLeft = moveDirection < 0;
        if (shouldFaceLeft != _facingLeft) {
          _facingLeft = shouldFaceLeft;
          _spriteComp!.scale.x = label == 'A'
              ? (shouldFaceLeft ? -1 : 1)
              : (shouldFaceLeft ? 1 : -1);
        }
      }
    }

    // Di chuyển ngang
    velocity.x = moveDirection * moveSpeed;

    // Nhảy
    if (wantsToJump && isOnGround) {
      velocity.y = jumpForce;
      isOnGround = false;
    }
    wantsToJump = false;

    // Trọng lực
    velocity.y += gravity * dt;
    if (velocity.y > maxFallSpeed) {
      velocity.y = maxFallSpeed;
    }

    // Cập nhật vị trí
    position.x += velocity.x * dt;
    position.y += velocity.y * dt;

    // Giới hạn trong vùng cho phép
    if (position.x < boundMinX) {
      position.x = boundMinX;
      velocity.x = 0;
    } else if (position.x + size.x > boundMaxX) {
      position.x = boundMaxX - size.x;
      velocity.x = 0;
    }

    // Rơi ra khỏi màn hình = chết
    if (position.y > 500) {
      isDead = true;
    }
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    _activeCollisions.add(other);

    if (other is PlatformComponent || other is DoorComponent) {
      _handleSolidCollision(intersectionPoints, other);
    } else if (other is HiddenPlatformComponent && other.isVisible) {
      _handleSolidCollision(intersectionPoints, other);
    } else if (other is GoalComponent && other.label == label) {
      // Chạm goal đúng của mình
      reachedGoal = true;
      other.isReached = true;
    } else if (other is HazardComponent) {
      if (!other.isHidden) isDead = true;
    } else if (other is MovingObstacleComponent) {
      isDead = true;
    } else if (other is SwitchComponent) {
      other.activate(fromPlayer: true);
    } else if (other is PushableBlockComponent) {
      _handlePushBlock(other);
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    if (other is PlatformComponent || other is DoorComponent) {
      _handleSolidCollision(intersectionPoints, other);
    } else if (other is HiddenPlatformComponent && other.isVisible) {
      _handleSolidCollision(intersectionPoints, other);
    } else if (other is PushableBlockComponent) {
      _handlePushBlock(other);
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    _activeCollisions.remove(other);

    if (other is SwitchComponent) {
      other.deactivate(fromPlayer: true);
    }

    // Kiểm tra còn đứng trên ground nào không
    _checkStillOnGround();
  }

  void _handleSolidCollision(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    if (other is DoorComponent && !other.isVisible) return;

    // Tính hướng va chạm
    final playerCenter = position + size / 2;
    final otherCenter = other.position + other.size / 2;
    final diff = playerCenter - otherCenter;

    final overlapX = (size.x / 2 + other.size.x / 2) - diff.x.abs();
    final overlapY = (size.y / 2 + other.size.y / 2) - diff.y.abs();

    if (overlapX <= 0 || overlapY <= 0) return;

    if (overlapY < overlapX) {
      // Va chạm dọc
      if (diff.y < 0) {
        // Player ở trên platform -> đứng trên
        position.y = other.position.y - size.y;
        velocity.y = 0;
        isOnGround = true;
      } else {
        // Va đầu vào bên dưới platform
        position.y = other.position.y + other.size.y;
        velocity.y = 0;
      }
    } else {
      // Va chạm ngang
      if (diff.x < 0) {
        position.x = other.position.x - size.x;
      } else {
        position.x = other.position.x + other.size.x;
      }
      velocity.x = 0;
    }
  }

  void _checkStillOnGround() {
    bool onAny = false;
    for (final c in _activeCollisions) {
      if (c is PlatformComponent ||
          (c is DoorComponent && c.isVisible) ||
          (c is HiddenPlatformComponent && c.isVisible)) {
        onAny = true;
        break;
      }
    }
    if (!onAny) {
      isOnGround = false;
    }
  }

  /// Đẩy cục gạch khi đi vào nó
  void _handlePushBlock(PushableBlockComponent block) {
    final playerCenter = position.x + size.x / 2;
    final blockCenter = block.position.x + block.size.x / 2;

    if (playerCenter < blockCenter) {
      // Player bên trái → đẩy gạch sang phải
      block.pushDirection = 1;
      position.x = block.position.x - size.x;
    } else {
      // Player bên phải → đẩy gạch sang trái
      block.pushDirection = -1;
      position.x = block.position.x + block.size.x;
    }
    velocity.x = 0;
  }

  @override
  void render(Canvas canvas) {
    // Nếu sprite chưa load được, vẽ fallback hình chữ nhật
    if (_spriteComp == null) {
      final paint = Paint()..color = isDead ? const Color(0xFF888888) : color;
      canvas.drawRect(size.toRect(), paint);
    }
    // Khi chết, vẽ overlay mờ lên sprite
    if (isDead && _spriteComp != null) {
      canvas.drawRect(
        size.toRect(),
        Paint()..color = const Color(0x88000000),
      );
    }
  }
}
