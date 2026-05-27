import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'providers/progress_provider.dart';
import 'screens/expression_mirroring/expression_mirroring_screen.dart';
import 'screens/social_situations/social_situations_screen.dart';
import 'screens/feel_cards/feel_cards_design_system_screen.dart';
import 'screens/feel_cards/feel_cards_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/teacher_mode/pin_entry_screen.dart';
import 'screens/teacher_mode/teacher_dashboard_screen.dart';
import 'screens/profile/profile_select_screen.dart';
import 'screens/progress/progress_screen.dart';
import 'services/audio_service.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final storageService = StorageService();
  await storageService.init();

  final audioService = AudioService();
  await audioService.init();

  final progressProvider = ProgressProvider(storageService);
  await progressProvider.load();

  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storageService),
        Provider<AudioService>.value(value: audioService),
        ChangeNotifierProvider<ProgressProvider>.value(value: progressProvider),
      ],
      child: const MoodmatesApp(),
    ),
  );
}

GoRouter _buildRouter(ProgressProvider progressProvider) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: progressProvider,
    redirect: (context, state) {
      final hasProfiles = progressProvider.hasAnyProfile;
      final hasActiveProfile = progressProvider.hasActiveProfile &&
          progressProvider.progress.childName.isNotEmpty;
      final isHome = state.matchedLocation == '/home';
      final isOnboarding = state.matchedLocation == '/onboarding';
      final isProfiles = state.matchedLocation == '/profiles';

      if (!hasProfiles && !isOnboarding) return '/onboarding';
      if (hasProfiles && !hasActiveProfile && !isProfiles) return '/profiles';
      if (hasProfiles && isOnboarding) {
        return hasActiveProfile ? '/home' : '/profiles';
      }
      if (hasProfiles && state.matchedLocation == '/') return '/profiles';
      if (!hasProfiles && isHome) return '/onboarding';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/profiles',
        builder: (_, __) => const ProfileSelectScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (_, __) => const ProfileSelectScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: '/progress',
        builder: (_, __) => const ProgressScreen(),
      ),
      GoRoute(
        path: '/think',
        builder: (_, __) => const SocialSituationsScreen(),
      ),
      GoRoute(
        path: '/mirror',
        builder: (_, __) => const ExpressionMirroringScreen(),
      ),
      GoRoute(
        path: '/feel-cards',
        builder: (_, __) => const FeelCardsScreen(),
      ),
      GoRoute(
        path: '/feel-cards-design',
        builder: (_, __) => const FeelCardsDesignSystemScreen(),
      ),
      GoRoute(
        path: '/teacher-pin',
        builder: (_, __) => const PinEntryScreen(),
      ),
      GoRoute(
        path: '/teacher-dashboard',
        builder: (_, __) => const TeacherDashboardScreen(),
      ),
    ],
  );
}

class MoodmatesApp extends StatefulWidget {
  const MoodmatesApp({super.key});

  @override
  State<MoodmatesApp> createState() => _MoodmatesAppState();
}

class _MoodmatesAppState extends State<MoodmatesApp> {
  late GoRouter _router;

  @override
  void initState() {
    super.initState();
    final progressProvider = context.read<ProgressProvider>();
    _router = _buildRouter(progressProvider);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'EduSel with Raccoo',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      builder: (context, child) => PortraitAppFrame(
        child: child ?? const SizedBox.shrink(),
      ),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF9A3C),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8E7),
        textTheme: GoogleFonts.dmSansTextTheme().copyWith(
          displayLarge: GoogleFonts.baloo2(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF3D2B1A),
            height: 1.1,
          ),
          displayMedium: GoogleFonts.baloo2(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF3D2B1A),
            height: 1.15,
          ),
          titleLarge: GoogleFonts.baloo2(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF3D2B1A),
            height: 1.15,
          ),
          titleMedium: GoogleFonts.dmSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF3D2B1A),
          ),
          bodyLarge: GoogleFonts.dmSans(
            fontSize: 18,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF3D2B1A),
          ),
          bodyMedium: GoogleFonts.dmSans(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF3D2B1A),
          ),
          bodySmall: GoogleFonts.dmSans(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF8D6E63),
          ),
          labelLarge: GoogleFonts.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF3D2B1A),
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFFFF9A3C),
          foregroundColor: Colors.white,
          centerTitle: true,
          titleTextStyle: GoogleFonts.baloo2(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFFF8E7),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}

class PortraitAppFrame extends StatelessWidget {
  static const double _portraitAspectRatio = 9 / 16;
  static const double _minimumLogicalHeight = 640;

  final Widget child;

  const PortraitAppFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;

    if (screenSize.height >= screenSize.width) {
      return child;
    }

    final viewportHeight = screenSize.height;
    final viewportWidth = viewportHeight * _portraitAspectRatio;
    final viewportSize = Size(viewportWidth, viewportHeight);
    final logicalHeight = viewportHeight < _minimumLogicalHeight
        ? _minimumLogicalHeight
        : viewportHeight;
    final logicalWidth = logicalHeight * _portraitAspectRatio;
    final logicalSize = Size(logicalWidth, logicalHeight);

    return ColoredBox(
      color: const Color(0xFF1F2933),
      child: Center(
        child: SizedBox(
          key: const ValueKey('portrait-app-frame-viewport'),
          width: viewportSize.width,
          height: viewportSize.height,
          child: ClipRect(
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: logicalSize.width,
                height: logicalSize.height,
                child: MediaQuery(
                  data: mediaQuery.copyWith(size: logicalSize),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
