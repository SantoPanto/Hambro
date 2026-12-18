import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/responsive_layout.dart';
import 'features/analytics/presentation/analytics_screen.dart';
import 'features/dashboard/presentation/dashboard_screen.dart';
import 'features/exercises/presentation/exercises_screen.dart';
import 'features/faq/presentation/faq_screen.dart';
import 'features/routines/presentation/routines_screen.dart';
import 'features/workout_session/presentation/active_workout_screen.dart';
import 'features/workout_session/presentation/widgets/floating_rest_timer.dart';
import 'features/workout_session/providers/active_workout_provider.dart';
import 'features/workout_session/providers/rest_timer_provider.dart';

class HambroApp extends ConsumerStatefulWidget {
  const HambroApp({super.key});

  @override
  ConsumerState<HambroApp> createState() => _HambroAppState();
}

class _HambroAppState extends ConsumerState<HambroApp>
    with WidgetsBindingObserver {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(activeWorkoutProvider.notifier).restoreDraft();
      ref.read(restTimerProvider.notifier).restoreDraft();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(restTimerProvider.notifier).syncWithClock();
    }
  }

  @override
  Widget build(BuildContext context) {
    final navItems = [
      NavigationItem(
        label: 'Ana Ekran',
        icon: Icons.dashboard_rounded,
        screen: DashboardScreen(
          onStartQuickWorkout: () {
            setState(() => _currentIndex = 1);
          },
        ),
      ),
      const NavigationItem(
        label: 'Antrenman',
        icon: Icons.bolt_rounded,
        screen: ActiveWorkoutScreen(),
      ),
      NavigationItem(
        label: 'Şablonlar',
        icon: Icons.layers_rounded,
        screen: RoutinesScreen(
          onRoutineStarted: () {
            setState(() => _currentIndex = 1);
          },
        ),
      ),
      const NavigationItem(
        label: 'Analiz',
        icon: Icons.insights_rounded,
        screen: AnalyticsScreen(),
      ),
      const NavigationItem(
        label: 'Egzersizler',
        icon: Icons.fitness_center_rounded,
        screen: ExercisesScreen(),
      ),
      const NavigationItem(
        label: 'FAQ',
        icon: Icons.help_outline_rounded,
        screen: FaqScreen(),
      ),
    ];

    return MaterialApp(
      title: 'Hambro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: ResponsiveLayout(
        currentIndex: _currentIndex,
        onDestinationSelected: (index) {
          if (index == _currentIndex) return;
          FocusManager.instance.primaryFocus?.unfocus();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() => _currentIndex = index);
            }
          });
        },
        items: navItems,
        floatingOverlay: const FloatingRestTimer(),
      ),
    );
  }
}
