import 'package:material_ui/material_ui.dart';

import '../core/game.dart';
import '../l10n/strings.dart';
import '../services/ads_service.dart';
import '../services/feedback.dart';
import '../state/app_state.dart';
import 'glyphs.dart';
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

class _PlayPageState extends State<PlayPage> {
  Session? _session;
  LevelDef? _level;
  bool _recorded = false;
  bool _howTo = false;
  bool _fail = false;
  bool _pause = false;
  bool _hintOffer = false;
  bool _ready = false;

  Session get session => _session!;
  LevelDef get level => _level!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final app = AppScope.of(context);
    _level = widget.daily ? dailyLevel(DateTime.now()) : campaignLevel(widget.levelId);
    _session = Session(_level!);
    _howTo = !widget.daily && widget.levelId == 1 && !app.progress.howToSeen;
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
    final result = session.tap(id);
    if (result is TapBlocked) {
      Haptics.deny();
      AudioService.instance.deny();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('blocked'))));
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
      }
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('noHint'))));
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
      Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => PlayPage(levelId: widget.levelId + 1)));
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.shrink();
    final app = AppScope.of(context);
    final s = S(app.languageCode);
    final colors = GameColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tidy = level.items.isEmpty ? 1.0 : 1 - session.state.remaining.length / level.items.length;
    final won = session.state.isClear;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      BackButton(onPressed: () => Navigator.pop(context)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.roomName(level.room), style: Theme.of(context).textTheme.titleMedium),
                            Text(widget.daily ? s.t('dailyTitle') : s.levelTitle(level.id), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.muted)),
                          ],
                        ),
                      ),
                      IconButton(onPressed: () => setState(() => _pause = true), icon: const Icon(Icons.pause_rounded)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _Baskets(level: level, state: session.state, labelFor: s.kindName),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(color: colors.cardEdge),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final items = [...session.layout]..sort((a, b) => a.layer.compareTo(b.layer));
                            final free = Engine.freeIds(session.layout, session.state.remaining).toSet();
                            return Stack(
                              children: [
                                Positioned.fill(child: RoomView(room: level.room, tidy: tidy, dark: dark)),
                                for (final item in items)
                                  if (session.state.remaining.contains(item.id))
                                    Positioned(
                                      left: (item.x - item.w / 2) * constraints.maxWidth,
                                      top: (item.y - item.h / 2) * constraints.maxHeight,
                                      width: item.w * constraints.maxWidth,
                                      height: item.h * constraints.maxHeight,
                                      child: GestureDetector(
                                        key: Key('item-${item.id}'),
                                        onTap: () => _tap(item.id),
                                        child: Transform.rotate(
                                          angle: item.rot,
                                          child: GlyphView(item.kind, highlighted: session.hintId == item.id && free.contains(item.id)),
                                        ),
                                      ),
                                    ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _Tray(slots: session.traySlots, kinds: session.state.tray),
                  const SizedBox(height: 8),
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
                          session.shuffle(Rng(DateTime.now().microsecondsSinceEpoch));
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
            if (_howTo) _Sheet(child: _HowTo(s: s, onDone: () {
              app.markHowTo();
              setState(() => _howTo = false);
            })),
            if (won) _Sheet(child: _Win(s: s, stars: session.stars, last: widget.daily || level.id >= levelCount, onNext: _leaveAfterWin)),
            if (_fail) _Sheet(child: _Fail(s: s, onUndo: session.canUndo ? () {
              session.undo();
              setState(() => _fail = false);
            } : null, onRetry: () => setState(() {
              _session = Session(level);
              _fail = false;
              _recorded = false;
            }), onSlots: () {
              AdsService.instance.showRewarded(
                onReward: () => setState(() {
                  session.addSlots(2);
                  _fail = false;
                }),
                onUnavailable: () {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('videoUnavailable'))));
                },
              );
            })),
            if (_pause) _Sheet(child: _Pause(s: s, onResume: () => setState(() => _pause = false), onRestart: () => setState(() {
              _session = Session(level);
              _pause = false;
              _recorded = false;
            }), onMap: () => Navigator.pop(context))),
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
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('videoUnavailable'))));
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Baskets extends StatelessWidget {
  const _Baskets({required this.level, required this.state, required this.labelFor});

  final LevelDef level;
  final EngineState state;
  final String Function(String kind) labelFor;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    final slots = state.slots;
    if (slots.isEmpty) {
      return SizedBox(height: 74, child: Center(child: Text('✓', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: colors.accent))));
    }
    return SizedBox(
      height: 78,
      child: Row(
        children: [
          for (var i = 0; i < slots.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.cardEdge),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    children: [
                      SizedBox(width: 36, height: 36, child: GlyphView(slots[i].kind)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(labelFor(slots[i].kind), maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelLarge),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                for (var p = 0; p < LevelDef.boxSize; p++)
                                  Container(
                                    width: 10,
                                    height: 10,
                                    margin: const EdgeInsetsDirectional.only(end: 4),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: p < slots[i].filled ? colors.accent : colors.cardEdge,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Tray extends StatelessWidget {
  const _Tray({required this.slots, required this.kinds});

  final int slots;
  final List<String> kinds;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.wood.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.cardEdge),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gap = 6.0;
            final width = ((constraints.maxWidth - gap * (slots - 1)) / slots).clamp(28.0, 48.0);
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < slots; i++) ...[
                  if (i > 0) SizedBox(width: gap),
                  Container(
                    key: Key('tray-slot-$i'),
                    width: width,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.cardEdge),
                    ),
                    child: i < kinds.length ? Padding(padding: const EdgeInsets.all(4), child: GlyphView(kinds[i])) : null,
                  ),
                ],
              ],
            );
          },
        ),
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
        child: Center(child: Padding(padding: const EdgeInsets.all(24), child: child)),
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
          Text(s.t('howToTitle'), style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Text(s.t('howTo1'), style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          Text(s.t('howTo2'), style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          Text(s.t('howTo3'), style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colors.muted)),
          const SizedBox(height: 18),
          FilledButton(key: const Key('howto-got-it'), onPressed: onDone, child: Text(s.t('gotIt'))),
        ],
      ),
    );
  }
}

class _Win extends StatelessWidget {
  const _Win({required this.s, required this.stars, required this.last, required this.onNext});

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
          Text(s.t('winTitle'), style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          StarRow(count: stars, size: 32),
          const SizedBox(height: 8),
          Text(line, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(key: const Key('win-next'), onPressed: onNext, child: Text(last ? s.t('backToRooms') : s.t('next'))),
        ],
      ),
    );
  }
}

class _Fail extends StatelessWidget {
  const _Fail({required this.s, required this.onUndo, required this.onRetry, required this.onSlots});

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
          Text(s.t('trayFullTitle'), style: Theme.of(context).textTheme.headlineSmall),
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
  const _Pause({required this.s, required this.onResume, required this.onRestart, required this.onMap});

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
          Text(s.t('pauseTitle'), style: Theme.of(context).textTheme.headlineSmall),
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
  const _HintOffer({required this.s, required this.onWatch, required this.onClose});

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
          Text(s.t('hintOfferTitle'), style: Theme.of(context).textTheme.headlineSmall),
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
