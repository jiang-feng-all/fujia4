import 'package:flutter/material.dart';

import '../data/game_data.dart';
import '../models/game.dart';
import '../services/game_engine.dart';
import '../theme/app_theme.dart';
import 'siege_page.dart';

/// 大富翁核心游戏页：环形地图 + 掷骰移动 + 占城 + 过路费 + AI 对战
class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late GameState _state;
  final GameEngine _engine = GameEngine();
  String _log = '游戏开始！点击「掷骰」前进。';
  bool _diceRolled = false;
  bool _awaitingChoice = false; // 等待玩家占城/缴过路费选择
  String? _landedCity;
  bool _diceAnimating = false;

  @override
  void initState() {
    super.initState();
    _state = GameState(
      lords: buildInitialLords(),
      tiles: buildMap(),
      cityOwner: {},
      currentLordIndex: 0,
      day: 1,
      round: 1,
    );
  }

  /// 玩家掷骰
  void _rollDice() {
    if (_diceRolled || _awaitingChoice || _state.isOver) return;
    setState(() => _diceAnimating = true);
    final steps = _engine.rollDice();
    final lord = _state.currentLord;

    Future.delayed(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() {
        _diceAnimating = false;
        _diceRolled = true;
        final tile = _engine.moveLord(_state, steps);
        _log = '你掷出 $steps 点，移动到「${tile.label}」';

        final result = _engine.landOnTile(_state);
        if (result == 'occupy') {
          _landedCity = tile.cityName;
          _awaitingChoice = true;
          _log += '，这是无主城池，可以占领！';
          return; // 等待玩家选择，不结束回合
        } else if (result == 'toll') {
          _landedCity = tile.cityName;
          _awaitingChoice = true;
          _log += '，这是 ${_state.cityOwner[tile.cityName]} 的城池，需缴过路费。';
          return; // 等待玩家选择，不结束回合
        } else if (result == 'own') {
          final tax = _engine.collectTax(_state, tile.cityName!);
          _log += '，收取本城税收 +$tax 两。';
        } else if (result == 'event') {
          _log += '，${_engine.randomEvent(_state)}';
        } else if (result != null) {
          _log += '，$result';
        }
        // 无需选择，直接结束玩家回合，进入 AI 回合
        _endPlayerTurn();
      });
    });
  }

  /// 玩家选择占城：进入攻城战
  void _chooseOccupy() {
    final city = cityByName(_landedCity!)!;
    setState(() {
      _awaitingChoice = false;
    });
    // 进入攻城战页面
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SiegePage(
          city: city,
          availableGenerals: _state.currentLord.generals,
          onResult: (win, general) {
            if (win) {
              _engine.occupyCity(_state, city.name);
              // 扣除攻城兵力消耗（武将兵力已在上次战斗结算中变化，这里保留）
              setState(() {
                _log = '你派 ${general.name} 攻占了「${city.name}」！';
              });
            } else {
              setState(() {
                _log = '${general.name} 攻打「${city.name}」失败，城池仍在。';
              });
            }
            _landedCity = null;
            _endPlayerTurn();
          },
        ),
      ),
    );
  }

  /// 玩家选择缴过路费
  void _choosePayToll() {
    setState(() {
      final toll = _engine.payToll(_state, _landedCity!);
      _log = '你缴纳过路费 $toll 两给 ${_state.cityOwner[_landedCity]}。';
      _landedCity = null;
      _awaitingChoice = false;
    });
    _endPlayerTurn();
  }

  /// 结束玩家回合，进入 AI 回合
  void _endPlayerTurn() {
    _engine.checkWin(_state);
    if (_state.isOver) {
      setState(() {});
      return;
    }
    final settle = _engine.nextLord(_state);
    if (settle.isNotEmpty) _log = '$settle\n$_log';
    _runAiTurns();
  }

  /// 依次执行 AI 回合
  void _runAiTurns() {
    // 收集 AI 日志
    final logs = <String>[];
    while (!_state.isOver && !_state.currentLord.isPlayer) {
      final log = _engine.aiTurn(_state);
      logs.add(log);
      _engine.checkWin(_state);
      if (_state.isOver) break;
      final settle = _engine.nextLord(_state);
      if (settle.isNotEmpty) logs.add(settle);
    }

    setState(() {
      if (logs.isNotEmpty) {
        _log = logs.join('\n');
      }
      _diceRolled = false;
      if (_state.currentLord.isPlayer && !_state.isOver) {
        _log = '轮到你了，点击「掷骰」。\n' + _log;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_state.isOver ? '游戏结束' : '富甲天下 · 第 ${_state.round} 轮'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 主公状态栏
          _lordStatusBar(),
          // 随身武将栏（仅显示当前主公）
          _generalBar(),
          const Divider(height: 1),
          // 地图
          Expanded(child: _mapView()),
          // 日志
          _logPanel(),
          // 操作区
          _actionBar(),
        ],
      ),
    );
  }

  /// 主公状态栏
  Widget _lordStatusBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Row(
        children: [
          for (final lord in _state.lords) ...[
            Expanded(
              child: Column(
                children: [
                  Text(
                    lord.name,
                    style: TextStyle(
                      fontWeight: lord.isPlayer ? FontWeight.bold : FontWeight.normal,
                      color: _state.currentLord.name == lord.name
                          ? AppTheme.cinnabar
                          : Colors.black87,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text('${lord.money}两', style: const TextStyle(fontSize: 12)),
                  Text('城${lord.ownedCities.length}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                ],
              ),
            ),
            if (lord != _state.lords.last) const SizedBox(width: 4),
          ],
        ],
      ),
    );
  }

  /// 随身武将栏：显示当前主公携带的武将，点击查看详情
  Widget _generalBar() {
    final lord = _state.currentLord;
    return Container(
      color: const Color(0xFFF7F1E3),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: Row(
        children: [
          Text('随身武将',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
          const SizedBox(width: 8),
          Expanded(
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final g in lord.generals)
                    GestureDetector(
                      onTap: () => _showGeneralDetail(g),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.cinnabar.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: AppTheme.cinnabar,
                              child: Text(g.name.substring(0, 1),
                                  style: const TextStyle(color: Colors.white, fontSize: 12)),
                            ),
                            const SizedBox(width: 6),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(g.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                Text('${troopName(g.troop)} ${g.troops}',
                                    style: const TextStyle(fontSize: 10, color: Colors.black54)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 武将详情弹窗
  void _showGeneralDetail(General g) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppTheme.cinnabar,
              child: Text(g.name.substring(0, 1), style: const TextStyle(color: Colors.white)),
            ),
            const SizedBox(width: 12),
            Text(g.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _statRow('武力', g.force),
              _statRow('智力', g.intel),
              _statRow('水战', g.water),
              _statRow('陆战', g.land),
              _statRow('林战', g.forest),
              _statRow('体力', g.stamina),
              const Divider(height: 20),
              Text('兵种：${troopName(g.troop)}', style: const TextStyle(fontSize: 13)),
              Text('兵力：${g.troops}', style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 8),
              if (g.skills.isNotEmpty) ...[
                const Text('计谋：', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                for (final s in g.skills)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('· ${s.name}（${s.desc}，耗体力 ${s.cost}）',
                        style: const TextStyle(fontSize: 12, color: Colors.black87)),
                  ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('关闭')),
        ],
      ),
    );
  }

  Widget _statRow(String label, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(width: 50, child: Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54))),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value / 100,
                minHeight: 8,
                backgroundColor: Colors.black12,
                valueColor: const AlwaysStoppedAnimation(AppTheme.cinnabar),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('$value', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  /// 环形地图视图
  Widget _mapView() {
    final tiles = _state.tiles;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (var i = 0; i < tiles.length; i++) _tileWidget(tiles[i], i),
        ],
      ),
    );
  }

  /// 单个格子
  Widget _tileWidget(Tile tile, int index) {
    final lord = _state.currentLord;
    final isHere = lord.position == index;
    final owner = tile.cityName != null ? _state.cityOwner[tile.cityName] : null;

    Color bg;
    switch (tile.type) {
      case TileType.start:
        bg = const Color(0xFFFFF3C4);
        break;
      case TileType.city:
        bg = owner == null ? Colors.white : _ownerColor(owner);
        break;
      case TileType.event:
        bg = const Color(0xFFE8E0F0);
        break;
      default:
        bg = Colors.grey.shade200;
    }

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isHere ? AppTheme.cinnabar : Colors.black26,
          width: isHere ? 2.5 : 1,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            tile.label.length > 2 ? tile.label.substring(0, 2) : tile.label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
          // 显示占据标记
          if (tile.type == TileType.city && owner != null)
            Positioned(
              top: 2,
              right: 2,
              child: Text(owner.substring(0, 1),
                  style: const TextStyle(fontSize: 9, color: Colors.black54)),
            ),
        ],
      ),
    );
  }

  Color _ownerColor(String ownerName) {
    final idx = _state.lords.indexWhere((l) => l.name == ownerName);
    const colors = [Color(0xFFFFE0E0), Color(0xFFE0E8FF), Color(0xFFE0FFE0)];
    return colors[idx % colors.length];
  }

  /// 日志面板
  Widget _logPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      constraints: const BoxConstraints(maxHeight: 120),
      child: SingleChildScrollView(
        child: Text(_log, style: const TextStyle(fontSize: 13, height: 1.5)),
      ),
    );
  }

  /// 操作区
  Widget _actionBar() {
    if (_state.isOver) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('${_state.winner} 统一天下！',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.cinnabar)),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('返回主页'),
            ),
          ],
        ),
      );
    }

    if (_awaitingChoice && _landedCity != null) {
      final isOwn = _state.cityOwner[_landedCity] == _state.currentLord.name;
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isOwn) ...[
              FilledButton.icon(
                icon: const Icon(Icons.flag),
                label: const Text('攻打城池'),
                onPressed: _chooseOccupy,
              ),
              const SizedBox(width: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.payments),
                label: Text('缴过路费 ${cityByName(_landedCity!)!.baseToll}两'),
                onPressed: _choosePayToll,
              ),
            ],
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton.icon(
          icon: _diceAnimating
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.casino),
          label: Text(_diceAnimating ? '掷骰中…' : '掷骰'),
          onPressed: (_diceRolled || _diceAnimating) ? null : _rollDice,
        ),
      ),
    );
  }
}
