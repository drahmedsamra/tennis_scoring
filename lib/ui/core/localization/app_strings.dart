import '../../../domain/models/match_config.dart';
import '../../../domain/models/tennis_models.dart';

class AppStrings {
  const AppStrings(this.isArabic);

  final bool isArabic;

  String get appTitle => 'Tennis Scoring';
  String get subtitle =>
      isArabic ? 'مسجل نقاط التنس الاحترافي' : 'Pro On-Court Match Scorer';

  // Navigation
  String get navNewMatch => isArabic ? 'مباراة جديدة' : 'New Match';
  String get navLive => isArabic ? 'المباراة الحالية' : 'Live Match';
  String get navHistory => isArabic ? 'السجل' : 'History';

  // Resume banner
  String get resumeMatch => isArabic ? 'استكمال المباراة الجارية' : 'Resume Live Match';
  String get resumeBtn => isArabic ? 'استكمال' : 'Resume';
  String get discardBtn => isArabic ? 'إلغاء' : 'Discard';

  // Setup sections
  String get quickPresets => isArabic ? 'أنظمة جاهزة سريعة' : 'Quick Match Formats';
  String get playersSection => isArabic ? 'اللاعبون والإرسال' : 'Players & First Server';
  String get rulesSection => isArabic ? 'تخصيص قوانين المباراة' : 'Customize Rules';
  String get currentFormatLabel => isArabic ? 'نظام المباراة الحالي' : 'Match Format';
  String get customizeFormatBtn =>
      isArabic ? 'تخصيص النظام والقوانين' : 'Customize Format & Rules';
  String get hideCustomizeBtn =>
      isArabic ? 'إخفاء الإعدادات المتقدمة' : 'Hide Advanced Rules';
  String get tapStartHint => isArabic
      ? 'أدخل أسماء اللاعبين واضغط ابدأ مباشرة بالإعدادات الافتراضية'
      : 'Enter player names and start right away with default rules';
  String get startMatch => isArabic ? 'ابدأ المباراة' : 'START MATCH';
  String get player1Hint => isArabic ? 'اللاعب 1' : 'Player 1';
  String get player2Hint => isArabic ? 'اللاعب 2' : 'Player 2';
  String get team1Hint => isArabic ? 'الفريق 1' : 'Team 1';
  String get team2Hint => isArabic ? 'الفريق 2' : 'Team 2';
  String get servesFirst => isArabic ? 'يبدأ الإرسال' : 'Serves 1st';
  String get singles => isArabic ? 'فردي' : 'Singles';
  String get doubles => isArabic ? 'زوجي' : 'Doubles';
  String get matchModeLabel => isArabic ? 'نوع اللعب' : 'Match Type';

  // Rule labels
  String get setsFormatLabel => isArabic ? 'عدد المجموعات (Sets)' : 'Sets';
  String get oneSet => isArabic ? '\u200E1 Set' : '1 Set';
  String get bestOf3 => isArabic ? '\u200EBest of 3' : 'Best of 3';
  String get bestOf5 => isArabic ? '\u200EBest of 5' : 'Best of 5';
  String get superTbOnlyLabel => isArabic ? 'سوبر تاي بريك' : 'Super Tie-break';

  String get gamesPerSetLabel => isArabic ? 'الأشواط في الـ Set' : 'Games per Set';
  String get fast4Games => isArabic ? '4 أشواط' : '4 Games';
  String get standard6Games => isArabic ? '6 أشواط' : '6 Games';
  String get proSet9Games => isArabic ? '9 أشواط' : '9 Games';

