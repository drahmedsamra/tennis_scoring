import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'data/repositories/match_repository.dart';
import 'data/services/local_storage_service.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/app/views/home_shell.dart';
import 'ui/features/match/view_models/match_view_model.dart';
import 'ui/features/setup/view_models/setup_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: CourtColors.surface,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final repository = MatchRepository(storage: LocalStorageService());
  final matchViewModel = MatchViewModel(repository: repository);
  final setupViewModel = SetupViewModel();
  await matchViewModel.initialize();

  runApp(
    TennisScoringApp(
      matchViewModel: matchViewModel,
      setupViewModel: setupViewModel,
    ),
  );
}

class TennisScoringApp extends StatelessWidget {
  const TennisScoringApp({
    super.key,
    required this.matchViewModel,
    required this.setupViewModel,
  });

  final MatchViewModel matchViewModel;
  final SetupViewModel setupViewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: matchViewModel,
      builder: (context, _) {
        final locale = Locale(matchViewModel.settings.languageCode);
        return MaterialApp(
          title: 'Tennis Scoring',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme(),
          locale: locale,
          supportedLocales: const [
            Locale('en'),
            Locale('ar'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: HomeShell(
            matchViewModel: matchViewModel,
            setupViewModel: setupViewModel,
          ),
        );
      },
    );
  }
}
