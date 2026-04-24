# SplitMind - Tài liệu giải thích code

## Tổng quan kiến trúc

```
lib/
├── main.dart                          # Entry point + UI wrapper
├── game/
│   └── my_game.dart                   # Game loop chính (Flame)
├── components/
│   ├── player_component.dart          # Nhân vật người chơi
│   ├── platform_component.dart        # Nền đất / sàn
│   ├── goal_component.dart            # Vùng đích (mục tiêu)
│   ├── hazard_component.dart          # Vật nguy hiểm (spike)
│   ├── switch_component.dart          # Công tắc
│   └── door_component.dart            # Cánh cửa
├── models/
│   └── level_data.dart                # Dữ liệu cấu hình level
└── logic/
    └── game_rule_engine.dart          # Logic thắng/thua
```

---

## 1. `lib/main.dart` — Entry point & UI

File khởi động app Flutter, bọc Flame game trong widget Flutter và thêm nút điều khiển cảm ứng.

### Functions / Classes

| Tên                        | Loại            | Mô tả                                                                    |
| -------------------------- | --------------- | ------------------------------------------------------------------------ |
| `main()`                   | Function        | Hàm khởi động app, gọi `runApp()`                                        |
| `SplitMindApp`             | StatelessWidget | Widget gốc, cấu hình MaterialApp với theme tối                           |
| `GameScreen`               | StatefulWidget  | Màn hình chính, chứa `GameWidget` (Flame) + overlay nút điều khiển       |
| `_GameScreenState.build()` | Method          | Dựng layout: game ở giữa (tỉ lệ 800x400), nút bấm ở dưới                 |
| `_buildControls()`         | Method          | Tạo hàng nút: Trái, Phải (bên trái màn hình) và Restart, Nhảy (bên phải) |
| `_buildButton()`           | Method          | Tạo một nút bấm có `GestureDetector` xử lý nhấn/thả (onTapDown/onTapUp)  |

**Luồng hoạt động:**

- Nút Trái/Phải → set `game.leftPressed` / `game.rightPressed`
- Nút Nhảy → gọi `game.triggerJump()`
- Nút Restart → gọi `game.loadLevel()`

---

## 2. `lib/game/my_game.dart` — Game loop chính

Class trung tâm điều khiển toàn bộ game. Kế thừa `FlameGame`, xử lý vòng lặp game, input bàn phím, load/restart level.

### Class: `MyGame`

| Thuộc tính                    | Kiểu                  | Mô tả                                            |
| ----------------------------- | --------------------- | ------------------------------------------------ |
| `playerA`, `playerB`          | `PlayerComponent`     | 2 nhân vật chính                                 |
| `goals`                       | `List<GoalComponent>` | Danh sách goal trên map                          |
| `currentLevelIndex`           | `int`                 | Index level đang chơi                            |
| `isLevelComplete`             | `bool`                | Đã thắng level chưa                              |
| `isGameOver`                  | `bool`                | Đã thua chưa                                     |
| `restartTimer`                | `double`              | Đếm thời gian trước khi restart (khi thua)       |
| `winTimer`                    | `double`              | Đếm thời gian trước khi chuyển level (khi thắng) |
| `leftPressed`, `rightPressed` | `bool`                | Trạng thái nút trái/phải                         |

| Method                 | Mô tả                                                                                                               |
| ---------------------- | ------------------------------------------------------------------------------------------------------------------- |
| `onLoad()`             | Khởi tạo camera, load level đầu tiên                                                                                |
| `loadLevel(int index)` | Xóa toàn bộ component cũ, đọc `LevelData`, tạo lại platform/hazard/switch/door/goal/player cho level mới            |
| `update(double dt)`    | Vòng lặp game mỗi frame: áp dụng input chung cho cả 2 player, kiểm tra thắng/thua, xử lý timer restart/chuyển level |
| `triggerJump()`        | Gửi lệnh nhảy cho cả 2 player cùng lúc                                                                              |
| `onKeyEvent()`         | Xử lý input bàn phím: ←→ hoặc A/D để di chuyển, ↑/W/Space để nhảy, R để restart                                     |
| `render(Canvas)`       | Vẽ overlay text "LEVEL COMPLETE" hoặc "GAME OVER"                                                                   |
| `_drawOverlayText()`   | Helper vẽ text ở giữa màn hình                                                                                      |

