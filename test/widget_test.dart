import 'package:flutter_test/flutter_test.dart';
import 'package:moodmates/screens/home/home_screen.dart';
import 'package:moodmates/providers/progress_provider.dart';
import 'package:moodmates/services/audio_service.dart';
import 'package:moodmates/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Minimal test that verifies the HomeScreen renders without crashing.
void main() {
  testWidgets('HomeScreen renders current menu and Mode Guru',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final storageService = StorageService();
    await storageService.init();
    final progressProvider = ProgressProvider(storageService);
    await progressProvider.load();
    final audioService = AudioService();

    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
    ]);
    addTearDown(audioService.dispose);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<StorageService>.value(value: storageService),
          Provider<AudioService>.value(value: audioService),
          ChangeNotifierProvider<ProgressProvider>.value(value: progressProvider),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    expect(find.text('Raccoo Feel Cards'), findsOneWidget);
    expect(find.text('Raccoo Mirror'), findsOneWidget);
    expect(find.text('Raccoo Think'), findsOneWidget);
    expect(find.text('Mode Guru'), findsOneWidget);
  });
}
