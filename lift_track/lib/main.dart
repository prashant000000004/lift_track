// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/hive_service.dart';
import 'services/seed_service.dart';
import 'providers/user_provider.dart';
import 'providers/template_provider.dart';
import 'providers/workout_session_provider.dart';
import 'providers/analytics_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/rest_timer_provider.dart';
import 'theme/app_theme.dart';
import 'screens/home/home_screen.dart';
import 'screens/template/template_screen.dart';
import 'screens/analytics/analytics_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/workout/start_workout_screen.dart';
import 'screens/workout/active_workout_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  await SeedService.seedDefaultExercises();
  runApp(const LiftTrackApp());
}

class LiftTrackApp extends StatelessWidget {
  const LiftTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => TemplateProvider()),
        ChangeNotifierProvider(create: (_) => WorkoutSessionProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => RestTimerProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (ctx, settings, _) => MaterialApp(
          title: 'LiftTrack',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          home: const _AppBootstrap(),
        ),
      ),
    );
  }
}

class _AppBootstrap extends StatefulWidget {
  const _AppBootstrap();

  @override
  State<_AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<_AppBootstrap> {
  bool _initialized = false;
  bool _showOnboarding = false;
  bool _hasActiveSession = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final settingsProv = context.read<SettingsProvider>();
    final userProv = context.read<UserProvider>();
    final sessionProv = context.read<WorkoutSessionProvider>();
    final restProv = context.read<RestTimerProvider>();

    settingsProv.init();
    await userProv.init();

    restProv.setDuration(settingsProv.restTimerDuration);

    if (!settingsProv.onboardingComplete || userProv.activeUser == null) {
      setState(() { _showOnboarding = true; _initialized = true; });
      return;
    }

    final restored = await sessionProv.tryRestoreSession();

    setState(() {
      _hasActiveSession = restored;
      _initialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (_showOnboarding) {
      return OnboardingScreen(
        onComplete: () => setState(() => _showOnboarding = false),
      );
    }

    if (_hasActiveSession) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_hasActiveSession) {
          _showResumeDialog();
          _hasActiveSession = false;
        }
      });
    }

    return const _AppShell();
  }

  void _showResumeDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Resume Workout?'),
        content: const Text('You have an unfinished workout session. Would you like to resume or discard it?'),
        actions: [
          TextButton(
            onPressed: () async {
              await context.read<WorkoutSessionProvider>().cancelSession();
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Discard', style: TextStyle(color: AppColors.error)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ActiveWorkoutScreen()));
            },
            child: const Text('Resume'),
          ),
        ],
      ),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell();

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<UserProvider>().activeUserId;
      if (uid != null) {
        context.read<TemplateProvider>().loadSplits(uid);
        context.read<AnalyticsProvider>().load(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = const [
      HomeScreen(),
      TemplateScreen(),
      SizedBox(), // placeholder for center FAB
      AnalyticsScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) {
          if (i == 2) return; // handled by FAB
          setState(() => _currentIndex = i);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.library_books_outlined), activeIcon: Icon(Icons.library_books), label: 'Templates'),
          BottomNavigationBarItem(icon: Icon(Icons.add_box_outlined), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.insights_outlined), activeIcon: Icon(Icons.insights), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _startWorkout(context),
        elevation: 8,
        child: const Icon(Icons.add, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  void _startWorkout(BuildContext context) {
    final sessionProv = context.read<WorkoutSessionProvider>();
    if (sessionProv.hasActiveSession) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ActiveWorkoutScreen()));
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const StartWorkoutScreen()));
    }
  }
}