  String get deuceRuleLabel => isArabic ? 'نظام التعادل (40-40)' : 'Deuce / Deciding';
  String get deuceShort => isArabic ? 'Deuce (Ad)' : 'Deuce (Ad)';
  String get decidingShort => isArabic ? 'Deciding Point' : 'Deciding Point';
  String get decidingPointTitle =>
      isArabic ? 'Deciding Point (نقطة فاصلة)' : 'Deciding Point (No-Ad)';
  String get decidingPointSub => isArabic
      ? 'عند 40-40 النقطة التالية تحسم الشوط فوراً'
      : 'Sudden-death point at 40-40';
  String get advantageTitle => isArabic ? 'Deuce (Advantage)' : 'Deuce (Advantage)';
  String get advantageSub => isArabic
      ? 'النظام التقليدي — فارق نقطتين بعد 40-40'
      : 'Classic — win by 2 points after 40-40';

  String get tiebreakRuleLabel => isArabic ? 'التاي بريك' : 'Tie-break';
  String get tiebreakStartsAtLabel =>
      isArabic ? 'يبدأ التاي بريك عند' : 'Tie-break starts at';
  String get tiebreakPointsLabel =>
      isArabic ? 'نقاط التاي بريك' : 'Tie-break points';
  String get superTbTargetLabel =>
      isArabic ? 'نقاط السوبر تاي بريك' : 'Super Tie-break Points';
  String get tb7Pts => isArabic ? '7 نقاط' : '7 pts';
  String get tb10Pts => isArabic ? '10 نقاط' : '10 pts';
  String get noTiebreak => isArabic ? 'بدون (فارق 2)' : 'Win by 2';

  String tiebreakSummaryValue(MatchConfig config) {
    if (config.superTiebreakOnly) {
      return config.superTiebreakTarget == 10 ? tb10Pts : tb7Pts;
    }
    if (!config.hasTiebreak) return noTiebreak;
    final pts = config.tiebreakTarget == 10 ? tb10Pts : tb7Pts;
    final at = '${config.tiebreakAt}-${config.tiebreakAt}';
    return isArabic ? '$pts ($at)' : '$pts @ $at';
  }

  String get finalSetRuleLabel =>
      isArabic ? 'المجموعة الفاصلة' : 'Final Set';
  String get superTiebreak10 =>
      isArabic ? 'سوبر تاي بريك (10)' : 'Super Tie-break (10)';
  String get tiebreak7Final => isArabic ? 'تاي بريك (7)' : 'Tie-break (7)';
  String get fullSet => isArabic ? 'مجموعة كاملة' : 'Full Set';

  String get matchOptionsTitle => isArabic ? 'إعدادات المباراة' : 'Match Settings';
  String get quickStatsShort =>
      isArabic ? 'إحصائيات متقدمة (اختياري)' : 'Pro Point Stats (Optional)';
  String get quickStatsSimpleSub => isArabic
      ? 'Ace / Double Fault / Winner — اتركه مغلقاً للتسجيل البسيط'
      : 'Ace / Double Fault / Winner — leave off for simple scoring';
  String get tapWinnerHint => isArabic
      ? 'اضغط الآن على اللاعب الذي كسب النقطة ↓'
      : 'Now tap the player who won the point ↓';
  String get doubleFaultShort => isArabic ? 'مزدوج (DF)' : 'D. Fault';
  String get errorShort => isArabic ? 'خطأ' : 'Error';
  String get faultShort => isArabic ? 'Fault' : 'Fault';
  String get secondServeBadge => isArabic ? 'إرسال ثانٍ' : '2ND SERVE';
  String get firstServePctLabel =>
      isArabic ? 'نسبة الإرسال الأول (1st Serve)' : '1st Serve %';
  String get voiceUmpireLabel =>
      isArabic ? 'الحكم الصوتي (Voice Score)' : 'Voice Umpire';
  String get voiceUmpireSub => isArabic
      ? 'نطق النتيجة بالإنجليزي بصوت الحكم (Thirty-Fifteen, Deuce)'
      : 'Speak scores aloud like a chair umpire';
  String get toggleProStatsMenu =>
      isArabic ? 'إظهار/إخفاء أزرار الإحصائيات' : 'Show/Hide Pro Stats Bar';

