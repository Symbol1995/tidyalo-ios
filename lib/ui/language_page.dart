import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import 'theme.dart';

class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key, this.firstLaunch = false});

  final bool firstLaunch;

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  String? _picked;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _picked ??= AppScope.of(context).languageCode;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = S(_picked ?? state.languageCode);
    final colors = GameColors.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!widget.firstLaunch) Align(alignment: AlignmentDirectional.centerStart, child: BackButton(onPressed: () => Navigator.pop(context))),
              const Spacer(),
              Text(s.t('selectLanguage'), style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(s.t('languageBlurb'), style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colors.muted)),
              const SizedBox(height: 28),
              _LangTile(id: 'en', label: 'English', selected: _picked == 'en', onTap: () => setState(() => _picked = 'en')),
              const SizedBox(height: 12),
              _LangTile(id: 'de', label: 'Deutsch', selected: _picked == 'de', onTap: () => setState(() => _picked = 'de')),
              const SizedBox(height: 12),
              _LangTile(id: 'ar', label: 'العربية', selected: _picked == 'ar', onTap: () => setState(() => _picked = 'ar')),
              const Spacer(),
              FilledButton(
                key: const Key('lang-continue'),
                onPressed: _picked == null
                    ? null
                    : () {
                        state.chooseLanguage(_picked!);
                        if (!widget.firstLaunch && Navigator.canPop(context)) Navigator.pop(context);
                      },
                child: Text(s.t('continueLabel')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LangTile extends StatelessWidget {
  const _LangTile({required this.id, required this.label, required this.selected, required this.onTap});

  final String id;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    return Material(
      color: selected ? colors.accent : colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: selected ? colors.accent : colors.cardEdge),
      ),
      child: InkWell(
        key: Key('lang-$id'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: selected ? colors.onAccent : colors.ink),
                ),
              ),
              Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined, color: selected ? colors.onAccent : colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
