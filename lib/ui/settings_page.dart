import 'package:material_ui/material_ui.dart';

import '../config/ads_config.dart';
import '../config/app_config.dart';
import '../l10n/strings.dart';
import '../services/ads_service.dart';
import '../services/purchase_service.dart';
import '../state/app_state.dart';
import 'ad_banner.dart';
import 'language_page.dart';
import 'privacy_page.dart';
import 'theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([state, AdsService.instance, PurchaseService.instance]),
      builder: (context, _) {
        final s = S(state.languageCode);
        final colors = GameColors.of(context);
        final pro = AdsService.instance.isPro;
        final price = PurchaseService.instance.price;
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 12, 0),
                  child: Row(
                    children: [
                      BackButton(key: const Key('settings-back'), onPressed: () => Navigator.pop(context)),
                      Text(s.t('settings'), style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    children: [
                      SoftCard(
                        child: Column(
                          children: [
                            _SwitchRow(
                              label: s.t('sound'),
                              value: state.progress.sound,
                              onChanged: state.setSound,
                              switchKey: const Key('toggle-sound'),
                            ),
                            Divider(height: 1, color: colors.cardEdge),
                            _SwitchRow(
                              label: s.t('haptics'),
                              value: state.progress.haptics,
                              onChanged: state.setHaptics,
                              switchKey: const Key('toggle-haptics'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.t('appearance'), style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 10),
                            SegmentedButton<String>(
                              segments: [
                                ButtonSegment(value: 'system', label: Text(s.t('themeSystem'))),
                                ButtonSegment(value: 'light', label: Text(s.t('themeLight'))),
                                ButtonSegment(value: 'dark', label: Text(s.t('themeDark'))),
                              ],
                              selected: {state.progress.theme},
                              onSelectionChanged: (value) => state.setTheme(value.first),
                            ),
                            const SizedBox(height: 8),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(s.t('language')),
                              subtitle: Text(s.t(state.languageCode == 'de' ? 'german' : state.languageCode == 'ar' ? 'arabic' : 'english')),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguagePage())),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.t('proTitle'), style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 6),
                            Text(s.t('proBody'), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.muted)),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: pro
                                  ? null
                                  : () async {
                                      final ok = await PurchaseService.instance.buy();
                                      if (!ok && context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('proUnavailable'))));
                                      }
                                    },
                              child: Text(pro ? s.t('proOwned') : (price == null ? s.t('proBuy') : '${s.t('proBuy')} · $price')),
                            ),
                            TextButton(
                              onPressed: () async {
                                final result = await PurchaseService.instance.restore();
                                if (!context.mounted) return;
                                final message = switch (result) {
                                  RestoreResult.restored => s.t('restored'),
                                  RestoreResult.none => s.t('restoreNone'),
                                  RestoreResult.unavailable => s.t('restoreUnavailable'),
                                };
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
                              },
                              child: Text(s.t('restore')),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SoftCard(
                        child: Column(
                          children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(s.t('privacy')),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPage())),
                            ),
                            if (AdsService.instance.privacyOptionsRequired)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(s.t('consent')),
                                trailing: const Icon(Icons.chevron_right_rounded),
                                onTap: () => AdsService.instance.showPrivacyOptions(),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(s.versionLabel(AppConfig.versionName), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.muted)),
                      if (AdsConfig.usesTestIds)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(s.t('testAds'), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.muted)),
                        ),
                    ],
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

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.label, required this.value, required this.onChanged, required this.switchKey});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Key switchKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: Theme.of(context).textTheme.titleMedium)),
        Switch(key: switchKey, value: value, onChanged: onChanged),
      ],
    );
  }
}
