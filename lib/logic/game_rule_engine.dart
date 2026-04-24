import '../components/player_component.dart';
import '../components/goal_component.dart';

/// Game Rule Engine - xử lý logic thắng/thua.
class GameRuleEngine {
  /// Kiểm tra điều kiện thắng: cả 2 player đều chạm goal đúng.
  static bool checkWin(PlayerComponent playerA, PlayerComponent playerB) {
    return playerA.reachedGoal && playerB.reachedGoal;
  }

  /// Kiểm tra điều kiện thua: một trong hai player chết.
  static bool checkLose(PlayerComponent playerA, PlayerComponent playerB) {
    return playerA.isDead || playerB.isDead;
  }

  /// Reset trạng thái goal.
  static void resetGoals(List<GoalComponent> goals) {
    for (final goal in goals) {
      goal.isReached = false;
    }
  }
}
