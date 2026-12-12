/// 富甲天下4 复刻 —— 核心数据模型
/// 主公、武将、城池、地图格子、游戏状态

/// 兵种：不同兵种之间相克
enum TroopType { infantry, cavalry, archer, navy }

/// 兵种相克表：key 克制 value（额外 +30% 伤害）
const Map<TroopType, TroopType> troopCounter = {
  TroopType.cavalry: TroopType.infantry, // 骑克步
  TroopType.infantry: TroopType.archer,  // 步克弓
  TroopType.archer: TroopType.cavalry,   // 弓克骑
  TroopType.navy: TroopType.navy,        // 水军水战强，互不克制
};

/// 兵种中文名
String troopName(TroopType t) {
  switch (t) {
    case TroopType.infantry: return '步兵';
    case TroopType.cavalry: return '骑兵';
    case TroopType.archer: return '弓兵';
    case TroopType.navy: return '水军';
  }
}

/// 武将：有武力/智力/水战/陆战/林战/体力 六维属性 + 兵种
class General {
  final String name;
  final int force;    // 武力
  final int intel;    // 智力
  final int water;    // 水战
  final int land;     // 陆战
  final int forest;   // 林战
  final int stamina;  // 体力
  final TroopType troop; // 所带兵种
  int troops;         // 当前兵力（可增减）

  General({
    required this.name,
    required this.force,
    required this.intel,
    required this.water,
    required this.land,
    required this.forest,
    required this.stamina,
    this.troop = TroopType.infantry,
    this.troops = 1000,
  });

  /// 综合战斗力（单挑用，武力为主）
  int get power => force;

  /// 按地形返回地形适应力（0~100）
  int terrainApt(String terrain) {
    switch (terrain) {
      case '水': return water;
      case '林': return forest;
      default: return land;
    }
  }
}

/// 城池：占据后提供税收，敌人经过缴过路费
class City {
  final String name;
  final String terrain; // 陆/水/林
  final int population; // 人口（影响税收规模）
  final int baseTax;    // 基础税收
  final int baseToll;   // 基础过路费
  final int defense;    // 守军强度（无主城的守城兵力）
  final int wall;       // 城墙耐久度（HP）

  const City({
    required this.name,
    required this.terrain,
    required this.population,
    required this.baseTax,
    required this.baseToll,
    this.defense = 500,
    this.wall = 1000,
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
