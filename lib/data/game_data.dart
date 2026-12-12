/// 富甲天下4 复刻 —— 静态游戏内容数据
/// 三国武将、城池、主公、地图布局

import '../models/game.dart';

/// 三国武将池（属性参考原版：武力/智力/水战/陆战/林战/体力 + 兵种 + 计谋）
final List<General> kGenerals = [
  General(name: '关羽', force: 97, intel: 78, water: 76, land: 82, forest: 78, stamina: 96, troop: TroopType.cavalry, skills: [Skill(type: SkillType.fire, name: '火计', desc: skillDesc(SkillType.fire), cost: 30), Skill(type: SkillType.rally, name: '鼓舞', desc: skillDesc(SkillType.rally), cost: 20)]),
  General(name: '张飞', force: 96, intel: 35, water: 50, land: 84, forest: 80, stamina: 94, troop: TroopType.infantry, skills: [Skill(type: SkillType.rally, name: '鼓舞', desc: skillDesc(SkillType.rally), cost: 20)]),
  General(name: '赵云', force: 95, intel: 84, water: 78, land: 90, forest: 86, stamina: 95, troop: TroopType.cavalry, skills: [Skill(type: SkillType.volley, name: '齐射', desc: skillDesc(SkillType.volley), cost: 25), Skill(type: SkillType.heal, name: '治疗', desc: skillDesc(SkillType.heal), cost: 25)]),
  General(name: '马超', force: 94, intel: 50, water: 55, land: 92, forest: 88, stamina: 93, troop: TroopType.cavalry, skills: [Skill(type: SkillType.fire, name: '火计', desc: skillDesc(SkillType.fire), cost: 30)]),
  General(name: '黄忠', force: 91, intel: 62, water: 60, land: 88, forest: 90, stamina: 88, troop: TroopType.archer, skills: [Skill(type: SkillType.volley, name: '齐射', desc: skillDesc(SkillType.volley), cost: 25), Skill(type: SkillType.ambush, name: '埋伏', desc: skillDesc(SkillType.ambush), cost: 30)]),
  General(name: '典韦', force: 94, intel: 30, water: 40, land: 85, forest: 75, stamina: 92, troop: TroopType.infantry, skills: [Skill(type: SkillType.rally, name: '鼓舞', desc: skillDesc(SkillType.rally), cost: 20)]),
  General(name: '许褚', force: 92, intel: 30, water: 42, land: 84, forest: 72, stamina: 94, troop: TroopType.infantry, skills: [Skill(type: SkillType.rock, name: '落石', desc: skillDesc(SkillType.rock), cost: 30)]),
  General(name: '吕布', force: 100, intel: 25, water: 48, land: 88, forest: 82, stamina: 95, troop: TroopType.cavalry, skills: [Skill(type: SkillType.fire, name: '火计', desc: skillDesc(SkillType.fire), cost: 30)]),
  General(name: '周瑜', force: 72, intel: 96, water: 96, land: 68, forest: 70, stamina: 80, troop: TroopType.navy, skills: [Skill(type: SkillType.water, name: '水计', desc: skillDesc(SkillType.water), cost: 35), Skill(type: SkillType.fire, name: '火计', desc: skillDesc(SkillType.fire), cost: 30)]),
  General(name: '陆逊', force: 68, intel: 94, water: 88, land: 82, forest: 78, stamina: 78, troop: TroopType.navy, skills: [Skill(type: SkillType.water, name: '水计', desc: skillDesc(SkillType.water), cost: 35)]),
  General(name: '诸葛亮', force: 60, intel: 100, water: 82, land: 80, forest: 84, stamina: 76, troop: TroopType.archer, skills: [Skill(type: SkillType.fire, name: '火计', desc: skillDesc(SkillType.fire), cost: 30), Skill(type: SkillType.rock, name: '落石', desc: skillDesc(SkillType.rock), cost: 30)]),
  General(name: '司马懿', force: 62, intel: 97, water: 74, land: 84, forest: 80, stamina: 82, troop: TroopType.infantry, skills: [Skill(type: SkillType.ambush, name: '埋伏', desc: skillDesc(SkillType.ambush), cost: 30), Skill(type: SkillType.rock, name: '落石', desc: skillDesc(SkillType.rock), cost: 30)]),
  General(name: '孙策', force: 93, intel: 70, water: 90, land: 86, forest: 80, stamina: 90, troop: TroopType.cavalry, skills: [Skill(type: SkillType.rally, name: '鼓舞', desc: skillDesc(SkillType.rally), cost: 20)]),
  General(name: '太史慈', force: 90, intel: 62, water: 82, land: 86, forest: 78, stamina: 88, troop: TroopType.archer, skills: [Skill(type: SkillType.volley, name: '齐射', desc: skillDesc(SkillType.volley), cost: 25)]),
  General(name: '甘宁', force: 89, intel: 58, water: 95, land: 80, forest: 74, stamina: 86, troop: TroopType.navy, skills: [Skill(type: SkillType.water, name: '水计', desc: skillDesc(SkillType.water), cost: 35)]),
  General(name: '张辽', force: 91, intel: 72, water: 64, land: 90, forest: 82, stamina: 90, troop: TroopType.cavalry, skills: [Skill(type: SkillType.ambush, name: '埋伏', desc: skillDesc(SkillType.ambush), cost: 30)]),
  General(name: '徐晃', force: 88, intel: 66, water: 60, land: 88, forest: 80, stamina: 86, troop: TroopType.infantry, skills: [Skill(type: SkillType.rock, name: '落石', desc: skillDesc(SkillType.rock), cost: 30)]),
  General(name: '夏侯惇', force: 89, intel: 55, water: 50, land: 86, forest: 76, stamina: 88, troop: TroopType.cavalry, skills: [Skill(type: SkillType.rally, name: '鼓舞', desc: skillDesc(SkillType.rally), cost: 20)]),
  General(name: '姜维', force: 86, intel: 90, water: 70, land: 84, forest: 78, stamina: 84, troop: TroopType.archer, skills: [Skill(type: SkillType.fire, name: '火计', desc: skillDesc(SkillType.fire), cost: 30)]),
  General(name: '魏延', force: 88, intel: 62, water: 58, land: 86, forest: 82, stamina: 86, troop: TroopType.infantry, skills: [Skill(type: SkillType.ambush, name: '埋伏', desc: skillDesc(SkillType.ambush), cost: 30)]),
];

