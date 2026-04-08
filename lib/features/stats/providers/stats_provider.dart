import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/models/dashboard_model.dart';

class StatsState {
  const StatsState({
    this.weekly,
    this.nutrientHeatmap,
    this.isLoading = false,
    this.error,
  });

  final WeeklyDashboard? weekly;
  final Map<String, double>? nutrientHeatmap; // key → dv_percent (7-day avg)
  final bool isLoading;
  final String? error;

  StatsState copyWith({
    WeeklyDashboard? weekly,
    Map<String, double>? nutrientHeatmap,
    bool? isLoading,
    String? error,
  }) => StatsState(
    weekly: weekly ?? this.weekly,
    nutrientHeatmap: nutrientHeatmap ?? this.nutrientHeatmap,
    isLoading: isLoading ?? this.isLoading,
    error: error,
  );
}

final statsProvider = StateNotifierProvider<StatsNotifier, StatsState>((ref) {
  return StatsNotifier(ref.read(apiClientProvider));
});

class StatsNotifier extends StateNotifier<StatsState> {
  StatsNotifier(this._api) : super(const StatsState());

  final ApiClient _api;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _api.getDashboardWeekly(),
        _api.getNutrientHeatmap(),
      ]);

      final weekly = WeeklyDashboard.fromJson(results[0]);
      final heatmap = Map<String, double>.from(
        results[1].map((k, v) => MapEntry(k, (v as num?)?.toDouble() ?? 0.0)),
      );

      state = state.copyWith(
        weekly: weekly,
        nutrientHeatmap: heatmap,
        isLoading: false,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    }
  }
}
