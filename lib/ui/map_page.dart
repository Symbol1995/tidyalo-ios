import 'package:material_ui/material_ui.dart';

import '../core/game.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';
import 'ad_banner.dart';
import 'play_page.dart';
import 'theme.dart';

class MapPage extends StatelessWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final s = S(state.languageCode);
        final colors = GameColors.of(context);
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 20, 0),
                  child: Row(
                    children: [
                      const BackButton(),
                      Expanded(child: Text(s.t('mapTitle'), style: Theme.of(context).textTheme.titleLarge)),
                      StarRow(count: state.progress.totalStars > 0 ? 3 : 0, size: 18),
                      const SizedBox(width: 6),
                      Text('${state.progress.totalStars}', style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: chapterCount,
                    itemBuilder: (context, chapter) {
                      final bounds = chapterBounds(chapter);
                      final room = roomForLevel(bounds.$1);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: SoftCard(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.roomName(room), style: Theme.of(context).textTheme.titleMedium),
                              Text(
                                '${bounds.$1}–${bounds.$2}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.muted),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  for (var id = bounds.$1; id <= bounds.$2; id++)
                                    _Node(
                                      id: id,
                                      stars: state.progress.starsFor(id),
                                      locked: id > state.progress.unlocked,
                                      current: id == state.progress.unlocked,
                                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlayPage(levelId: id))),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const MenuBanner(),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.id, required this.stars, required this.locked, required this.current, required this.onTap});

  final int id;
  final int stars;
  final bool locked;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    final bg = locked ? colors.cardEdge.withValues(alpha: 0.45) : (current ? colors.accent : colors.card);
    final fg = current && !locked ? colors.onAccent : colors.ink;
    return GestureDetector(
      key: Key('level-node-$id'),
      onTap: locked ? null : onTap,
      child: Container(
        width: 64,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: current ? colors.accent : colors.cardEdge, width: current ? 2 : 1),
        ),
        child: Column(
          children: [
            Text('$id', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: locked ? colors.muted : fg)),
            const SizedBox(height: 2),
            if (locked)
              Icon(Icons.lock_rounded, size: 14, color: colors.muted)
            else
              StarRow(count: stars, size: 12),
          ],
        ),
      ),
    );
  }
}