  String formatLastActionBanner(MatchSnapshot snapshot, MatchConfig config) {
    String nameOf(PlayerSide side) =>
        side == PlayerSide.player1 ? config.player1Name : config.player2Name;

    if (snapshot.lastPointTag == PointTag.fault && snapshot.isSecondServe) {
      final srv = nameOf(snapshot.currentServer);
      return isArabic
          ? 'خطأ إرسال أول ($srv) • إرسال ثانٍ'
          : 'Fault ($srv) • 2nd Serve';
    }

    final winnerSide = snapshot.lastPointWinner;
    if (winnerSide == null) return '';
    final winner = nameOf(winnerSide);
    final loser = nameOf(winnerSide.other);

    return switch (snapshot.lastPointTag) {
      PointTag.ace => isArabic ? '⚡ Ace • $winner' : '⚡ Ace • $winner',
      PointTag.doubleFault => isArabic
          ? '✕ خطأ مزدوج من $loser ← نقطة لـ $winner'
          : '✕ Double Fault ($loser) → Point $winner',
      PointTag.winner => isArabic ? '★ Winner • $winner' : '★ Winner • $winner',
      PointTag.unforcedError => isArabic
          ? '! خطأ من $loser ← نقطة لـ $winner'
          : '! Unforced Error ($loser) → Point $winner',
      PointTag.fault => '',
      PointTag.none => isArabic ? '+ نقطة لـ $winner' : '+ Point • $winner',
    };
  }

  String get quickStatsBarLabel =>
      isArabic ? 'شريط الإحصائيات السريعة (Ace / DF / Winner)' : 'Quick Stats Bar (Ace / DF / Winner)';
  String get quickStatsBarSub => isArabic
      ? 'تسجيل الإرسال الساحق والأخطاء بضغطة واحدة أثناء اللعب'
      : 'One-tap Ace, Double Fault & Winner logging on court';

  // Presets
  String presetTitle(MatchPreset preset) {
    return switch (preset) {
      MatchPreset.clubSuperTiebreak =>
        isArabic ? 'ماتش + سوبر تاي بريك' : 'Sets + Super Tie-break',
      MatchPreset.superTiebreakOnly =>
        isArabic ? 'سوبر تاي بريك فقط' : 'Super Tie-break Duel',
      MatchPreset.quickOneSet =>
        isArabic ? 'مجموعة واحدة سريعة' : 'Quick 1 Set (No-Ad)',
      MatchPreset.fast4 => isArabic ? 'Fast4 (4 جيمز)' : 'Fast4 Match',
      MatchPreset.classicBestOf3 =>
        isArabic ? 'كلاسيكي (Best of 3)' : 'Classic Best of 3',
      MatchPreset.proSet9 => isArabic ? 'Pro Set (9 أشواط)' : '9-Game Pro Set',
      MatchPreset.custom => isArabic ? 'مخصص' : 'Custom',
    };
  }

  String presetSubtitle(MatchPreset preset) {
    return switch (preset) {
      MatchPreset.clubSuperTiebreak => isArabic
          ? 'Bo3 • Deciding Point • فاصلة 10 نقاط'
          : 'Bo3 • Deciding Point • 10-pt 3rd Set',
      MatchPreset.superTiebreakOnly => isArabic
          ? 'مباشرة لأول 10 نقاط (بفارق نقطتين)'
          : 'Straight to 10 pts (win by 2)',
      MatchPreset.quickOneSet => isArabic
          ? '6 جيمز • Deciding Point • تاي بريك 7'
          : '6 Games • Deciding Point • 7-pt TB',
      MatchPreset.fast4 => isArabic
          ? '4 جيمز • TB عند 3-3 • Deciding Point'
          : '4 Games • TB at 3-3 • Deciding Point',
      MatchPreset.classicBestOf3 => isArabic
          ? 'Bo3 • Advantage • 3 مجموعات كاملة'
          : 'Bo3 • Advantage • Full 3rd Set',
      MatchPreset.proSet9 => isArabic
          ? 'مجموعة لـ 9 أشواط • TB عند 8-8'
          : '1 Set to 9 • TB at 8-8',
      MatchPreset.custom =>
        isArabic ? 'قوانين مخصصة بالكامل' : 'Fully custom match rules',
    };
  }

