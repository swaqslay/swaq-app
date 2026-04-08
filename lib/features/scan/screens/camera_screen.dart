import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/swaq_colors.dart';
import '../../../shared/widgets/swaq_card.dart';
import '../providers/scan_provider.dart';

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bracketController;
  late Animation<double> _viewfinderScale;
  late ScanNotifier _scanNotifier;
  final _picker = ImagePicker();
  final _notesController = TextEditingController();

  static const _mealTypes = ['breakfast', 'lunch', 'dinner', 'snack'];
  static const _mealTypeLabels = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];

  @override
  void initState() {
    super.initState();
    _scanNotifier = ref.read(scanProvider.notifier);
    _bracketController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    )..forward();
    _viewfinderScale = Tween<double>(begin: 0.96, end: 1).animate(
      CurvedAnimation(parent: _bracketController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _scanNotifier.cancelScan();
    _bracketController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    if (ref.read(scanProvider).isScanning) return;
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );
    if (file != null && mounted) {
      await _startScan(File(file.path));
    }
  }

  Future<void> _capturePhoto() async {
    if (ref.read(scanProvider).isScanning) return;
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );
    if (file != null && mounted) {
      await _startScan(File(file.path));
    }
  }

  Future<void> _startScan(File imageFile) async {
    if (ref.read(scanProvider).isScanning) return;
    await _scanNotifier.scan(imageFile, notes: _notesController.text);
  }



  String _mealTypeLabel(String mealType) {
    final index = _mealTypes.indexOf(mealType);
    if (index == -1) return mealType;
    return _mealTypeLabels[index];
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ScanState>(scanProvider, (previous, next) {
      if (!mounted || previous?.status == next.status) return;
      if (next.status == ScanStatus.success && next.meal != null) {
        context.go('/scan/results');
        return;
      }
      if (next.status == ScanStatus.error) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(next.error ?? 'Scan failed. Please try again.'),
              backgroundColor: SwaqColors.danger,
            ),
          );
      }
    });

    final scanState = ref.watch(scanProvider);
    final quickSnacksAsync = ref.watch(quickSnacksProvider);
    final isScanning = scanState.isScanning;
    final previewFile = scanState.imageFile;
    final mealType = scanState.mealType;
    final mealTypeLabel = _mealTypeLabel(mealType);
    final hasSavedResult = scanState.hasSavedResult;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: SwaqGradients.background,
              ),
            ),
          ),

          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(36),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    previewFile != null
                        ? Image.file(
                            previewFile,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _placeholder(),
                          )
                        : _placeholder(),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              SwaqColors.bgPrimary.withValues(alpha: 0.22),
                              Colors.transparent,
                              SwaqColors.bgPrimary.withValues(alpha: 0.78),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  SwaqCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        _TopBarButton(
                          icon: LucideIcons.x,
                          onTap: () => context.go('/home'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Scan meal',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              Text(
                                'Capture once, get food items and full nutrients.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),
                  ScaleTransition(
                    scale: _viewfinderScale,
                    child: SizedBox(
                      width: 296,
                      height: 296,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CustomPaint(
                            painter: _CornerBracketPainter(
                              color: SwaqColors.accentGreen,
                            ),
                          ),
                          Center(
                            child: Container(
                              width: 216,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: SwaqColors.bgOverlay.withValues(
                                  alpha: 0.74,
                                ),
                                borderRadius: BorderRadius.circular(
                                  SwaqRadii.md,
                                ),
                                border: Border.all(
                                  color: SwaqColors.glassBorder,
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$mealTypeLabel scan',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    previewFile == null
                                        ? 'Center your full plate inside the guide.'
                                        : 'Photo locked. Swaq will estimate each item separately.',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: SwaqColors.textSecondary,
                                          height: 1.45,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                        decoration: SwaqDecorations.glass(
                          borderRadius: BorderRadius.circular(32),
                          gradient: SwaqGradients.elevatedGlass,
                          boxShadow: SwaqShadows.floating,
                        ),
                        child: SafeArea(
                          top: false,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextField(
                                controller: _notesController,
                                decoration: InputDecoration(
                                  hintText: 'Add a note (e.g. vegan, sugar-free)...',
                                  hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: SwaqColors.textSecondary),
                                  filled: true,
                                  fillColor: SwaqColors.glassWhite,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(color: SwaqColors.glassBorder),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(color: SwaqColors.glassBorder),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(color: SwaqColors.accentGreen),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                ),
                                style: Theme.of(context).textTheme.bodyMedium,
                                textInputAction: TextInputAction.done,
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: _ControlButton(
                                      icon: LucideIcons.image,
                                      label: 'Gallery',
                                      onTap: _pickFromGallery,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  GestureDetector(
                                    onTap: _capturePhoto,
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 220),
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: const LinearGradient(
                                          colors: [
                                            SwaqColors.accentGreen,
                                            SwaqColors.accentBlue,
                                          ],
                                        ),
                                        boxShadow: SwaqShadows.glow(SwaqColors.accentGreen),
                                      ),
                                      child: const Center(
                                        child: CircleAvatar(
                                          radius: 26,
                                          backgroundColor: SwaqColors.bgPrimary,
                                          child: Icon(
                                            LucideIcons.camera,
                                            size: 24,
                                            color: SwaqColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Container(),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: List.generate(_mealTypes.length, (index) {
                                    final isSelected = _mealTypes[index] == mealType;
                                    return GestureDetector(
                                      onTap: () => ref.read(scanProvider.notifier).setMealType(_mealTypes[index]),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 220),
                                        curve: Curves.easeOutCubic,
                                        margin: const EdgeInsets.only(right: 8),
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                        decoration: BoxDecoration(
                                          color: isSelected ? SwaqColors.accentGreen : SwaqColors.glassWhite,
                                          borderRadius: BorderRadius.circular(SwaqRadii.pill),
                                          border: Border.all(
                                            color: isSelected ? SwaqColors.accentGreen : SwaqColors.glassBorder,
                                            width: 1,
                                          ),
                                        ),
                                        child: Text(
                                          _mealTypeLabels[index],
                                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                color: isSelected ? SwaqColors.bgPrimary : SwaqColors.textPrimary,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Quick Indian Snacks',
                                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                      color: SwaqColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              quickSnacksAsync.when(
                                data: (snacks) {
                                  if (snacks.isEmpty) return const SizedBox.shrink();
                                  return SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: snacks.map((snack) {
                                        return Padding(
                                          padding: const EdgeInsets.only(right: 8),
                                          child: GestureDetector(
                                            onTap: () => ref.read(scanProvider.notifier).logQuickSnack(snack['id']),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                              decoration: BoxDecoration(
                                                color: SwaqColors.glassWhite,
                                                borderRadius: BorderRadius.circular(SwaqRadii.pill),
                                                border: Border.all(color: SwaqColors.glassBorder),
                                              ),
                                              child: Text(
                                                '${snack['emoji'] ?? ''} ${snack['name']}',
                                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                      color: SwaqColors.textPrimary,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  );
                                },
                                loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                error: (_, __) => const Text('Failed to load snacks.'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isScanning)
            Positioned.fill(
              child: Container(
                color: SwaqColors.bgOverlay.withValues(alpha: 0.86),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: SwaqCard(
                      gradient: SwaqGradients.elevatedGlass,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(SwaqRadii.md),
                            child: SizedBox(
                              width: 92,
                              height: 92,
                              child: previewFile != null
                                  ? Image.file(
                                      previewFile,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          _placeholder(),
                                    )
                                  : _placeholder(),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Analyzing your $mealTypeLabel',
                            style: Theme.of(context).textTheme.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Swaq AI is identifying dishes and calculating macros, vitamins, and minerals.',
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(height: 1.6),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 18),
                          const _ProcessingStep(
                            icon: LucideIcons.upload,
                            label: 'Upload image',
                          ),
                          const SizedBox(height: 10),
                          const _ProcessingStep(
                            icon: LucideIcons.utensils,
                            label: 'Detect food items',
                          ),
                          const SizedBox(height: 10),
                          const _ProcessingStep(
                            icon: LucideIcons.barChart3,
                            label: 'Estimate macros and micros',
                          ),
                          const SizedBox(height: 20),
                          const SizedBox(
                            width: 220,
                            child: LinearProgressIndicator(
                              minHeight: 6,
                              backgroundColor: SwaqColors.glassWhite,
                              color: SwaqColors.accentGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      decoration: const BoxDecoration(gradient: SwaqGradients.hero),
      child: const Center(
        child: Icon(
          LucideIcons.camera,
          size: 88,
          color: SwaqColors.glassStrong,
        ),
      ),
    );
  }
}

class _TopBarButton extends StatelessWidget {
  const _TopBarButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: SwaqColors.glassWhite,
          borderRadius: BorderRadius.circular(SwaqRadii.md),
        ),
        child: Icon(icon, size: 18, color: SwaqColors.textPrimary),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: SwaqColors.glassWhite,
              borderRadius: BorderRadius.circular(SwaqRadii.md),
              border: Border.all(color: SwaqColors.glassBorder, width: 1),
            ),
            child: Icon(icon, color: SwaqColors.textPrimary, size: 20),
          ),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _TipChip extends StatelessWidget {
  const _TipChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: SwaqColors.glassWhite,
        borderRadius: BorderRadius.circular(SwaqRadii.pill),
        border: Border.all(color: SwaqColors.glassBorder, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: SwaqColors.accentGreen),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: SwaqColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SwaqColors.glassWhite,
        borderRadius: BorderRadius.circular(SwaqRadii.md),
        border: Border.all(color: SwaqColors.glassBorder, width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: SwaqColors.accentGreen),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: SwaqColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: SwaqColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideLine extends StatelessWidget {
  const _GuideLine({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: SwaqDecorations.softFill(color: SwaqColors.accentGreen),
          child: Icon(icon, size: 18, color: SwaqColors.accentGreen),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                body,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: SwaqColors.textSecondary,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProcessingStep extends StatelessWidget {
  const _ProcessingStep({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: SwaqDecorations.softFill(color: SwaqColors.accentGreen),
          child: Icon(icon, size: 16, color: SwaqColors.accentGreen),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: SwaqColors.textPrimary),
          ),
        ),
      ],
    );
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 72, sigmaY: 72),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: SwaqGradients.orb(color, opacity: 0.22),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _CornerBracketPainter extends CustomPainter {
  _CornerBracketPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    const length = 34.0;
    final bounds = size;

    canvas.drawLine(const Offset(0, length), Offset.zero, paint);
    canvas.drawLine(Offset.zero, const Offset(length, 0), paint);

    canvas.drawLine(
      Offset(bounds.width - length, 0),
      Offset(bounds.width, 0),
      paint,
    );
    canvas.drawLine(
      Offset(bounds.width, 0),
      Offset(bounds.width, length),
      paint,
    );

    canvas.drawLine(
      Offset(0, bounds.height - length),
      Offset(0, bounds.height),
      paint,
    );
    canvas.drawLine(
      Offset(0, bounds.height),
      Offset(length, bounds.height),
      paint,
    );

    canvas.drawLine(
      Offset(bounds.width - length, bounds.height),
      Offset(bounds.width, bounds.height),
      paint,
    );
    canvas.drawLine(
      Offset(bounds.width, bounds.height - length),
      Offset(bounds.width, bounds.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(_CornerBracketPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
