import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/game.dart';
import '../l10n/strings.dart';
import '../services/ads_service.dart';
import '../services/feedback.dart';
import '../state/app_state.dart';
import 'room_art.dart';
import 'theme.dart';

class PlayPage extends StatefulWidget {
  const PlayPage({super.key, required this.levelId, this.daily = false});

  const PlayPage.daily({super.key}) : levelId = 0, daily = true;

  final int levelId;
  final bool daily;

  @override
  State<PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends State<PlayPage> with TickerProviderStateMixin {
  Session? _session;
  LevelDef? _level;
  bool _recorded = false;
  bool _howTo = false;
  bool _fail = false;
  bool _pause = false;
  bool _hintOffer = false;
  bool _ready = false;
  final _roomKey = GlobalKey();
  final _trayKey = GlobalKey();
  final _slotKeys = List<GlobalKey>.generate(4, (_) => GlobalKey());
  final List<_Flyer> _flyers = [];
  final List<_Burst> _bursts = [];
  AnimationController? _confetti;

  Session get session => _session!;
  LevelDef get level => _level!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final app = AppScope.of(context);
    _level = widget.daily
        ? dailyLevel(DateTime.now())
        : campaignLevel(widget.levelId);
    _session = Session(_level!);
    _howTo = !widget.daily && widget.levelId == 1 && !app.progress.howToSeen;
  }

  @override
  void dispose() {
    for (final flyer in _flyers) {
      flyer.controller.dispose();
    }
    for (final burst in _bursts) {
      burst.controller.dispose();
    }
    _confetti?.dispose();
    super.dispose();
  }

