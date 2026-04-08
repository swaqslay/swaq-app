import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/swaq_colors.dart';
import '../../../shared/widgets/swaq_button.dart';
import '../../../shared/widgets/swaq_card.dart';
import '../../../shared/widgets/swaq_page_background.dart';
import '../providers/profile_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _gender;
  late String _activityLevel;
  late String _healthGoal;

  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _ageController;

  static const _genders = [
    ('male', 'Male'),
    ('female', 'Female'),
    ('other', 'Other'),
  ];
  static const _activityLevels = [
    ('sedentary', 'Sedentary'),
    ('light', 'Light'),
    ('moderate', 'Moderate'),
    ('active', 'Active'),
    ('very_active', 'Very Active'),
  ];
  static const _goals = [
    ('lose_weight', 'Lose Weight'),
    ('maintain', 'Maintain'),
    ('gain_weight', 'Gain Weight'),
    ('build_muscle', 'Build Muscle'),
  ];

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider).profile;
    _gender = profile?.gender ?? 'male';
    _activityLevel = profile?.activityLevel ?? 'moderate';
    _healthGoal = profile?.healthGoal ?? 'maintain';
    _heightController = TextEditingController(
      text: profile != null ? profile.heightCm.toInt().toString() : '170',
    );
    _weightController = TextEditingController(
      text: profile != null ? profile.weightKg.toInt().toString() : '70',
    );
    _ageController = TextEditingController(
      text: profile != null ? profile.age.toString() : '25',
    );
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final age = int.tryParse(_ageController.text.trim());
    final height = double.tryParse(_heightController.text.trim());
    final weight = double.tryParse(_weightController.text.trim());
    if (age == null || height == null || weight == null) return;
    final data = {
      'age': age,
      'gender': _gender,
      'height_cm': height,
      'weight_kg': weight,
      'activity_level': _activityLevel,
      'health_goal': _healthGoal,
    };
    final ok = await ref.read(profileProvider.notifier).save(data);
    if (!mounted) return;
    if (ok) {
      context.go('/profile');
    } else {
      final error = ref.read(profileProvider).error ?? 'Failed to save profile';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: SwaqColors.danger),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = ref.watch(profileProvider).isSaving;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/profile');
            }
          },
        ),
        title: const Text('Edit Profile'),
      ),
      extendBodyBehindAppBar: true,
      body: SwaqPageBackground(
        topGlow: SwaqColors.accentPurple,
        bottomGlow: SwaqColors.accentBlue,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  Text(
                    'Tune the profile that powers your nutrition targets.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: SwaqColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SwaqCard(
                    gradient: SwaqGradients.elevatedGlass,
                    child: Column(
                      children: [
                        _buildField(
                          'Age (years)',
                          _ageController,
                          TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        _buildField(
                          'Height (cm)',
                          _heightController,
                          TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        _buildField(
                          'Weight (kg)',
                          _weightController,
                          TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildChipGroup(
                    label: 'Gender',
                    options: _genders.map((gender) => gender.$1).toList(),
                    labels: _genders.map((gender) => gender.$2).toList(),
                    selected: _gender,
                    onSelect: (value) => setState(() => _gender = value),
                  ),
                  const SizedBox(height: 20),
                  _buildChipGroup(
                    label: 'Activity level',
                    options: _activityLevels.map((level) => level.$1).toList(),
                    labels: _activityLevels.map((level) => level.$2).toList(),
                    selected: _activityLevel,
                    onSelect: (value) => setState(() => _activityLevel = value),
                  ),
                  const SizedBox(height: 20),
                  _buildChipGroup(
                    label: 'Health goal',
                    options: _goals.map((goal) => goal.$1).toList(),
                    labels: _goals.map((goal) => goal.$2).toList(),
                    selected: _healthGoal,
                    onSelect: (value) => setState(() => _healthGoal = value),
                  ),
                  const SizedBox(height: 32),
                  SwaqPrimaryButton(
                    label: 'Save Profile',
                    onPressed: _save,
                    isLoading: isSaving,
                    icon: LucideIcons.check,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller,
    TextInputType type,
  ) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      style: const TextStyle(color: SwaqColors.textPrimary),
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        if (value == null || value.trim().isEmpty) return 'Required';
        if (double.tryParse(value.trim()) == null) {
          return 'Enter a valid number';
        }
        return null;
      },
    );
  }

  Widget _buildChipGroup({
    required String label,
    required List<String> options,
    required List<String> labels,
    required String selected,
    required ValueChanged<String> onSelect,
  }) {
    return SwaqCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(options.length, (index) {
              final isSelected = options[index] == selected;
              return GestureDetector(
                onTap: () => onSelect(options[index]),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? SwaqColors.accentGreen
                        : SwaqColors.glassWhite,
                    borderRadius: BorderRadius.circular(SwaqRadii.pill),
                    border: Border.all(
                      color: isSelected
                          ? SwaqColors.accentGreen
                          : SwaqColors.glassBorder,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    labels[index],
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isSelected
                          ? SwaqColors.bgPrimary
                          : SwaqColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
