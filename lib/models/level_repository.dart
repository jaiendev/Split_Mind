import 'package:flame/components.dart';
import 'level_data.dart';

/// Danh sách các level mẫu
class LevelRepository {
  static List<LevelData> get levels => [
        _level1,
        _level2,
        _level3,
        _level4,
        _level5,
        _level6,
        _level7,
        _level8,
        _level9
      ];

  /// Level 1: Đơn giản - dạy cơ chế 2 nhân vật chung input
  static final _level1 = LevelData(
    playerASpawn: Vector2(80, 300),
    playerBSpawn: Vector2(480, 300),
    goalAPosition: Vector2(300, 300),
    goalBPosition: Vector2(700, 300),
    platforms: [
      // Nền đất bên trái (cho Player A)
      PlatformData(position: Vector2(0, 360), size: Vector2(400, 40)),
      // Nền đất bên phải (cho Player B)
      PlatformData(position: Vector2(400, 360), size: Vector2(400, 40)),
    ],
  );

  /// Level 2: Thêm platform cao - cần nhảy
  static final _level2 = LevelData(
    playerASpawn: Vector2(50, 300),
    playerBSpawn: Vector2(450, 300),
    goalAPosition: Vector2(320, 200),
    goalBPosition: Vector2(720, 200),
    platforms: [
      // Nền đất bên trái
      PlatformData(position: Vector2(0, 360), size: Vector2(400, 40)),
      // Nền đất bên phải
      PlatformData(position: Vector2(400, 360), size: Vector2(400, 40)),
      // Platform cao bên trái
      PlatformData(position: Vector2(200, 290), size: Vector2(150, 20)),
      // Platform cao bên phải
      PlatformData(position: Vector2(600, 290), size: Vector2(150, 20)),
    ],
    hazards: [
      // Spike bên trái
      HazardData(position: Vector2(150, 345), size: Vector2(40, 15)),
    ],
  );

  /// Level 3: Thêm switch + door
  static final _level3 = LevelData(
    playerASpawn: Vector2(50, 300),
    playerBSpawn: Vector2(450, 300),
    goalAPosition: Vector2(320, 300),
    goalBPosition: Vector2(720, 200),
    platforms: [
      // Nền đất bên trái
      PlatformData(position: Vector2(0, 360), size: Vector2(400, 40)),
      // Nền đất bên phải
      PlatformData(position: Vector2(400, 360), size: Vector2(400, 40)),
      // Platform cao bên phải (để đến goal B)
      PlatformData(position: Vector2(620, 260), size: Vector2(150, 20)),
    ],
    switchDoorPairs: [
      // Player A đạp switch -> mở door cho Player B lên platform
      SwitchDoorPair(
        switchPosition: Vector2(200, 340),
        doorPosition: Vector2(600, 280),
        doorSize: Vector2(20, 80),
      ),
    ],
  );

  /// Level 4: 2 nhân vật đi ngược hướng, map bất đối xứng, phải hỗ trợ nhau
  static final _level4 = LevelData(
    playerASpawn: Vector2(50, 300),
    playerBSpawn: Vector2(750, 300),
    goalAPosition: Vector2(100, 170),
    goalBPosition: Vector2(680, 170),
    invertB: true,
    platforms: [
      // === BÊN TRÁI (Player A) ===
      PlatformData(position: Vector2(0, 360), size: Vector2(160, 40)),
      PlatformData(position: Vector2(220, 360), size: Vector2(180, 40)),
      PlatformData(position: Vector2(60, 220), size: Vector2(120, 20)),
      PlatformData(position: Vector2(250, 290), size: Vector2(80, 20)),
      // === BÊN PHẢI (Player B) ===
      PlatformData(position: Vector2(420, 360), size: Vector2(180, 40)),
      PlatformData(position: Vector2(660, 360), size: Vector2(140, 40)),
      PlatformData(position: Vector2(640, 220), size: Vector2(120, 20)),
      PlatformData(position: Vector2(470, 290), size: Vector2(80, 20)),
    ],
    hazards: [
      HazardData(position: Vector2(165, 385), size: Vector2(50, 15)),
      HazardData(position: Vector2(605, 385), size: Vector2(50, 15)),
    ],
    switchDoorPairs: [
      SwitchDoorPair(
        switchPosition: Vector2(440, 340),
        doorPosition: Vector2(60, 220),
        doorSize: Vector2(15, 60),
      ),
      SwitchDoorPair(
        switchPosition: Vector2(310, 340),
        doorPosition: Vector2(760, 220),
        doorSize: Vector2(15, 60),
      ),
    ],
  );

