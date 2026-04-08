import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/swaq_theme.dart';

class SwaqApp extends ConsumerWidget {
  const SwaqApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Swaq',
      debugShowCheckedModeBanner: false,
      theme: SwaqTheme.dark,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
