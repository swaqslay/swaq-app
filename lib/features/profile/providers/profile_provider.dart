import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';

// ── Profile state ──

class ProfileState {
  const ProfileState({
    this.profile,
    this.isLoading = false,
    this.isSaving = false,
    this.error,
  });

  final UserProfileModel? profile;
  final bool isLoading;
  final bool isSaving;
  final String? error;

  bool get hasProfile => profile != null;

  ProfileState copyWith({
    UserProfileModel? profile,
    bool? isLoading,
    bool? isSaving,
    String? error,
  }) => ProfileState(
    profile: profile ?? this.profile,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    error: error,
  );
}

// ── Provider ──

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((
  ref,
) {
  return ProfileNotifier(ref.read(apiClientProvider), ref);
});

class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier(this._api, this._ref) : super(const ProfileState());

  final ApiClient _api;
  final Ref _ref;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _api.getProfile();
      state = state.copyWith(
        profile: UserProfileModel.fromJson(data),
        isLoading: false,
      );
      // Mark profile complete if successfully loaded (fixes Edge case on app restart)
      _ref.read(authProvider.notifier).markProfileComplete();
    } on ApiException catch (e) {
      if (e.isNotFound) {
        state = state.copyWith(isLoading: false);
      } else {
        state = state.copyWith(isLoading: false, error: e.message);
      }
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    }
  }

  Future<bool> save(Map<String, dynamic> data) async {
    state = state.copyWith(isSaving: true, error: null);
    try {
      final result = state.hasProfile
          ? await _api.updateProfile(data)
          : await _api.createProfile(data);
      state = state.copyWith(
        profile: UserProfileModel.fromJson(result),
        isSaving: false,
      );
      _ref.read(authProvider.notifier).markProfileComplete();
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isSaving: false, error: e.message);
      return false;
    } on NetworkException catch (e) {
      state = state.copyWith(isSaving: false, error: e.message);
      return false;
    }
  }

  void clearError() => state = state.copyWith(error: null);
}