  // Scoreboard
  String get serving => isArabic ? 'الإرسال' : 'SERVING';
  String get pointBtn => isArabic ? '+ نقطة' : '+ POINT';
  String get undo => isArabic ? 'تراجع' : 'Undo';
  String get redo => isArabic ? 'إعادة' : 'Redo';
  String get stats => isArabic ? 'إحصائيات' : 'Stats';
  String get changeEnds =>
      isArabic ? 'بدّل الملاعب (Change Ends)' : 'CHANGE ENDS';
  String get swapServer => isArabic ? 'تبديل صاحب الإرسال' : 'Switch Server';
  String get editPlayerNames =>
      isArabic ? 'تعديل أسماء اللاعبين' : 'Edit Player Names';
  String get saveBtn => isArabic ? 'حفظ' : 'Save';
  String get resetMatch => isArabic ? 'إعادة المباراة من الصفر' : 'Reset Match';
  String get endMatchEarly => isArabic ? 'إنهاء وحفظ النتيجة' : 'Finish & Save Match';
  String get discardMatch => isArabic ? 'إلغاء المباراة' : 'Discard Match';
  String get confirm => isArabic ? 'تأكيد' : 'Confirm';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get resetConfirmBody => isArabic
      ? 'سيتم مسح النقاط الحالية والبدء من 0-0 بنفس الإعدادات.'
      : 'Reset all points and games to 0-0 with the same match rules?';
  String get discardConfirmBody => isArabic
      ? 'سيتم حذف المباراة الجارية بدون حفظها في السجل.'
      : 'Discard this in-progress match without saving to history?';

  // Quick point tags
  String get ace => 'Ace';
  String get doubleFault => isArabic ? 'خطأ مزدوج (DF)' : 'Double Fault';
  String get winner => 'Winner';
  String get unforcedError => isArabic ? 'خطأ (UE)' : 'Error (UE)';
  String get serverQuickActions =>
      isArabic ? 'تسجيل سريع للإرسال' : 'Quick Serve Tag';
  String get pointTagHint =>
      isArabic ? 'أو سجّل نقطة مع تصنيف:' : 'Optional point tag:';

  // Callouts
  String calloutLabel(MatchCallout callout, MatchConfig config) {
    final name = callout.side == null
        ? ''
        : (callout.side == PlayerSide.player1
            ? config.player1Name
            : config.player2Name);
    return switch (callout.type) {
      CalloutType.matchPoint =>
        isArabic ? 'نقطة المباراة • $name' : 'MATCH POINT • $name',
      CalloutType.setPoint =>
        isArabic ? 'نقطة المجموعة • $name' : 'SET POINT • $name',
      CalloutType.decidingPoint =>
        isArabic ? 'نقطة فاصلة • DECIDING POINT' : 'DECIDING POINT • NO-AD',
      CalloutType.breakPoint =>
        isArabic ? 'كسر إرسال • $name' : 'BREAK POINT • $name',
      CalloutType.superTiebreak =>
        isArabic ? 'سوبر تاي بريك (إلى 10)' : 'SUPER TIE-BREAK (TO 10)',
      CalloutType.tiebreak => isArabic ? 'تاي بريك' : 'TIE-BREAK',
      CalloutType.deuce => isArabic ? 'تعادل • DEUCE' : 'DEUCE',
    };
  }