  /// Level 5: Platform ẩn + pushable block + switch-hazard
  static final _level5 = LevelData(
    playerASpawn: Vector2(50, 300),
    playerBSpawn: Vector2(750, 300),
    goalAPosition: Vector2(200, 100),
    goalBPosition: Vector2(580, 100),
    invertB: true,
    platforms: [
      // === BÊN TRÁI (Player A) ===
      PlatformData(position: Vector2(0, 360), size: Vector2(400, 40)),
      PlatformData(position: Vector2(100, 290), size: Vector2(80, 20)),
      PlatformData(position: Vector2(170, 150), size: Vector2(100, 20)),
      // === BÊN PHẢI (Player B) ===
      PlatformData(position: Vector2(400, 360), size: Vector2(400, 40)),
      PlatformData(position: Vector2(720, 290), size: Vector2(80, 20)),
      PlatformData(position: Vector2(550, 150), size: Vector2(100, 20)),
    ],
    hazards: [],
    switchHazardPairs: [
      SwitchHazardPair(
        switchPosition: Vector2(115, 280),
        hazardPosition: Vector2(180, 345),
        hazardSize: Vector2(50, 15),
      ),
    ],
    switchPlatformPairs: [
      SwitchPlatformPair(
        switchPosition: Vector2(300, 340),
        platformPosition: Vector2(620, 230),
        platformSize: Vector2(100, 20),
        doorPosition: Vector2(550, 150),
        doorSize: Vector2(15, 60),
        hazardPosition: Vector2(570, 345),
        hazardSize: Vector2(50, 15),
      ),
      SwitchPlatformPair(
        switchPosition: Vector2(540, 340),
        platformPosition: Vector2(100, 220),
        platformSize: Vector2(100, 20),
        doorPosition: Vector2(170, 150),
        doorSize: Vector2(15, 60),
      ),
    ],
    blocks: [
      BlockData(position: Vector2(470, 328), size: Vector2(28, 32)),
    ],
  );

