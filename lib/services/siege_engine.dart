/// 富甲天下4 复刻 —— 攻城战引擎
/// 还原原版攻城战核心：城墙耐久、守城军、兵种相克、地形加成、掷骰伤害、武将单挑
library;

import 'dart:math';

import '../data/game_data.dart';
import '../models/game.dart';

/// 一场攻城战的实时状态
class SiegeBattle {
  final City city;               // 目标城池
  final General attacker;        // 进攻武将
  int wallHp;                    // 城墙剩余耐久
  int garrison;                  // 守城军剩余兵力
  int attackerTroops;            // 进攻方当前兵力
  final Random _rng;
  final List<String> log = [];   // 战斗日志

  SiegeBattle({
    required this.city,
    required this.attacker,
    Random? rng,
  })  : wallHp = city.wall,
        garrison = city.defense,
        attackerTroops = attacker.troops,
        _rng = rng ?? Random();

  bool get isOver =>
      (wallHp <= 0 && garrison <= 0) || attackerTroops <= 0;

  /// 守城方是否还有城墙（城墙未破前，守军受城墙保护，伤害减免）
  bool get wallIntact => wallHp > 0;

  /// 进攻方是否获胜（破城且灭守军）
  bool get attackerWon => wallHp <= 0 && garrison <= 0 && attackerTroops > 0;

  /// 进攻方单次攻击：掷骰 + 武力 + 地形 + 兵种相克，对城墙/守军造成伤害
  /// 返回本回合描述
  String attack() {
    if (isOver) return '战斗已结束';

    final dice = 1 + _rng.nextInt(6);
    final aptitude = attacker.terrainApt(city.terrain);
    // 基础攻击 = 武力 * 掷骰系数 + 地形适应加成
    var dmg = (attacker.force * dice / 3).round() + (aptitude ~/ 4);

    // 兵种相克：若守城地形对应兵种被克制，伤害 +30%
    final defenderTroop = _garrisonTroop(city.terrain);
    if (troopCounter[attacker.troop] == defenderTroop) {
      dmg = (dmg * 1.3).round();
      log.add('${attacker.name} 的${troopName(attacker.troop)}克制守城${troopName(defenderTroop)}，伤害 +30%！');
    }

    // 城墙未破：先打城墙
    if (wallIntact) {
      wallHp -= dmg;
      if (wallHp < 0) wallHp = 0;
      log.add('${attacker.name} 掷出 $dice 点，对城墙造成 $dmg 伤害（城墙剩 $wallHp）');
      if (wallHp <= 0) {
        log.add('城墙攻破！守军失去屏障，开始白刃战！');
      }
    } else {
      // 城墙已破：打守军
      garrison -= dmg;
      if (garrison < 0) garrison = 0;
      log.add('${attacker.name} 掷出 $dice 点，歼敌 $dmg 人（守军剩 $garrison）');
    }

    _defend();
    return log.last;
  }

  /// 守城方反击
  void _defend() {
    if (isOver) return;
    final dice = 1 + _rng.nextInt(6);
    // 守军反击：随剩余兵力递减，受城墙保护时更猛
    final base = (garrison * dice / 400).round() + 2;
    var dmg = wallIntact ? (base * 1.2).round() : base; // 城墙内守军有地形优势
    attackerTroops -= dmg;
    if (attackerTroops < 0) attackerTroops = 0;
    log.add('守军反击，${attacker.name} 兵力损失 $dmg（剩 $attackerTroops）');
  }

  /// 守城兵种（按城池地形推断）
  TroopType _garrisonTroop(String terrain) {
    switch (terrain) {
      case '水': return TroopType.navy;
      case '林': return TroopType.archer;
      default: return TroopType.infantry;
    }
  }

  /// 攻城战结果描述
  String result() {
    if (attackerWon) {
      return '${attacker.name} 攻破「${city.name}」，成功占领！';
    }
    if (attackerTroops <= 0) {
      return '${attacker.name} 兵败「${city.name}」，未能占领。';
    }
    return '';
  }

  /// 战斗结束后，把剩余兵力回写到武将身上（持久化兵力消耗）
  void commitTroops() {
    attacker.troops = attackerTroops;
    if (attacker.troops < 0) attacker.troops = 0;
  }
}

/// 根据城池难度估算守军强度（辅助显示用）
int garrisonByCity(City city) => city.defense;