### Classes phụ (private)

| Tên           | Mô tả                                                                                         |
| ------------- | --------------------------------------------------------------------------------------------- |
| `_Background` | Vẽ nền tối (800x400) cho game                                                                 |
| `_Divider`    | Vẽ đường kẻ dọc ở giữa (x=400) phân cách khu vực Player A và B                                |
| `_LevelHud`   | Hiển thị text hướng dẫn phím ở góc trên: "Level X \| R: Restart \| ←→: Move \| ↑/Space: Jump" |

---

## 3. `lib/components/player_component.dart` — Nhân vật

Class đại diện cho mỗi nhân vật (A hoặc B). Xử lý physics (trọng lực, di chuyển), collision, render hình vuông + label.

### Class: `PlayerComponent`

| Thuộc tính          | Kiểu      | Mô tả                                                                    |
| ------------------- | --------- | ------------------------------------------------------------------------ |
| `label`             | `String`  | Tên nhân vật: "A" hoặc "B"                                               |
| `color`             | `Color`   | Màu hiển thị (A = xanh, B = hồng)                                        |
| `velocity`          | `Vector2` | Vận tốc hiện tại (x, y)                                                  |
| `moveSpeed`         | `double`  | Tốc độ di chuyển ngang: 150 px/s                                         |
| `jumpForce`         | `double`  | Lực nhảy: -320 (hướng lên)                                               |
| `gravity`           | `double`  | Trọng lực: 600 px/s²                                                     |
| `maxFallSpeed`      | `double`  | Tốc độ rơi tối đa: 500 px/s                                              |
| `isOnGround`        | `bool`    | Đang đứng trên mặt đất không                                             |
| `isDead`            | `bool`    | Đã chết chưa (rơi hố hoặc chạm hazard)                                   |
| `reachedGoal`       | `bool`    | Đã chạm goal đúng chưa                                                   |
| `moveDirection`     | `int`     | Hướng di chuyển: -1 (trái), 0 (đứng yên), 1 (phải) — được set bởi MyGame |
| `wantsToJump`       | `bool`    | Muốn nhảy frame này — được set bởi MyGame                                |
| `_activeCollisions` | `Set`     | Danh sách object đang va chạm (để biết còn đứng trên ground không)       |

| Method                    | Mô tả                                                                                                                                                                                      |
| ------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `onLoad()`                | Thêm `RectangleHitbox` để phát hiện va chạm                                                                                                                                                |
| `update(double dt)`       | Mỗi frame: tính vận tốc ngang theo `moveDirection`, xử lý nhảy nếu `wantsToJump` và đang `isOnGround`, áp dụng trọng lực, cập nhật vị trí, kiểm tra rơi ra ngoài màn hình (y > 500 = chết) |
| `onCollisionStart()`      | Khi bắt đầu va chạm: với Platform/Door → xử lý collision vật lý, với Goal đúng label → đánh dấu `reachedGoal`, với Hazard → chết, với Switch → kích hoạt                                   |
| `onCollision()`           | Va chạm đang xảy ra (liên tục) — tiếp tục xử lý collision vật lý với Platform/Door                                                                                                         |
| `onCollisionEnd()`        | Khi hết va chạm: hủy kích hoạt Switch, kiểm tra lại `isOnGround`                                                                                                                           |
| `_handleSolidCollision()` | Xử lý va chạm vật lý AABB: tính overlap X/Y, đẩy player ra ngoài theo hướng overlap nhỏ hơn (đứng trên / đập đầu / đụng tường)                                                             |
| `_checkStillOnGround()`   | Duyệt `_activeCollisions`, nếu không còn đứng trên Platform/Door nào → `isOnGround = false`                                                                                                |
| `render(Canvas)`          | Vẽ hình chữ nhật màu (xám nếu chết) + label text ở giữa                                                                                                                                    |

