import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/models/dashboard_model.dart';

// ── Today's dashboard ──

class DashboardState {
  const DashboardState({
    this.today,
    this.weekly,
    this.isLoading = false,
    this.isLoadingWeekly = false,
    this.error,
  });

  final TodayDashboard? today;
  final WeeklyDashboard? weekly;
  final bool isLoading;
  final bool isLoadingWeekly;
  final String? error;

  DashboardState copyWith({
    TodayDashboard? today,
    WeeklyDashboard? weekly,
    bool? isLoading,
    bool? isLoadingWeekly,
    String? error,
  }) => DashboardState(
    today: today ?? this.today,
    weekly: weekly ?? this.weekly,
    isLoading: isLoading ?? this.isLoading,
    isLoadingWeekly: isLoadingWeekly ?? this.isLoadingWeekly,
    error: error,
  );
}

// ── Provider ──

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
      return DashboardNotifier(ref.read(apiClientProvider));
    });

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier(this._api) : super(const DashboardState());

  final ApiClient _api;

  Future<void> loadToday() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _api.getDashboardToday();
      state = state.copyWith(
        today: TodayDashboard.fromJson(data),
        isLoading: false,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    }
  }

  Future<void> loadWeekly() async {
    state = state.copyWith(isLoadingWeekly: true);
    try {
      final data = await _api.getDashboardWeekly();
      state = state.copyWith(
        weekly: WeeklyDashboard.fromJson(data),
        isLoadingWeekly: false,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoadingWeekly: false, error: e.message);
    } on NetworkException catch (e) {
      state = state.copyWith(isLoadingWeekly: false, error: e.message);
    }
  }

  /// Refresh after a meal is logged.
  Future<void> refresh() => loadToday();
}