  Offset? _centerOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    final root = context.findRenderObject() as RenderBox?;
    if (box == null || root == null || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero), ancestor: root);
  }

  Offset? _itemCenter(Item item) {
    final room = _roomKey.currentContext?.findRenderObject() as RenderBox?;
    final root = context.findRenderObject() as RenderBox?;
    if (room == null || root == null || !room.hasSize) return null;
    return room.localToGlobal(
      Offset(item.x * room.size.width, item.y * room.size.height),
      ancestor: root,
    );
  }

  void _launch(String kind, Offset? from, Offset? to, {required bool burst}) {
    if (from == null || to == null || !mounted) return;
    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    final flyer = _Flyer(kind, from, to, controller);
    _flyers.add(flyer);
    controller.forward().whenComplete(() {
      if (!mounted) return;
      setState(() => _flyers.remove(flyer));
      controller.dispose();
    });
    if (!burst) return;
    final popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
    final pop = _Burst(to, popController);
    _bursts.add(pop);
    popController.forward().whenComplete(() {
      if (!mounted) return;
      setState(() => _bursts.remove(pop));
      popController.dispose();
    });
  }

  void _record() {
    if (_recorded || !session.state.isClear) return;
    _recorded = true;
    final app = AppScope.of(context);
    final stars = session.stars;
    if (widget.daily) {
      app.completeDaily(dailyKey(DateTime.now()), stars);
    } else {
      app.completeLevel(level.id, stars);
    }
  }

  void _tap(int id) {
    final s = S(AppScope.of(context).languageCode);
    final item = session.layout
        .where((candidate) => candidate.id == id)
        .firstOrNull;
    final from = item == null ? null : _itemCenter(item);
    final slotIndex = item == null
        ? -1
        : session.state.slots.indexWhere(
            (slot) => slot.kind == item.kind && slot.filled < level.capacity,
          );
    final to = slotIndex >= 0
        ? _centerOf(_slotKeys[slotIndex])
        : _centerOf(_trayKey);
    final result = session.tap(id);
    if (result is TapBlocked) {
      Haptics.deny();
      AudioService.instance.deny();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.t('blocked'))));
      return;
    }
    if (result is TapOverflow) {
      Haptics.deny();
      AudioService.instance.deny();
      setState(() => _fail = true);
      return;
    }
    if (result is TapOk) {
      if (result.completed) {
        Haptics.win();
        AudioService.instance.complete();
      } else {
        Haptics.place();
        AudioService.instance.place();
      }
      if (result.won) {
        AudioService.instance.win();
        _record();
        _confetti?.dispose();
        _confetti = AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1200),
        )..forward();
      }
      if (item != null) _launch(item.kind, from, to, burst: result.completed);
      setState(() => _fail = false);
    }
  }

  Future<void> _hint() async {
    final app = AppScope.of(context);
    final s = S(app.languageCode);
    final pro = AdsService.instance.isPro;
    if (!pro && app.progress.freeHints <= 0) {
      setState(() => _hintOffer = true);
      return;
    }
    final id = session.hint();
    if (id == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.t('noHint'))));
      return;
    }
    if (!pro) app.spendHint();
    Haptics.tap();
    setState(() {});
  }

  void _leaveAfterWin() {
    AdsService.instance.afterLevel(() {
      if (!mounted) return;
      if (widget.daily || widget.levelId >= levelCount) {
        Navigator.pop(context);
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => PlayPage(levelId: widget.levelId + 1),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.shrink();
    final app = AppScope.of(context);
    final s = S(app.languageCode);
    final won = session.state.isClear;
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: const Color(0xFF6E5438),
      body: Stack(
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final scenery = [...level.scenery]
                  ..sort((a, b) => a.y.compareTo(b.y));
                final items = [...session.layout]
                  ..sort((a, b) => a.layer.compareTo(b.layer));
                final free = Engine.freeIds(
                  session.layout,
                  session.state.remaining,
                ).toSet();
                Widget pile(Item item, Widget child) {
                  final side = item.w * constraints.maxWidth;
                  return Positioned(
                    left: item.x * constraints.maxWidth - side / 2,
                    top: item.y * constraints.maxHeight - side / 2,
                    width: side,
                    height: side,
                    child: child,
                  );
                }

                return Stack(
                  key: _roomKey,
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(child: RoomView(room: level.room)),
                    for (final item in scenery)
                      pile(
                        item,
                        IgnorePointer(
                          child: Transform.rotate(
                            angle: item.rot,
                            child: ItemSprite(item.kind),
                          ),
                        ),
                      ),
                    for (final item in items)
                      if (session.state.remaining.contains(item.id))
                        pile(
                          item,
                          GestureDetector(
                            key: Key('item-${item.id}'),
                            onTap: () => _tap(item.id),
                            child: Transform.rotate(
                              angle: item.rot,
                              child: ItemSprite(
                                item.kind,
                                dimmed: !free.contains(item.id),
                                highlighted:
                                    session.hintId == item.id &&
                                    free.contains(item.id),
                              ),
                            ),
                          ),
                        ),
                  ],
                );
              },
            ),
          ),
          Positioned(
            top: pad.top + 2,
            left: 4,
            right: 4,
            child: Column(
              children: [
                Row(
                  children: [
                    _HudChip(
                      child: BackButton(
                        color: Colors.white,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.daily
                            ? s.t('dailyTitle')
                            : s.levelTitle(level.id),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Color(0xCC3A2418),
                              blurRadius: 6,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _HudChip(
                      child: IconButton(
                        onPressed: () => setState(() => _pause = true),
                        icon: const Icon(
                          Icons.pause_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _Baskets(
                  level: level,
                  state: session.state,
                  labelFor: s.kindName,
                  slotKeys: _slotKeys,
                ),
              ],
            ),
          ),
          Positioned(
            left: 10,
            right: 10,
            bottom: pad.bottom + 6,
            child: Column(
              children: [
                _Tray(
                  key: _trayKey,
                  slots: session.traySlots,
                  kinds: session.state.tray,
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    RoundIconButton(
                      key: const Key('undo'),
                      icon: Icons.undo_rounded,
                      label: s.t('undo'),
                      onTap: session.canUndo
                          ? () {
                              session.undo();
                              Haptics.tap();
                              setState(() => _fail = false);
                            }
                          : null,
                    ),
                    RoundIconButton(
                      key: const Key('hint'),
                      icon: Icons.lightbulb_outline_rounded,
                      label: s.t('hint'),
                      filled: true,
                      onTap: () => _hint(),
                    ),
                    RoundIconButton(
                      key: const Key('shuffle'),
                      icon: Icons.shuffle_rounded,
                      label: s.t('shuffle'),
                      onTap: () {
                        session.shuffle(
                          Rng(DateTime.now().microsecondsSinceEpoch),
                        );
                        Haptics.tap();
                        AudioService.instance.tap();
                        setState(() {});
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          for (final flyer in _flyers)
            AnimatedBuilder(
              animation: flyer.controller,
              builder: (context, _) {
                final t = Curves.easeInOut.transform(flyer.controller.value);
                final arc = math.sin(t * math.pi) * -110;
                final pos =
                    Offset.lerp(flyer.from, flyer.to, t)! + Offset(0, arc);
                return Positioned(
                  left: pos.dx - 40,
                  top: pos.dy - 40,
                  width: 80,
                  height: 80,
                  child: ItemSprite(flyer.kind),
                );
              },
            ),
          for (final burst in _bursts) _BurstView(burst: burst),
          if (_confetti != null)
            Positioned.fill(
              child: IgnorePointer(child: _Confetti(animation: _confetti!)),
            ),
          if (_howTo)
            _Sheet(
              child: _HowTo(
                s: s,
                onDone: () {
                  app.markHowTo();
                  setState(() => _howTo = false);
                },
              ),
            ),
          if (won)
            _Sheet(
              child: _Win(
                s: s,
                stars: session.stars,
                last: widget.daily || level.id >= levelCount,
                onNext: _leaveAfterWin,
              ),
            ),
          if (_fail)
            _Sheet(
              child: _Fail(
                s: s,
                onUndo: session.canUndo
                    ? () {
                        session.undo();
                        setState(() => _fail = false);
                      }
                    : null,
                onRetry: () => setState(() {
                  _session = Session(level);
                  _fail = false;
                  _recorded = false;
                }),
                onSlots: () {
                  AdsService.instance.showRewarded(
                    onReward: () => setState(() {
                      session.addSlots(2);
                      _fail = false;
                    }),
                    onUnavailable: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.t('videoUnavailable'))),
                      );
                    },
                  );
                },
              ),
            ),
          if (_pause)
            _Sheet(
              child: _Pause(
                s: s,
                onResume: () => setState(() => _pause = false),
                onRestart: () => setState(() {
                  _session = Session(level);
                  _pause = false;
                  _recorded = false;
                }),
                onMap: () => Navigator.pop(context),
              ),
            ),
          if (_hintOffer)
            _Sheet(
              child: _HintOffer(
                s: s,
                onClose: () => setState(() => _hintOffer = false),
                onWatch: () {
                  AdsService.instance.showRewarded(
                    onReward: () {
                      app.grantHint();
                      setState(() => _hintOffer = false);
                      _hint();
                    },
                    onUnavailable: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.t('videoUnavailable'))),
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _HudChip extends StatelessWidget {
  const _HudChip({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xCC3A2418),
        shape: BoxShape.circle,
      ),
      child: child,
    );
  }
}

class _Baskets extends StatelessWidget {
  const _Baskets({
    required this.level,
    required this.state,
    required this.labelFor,
    required this.slotKeys,
  });

  final LevelDef level;
  final EngineState state;
  final String Function(String kind) labelFor;
  final List<GlobalKey> slotKeys;

  @override
  Widget build(BuildContext context) {
    final slots = state.slots;
    if (slots.isEmpty) {
      return const SizedBox(height: 96);
    }
    final roomy = slots.length <= 3;
    return SizedBox(
      height: roomy ? 124 : 116,
      child: Row(
        children: [
          for (var i = 0; i < slots.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              flex: _nameFlex(labelFor(slots[i].kind)),
              child: _Plaque(
                key: i < slotKeys.length ? slotKeys[i] : null,
                kind: slots[i].kind,
                name: labelFor(slots[i].kind),
                filled: slots[i].filled,
                capacity: level.capacity,
                roomy: roomy,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Longer names borrow a little width from short ones so German and Arabic still fit.
int _nameFlex(String name) {
  final extra = name.runes.length - 6;
  return extra <= 0 ? 6 : 6 + extra;
}

class _Plaque extends StatefulWidget {
  const _Plaque({
    super.key,
    required this.kind,
    required this.name,
    required this.filled,
    required this.capacity,
    required this.roomy,
  });

  final String kind;
  final String name;
  final int filled;
  final int capacity;
  final bool roomy;

  @override
  State<_Plaque> createState() => _PlaqueState();
}

class _PlaqueState extends State<_Plaque> with SingleTickerProviderStateMixin {
  late final AnimationController _pop;

  @override
  void initState() {
    super.initState();
    _pop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
  }

  @override
  void didUpdateWidget(_Plaque oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filled != oldWidget.filled) _pop.forward(from: 0);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pop,
      builder: (context, child) {
        final scale = 1 + math.sin(_pop.value * math.pi) * 0.08;
        return Transform.scale(scale: scale, child: child);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          final icon = (h * (widget.roomy ? 0.32 : 0.28)).clamp(22.0, 36.0);
          final family = Localizations.localeOf(context).languageCode == 'ar'
              ? 'Cairo'
              : 'Nunito';
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset('assets/art/ui/plaque.png', fit: BoxFit.fill),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  w * 0.15,
                  h * 0.28,
                  w * 0.18,
                  h * 0.16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: icon,
                          height: icon,
                          child: ItemSprite(widget.kind),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${widget.filled}/${widget.capacity}',
                                style: TextStyle(
                                  fontFamily: family,
                                  fontWeight: FontWeight.w800,
                                  fontSize: widget.roomy ? 15 : 13,
                                  color: const Color(0xFF1F8A86),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: widget.roomy ? 20 : 18,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          widget.name,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontFamily: family,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            height: 1,
                            color: const Color(0xFF3C2F2A),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Tray extends StatelessWidget {
  const _Tray({super.key, required this.slots, required this.kinds});

  final int slots;
  final List<String> kinds;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/art/ui/tray.png', fit: BoxFit.fill),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                for (var i = 0; i < slots; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Stack(
                        key: Key('tray-slot-$i'),
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/art/ui/slot.png',
                            fit: BoxFit.contain,
                          ),
                          if (i < kinds.length)
                            Padding(
                              padding: const EdgeInsets.all(4),
                              child: ItemSprite(
                                kinds[i],
                                key: Key('tray-item-$i'),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0x66000000),
        child: Center(
          child: Padding(padding: const EdgeInsets.all(24), child: child),
        ),
      ),
    );
  }
}

class _HowTo extends StatelessWidget {
  const _HowTo({required this.s, required this.onDone});

  final S s;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    return SoftCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.t('howToTitle'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(s.t('howTo1'), style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          Text(s.t('howTo2'), style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          Text(
            s.t('howTo3'),
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: colors.muted),
          ),
          const SizedBox(height: 18),
          FilledButton(
            key: const Key('howto-got-it'),
            onPressed: onDone,
            child: Text(s.t('gotIt')),
          ),
        ],
      ),
    );
  }
}

class _Win extends StatelessWidget {
  const _Win({
    required this.s,
    required this.stars,
    required this.last,
    required this.onNext,
  });

  final S s;
  final int stars;
  final bool last;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final line = switch (stars) {
      3 => s.t('winPerfect'),
      2 => s.t('winGreat'),
      _ => s.t('winCleared'),
    };
    return SoftCard(
      key: const Key('win-panel'),
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            s.t('winTitle'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          StarRow(count: stars, size: 32),
          const SizedBox(height: 8),
          Text(line, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('win-next'),
            onPressed: onNext,
            child: Text(last ? s.t('backToRooms') : s.t('next')),
          ),
        ],
      ),
    );
  }
}

class _Fail extends StatelessWidget {
  const _Fail({
    required this.s,
    required this.onUndo,
    required this.onRetry,
    required this.onSlots,
  });

  final S s;
  final VoidCallback? onUndo;
  final VoidCallback onRetry;
  final VoidCallback onSlots;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      key: const Key('fail-panel'),
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.t('trayFullTitle'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(s.t('trayFullBody')),
          const SizedBox(height: 16),
          FilledButton(onPressed: onSlots, child: Text(s.t('extraSlots'))),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: onUndo, child: Text(s.t('undo'))),
          TextButton(onPressed: onRetry, child: Text(s.t('retry'))),
        ],
      ),
    );
  }
}

class _Pause extends StatelessWidget {
  const _Pause({
    required this.s,
    required this.onResume,
    required this.onRestart,
    required this.onMap,
  });

  final S s;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onMap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.t('pauseTitle'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onResume, child: Text(s.t('resume'))),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: onRestart, child: Text(s.t('restart'))),
          TextButton(onPressed: onMap, child: Text(s.t('backToRooms'))),
        ],
      ),
    );
  }
}

class _HintOffer extends StatelessWidget {
  const _HintOffer({
    required this.s,
    required this.onWatch,
    required this.onClose,
  });

  final S s;
  final VoidCallback onWatch;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.t('hintOfferTitle'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(s.t('hintOfferBody')),
          const SizedBox(height: 16),
          FilledButton(onPressed: onWatch, child: Text(s.t('watch'))),
          TextButton(onPressed: onClose, child: Text(s.t('notNow'))),
        ],
      ),
    );
  }
}

class _Flyer {
  _Flyer(this.kind, this.from, this.to, this.controller);

  final String kind;
  final Offset from;
  final Offset to;
  final AnimationController controller;
}

class _Burst {
  _Burst(this.at, this.controller);

  final Offset at;
  final AnimationController controller;
}

class _BurstView extends StatelessWidget {
  const _BurstView({required this.burst});

  final _Burst burst;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: burst.controller,
      builder: (context, _) {
        final t = burst.controller.value;
        return Stack(
          children: [
            for (var i = 0; i < 8; i++)
              Positioned(
                left: burst.at.dx + math.cos(i * math.pi / 4) * 46 * t - 5,
                top: burst.at.dy + math.sin(i * math.pi / 4) * 46 * t - 5,
                child: Opacity(
                  opacity: (1 - t).clamp(0, 1),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: i.isEven
                          ? const Color(0xFFE7B23C)
                          : const Color(0xFF6E9A78),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Confetti extends StatelessWidget {
  const _Confetti({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        final size = MediaQuery.sizeOf(context);
        return Stack(
          children: [
            for (var i = 0; i < 28; i++)
              Positioned(
                left:
                    (0.08 + (i % 7) * 0.13) * size.width +
                    math.sin(i + t * 6) * 12,
                top: -20 + t * (size.height * (0.45 + (i % 5) * 0.08)),
                child: Opacity(
                  opacity: t < 0.8 ? 1 : (1 - t) * 5,
                  child: Transform.rotate(
                    angle: t * 4 + i,
                    child: Container(
                      width: 8,
                      height: 12,
                      color: const [
                        Color(0xFFE7B23C),
                        Color(0xFF6E9A78),
                        Color(0xFFE08A6D),
                        Color(0xFF8FB8D6),
                        Color(0xFFF4D6CF),
                      ][i % 5],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
