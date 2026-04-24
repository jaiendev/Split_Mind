import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'game/my_game.dart';
import 'models/level_data.dart';

enum _ControlMode { buttons, joystick }

void main() {
  runApp(const SplitMindApp());
}

class SplitMindApp extends StatelessWidget {
  const SplitMindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SplitMind',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const GameScreen(),
    );
  }
}

/// Màn hình game chính - chứa GameWidget + nút điều khiển on-screen.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final MyGame game = MyGame();
  _ControlMode _controlMode = _ControlMode.buttons;

  @override
  void initState() {
    super.initState();
    game.onLevelChanged = () {
      if (mounted) setState(() {});
    };
  }

  void _setMoveDirection(int direction) {
    game.leftPressed = direction < 0;
    game.rightPressed = direction > 0;
  }

  void _setControlMode(_ControlMode mode) {
    setState(() {
      _controlMode = mode;
      _setMoveDirection(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Game widget
          Center(
            child: AspectRatio(
              aspectRatio: 800 / 400,
              child: GameWidget(game: game),
            ),
          ),

          // Level selector — nằm gần tai thỏ iPhone
          Positioned(
            top: MediaQuery.of(context).padding.top + 4,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(child: _buildLevelSelector()),
                const SizedBox(height: 8),
                Center(child: _buildControlModeSelector()),
              ],
            ),
          ),

          // On-screen controls (cho mobile)
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: _buildControls(),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelSelector() {
    final totalLevels = LevelRepository.levels.length;
    return PopupMenuButton<int>(
      offset: const Offset(0, 40),
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white12,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.map, color: Colors.white70, size: 18),
            const SizedBox(width: 6),
            Text(
              'Level ${game.currentLevelIndex + 1}',
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            const Icon(Icons.arrow_drop_down, color: Colors.white70, size: 20),
          ],
        ),
      ),
      itemBuilder: (context) => List.generate(
        totalLevels,
        (i) => PopupMenuItem<int>(
          value: i,
          child: Text(
            'Level ${i + 1}',
            style: TextStyle(
              color: i == game.currentLevelIndex
                  ? Colors.greenAccent
                  : Colors.white,
              fontWeight: i == game.currentLevelIndex
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
        ),
      ),
      onSelected: (index) {
        setState(() {
          game.currentLevelIndex = index;
          game.loadLevel(index);
        });
      },
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _controlMode == _ControlMode.buttons
              ? Row(
                  children: [
                    _buildButton(
                      icon: Icons.chevron_left_rounded,
                      onDown: () => game.leftPressed = true,
                      onUp: () => game.leftPressed = false,
                      size: 60,
                    ),
                    const SizedBox(width: 6),
                    _buildButton(
                      icon: Icons.chevron_right_rounded,
                      onDown: () => game.rightPressed = true,
                      onUp: () => game.rightPressed = false,
                      size: 60,
                    ),
                  ],
                )
              : _JoystickControl(
                  onDirectionChanged: _setMoveDirection,
                  onJump: game.triggerJump,
                ),
          // Nút restart + nhảy
          Row(
            children: [
              _buildButton(
                icon: Icons.replay_rounded,
                onDown: () => game.loadLevel(game.currentLevelIndex),
                onUp: () {},
                size: 48,
                color: const Color(0xAAFF6B00),
              ),
              if (_controlMode == _ControlMode.buttons) ...[
                const SizedBox(width: 10),
                _buildButton(
                  icon: Icons.keyboard_arrow_up_rounded,
                  onDown: () => game.triggerJump(),
                  onUp: () {},
                  size: 70,
                  color: const Color(0xAA2979FF),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlModeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildModeChip(
            label: 'Buttons',
            icon: Icons.tune_rounded,
            selected: _controlMode == _ControlMode.buttons,
            onTap: () => _setControlMode(_ControlMode.buttons),
          ),
          const SizedBox(width: 6),
          _buildModeChip(
            label: 'Joystick',
            icon: Icons.radio_button_checked_rounded,
            selected: _controlMode == _ControlMode.joystick,
            onTap: () => _setControlMode(_ControlMode.joystick),
          ),
        ],
      ),
    );
  }

  Widget _buildModeChip({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xAA20C997) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xCC7FFFD4) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required VoidCallback onDown,
    required VoidCallback onUp,
    Color color = const Color(0x55FFFFFF),
    double size = 56,
  }) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => onDown(),
      onPointerUp: (_) => onUp(),
      onPointerCancel: (_) => onUp(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white24, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.55),
      ),
    );
  }
}

class _JoystickControl extends StatefulWidget {
  final ValueChanged<int> onDirectionChanged;
  final VoidCallback onJump;

  const _JoystickControl({
    required this.onDirectionChanged,
    required this.onJump,
  });

  @override
  State<_JoystickControl> createState() => _JoystickControlState();
}

class _JoystickControlState extends State<_JoystickControl> {
  static const double _baseSize = 112;
  static const double _knobSize = 46;
  static const double _maxOffset = 26;
  Offset _knobOffset = Offset.zero;
  bool _jumpTriggered = false;

  void _updateFromLocalPosition(Offset localPosition) {
    final center = const Offset(_baseSize / 2, _baseSize / 2);
    var delta = localPosition - center;
    final distance = delta.distance;
    if (distance > _maxOffset && distance > 0) {
      final scale = _maxOffset / distance;
      delta = Offset(delta.dx * scale, delta.dy * scale);
    }

    final horizontal = delta.dx;
    var direction = 0;
    if (horizontal < -12) {
      direction = -1;
    } else if (horizontal > 12) {
      direction = 1;
    }

    if (delta.dy < -16) {
      if (!_jumpTriggered) {
        _jumpTriggered = true;
        widget.onJump();
      }
    } else if (delta.dy > -8) {
      _jumpTriggered = false;
    }

    setState(() {
      _knobOffset = delta;
    });
    widget.onDirectionChanged(direction);
  }

  void _reset() {
    _jumpTriggered = false;
    setState(() {
      _knobOffset = Offset.zero;
    });
    widget.onDirectionChanged(0);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) => _updateFromLocalPosition(event.localPosition),
      onPointerMove: (event) => _updateFromLocalPosition(event.localPosition),
      onPointerUp: (_) => _reset(),
      onPointerCancel: (_) => _reset(),
      child: SizedBox(
        width: _baseSize,
        height: _baseSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: _baseSize,
              height: _baseSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [Color(0x5598A8C7), Color(0x22445A78)],
                ),
                border: Border.all(color: Colors.white24, width: 2),
              ),
              child: const Center(
                child: Icon(
                  Icons.north_rounded,
                  color: Colors.white38,
                  size: 28,
                ),
              ),
            ),
            Transform.translate(
              offset: _knobOffset,
              child: Container(
                width: _knobSize,
                height: _knobSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFEFEFE), Color(0xFF8FB3D9)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.28),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.circle,
                  color: Color(0x5520425E),
                  size: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
