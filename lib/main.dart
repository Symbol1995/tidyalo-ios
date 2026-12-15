import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'config/ads_config.dart';
import 'l10n/strings.dart';
import 'services/ads_service.dart';
import 'services/purchase_service.dart';
import 'state/app_state.dart';
import 'state/progress.dart';
import 'ui/home_page.dart';
import 'ui/language_page.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kReleaseMode && AdsConfig.iosReleaseUsesTestIds) {
    debugPrint('WARNING: Tidyalo release build uses AdMob TEST ids (see lib/config/ads_config.dart)');
  }
  final ads = AdsService.instance;
  await ads.attach();
  final state = AppState(store: PrefsProgressStore());
  await state.load();
  unawaited(PurchaseService.instance.start());
  runApp(TidyaloApp(state: state));
}

class TidyaloApp extends StatefulWidget {
  const TidyaloApp({super.key, required this.state});

  final AppState state;

  @override
  State<TidyaloApp> createState() => _TidyaloAppState();
}

class _TidyaloAppState extends State<TidyaloApp> {
  @override
  void initState() {
    super.initState();
    widget.state.addListener(_onState);
    if (widget.state.progress.languageChosen) AdsService.instance.gatherConsent();
  }

  @override
  void dispose() {
    widget.state.removeListener(_onState);
    super.dispose();
  }

  void _onState() {
    if (widget.state.progress.languageChosen) AdsService.instance.gatherConsent();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.state.languageCode;
    return AppScope(
      state: widget.state,
      child: MaterialApp(
        title: 'Tidyalo',
        debugShowCheckedModeBanner: false,
        locale: Locale(lang),
        supportedLocales: S.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        theme: TidyTheme.light(lang),
        darkTheme: TidyTheme.dark(lang),
        themeMode: switch (widget.state.progress.theme) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        },
        builder: (context, child) {
          final dark = Theme.of(context).brightness == Brightness.dark;
          return GameBackdrop(
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
              child: child ?? const SizedBox.shrink(),
            ),
          );
        },
        home: const RootPage(),
      ),
    );
  }
}

class RootPage extends StatelessWidget {
  const RootPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => state.progress.languageChosen ? const HomePage() : const LanguagePage(firstLaunch: true),
    );
  }
}