  /// Level 6: Tổng hợp tất cả cơ chế + vật cản di chuyển
  static final _level6 = LevelData(
    playerASpawn: Vector2(60, 300),
    playerBSpawn: Vector2(735, 300),
    goalAPosition: Vector2(150, 80),
    goalBPosition: Vector2(650, 80),
    invertB: true,
    platforms: [
      // === BÊN TRÁI (Player A) ===
      PlatformData(position: Vector2(0, 360), size: Vector2(160, 40)),
      PlatformData(position: Vector2(190, 360), size: Vector2(210, 40)),
      PlatformData(position: Vector2(230, 300), size: Vector2(95, 20)),
      PlatformData(position: Vector2(90, 245), size: Vector2(90, 20)),
      PlatformData(position: Vector2(120, 150), size: Vector2(110, 20)),
      // === BÊN PHẢI (Player B) ===
      PlatformData(position: Vector2(400, 360), size: Vector2(210, 40)),
      PlatformData(position: Vector2(650, 360), size: Vector2(150, 40)),
      PlatformData(position: Vector2(500, 300), size: Vector2(95, 20)),
      PlatformData(position: Vector2(635, 245), size: Vector2(90, 20)),
      PlatformData(position: Vector2(570, 150), size: Vector2(110, 20)),
    ],
    hazards: [
      HazardData(position: Vector2(145, 385), size: Vector2(50, 15)),
      HazardData(position: Vector2(625, 385), size: Vector2(50, 15)),
    ],
    switchDoorPairs: [
      SwitchDoorPair(
        switchPosition: Vector2(350, 340),
        doorPosition: Vector2(620, 130),
        doorSize: Vector2(15, 60),
      ),
    ],
    switchHazardPairs: [],
    switchPlatformPairs: [
      SwitchPlatformPair(
        switchPosition: Vector2(270, 340),
        platformPosition: Vector2(165, 225),
        platformSize: Vector2(120, 20),
      ),
      SwitchPlatformPair(
        switchPosition: Vector2(520, 280),
        platformPosition: Vector2(500, 225),
        platformSize: Vector2(120, 20),
      ),
    ],
    blocks: [
      BlockData(position: Vector2(300, 328), size: Vector2(28, 32)),
      BlockData(position: Vector2(560, 180), size: Vector2(28, 32)),
    ],
    movingObstacles: [
      MovingObstacleData(
        position: Vector2(215, 330),
        size: Vector2(30, 30),
        pointA: Vector2(215, 330),
        pointB: Vector2(345, 330),
        speed: 80,
      ),
      MovingObstacleData(
        position: Vector2(650, 255),
        size: Vector2(25, 25),
        pointA: Vector2(650, 255),
        pointB: Vector2(650, 325),
        speed: 70,
      ),
      MovingObstacleData(
        position: Vector2(105, 200),
        size: Vector2(20, 20),
        pointA: Vector2(105, 200),
        pointB: Vector2(200, 200),
        speed: 55,
      ),
    ],
  );

