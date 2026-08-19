import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tape_model.dart';
import '../services/preference_service.dart';
import 'service_providers.dart';

class RecentTapesNotifier extends StateNotifier<List<TapeModel>> {
  final PreferenceService _preferenceService;

  RecentTapesNotifier(this._preferenceService)
      : super(_preferenceService.getRecentTapes());

  Future<void> addTape(TapeModel tape) async {
    await _preferenceService.addOrUpdateRecentTape(tape);
    state = _preferenceService.getRecentTapes();
  }

  Future<void> updateTapePosition(String id, Duration position, Duration duration) async {
    final list = [...state];
    final idx = list.indexWhere((t) => t.id == id);
    if (idx >= 0) {
      list[idx] = list[idx].copyWith(
        lastPosition: position,
        duration: duration > Duration.zero ? duration : list[idx].duration,
        lastPlayedAt: DateTime.now(),
      );
      state = list;
      await _preferenceService.saveRecentTapes(list);
    }
  }

  Future<void> removeTape(String id) async {
    final list = state.where((t) => t.id != id).toList();
    state = list;
    await _preferenceService.saveRecentTapes(list);
  }
}

final recentTapesProvider = StateNotifierProvider<RecentTapesNotifier, List<TapeModel>>((ref) {
  final prefs = ref.watch(preferenceServiceProvider);
  return RecentTapesNotifier(prefs);
});
