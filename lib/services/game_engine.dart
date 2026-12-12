/// 富甲天下4 复刻 —— 游戏引擎
/// 掷骰、移动、占城、过路费、税收结算、AI 决策、胜负判定

import 'dart:math';

import '../data/game_data.dart';
import '../models/game.dart';
import 'siege_engine.dart';

class GameEngine {
  final Random _rng = Random();

  /// 掷骰：1~6
  int rollDice() => 1 + _rng.nextInt(6);

  /// 移动主公，返回落点格子
  Tile moveLord(GameState state, int steps) {
    final lord = state.currentLord;
    final n = state.tiles.length;
    lord.position = (lord.position + steps) % n;
    return state.tiles[lord.position];
  }

  /// 玩家落地处理：返回事件描述
  /// 返回值：需要 UI 处理的动作类型
  String? landOnTile(GameState state) {
    final lord = state.currentLord;
    final tile = state.tiles[lord.position];
    switch (tile.type) {
      case TileType.start:
        // 经过/停留起点发工资
        lord.money += 1000;
        return '${lord.name} 经过起点，领到俸禄 1000 两';
      case TileType.city:
        final owner = state.cityOwner[tile.cityName];
        if (owner == null) {
          return 'occupy'; // 可占领
        } else if (owner == lord.name) {
          return 'own'; // 自己的城，收税
        } else {
          return 'toll'; // 他人城池，缴过路费
        }
      case TileType.event:
        return 'event';
      default:
        return null;
    }
  }

  /// 占领城池
  void occupyCity(GameState state, String cityName) {
    state.cityOwner[cityName] = state.currentLord.name;
    state.currentLord.ownedCities.add(cityName);
  }

  /// 缴过路费
  int payToll(GameState state, String cityName) {
    final city = cityByName(cityName)!;
    final toll = city.baseToll;
    state.currentLord.money -= toll;
    final ownerName = state.cityOwner[cityName]!;
    final owner = state.lords.firstWhere((l) => l.name == ownerName);
    owner.money += toll;
    return toll;
  }

  /// 收取自己城池税收
  int collectTax(GameState state, String cityName) {
    final city = cityByName(cityName)!;
    state.currentLord.money += city.baseTax;
    return city.baseTax;
  }

  /// 15 天结算：所有主公按占据城池收税
  String settleRound(GameState state) {
    final lines = <String>[];
    for (final lord in state.lords) {
      var income = 0;
      for (final cityName in lord.ownedCities) {
        income += cityByName(cityName)!.baseTax;
      }
      lord.money += income;
      if (income > 0) lines.add('${lord.name} 收税 +$income 两');
    }
    return lines.isEmpty ? '本回合无人收税' : lines.join('，');
  }

  /// 随机事件
  String randomEvent(GameState state) {
    final lord = state.currentLord;
    final r = _rng.nextInt(5);
    switch (r) {
      case 0:
        lord.money += 800;
        return '${lord.name} 遇到商人，获利 800 两';
      case 1:
        lord.money -= 500;
        return '${lord.name} 遭遇山贼，损失 500 两';
      case 2:
        lord.money += 1500;
        return '${lord.name} 挖到宝藏，得 1500 两';
      case 3:
        lord.money -= 800;
        return '${lord.name} 天灾歉收，损失 800 两';
      default:
        return '${lord.name} 平安无事';
    }
  }

  /// AI 决策：占城则攻城（自动结算），缴过路费则缴（简化 AI）
  String aiTurn(GameState state) {
    final steps = rollDice();
    final lord = state.currentLord;
    moveLord(state, steps);
    final tile = state.tiles[lord.position];
    var log = '${lord.name} 掷出 $steps 点，移动到「${tile.label}」';

    if (tile.type == TileType.city) {
      final owner = state.cityOwner[tile.cityName];
      if (owner == null) {
        // AI 攻打无主城：派武力最高的武将自动打一仗
        final city = cityByName(tile.cityName!)!;
        final best = lord.generals.reduce(
          (a, b) => a.force >= b.force ? a : b,
        );
        final battle = SiegeBattle(city: city, attacker: best, rng: _rng);
        while (!battle.isOver) {
          battle.attack();
        }
        battle.commitTroops();
        if (battle.attackerWon) {
          occupyCity(state, tile.cityName!);
          log += '，派 ${best.name} 攻占了 ${tile.cityName}（${battle.log.length} 回合）';
        } else {
          log += '，派 ${best.name} 攻打 ${tile.cityName} 失败';
        }
      } else if (owner != lord.name) {
        final toll = payToll(state, tile.cityName!);
        log += '，向 $owner 缴过路费 $toll 两';
      }
    } else if (tile.type == TileType.event) {
      log += '，${randomEvent(state)}';
    } else if (tile.type == TileType.start) {
      lord.money += 1000;
      log += '，领俸禄 1000 两';
    }
    return log;
  }

  /// 检查胜负：破产或占领 12 城
  void checkWin(GameState state) {
    // 破产判定
    final bankrupt = state.lords.where((l) => l.money < 0).toList();
    for (final l in bankrupt) {
      l.money = 0;
    }
    // 占领 12 城胜利（16 城地图）
    for (final lord in state.lords) {
      if (lord.ownedCities.length >= 12) {
        state.isOver = true;
        state.winner = lord.name;
        return;
      }
    }
    // 只剩一人未破产（money <= 0 视为破产出局）
    final alive = state.lords.where((l) => l.money > 0).toList();
    if (alive.length <= 1 && state.lords.isNotEmpty) {
      state.isOver = true;
      state.winner = alive.isEmpty
          ? state.lords.first.name
          : alive.first.name;
    }
  }

  /// 推进到下一个主公；一圈结束进入下一轮并结算税收
  String nextLord(GameState state) {
    state.currentLordIndex = (state.currentLordIndex + 1) % state.lords.length;
    state.day++;
    if (state.currentLordIndex == 0) {
      state.round++;
      // 每轮结束结算一次税收
      return settleRound(state);
    }
    return '';
  }
}