/// 城池（名称+地形+人口+税收+过路费+守军强度，参考原版三国地图）
/// 守军按城池难度分级：越靠后（越富）的城守军越强，早期只能打小城
const List<City> kCities = [
  City(name: '洛阳', terrain: '陆', population: 100000, baseTax: 2200, baseToll: 1800, defense: 2400, wall: 2400),
  City(name: '长安', terrain: '陆', population: 90000, baseTax: 2000, baseToll: 1600, defense: 2200, wall: 2200),
  City(name: '许昌', terrain: '陆', population: 85000, baseTax: 1900, baseToll: 1500, defense: 2000, wall: 2000),
  City(name: '邺城', terrain: '陆', population: 80000, baseTax: 1800, baseToll: 1400, defense: 1800, wall: 1800),
  City(name: '成都', terrain: '陆', population: 75000, baseTax: 1700, baseToll: 1300, defense: 1600, wall: 1600),
  City(name: '建业', terrain: '水', population: 70000, baseTax: 1600, baseToll: 1200, defense: 1500, wall: 1500),
  City(name: '襄阳', terrain: '陆', population: 68000, baseTax: 1500, baseToll: 1100, defense: 1400, wall: 1400),
  City(name: '江陵', terrain: '水', population: 62000, baseTax: 1400, baseToll: 1000, defense: 1300, wall: 1300),
  City(name: '汉中', terrain: '林', population: 55000, baseTax: 1300, baseToll: 900, defense: 1200, wall: 1200),
  City(name: '天水', terrain: '陆', population: 48000, baseTax: 1200, baseToll: 800, defense: 1000, wall: 1000),
  City(name: '柴桑', terrain: '水', population: 45000, baseTax: 1100, baseToll: 800, defense: 900, wall: 900),
  City(name: '下邳', terrain: '陆', population: 50000, baseTax: 1200, baseToll: 850, defense: 900, wall: 900),
  City(name: '北海', terrain: '陆', population: 42000, baseTax: 1000, baseToll: 700, defense: 800, wall: 800),
  City(name: '长沙', terrain: '林', population: 46000, baseTax: 1100, baseToll: 750, defense: 800, wall: 800),
  City(name: '零陵', terrain: '林', population: 38000, baseTax: 900, baseToll: 600, defense: 600, wall: 600),
  City(name: '武陵', terrain: '林', population: 35000, baseTax: 850, baseToll: 550, defense: 500, wall: 500),
];

/// 主公初始配置
List<Lord> buildInitialLords() {
  return [
    Lord(
      name: '刘备',
      isPlayer: true,
      money: 30000,
      position: 0,
      generals: [
        kGenerals[0], // 关羽
        kGenerals[1], // 张飞
        kGenerals[2], // 赵云
      ],
    ),
    Lord(
      name: '曹操',
      isPlayer: false,
      money: 30000,
      position: 0,
      generals: [
        kGenerals[5],  // 典韦
        kGenerals[6],  // 许褚
        kGenerals[11], // 司马懿
      ],
    ),
    Lord(
      name: '孙权',
      isPlayer: false,
      money: 30000,
      position: 0,
      generals: [
        kGenerals[9],  // 陆逊
        kGenerals[13], // 太史慈
        kGenerals[14], // 甘宁
      ],
    ),
  ];
}

/// 构建环形地图：城池 + 事件格交替
List<Tile> buildMap() {
  final tiles = <Tile>[];
  tiles.add(const Tile(type: TileType.start, label: '起点'));
  for (final city in kCities) {
    tiles.add(Tile(type: TileType.city, cityName: city.name, label: city.name));
    // 每座城后跟一个事件格（简化为空/事件）
    tiles.add(Tile(type: TileType.event, label: '事件'));
  }
  return tiles;
}

/// 按名称查找城池
City? cityByName(String name) {
  for (final c in kCities) {
    if (c.name == name) return c;
  }
  return null;
}

/// 按名称查找武将
General? generalByName(String name) {
  for (final g in kGenerals) {
    if (g.name == name) return g;
  }
  return null;
}