  /// Level 7: Khó hơn level 6 - nhiều vật cản di chuyển và phối hợp switch
  static final _level7 = LevelData(
    playerASpawn: Vector2(45, 300),
    playerBSpawn: Vector2(755, 300),
    goalAPosition: Vector2(85, 70),
    goalBPosition: Vector2(705, 70),
    invertB: true,
    platforms: [
      // === BÊN TRÁI (Player A) ===
      PlatformData(position: Vector2(0, 360), size: Vector2(130, 40)),
      PlatformData(position: Vector2(170, 360), size: Vector2(180, 40)),
      PlatformData(position: Vector2(60, 300), size: Vector2(80, 20)),
      PlatformData(position: Vector2(250, 300), size: Vector2(90, 20)),
      PlatformData(position: Vector2(110, 240), size: Vector2(80, 20)),
      PlatformData(position: Vector2(250, 210), size: Vector2(90, 20)),
      PlatformData(position: Vector2(70, 150), size: Vector2(100, 20)),
      // === BÊN PHẢI (Player B) ===
      PlatformData(position: Vector2(450, 360), size: Vector2(180, 40)),
      PlatformData(position: Vector2(670, 360), size: Vector2(130, 40)),
      PlatformData(position: Vector2(470, 300), size: Vector2(90, 20)),
      PlatformData(position: Vector2(660, 300), size: Vector2(80, 20)),
      PlatformData(position: Vector2(610, 240), size: Vector2(80, 20)),
      PlatformData(position: Vector2(500, 210), size: Vector2(90, 20)),
      PlatformData(position: Vector2(630, 150), size: Vector2(100, 20)),
    ],
    hazards: [
      HazardData(position: Vector2(135, 385), size: Vector2(40, 15)),
      HazardData(position: Vector2(350, 385), size: Vector2(40, 15)),
      HazardData(position: Vector2(430, 385), size: Vector2(40, 15)),
      HazardData(position: Vector2(615, 385), size: Vector2(40, 15)),
      HazardData(position: Vector2(245, 285), size: Vector2(50, 15)),
      HazardData(position: Vector2(505, 285), size: Vector2(50, 15)),
    ],
    switchDoorPairs: [],
    switchHazardPairs: [
      // Bên phải đạp switch để xóa hazard giữa đường leo của A
      SwitchHazardPair(
        switchPosition: Vector2(690, 290),
        hazardPosition: Vector2(245, 285),
        hazardSize: Vector2(50, 15),
      ),
      // Bên trái đạp switch để xóa hazard giữa đường leo của B
      SwitchHazardPair(
        switchPosition: Vector2(90, 290),
        hazardPosition: Vector2(505, 285),
        hazardSize: Vector2(50, 15),
      ),
    ],
    switchPlatformPairs: [
      // A mở nền ẩn cho B
      SwitchPlatformPair(
        switchPosition: Vector2(230, 340),
        platformPosition: Vector2(560, 260),
        platformSize: Vector2(110, 20),
      ),
      // B mở nền ẩn cho A
      SwitchPlatformPair(
        switchPosition: Vector2(560, 340),
        platformPosition: Vector2(130, 260),
        platformSize: Vector2(110, 20),
      ),
      // Switch cao: mở bậc ẩn cuối cho B
      SwitchPlatformPair(
        switchPosition: Vector2(300, 190),
        platformPosition: Vector2(590, 185),
        platformSize: Vector2(95, 20),
      ),
    ],
    blocks: [
      BlockData(position: Vector2(200, 328), size: Vector2(28, 32)),
      BlockData(position: Vector2(610, 328), size: Vector2(28, 32)),
      BlockData(position: Vector2(520, 178), size: Vector2(28, 32)),
    ],
    movingObstacles: [
      MovingObstacleData(
        position: Vector2(175, 330),
        size: Vector2(26, 26),
        pointA: Vector2(175, 330),
        pointB: Vector2(340, 330),
        speed: 90,
      ),
      MovingObstacleData(
        position: Vector2(460, 330),
        size: Vector2(26, 26),
        pointA: Vector2(460, 330),
        pointB: Vector2(625, 330),
        speed: 90,
      ),
      MovingObstacleData(
        position: Vector2(210, 230),
        size: Vector2(24, 24),
        pointA: Vector2(210, 230),
        pointB: Vector2(210, 315),
        speed: 75,
      ),
      MovingObstacleData(
        position: Vector2(590, 230),
        size: Vector2(24, 24),
        pointA: Vector2(590, 230),
        pointB: Vector2(590, 315),
        speed: 75,
      ),
      MovingObstacleData(
        position: Vector2(80, 180),
        size: Vector2(20, 20),
        pointA: Vector2(80, 180),
        pointB: Vector2(230, 180),
        speed: 70,
      ),
      // MovingObstacleData(
      //   position: Vector2(560, 180),
      //   size: Vector2(20, 20),
      //   pointA: Vector2(560, 180),
      //   pointB: Vector2(710, 180),
      //   speed: 70,
      // ),
    ],
  );

