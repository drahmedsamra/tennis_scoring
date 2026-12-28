import '../../domain/models/tennis_models.dart';
import '../services/local_storage_service.dart';

class MatchRepository {
  MatchRepository({required LocalStorageService storage})
      : this._(storage);

  MatchRepository._(this._storage);

  final LocalStorageService _storage;

  Future<ActiveMatchSession?> loadActiveMatch() async {
    final json = await _storage.readActiveMatch();
    if (json == null) return null;
    try {
      return ActiveMatchSession.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveActiveMatch(ActiveMatchSession session) async {
    await _storage.writeActiveMatch(session.toJson());
  }

  Future<void> clearActiveMatch() async {
    await _storage.clearActiveMatch();
  }

  Future<List<CompletedMatch>> loadHistory() async {
    final rawList = await _storage.readHistory();
    final matches = <CompletedMatch>[];
    for (final raw in rawList) {
      try {
        matches.add(CompletedMatch.fromJson(raw));
      } catch (_) {
        // Ignore corrupted entries rather than failing history load.
      }
    }
    matches.sort((a, b) => b.finishedAt.compareTo(a.finishedAt));
    return matches;
  }

  Future<List<CompletedMatch>> saveCompletedMatch(CompletedMatch match) async {
    final existing = await loadHistory();
    final updated = [
      match,
      ...existing.where((m) => m.id != match.id),
    ];
    final capped = updated.length > 200 ? updated.sublist(0, 200) : updated;
    await _storage.writeHistory(capped.map((m) => m.toJson()).toList());
    return capped;
  }

  Future<List<CompletedMatch>> deleteCompletedMatch(String id) async {
    final existing = await loadHistory();
    final updated = existing.where((m) => m.id != id).toList();
    await _storage.writeHistory(updated.map((m) => m.toJson()).toList());
    return updated;
  }

  Future<void> clearHistory() async {
    await _storage.writeHistory(const []);
  }

  Future<AppSettings> loadSettings() async {
    final json = await _storage.readSettings();
    if (json == null) return const AppSettings();
    try {
      return AppSettings.fromJson(json);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _storage.writeSettings(settings.toJson());
  }
}
