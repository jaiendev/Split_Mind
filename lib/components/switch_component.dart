import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'door_component.dart';
import 'hazard_component.dart';
import 'hidden_platform_component.dart';

/// Công tắc - khi player đứng trên nó sẽ hiện door / hiện platform liên kết.
class SwitchComponent extends PositionComponent with CollisionCallbacks {
  DoorComponent? linkedDoor;
  HiddenPlatformComponent? linkedPlatform;
  HazardComponent? linkedHazard;
  bool isActivated = false;
  bool canActivateByPlayer = true;
  bool openDoorOnActivate = false;

  SwitchComponent({required Vector2 position})
      : super(position: position, size: Vector2(30, 10));

  void activate({bool fromPlayer = false}) {
    if (fromPlayer && !canActivateByPlayer) return;
    if (!isActivated) {
      isActivated = true;
      if (openDoorOnActivate) {
        linkedDoor?.hide();
      } else {
        linkedDoor?.show();
      }
      linkedPlatform?.show();
      linkedHazard?.hide();
    }
  }

  void deactivate({bool fromPlayer = false}) {
    if (fromPlayer && !canActivateByPlayer) return;
    if (isActivated) {
      isActivated = false;
      if (openDoorOnActivate) {
        linkedDoor?.show();
      } else {
        linkedDoor?.hide();
      }
      linkedPlatform?.hide();
      linkedHazard?.show();
    }
  }

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox(isSolid: true));
  }

  @override
  void render(Canvas canvas) {
    // Đế switch
    final basePaint = Paint()..color = const Color(0xFF555555);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(0, 2, size.x, size.y - 2), const Radius.circular(3)),
        basePaint);

    // Nút bấm
    final btnColor =
        isActivated ? const Color(0xFF00E676) : const Color(0xFFFF6B35);
    final btnPaint = Paint()..color = btnColor;
    final btnH = isActivated ? 2.0 : 5.0;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(3, 0, size.x - 6, btnH), const Radius.circular(2)),
        btnPaint);

    // Ánh sáng viền
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(3, 0, size.x - 6, btnH), const Radius.circular(2)),
        Paint()
          ..color = const Color(0x66FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);
  }
}