  /// Level 8: Cực khó - nhiều vách dọc, chỉ mở khi đẩy block vào switch
  static final _level8 = LevelData(
    playerASpawn: Vector2(40, 300),
    playerBSpawn: Vector2(760, 300),
    goalAPosition: Vector2(90, 55),
    goalBPosition: Vector2(690, 55),
    invertB: true,
    platforms: [
      // === BÊN TRÁI (Player A) ===
      PlatformData(position: Vector2(0, 360), size: Vector2(120, 40)),
      PlatformData(position: Vector2(160, 360), size: Vector2(80, 40)),
      PlatformData(position: Vector2(280, 360), size: Vector2(120, 40)),
      PlatformData(position: Vector2(60, 305), size: Vector2(85, 20)),
      PlatformData(position: Vector2(205, 305), size: Vector2(90, 20)),
      PlatformData(position: Vector2(110, 250), size: Vector2(80, 20)),
      PlatformData(position: Vector2(250, 250), size: Vector2(90, 20)),
      PlatformData(position: Vector2(70, 190), size: Vector2(85, 20)),
      PlatformData(position: Vector2(220, 160), size: Vector2(95, 20)),
      PlatformData(position: Vector2(55, 105), size: Vector2(110, 20)),
      // === BÊN PHẢI (Player B) ===
      PlatformData(position: Vector2(400, 360), size: Vector2(120, 40)),
      PlatformData(position: Vector2(560, 360), size: Vector2(80, 40)),
      PlatformData(position: Vector2(680, 360), size: Vector2(120, 40)),
      PlatformData(position: Vector2(655, 305), size: Vector2(85, 20)),
      PlatformData(position: Vector2(505, 305), size: Vector2(90, 20)),
      PlatformData(position: Vector2(610, 250), size: Vector2(80, 20)),
      PlatformData(position: Vector2(460, 250), size: Vector2(90, 20)),
      PlatformData(position: Vector2(645, 190), size: Vector2(85, 20)),
      PlatformData(position: Vector2(485, 160), size: Vector2(95, 20)),
      PlatformData(position: Vector2(635, 105), size: Vector2(110, 20)),
    ],
    hazards: [
      HazardData(position: Vector2(122, 385), size: Vector2(35, 15)),
      HazardData(position: Vector2(242, 385), size: Vector2(35, 15)),
      HazardData(position: Vector2(522, 385), size: Vector2(35, 15)),
      HazardData(position: Vector2(642, 385), size: Vector2(35, 15)),
      HazardData(position: Vector2(168, 290), size: Vector2(32, 15)),
      HazardData(position: Vector2(600, 290), size: Vector2(32, 15)),
    ],
    // Vách dọc chặn đường, chỉ mở khi block đè switch tương ứng
    switchDoorPairs: [
      // Switch trái dưới mở vách phải dưới
      SwitchDoorPair(
        switchPosition: Vector2(300, 340),
        doorPosition: Vector2(610, 280),
        doorSize: Vector2(16, 80),
      ),
      // Switch phải dưới mở vách trái dưới
      SwitchDoorPair(
        switchPosition: Vector2(500, 340),
        doorPosition: Vector2(188, 280),
        doorSize: Vector2(16, 80),
      ),
      // Switch trái trên mở vách phải trên
      SwitchDoorPair(
        switchPosition: Vector2(95, 180),
        doorPosition: Vector2(700, 140),
        doorSize: Vector2(16, 70),
      ),
      // Switch phải trên mở vách trái trên
      SwitchDoorPair(
        switchPosition: Vector2(690, 180),
        doorPosition: Vector2(84, 140),
        doorSize: Vector2(16, 70),
      ),
    ],
    switchHazardPairs: [
      SwitchHazardPair(
        switchPosition: Vector2(120, 95),
        hazardPosition: Vector2(600, 290),
        hazardSize: Vector2(32, 15),
      ),
      SwitchHazardPair(
        switchPosition: Vector2(650, 95),
        hazardPosition: Vector2(168, 290),
        hazardSize: Vector2(32, 15),
      ),
    ],
    switchPlatformPairs: [
      SwitchPlatformPair(
        switchPosition: Vector2(330, 340),
        platformPosition: Vector2(540, 215),
        platformSize: Vector2(95, 20),
      ),
      SwitchPlatformPair(
        switchPosition: Vector2(470, 340),
        platformPosition: Vector2(165, 215),
        platformSize: Vector2(95, 20),
      ),
    ],
    blocks: [
      BlockData(position: Vector2(255, 328), size: Vector2(28, 32)),
      BlockData(position: Vector2(520, 328), size: Vector2(28, 32)),
      BlockData(position: Vector2(85, 158), size: Vector2(28, 32)),
      BlockData(position: Vector2(670, 158), size: Vector2(28, 32)),
    ],
    movingObstacles: [
      MovingObstacleData(
        position: Vector2(140, 330),
        size: Vector2(24, 24),
        pointA: Vector2(140, 330),
        pointB: Vector2(268, 330),
        speed: 95,
      ),
      MovingObstacleData(
        position: Vector2(532, 330),
        size: Vector2(24, 24),
        pointA: Vector2(532, 330),
        pointB: Vector2(660, 330),
        speed: 95,
      ),
      MovingObstacleData(
        position: Vector2(205, 245),
        size: Vector2(22, 22),
        pointA: Vector2(205, 245),
        pointB: Vector2(205, 320),
        speed: 80,
      ),
      MovingObstacleData(
        position: Vector2(595, 245),
        size: Vector2(22, 22),
        pointA: Vector2(595, 245),
        pointB: Vector2(595, 320),
        speed: 80,
      ),
      MovingObstacleData(
        position: Vector2(75, 175),
        size: Vector2(20, 20),
        pointA: Vector2(75, 175),
        pointB: Vector2(180, 175),
        speed: 75,
      ),
      MovingObstacleData(
        position: Vector2(620, 175),
        size: Vector2(20, 20),
        pointA: Vector2(620, 175),
        pointB: Vector2(725, 175),
        speed: 75,
      ),
      MovingObstacleData(
        position: Vector2(340, 210),
        size: Vector2(18, 18),
        pointA: Vector2(340, 210),
        pointB: Vector2(442, 210),
        speed: 85,
      ),
    ],
  );

