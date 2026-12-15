import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';
import 'theme.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S(AppScope.of(context).languageCode);
    final colors = GameColors.of(context);
    final body = Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Align(alignment: AlignmentDirectional.centerStart, child: BackButton(onPressed: () => Navigator.pop(context))),
            Text(s.t('privacyTitle'), style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            Text(s.t('privacyP1'), style: body),
            const SizedBox(height: 12),
            Text(s.t('privacyP2'), style: body),
            const SizedBox(height: 12),
            Text(s.t('privacyP3'), style: body),
            const SizedBox(height: 12),
            Text(s.t('privacyP4'), style: body),
            const SizedBox(height: 12),
            Text(s.t('privacyP5'), style: body?.copyWith(color: colors.muted)),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () async {
                final uri = Uri.parse(AppConfig.privacyPolicyUrl);
                final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
                if (!opened && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('privacy'))));
                }
              },
              child: Text(s.t('openPolicy')),
            ),
          ],
        ),
      ),
    );
  }
}
