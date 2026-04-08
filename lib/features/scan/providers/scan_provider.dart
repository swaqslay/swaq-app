import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/models/meal_model.dart';

const _lastMealStorageKey = 'last_scanned_meal';
const _lastMealImagePathKey = 'last_scanned_meal_image_path';

enum ScanStatus { idle, submitting, success, error }

class ScanState {
  const ScanState({
    this.status = ScanStatus.idle,
    this.meal,
    this.lastMeal,
    this.error,
    this.imageFile,
    this.lastImagePath,
    this.mealType = 'lunch',
    this.notes,
    this.restoring = false,
  });

  final ScanStatus status;
  final MealModel? meal;
  final MealModel? lastMeal;
  final String? error;
  final File? imageFile;
  final String? lastImagePath;
  final String mealType;
  final String? notes;
  final bool restoring;

  bool get isSubmitting => status == ScanStatus.submitting;
  bool get isLoading => isSubmitting || restoring;
  bool get isScanning => isSubmitting;
  bool get hasResult => displayedMeal != null;
  bool get hasSavedResult => lastMeal != null;

  MealModel? get displayedMeal => meal ?? lastMeal;

  File? get displayedImageFile {
    if (imageFile != null) return imageFile;
    if (lastImagePath == null || lastImagePath!.isEmpty) return null;
    final file = File(lastImagePath!);
    return file.existsSync() ? file : null;
  }

  ScanState copyWith({
    ScanStatus? status,
    MealModel? Function()? meal,
    MealModel? Function()? lastMeal,
    String? Function()? error,
    File? Function()? imageFile,
    String? Function()? lastImagePath,
    String? mealType,
    String? Function()? notes,
    bool? restoring,
  }) => ScanState(
    status: status ?? this.status,
    meal: meal != null ? meal() : this.meal,
    lastMeal: lastMeal != null ? lastMeal() : this.lastMeal,
    error: error != null ? error() : this.error,
    imageFile: imageFile != null ? imageFile() : this.imageFile,
    lastImagePath: lastImagePath != null ? lastImagePath() : this.lastImagePath,
    mealType: mealType ?? this.mealType,
    notes: notes != null ? notes() : this.notes,
    restoring: restoring ?? this.restoring,
  );
}

final scanProvider = StateNotifierProvider<ScanNotifier, ScanState>((ref) {
  return ScanNotifier(ref.read(apiClientProvider));
});

final quickSnacksProvider = FutureProvider.autoDispose<List<dynamic>>((ref) {
  return ref.watch(apiClientProvider).getQuickSnacks();
});

class ScanNotifier extends StateNotifier<ScanState> {
  ScanNotifier(this._api, {bool hydrateOnInit = true})
    : super(const ScanState()) {
    if (hydrateOnInit) {
      _restoreLastResult();
    }
  }

  final ApiClient _api;
  int _scanSession = 0;

  void setMealType(String type) {
    state = state.copyWith(mealType: type);
  }

  Future<void> scan(File imageFile, {String? notes}) async {
    final session = ++_scanSession;

    state = state.copyWith(
      status: ScanStatus.submitting,
      imageFile: () => imageFile,
      error: () => null,
      notes: () => notes,
      meal: () => null,
      restoring: false,
    );

    try {
      final bytes = await imageFile.readAsBytes();
      final meal = await _api.scanMeal(
        imageBytes: bytes,
        mimeType: _mimeTypeForPath(imageFile.path),
        mealType: state.mealType,
        notes: notes,
      );
      if (!_isActiveSession(session)) return;

      state = state.copyWith(
        status: ScanStatus.success,
        meal: () => meal,
        lastMeal: () => meal,
        imageFile: () => imageFile,
        lastImagePath: () => imageFile.path,
        error: () => null,
        restoring: false,
      );
      await _persistLastResult(meal, imageFile.path);
    } on ApiException catch (e) {
      if (_isActiveSession(session)) {
        state = state.copyWith(
          status: ScanStatus.error,
          error: () => e.message,
          restoring: false,
        );
      }
    } on NetworkException catch (e) {
      if (_isActiveSession(session)) {
        state = state.copyWith(
          status: ScanStatus.error,
          error: () => e.message,
          restoring: false,
        );
      }
    } catch (e) {
      if (_isActiveSession(session)) {
        state = state.copyWith(
          status: ScanStatus.error,
          error: () => 'Failed to process scan results: $e',
          restoring: false,
        );
      }
    }
  }

  Future<void> logQuickSnack(String snackId) async {
    final session = ++_scanSession;
    state = state.copyWith(
      status: ScanStatus.submitting,
      error: () => null,
      meal: () => null,
      restoring: false,
    );

    try {
      final meal = await _api.logQuickSnack(
        snackId: snackId,
        mealType: state.mealType,
      );
      if (!_isActiveSession(session)) return;

      state = state.copyWith(
        status: ScanStatus.success,
        meal: () => meal,
        lastMeal: () => meal,
        error: () => null,
        restoring: false,
      );
      await _persistLastResult(meal, state.lastImagePath);
    } on ApiException catch (e) {
      if (_isActiveSession(session)) {
        state = state.copyWith(status: ScanStatus.error, error: () => e.message, restoring: false);
      }
    } on NetworkException catch (e) {
      if (_isActiveSession(session)) {
        state = state.copyWith(status: ScanStatus.error, error: () => e.message, restoring: false);
      }
    } catch (e) {
      if (_isActiveSession(session)) {
        state = state.copyWith(status: ScanStatus.error, error: () => 'Failed to log snack: $e', restoring: false);
      }
    }
  }

  void showLastResult() {
    if (state.lastMeal == null) return;
    state = state.copyWith(
      status: ScanStatus.success,
      meal: () => state.lastMeal,
      imageFile: () => state.displayedImageFile,
      error: () => null,
      restoring: false,
    );
  }

  void cancelScan({bool resetState = false}) {
    _scanSession++;
    if (resetState && mounted) {
      reset();
    }
  }

  void reset() {
    _scanSession++;
    state = state.copyWith(
      status: ScanStatus.idle,
      meal: () => null,
      error: () => null,
      imageFile: () => null,
      restoring: false,
    );
  }

  bool _isActiveSession(int session) => mounted && session == _scanSession;

  Future<void> _restoreLastResult() async {
    state = state.copyWith(restoring: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawMeal = prefs.getString(_lastMealStorageKey);
      final imagePath = prefs.getString(_lastMealImagePathKey);

      MealModel? restoredMeal;
      if (rawMeal != null && rawMeal.isNotEmpty) {
        restoredMeal = MealModel.fromJson(
          Map<String, dynamic>.from(jsonDecode(rawMeal) as Map),
        );
      }

      if (!mounted) return;
      state = state.copyWith(
        lastMeal: () => restoredMeal,
        lastImagePath: () => imagePath,
        restoring: false,
      );
    } catch (_) {
      if (!mounted) return;
      state = state.copyWith(restoring: false);
    }
  }

  Future<void> _persistLastResult(MealModel meal, String? imagePath) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastMealStorageKey, jsonEncode(meal.toJson()));
    if (imagePath != null && imagePath.isNotEmpty) {
      await prefs.setString(_lastMealImagePathKey, imagePath);
    } else {
      await prefs.remove(_lastMealImagePathKey);
    }
  }

  String _mimeTypeForPath(String path) {
    final ext = path.split('.').last.toLowerCase();
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'jpg':
      case 'jpeg':
      default:
        return 'image/jpeg';
    }
  }
}
