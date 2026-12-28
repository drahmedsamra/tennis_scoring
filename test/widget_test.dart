import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tennis_scoring/data/repositories/match_repository.dart';
import 'package:tennis_scoring/data/services/local_storage_service.dart';
import 'package:tennis_scoring/data/services/voice_umpire_service.dart';
import 'package:tennis_scoring/main.dart';
import 'package:tennis_scoring/ui/features/match/view_models/match_view_model.dart';
import 'package:tennis_scoring/ui/features/setup/view_models/setup_view_model.dart';

void main() {
  testWidgets('Start match, score points, undo, and switch language', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final repository = MatchRepository(storage: LocalStorageService());
    final matchViewModel = MatchViewModel(
      repository: repository,
      voiceUmpire: VoiceUmpireService(enabled: false),
    );
    final setupViewModel = SetupViewModel();
    addTearDown(() {
      matchViewModel.dispose();
      setupViewModel.dispose();
    });
    await matchViewModel.initialize();

    await tester.pumpWidget(
      TennisScoringApp(
        matchViewModel: matchViewModel,
        setupViewModel: setupViewModel,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tennis Scoring'), findsOneWidget);
    expect(find.text('START MATCH'), findsOneWidget);
    // Defaults: 1 Set, Deuce (Ad), 6 Games — each row opens individually.
    expect(setupViewModel.config.bestOfSets, 1);
    expect(setupViewModel.config.deuceRule.name, 'advantage');
    expect(setupViewModel.config.gamesPerSet, 6);
    expect(find.text('1 Set'), findsOneWidget);
    expect(find.text('Deuce (Ad)'), findsOneWidget);
    expect(find.text('6 Games'), findsOneWidget);

    // Tap ONLY the Deuce/Deciding row to switch to Deciding Point
    await tester.ensureVisible(find.text('Deuce (Ad)'));
    await tester.tap(find.text('Deuce (Ad)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Deciding Point (No-Ad)'));
    await tester.tap(find.text('Deciding Point (No-Ad)'));
    await tester.pumpAndSettle();
    expect(setupViewModel.config.deuceRule.name, 'decidingPoint');

    // Start the match
    await tester.tap(find.text('START MATCH'));
    await tester.pumpAndSettle();

    // Score a point for Player 1 via the tap button
    final pointButtons = find.text('+ POINT');
    expect(pointButtons, findsNWidgets(2));
    await tester.tap(pointButtons.first);
    await tester.pumpAndSettle();

    expect(matchViewModel.activeSession?.current.currentP1Points, 1);
    expect(find.text('15'), findsWidgets);

    // Undo restores 0-0
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(matchViewModel.activeSession?.current.currentP1Points, 0);

    // Edit player names live mid-match
    await matchViewModel.updatePlayerNames(
      player1Name: 'Ahmed',
      player2Name: 'Karim',
    );
    await tester.pumpAndSettle();
    expect(find.text('Ahmed'), findsWidgets);
    expect(find.text('Karim'), findsWidgets);

    // Toggle to Arabic UI
    await tester.tap(find.text('عربي'));
    await tester.pumpAndSettle();
    expect(matchViewModel.settings.isArabic, isTrue);
    expect(find.text('تراجع'), findsOneWidget);
  });
}