---

## 4. `lib/components/platform_component.dart` — Nền đất / Sàn

Object tĩnh mà player có thể đứng trên, va chạm.

### Class: `PlatformComponent`

| Method           | Mô tả                                    |
| ---------------- | ---------------------------------------- |
| Constructor      | Nhận `position` và `size`                |
| `onLoad()`       | Thêm `RectangleHitbox` cho collision     |
| `render(Canvas)` | Vẽ hình chữ nhật màu xám đậm (`#4A4A4A`) |

---

## 5. `lib/components/goal_component.dart` — Vùng đích

Vùng mà player đúng label phải chạm vào để thắng.

### Class: `GoalComponent`

| Thuộc tính  | Kiểu     | Mô tả                                         |
| ----------- | -------- | --------------------------------------------- |
| `label`     | `String` | "A" hoặc "B" — phải khớp với player tương ứng |
| `isReached` | `bool`   | Player đúng đã chạm chưa                      |

| Method           | Mô tả                                                                       |
| ---------------- | --------------------------------------------------------------------------- |
| `onLoad()`       | Thêm `RectangleHitbox` (solid)                                              |
| `render(Canvas)` | Vẽ hình chữ nhật: vàng khi chưa đạt, xanh lá khi đã đạt + text label ở giữa |

---

## 6. `lib/components/hazard_component.dart` — Spike / Bẫy

Vật nguy hiểm — player chạm vào sẽ chết, restart level.

### Class: `HazardComponent`

| Method           | Mô tả                          |
| ---------------- | ------------------------------ |
| Constructor      | Nhận `position` và `size`      |
| `onLoad()`       | Thêm `RectangleHitbox` (solid) |
| `render(Canvas)` | Vẽ hình tam giác đỏ (spike)    |

---

## 7. `lib/components/switch_component.dart` — Công tắc

Khi player đứng trên → kích hoạt, mở door liên kết. Khi player rời đi → tắt, đóng door.

### Class: `SwitchComponent`

| Thuộc tính    | Kiểu             | Mô tả              |
| ------------- | ---------------- | ------------------ |
| `linkedDoor`  | `DoorComponent?` | Door được liên kết |
| `isActivated` | `bool`           | Đang bật hay tắt   |

| Method           | Mô tả                                       |
| ---------------- | ------------------------------------------- |
| `activate()`     | Bật switch, gọi `linkedDoor.open()`         |
| `deactivate()`   | Tắt switch, gọi `linkedDoor.close()`        |
| `onLoad()`       | Thêm `RectangleHitbox` (solid)              |
| `render(Canvas)` | Vẽ hình chữ nhật: cam khi tắt, xanh khi bật |

---

## 8. `lib/components/door_component.dart` — Cánh cửa

Vật chắn đường player. Có thể mở/đóng bởi switch.

### Class: `DoorComponent`

| Thuộc tính | Kiểu               | Mô tả                                  |
| ---------- | ------------------ | -------------------------------------- |
| `isOpen`   | `bool`             | Đang mở hay đóng                       |
| `_hitbox`  | `RectangleHitbox?` | Hitbox — xóa khi mở, thêm lại khi đóng |

| Method           | Mô tả                                                                    |
| ---------------- | ------------------------------------------------------------------------ |
| `onLoad()`       | Tạo và thêm `RectangleHitbox`                                            |
| `open()`         | Set `isOpen = true`, xóa hitbox khỏi component tree → player đi qua được |
| `close()`        | Set `isOpen = false`, thêm lại hitbox → player bị chặn                   |
| `render(Canvas)` | Đóng: vẽ hình chữ nhật màu nâu. Mở: vẽ mờ (alpha thấp)                   |

