import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moodmates/models/game_progress.dart';
import 'package:moodmates/providers/progress_provider.dart';
import 'package:moodmates/screens/progress/progress_screen.dart';
import 'package:moodmates/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('ProgressScreen displays only current games',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final storageService = StorageService();
    await storageService.init();
    final progressProvider = ProgressProvider(storageService);
    await progressProvider.load();
    await progressProvider.addProfile('Alya');
    await progressProvider.recordSession(
      gameId: GameProgress.gameFeelCards,
      wasCorrect: true,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<ProgressProvider>.value(
        value: progressProvider,
        child: const MaterialApp(home: ProgressScreen()),
      ),
    );

    expect(find.text('Raccoo Feel Cards'), findsOneWidget);
    expect(find.text('Tiru Ekspresi'), findsOneWidget);
    expect(find.text('Situasi Sosial'), findsOneWidget);
    expect(find.text('feel_cards'), findsNothing);
    expect(find.text('emotion_recognition'), findsNothing);
  });
}
