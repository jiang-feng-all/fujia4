/// 富甲天下4 复刻 —— 核心数据模型
/// 主公、武将、城池、地图格子、游戏状态

/// 武将：有武力/智力/水战/陆战/林战/体力 六维属性
class General {
  final String name;
  final int force;    // 武力
  final int intel;    // 智力
  final int water;    // 水战
  final int land;     // 陆战
  final int forest;   // 林战
  final int stamina;  // 体力

  const General({
    required this.name,
    required this.force,
    required this.intel,
    required this.water,
    required this.land,
    required this.forest,
    required this.stamina,
  });

  /// 综合战斗力（单挑用，武力为主）
  int get power => force;
}

/// 城池：占据后提供税收，敌人经过缴过路费
class City {
  final String name;
  final String terrain; // 陆/水/林
  final int population; // 人口（影响税收规模）
  final int baseTax;    // 基础税收
  final int baseToll;   // 基础过路费

  const City({
    required this.name,
    required this.terrain,
    required this.population,
    required this.baseTax,
    required this.baseToll,
  });
}

/// 地图格子类型
enum TileType { start, city, event, facility, empty }

/// 地图格子
class Tile {
  final TileType type;
  final String? cityName; // type==city 时的城池名
  final String label;     // 显示标签（事件名/设施名）

  const Tile({
    required this.type,
    this.cityName,
    this.label = '',
  });
}

/// 主公：玩家或 AI 对手
class Lord {
  final String name;
  final bool isPlayer;
  int money;         // 银两
  int position;      // 当前位置（格子索引）
  List<General> generals; // 随行武将
  final Set<String> ownedCities; // 占据的城池名

  Lord({
    required this.name,
    required this.isPlayer,
    required this.money,
    required this.position,
    required this.generals,
    Set<String>? ownedCities,
  }) : ownedCities = ownedCities ?? {};

  int get totalForce => generals.fold(0, (s, g) => s + g.force);
  int get totalIntel => generals.fold(0, (s, g) => s + g.intel);
}

/// 游戏状态
class GameState {
  final List<Lord> lords;
  final List<Tile> tiles;
  final Map<String, String> cityOwner; // 城池名 -> 主公名
  int currentLordIndex;   // 当前行动的主公索引
  int day;                // 当前天数
  int round;              // 当前轮数
  bool isOver;
  String? winner;

  GameState({
    required this.lords,
    required this.tiles,
    required this.cityOwner,
    required this.currentLordIndex,
    required this.day,
    required this.round,
    this.isOver = false,
    this.winner,
  });

  Lord get currentLord => lords[currentLordIndex];
}
