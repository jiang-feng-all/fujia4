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

/// 计谋类型
enum SkillType { fire, water, rock, volley, rally, heal, ambush }

/// 计谋中文名
String skillName(SkillType t) {
  switch (t) {
    case SkillType.fire: return '火计';
    case SkillType.water: return '水计';
    case SkillType.rock: return '落石';
    case SkillType.volley: return '齐射';
    case SkillType.rally: return '鼓舞';
    case SkillType.heal: return '治疗';
    case SkillType.ambush: return '埋伏';
  }
}

/// 计谋说明
String skillDesc(SkillType t) {
  switch (t) {
    case SkillType.fire: return '火攻守军，造成大量伤害';
    case SkillType.water: return '水淹七军，水城伤害翻倍';
    case SkillType.rock: return '投石砸城，削减城墙耐久';
    case SkillType.volley: return '弓弩齐射，杀伤守军';
    case SkillType.rally: return '鼓舞士气，攻击提升 3 回合';
    case SkillType.heal: return '救治伤兵，恢复己方兵力';
    case SkillType.ambush: return '设下埋伏，守军反击减半 2 回合';
  }
}

/// 计谋：武将掌握的技能，攻城战中消耗体力释放
class Skill {
  final SkillType type;
  final String name;
  final String desc;
  final int cost; // 消耗体力

  const Skill({
    required this.type,
    required this.name,
    required this.desc,
    required this.cost,
  });
}

/// 武将：有武力/智力/水战/陆战/林战/体力 六维属性 + 兵种 + 计谋
class General {
  final String name;
  final int force;    // 武力
  final int intel;    // 智力
  final int water;    // 水战
  final int land;     // 陆战
  final int forest;   // 林战
  int stamina;        // 体力（释放计谋消耗，可增减）
  final TroopType troop; // 所带兵种
  int troops;         // 当前兵力（可增减）
  List<Skill> skills; // 掌握的计谋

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
    this.skills = const [],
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