---

## 9. `lib/models/level_data.dart` — Dữ liệu Level

Chứa các data class mô tả cấu trúc level và danh sách level mẫu.

### Data Classes

| Class            | Mô tả                                                                                                  |
| ---------------- | ------------------------------------------------------------------------------------------------------ |
| `LevelData`      | Tổng hợp thông tin 1 level: vị trí spawn A/B, vị trí goal A/B, danh sách platform, hazard, switch-door |
| `PlatformData`   | Vị trí + kích thước 1 platform                                                                         |
| `HazardData`     | Vị trí + kích thước 1 hazard                                                                           |
| `SwitchDoorPair` | Vị trí switch + vị trí/kích thước door liên kết                                                        |

### Class: `LevelRepository`

| Method/Property   | Mô tả                                                                                            |
| ----------------- | ------------------------------------------------------------------------------------------------ |
| `levels` (getter) | Trả về danh sách 3 level mẫu                                                                     |
| `_level1`         | Level đơn giản: 2 nền đất phẳng, chỉ cần đi thẳng tới goal                                       |
| `_level2`         | Thêm platform cao (cần nhảy) + 1 spike bẫy bên trái                                              |
| `_level3`         | Thêm cơ chế switch-door: Player A đạp switch để mở đường cho Player B nhảy lên platform tới goal |

---

## 10. `lib/logic/game_rule_engine.dart` — Logic thắng/thua

Tập trung toàn bộ logic kiểm tra điều kiện thắng/thua vào 1 nơi, dễ mở rộng.

### Class: `GameRuleEngine`

| Method                        | Mô tả                                                          |
| ----------------------------- | -------------------------------------------------------------- |
| `checkWin(playerA, playerB)`  | Trả về `true` nếu **cả 2** player đều đã `reachedGoal`         |
| `checkLose(playerA, playerB)` | Trả về `true` nếu **một trong hai** player `isDead`            |
| `resetGoals(goals)`           | Set lại `isReached = false` cho tất cả goal (dùng khi restart) |

---

## Luồng chơi game tổng quát

```
1. App khởi động → main() → SplitMindApp → GameScreen → MyGame

2. MyGame.onLoad()
   → Camera setup
   → loadLevel(0)  // Load level đầu tiên

3. loadLevel(index)
   → Xóa hết component cũ
   → Đọc LevelData từ LevelRepository
   → Tạo: Background, Platforms, Hazards, Switch+Door, Goals, Players, Divider, HUD
   → Thêm tất cả vào world

4. Mỗi frame: MyGame.update(dt)
   → Đọc trạng thái input (leftPressed, rightPressed)
   → Gán moveDirection cho cả playerA và playerB (CÙNG INPUT)
   → Flame tự gọi playerA.update(dt) và playerB.update(dt)
     → Physics: vận tốc, trọng lực, di chuyển
     → Collision detection tự động bởi Flame engine
   → Kiểm tra GameRuleEngine.checkWin() → thắng → đợi 1.5s → loadLevel tiếp
   → Kiểm tra GameRuleEngine.checkLose() → thua → đợi 1.0s → restart level

5. Input
   → Bàn phím: ←→ / AD di chuyển, ↑/W/Space nhảy, R restart
   → Cảm ứng: Nút on-screen ở dưới màn hình
   → Cả 2 nguồn input đều set cùng biến leftPressed/rightPressed/triggerJump
```

## Phím điều khiển

| Phím                | Hành động                    |
| ------------------- | ---------------------------- |
| ← hoặc A            | Di chuyển trái (cả 2 player) |
| → hoặc D            | Di chuyển phải (cả 2 player) |
| ↑ hoặc W hoặc Space | Nhảy (cả 2 player)           |
| R                   | Restart level hiện tại       |