  /// Level 9: A chậm (100), B nhanh (210). Map zigzag hoàn toàn mới.
  /// Vật cản mới: cột dọc ngắn chặn lối hành lang, chuyển động lên xuống dồn dập.
  static final _level9 = LevelData(
    playerASpawn: Vector2(30, 330),
    playerBSpawn: Vector2(770, 330),
    goalAPosition: Vector2(175, 55),
    goalBPosition: Vector2(610, 55),
    invertB: true,
    playerASpeed: 100.0,
    playerBSpeed: 210.0,

    // Map zigzag: 3 hành lang cao dần, xen kẽ nhau
    platforms: [
      // === BÊN TRÁI (Player A – chậm) ===
      // Tầng 1: đất đầu
      PlatformData(position: Vector2(0, 360), size: Vector2(100, 40)),
      // Tầng 1: bậc giữa
      PlatformData(position: Vector2(140, 360), size: Vector2(260, 40)),
      // Tầng 2: hành lang
      PlatformData(position: Vector2(20, 295), size: Vector2(120, 18)),
      PlatformData(position: Vector2(210, 295), size: Vector2(100, 18)),
      // Tầng 3
      PlatformData(position: Vector2(60, 240), size: Vector2(110, 18)),
      PlatformData(position: Vector2(240, 240), size: Vector2(110, 18)),
      // Tầng 4
      PlatformData(position: Vector2(30, 185), size: Vector2(100, 18)),
      PlatformData(position: Vector2(200, 185), size: Vector2(120, 18)),
      // Tầng 5
      PlatformData(position: Vector2(75, 130), size: Vector2(130, 18)),
      PlatformData(position: Vector2(250, 110), size: Vector2(110, 18)),
      // Bậc đỉnh
      PlatformData(position: Vector2(130, 75), size: Vector2(130, 18)),

      // === BÊN PHẢI (Player B – nhanh) ===
      PlatformData(position: Vector2(660, 360), size: Vector2(140, 40)),
      PlatformData(position: Vector2(400, 360), size: Vector2(220, 40)),
      PlatformData(position: Vector2(680, 295), size: Vector2(120, 18)),
      PlatformData(position: Vector2(490, 295), size: Vector2(100, 18)),
      PlatformData(position: Vector2(630, 240), size: Vector2(110, 18)),
      PlatformData(position: Vector2(450, 240), size: Vector2(110, 18)),
      PlatformData(position: Vector2(670, 185), size: Vector2(100, 18)),
      PlatformData(position: Vector2(480, 185), size: Vector2(120, 18)),
      PlatformData(position: Vector2(595, 130), size: Vector2(130, 18)),
      PlatformData(position: Vector2(440, 110), size: Vector2(110, 18)),
      PlatformData(position: Vector2(540, 75), size: Vector2(130, 18)),
    ],

    hazards: [
      // Hố giữa tầng 1
      HazardData(position: Vector2(102, 385), size: Vector2(35, 15)),
      HazardData(position: Vector2(622, 385), size: Vector2(35, 15)),
      // Gai ở cạnh bậc đỉnh
      HazardData(position: Vector2(145, 112), size: Vector2(32, 15)),
      HazardData(position: Vector2(620, 112), size: Vector2(32, 15)),
    ],

    switchDoorPairs: [],

    switchHazardPairs: [
      // B giúp A: đạp switch để ẩn gai bên A
      SwitchHazardPair(
        switchPosition: Vector2(690, 175),
        hazardPosition: Vector2(145, 112),
        hazardSize: Vector2(32, 15),
      ),
      // A giúp B: đạp switch để ẩn gai bên B
      SwitchHazardPair(
        switchPosition: Vector2(100, 175),
        hazardPosition: Vector2(620, 112),
        hazardSize: Vector2(32, 15),
      ),
    ],

    switchPlatformPairs: [
      // A đạp switch mở bậc ẩn cho B
      SwitchPlatformPair(
        switchPosition: Vector2(295, 275),
        platformPosition: Vector2(540, 195),
        platformSize: Vector2(90, 18),
      ),
      // B đạp switch mở bậc ẩn cho A
      SwitchPlatformPair(
        switchPosition: Vector2(505, 275),
        platformPosition: Vector2(160, 195),
        platformSize: Vector2(90, 18),
      ),
    ],

    blocks: [
      BlockData(position: Vector2(230, 328), size: Vector2(28, 32)),
      BlockData(position: Vector2(545, 328), size: Vector2(28, 32)),
    ],

    // Vật cản mới: cột dọc ngắn chặn hành lang, di chuyển lên-xuống dồn
    movingObstacles: [
      // Hành lang A tầng 2: cột dọc nhỏ chặn lối
      MovingObstacleData(
        position: Vector2(70, 265),
        size: Vector2(16, 38),
        pointA: Vector2(70, 258),
        pointB: Vector2(70, 310),
        speed: 100,
      ),
      MovingObstacleData(
        position: Vector2(245, 265),
        size: Vector2(16, 38),
        pointA: Vector2(245, 258),
        pointB: Vector2(245, 305),
        speed: 110,
      ),
      // Hành lang B tầng 2
      MovingObstacleData(
        position: Vector2(715, 265),
        size: Vector2(16, 38),
        pointA: Vector2(715, 258),
        pointB: Vector2(715, 310),
        speed: 100,
      ),
      MovingObstacleData(
        position: Vector2(555, 265),
        size: Vector2(16, 38),
        pointA: Vector2(555, 258),
        pointB: Vector2(555, 305),
        speed: 110,
      ),
      // Tầng 3 bên trái: obstacle ngang chạy tới lui
      MovingObstacleData(
        position: Vector2(65, 225),
        size: Vector2(22, 22),
        pointA: Vector2(65, 225),
        pointB: Vector2(155, 225),
        speed: 90,
      ),
      // Tầng 3 bên phải
      MovingObstacleData(
        position: Vector2(635, 225),
        size: Vector2(22, 22),
        pointA: Vector2(545, 225),
        pointB: Vector2(635, 225),
        speed: 90,
      ),
      // Tầng 4 giữa màn: obstacle nhanh chặn lối lên
      MovingObstacleData(
        position: Vector2(200, 335),
        size: Vector2(20, 20),
        pointA: Vector2(145, 335),
        pointB: Vector2(380, 335),
        speed: 115,
      ),
      MovingObstacleData(
        position: Vector2(420, 335),
        size: Vector2(20, 20),
        pointA: Vector2(420, 335),
        pointB: Vector2(655, 335),
        speed: 115,
      ),
    ],
  );
}