  String compactFormatSummary(MatchConfig config) {
    if (config.superTiebreakOnly) {
      return 'SUPER TB (${config.superTiebreakTarget})';
    }
    final setsPart = config.bestOfSets == 1
        ? (config.gamesPerSet == 9 ? 'PRO SET (9)' : '1 SET')
        : 'BO${config.bestOfSets}';
    final gamesPart = '${config.gamesPerSet}G';
    final tbPart = config.hasTiebreak
        ? ' • TB@${config.tiebreakAt}-${config.tiebreakAt}'
        : ' • NO TB';
    final deucePart =
        config.deuceRule == DeuceRule.decidingPoint ? 'NO-AD' : 'DEUCE';
    final finalPart = config.bestOfSets > 1 &&
            config.finalSetFormat == FinalSetFormat.superTiebreak
        ? ' • SUPER TB'
        : '';
    final summary = '$setsPart • $gamesPart$tbPart • $deucePart$finalPart';
    return isArabic ? '\u200E$summary' : summary;
  }

  // Match Complete & Stats
  String get matchComplete => isArabic ? 'انتهت المباراة!' : 'MATCH COMPLETE';
  String get winnerLabel => isArabic ? 'الفائز' : 'WINNER';
  String get durationLabel => isArabic ? 'المدة' : 'Duration';
  String get shareResult => isArabic ? 'مشاركة النتيجة' : 'Share Score';
  String get rematch => isArabic ? 'إعادة مباراة' : 'Rematch';
  String get newMatchBtn => isArabic ? 'مباراة جديدة' : 'New Match';
  String get matchStatsTitle => isArabic ? 'إحصائيات المباراة' : 'Match Statistics';
  String get totalPoints => isArabic ? 'إجمالي النقاط' : 'Total Points Won';
  String get acesLabel => isArabic ? 'إرسالات ساحقة (Aces)' : 'Aces';
  String get doubleFaultsLabel => isArabic ? 'أخطاء مزدوجة (DF)' : 'Double Faults';
  String get winnersLabel => isArabic ? 'كرات حاسمة (Winners)' : 'Winners';
  String get unforcedErrorsLabel =>
      isArabic ? 'أخطاء مباشرة (UE)' : 'Unforced Errors';
  String get breakPointsLabel =>
      isArabic ? 'نقاط كسر الإرسال (BP)' : 'Break Points Won';
  String get serviceGamesLabel =>
      isArabic ? 'أشواط الإرسال المحفوظة' : 'Service Games Held';

  // History
  String get historyTitle => isArabic ? 'سجل المباريات' : 'Match History';
  String get noHistoryTitle =>
      isArabic ? 'لا توجد مباريات محفوظة بعد' : 'No Matches Recorded Yet';
  String get noHistorySub => isArabic
      ? 'ابدأ أول مباراة وستُحفظ نتائجها وإحصائياتها هنا تلقائياً.'
      : 'Start a match and completed scores & stats will be saved here automatically.';
  String get deleteMatch => isArabic ? 'حذف' : 'Delete';
  String get clearAllHistory => isArabic ? 'مسح السجل بالكامل' : 'Clear All History';
  String get clearHistoryConfirm => isArabic
      ? 'هل تريد حذف جميع المباريات المحفوظة نهائياً؟'
      : 'Permanently delete all saved matches from history?';

  // Settings
  String get settingsTitle => isArabic ? 'الإعدادات' : 'Settings';
  String get languageLabel => isArabic ? 'لغة التطبيق' : 'App Language';
  String get hapticsLabel => isArabic ? 'الاهتزاز عند تسجيل النقاط' : 'Haptic Feedback';
  String get hapticsSub => isArabic
      ? 'اهتزاز خفيف لتأكيد الضغط داخل الملعب'
      : 'Subtle vibration when tapping points on court';
  String get offlinePrivacyTitle =>
      isArabic ? 'خصوصية كاملة • يعمل بدون إنترنت' : '100% Offline & Private';
  String get offlinePrivacySub => isArabic
      ? 'جميع المباريات محفوظة محلياً على جهازك فقط بدون أي تتبع أو إعلانات.'
      : 'All matches and stats stay on your device. No account, no ads, no tracking.';
}
