import 'package:material_ui/material_ui.dart';

import '../core/game.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';
import 'ad_banner.dart';
import 'map_page.dart';
import 'play_page.dart';
import 'room_art.dart';
import 'settings_page.dart';
import 'theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final s = S(state.languageCode);
        final colors = GameColors.of(context);
        final level = state.progress.unlocked;
        final room = roomForLevel(level);
        final today = DateTime.now();
        final done = state.progress.dailyDone(dailyKey(today));
        final preview = [for (final item in campaignLevel(level).items.take(16)) item.kind];
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                  child: Row(
                    children: [
                      Text('Tidyalo', style: Theme.of(context).textTheme.titleLarge),
                      const Spacer(),
                      IconButton(
                        key: const Key('open-settings'),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage())),
                        icon: const Icon(Icons.settings_rounded),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: 300, child: HomeHero(room: room, kinds: preview)),
                      const SizedBox(height: 22),
                      Text(s.t('tagline'), style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 6),
                      Text(s.roomName(room), style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colors.muted)),
                      const SizedBox(height: 18),
                      FilledButton(
                        key: const Key('continue-play'),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlayPage(levelId: level))),
                        child: Text('${s.t('play')}  ·  ${s.continueLevel(level)}'),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: SoftCard(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlayPage.daily())),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(done ? Icons.check_circle_rounded : Icons.calendar_today_rounded, color: colors.accent),
                                  const SizedBox(height: 10),
                                  Text(s.t('daily'), style: Theme.of(context).textTheme.titleMedium),
                                  const SizedBox(height: 4),
                                  Text(
                                    done ? s.t('dailyDone') : s.t('dailyBlurb'),
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.muted),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SoftCard(
                              tapKey: const Key('open-map'),
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MapPage())),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.grid_view_rounded, color: colors.accent),
                                  const SizedBox(height: 10),
                                  Text(s.t('rooms'), style: Theme.of(context).textTheme.titleMedium),
                                  const SizedBox(height: 4),
                                  Text(s.starsCount(state.progress.totalStars), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.muted)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    ),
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
