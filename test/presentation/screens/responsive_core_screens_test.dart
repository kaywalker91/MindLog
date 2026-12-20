import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mindlog/core/constants/ai_character.dart';
import 'package:mindlog/core/theme/app_theme.dart';
import 'package:mindlog/domain/entities/notification_settings.dart';
import 'package:mindlog/presentation/providers/providers.dart';
import 'package:mindlog/presentation/screens/diary_detail_screen.dart';
import 'package:mindlog/presentation/screens/diary_list_screen.dart';
import 'package:mindlog/presentation/screens/diary_screen.dart';
import 'package:mindlog/presentation/screens/main_screen.dart';
import 'package:mindlog/presentation/screens/settings_screen.dart';
import 'package:mindlog/presentation/screens/statistics_screen.dart';
import 'package:mindlog/presentation/widgets/diary_list/diary_item_card.dart';
import 'package:mindlog/presentation/widgets/diary_list/write_fab.dart';
import 'package:mindlog/presentation/widgets/emotion_calendar/day_cell.dart';
import 'package:mindlog/presentation/widgets/result_card.dart';
import 'package:mindlog/presentation/widgets/settings/settings_sections.dart';
import 'package:mindlog/presentation/widgets/statistics/summary_row.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fixtures/diary_fixtures.dart';
import '../../fixtures/statistics_fixtures.dart';
import '../../helpers/mock_fallbacks.dart';
import '../../mocks/mock_repositories.dart';

/// 핵심 6화면의 화면 크기·글자 확대 대응 시험
///
/// - 넓은 화면: 본문이 600dp 안에서 중앙에 놓인다
/// - 좁은 화면·글자 확대: 넘침(overflow) 없이 그려진다
typedef _Screen = ({String name, Widget widget, Finder content});

final _screens = <_Screen>[
  (
    name: '메인(하단 탭)',
    widget: const MainScreen(),
    content: find.byType(NavigationBar),
  ),
  (
    name: '일기 목록',
    widget: const DiaryListScreen(),
    content: find.byType(DiaryItemCard).first,
  ),
  (
    name: '일기 작성',
    widget: const DiaryScreen(),
    content: find.byType(TextFormField),
  ),
  (
    name: '일기 상세',
    widget: DiaryDetailScreen(diary: DiaryFixtures.analyzed()),
    content: find.byType(ResultCard),
  ),
  (
    name: '감정 통계',
    widget: const StatisticsScreen(),
    content: find.byType(StatisticsSummaryRow),
  ),
  (
    name: '설정',
    widget: const SettingsScreen(),
    content: find.byType(AppInfoSection),
  ),
];

void main() {
  late MockDiaryRepository diaryRepository;
  late MockSettingsRepository settingsRepository;

  setUpAll(() async {
    Animate.restartOnHotReload = false;
    registerMockFallbackValues();
    await initializeDateFormatting('ko_KR');
  });

  setUp(() {
    // 알림 권한 안내를 이미 본 상태로 두어 플러그인 호출 없이 화면만 그린다
    SharedPreferences.setMockInitialValues({
      'notification_permission_prompted': true,
    });
    diaryRepository = MockDiaryRepository();
    when(
      () => diaryRepository.getAllDiaries(),
    ).thenAnswer((_) async => DiaryFixtures.mixed());

    settingsRepository = MockSettingsRepository();
    when(
      () => settingsRepository.getSelectedAiCharacter(),
    ).thenAnswer((_) async => AiCharacter.warmCounselor);
    when(() => settingsRepository.getUserName()).thenAnswer((_) async => null);
    when(
      () => settingsRepository.getNotificationSettings(),
    ).thenAnswer((_) async => NotificationSettings.defaults());
    when(
      () => settingsRepository.getSelfEncouragementMessages(),
    ).thenAnswer((_) async => []);
    when(
      () => settingsRepository.getLastSeenAppVersion(),
    ).thenAnswer((_) async => null);
    when(
      () => settingsRepository.getDismissedUpdateVersion(),
    ).thenAnswer((_) async => null);
    when(
      () => settingsRepository.getDismissedUpdateTimestamp(),
    ).thenAnswer((_) async => null);
  });

  /// 화면을 그리고, 그리는 동안 난 레이아웃 오류 요약을 돌려준다.
  Future<List<String>> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    required Size size,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final errors = <String>[];
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (details) => errors.add(
      '${details.exceptionAsString().split('\n').first} '
      '${details.toString().split('\n').where((l) => l.contains('.dart:')).take(1).join()}',
    );
    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            diaryRepositoryProvider.overrideWithValue(diaryRepository),
            settingsRepositoryProvider.overrideWithValue(settingsRepository),
            statisticsProvider.overrideWith(
              (ref) async => StatisticsFixtures.weekly(),
            ),
            hasPinProvider.overrideWith((ref) async => false),
            appInfoProvider.overrideWith(
              (ref) async =>
                  const AppVersionInfo(version: '1.4.31', buildNumber: '123'),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: screen,
          ),
        ),
      );
      // flutter_animate 반복 때문에 pumpAndSettle 대신 고정 프레임을 돌린다
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      // 화면 밖 항목은 스크롤해야 그려지므로 끝까지 내렸다가 되돌린다
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      while (position.pixels < position.maxScrollExtent) {
        position.jumpTo(
          (position.pixels + 300).clamp(0, position.maxScrollExtent),
        );
        await tester.pump();
      }
      position.jumpTo(0);
      await tester.pump(const Duration(milliseconds: 500));
    } finally {
      FlutterError.onError = originalOnError;
    }
    return errors;
  }

  group('넓은 화면(834dp)에서 본문은 600dp 안에 중앙 정렬되어야 한다', () {
    for (final screen in _screens) {
      testWidgets(screen.name, (tester) async {
        await pumpScreen(tester, screen.widget, size: const Size(834, 1194));

        final rect = tester.getRect(screen.content);
        expect(rect.width, lessThanOrEqualTo(600));
        expect(rect.center.dx, moreOrLessEquals(417, epsilon: 1));
      });
    }
  });

  group('본문을 좁혀도 가장자리에서 스크롤할 수 있어야 한다', () {
    testWidgets('설정', (tester) async {
      await pumpScreen(
        tester,
        const SettingsScreen(),
        size: const Size(834, 600),
      );
      final before = tester.getTopLeft(find.byType(AppInfoSection)).dy;

      await tester.dragFrom(const Offset(20, 400), const Offset(0, -150));
      await tester.pump();

      expect(
        tester.getTopLeft(find.byType(AppInfoSection)).dy,
        lessThan(before),
      );
    });
  });

  for (final width in const [280.0, 412.0, 834.0]) {
    testWidgets('${width.toInt()}dp에서 마음 달력의 마지막 주가 잘리지 않아야 한다', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const StatisticsScreen(),
        size: Size(width, 1400),
      );

      final calendar = tester.getRect(find.byType(PageView));
      final lastDay = tester.getRect(find.byType(DayCell).last);
      expect(find.byType(DayCell), findsNWidgets(42));
      expect(lastDay.bottom, lessThanOrEqualTo(calendar.bottom));
    });
  }

  testWidgets('280dp · 글자 2배에서 작성 버튼이 화면 안에 있어야 한다', (tester) async {
    await pumpScreen(
      tester,
      const DiaryListScreen(),
      size: const Size(280, 653),
      textScale: 2,
    );

    final button = tester.getRect(find.byType(WriteFab));
    expect(button.left, greaterThanOrEqualTo(0));
    expect(button.right, lessThanOrEqualTo(280));
  });

  for (final size in const [
    Size(280, 653),
    Size(320, 568),
    Size(360, 780),
    Size(834, 1194),
  ]) {
    for (final scale in const [1.0, 1.3, 2.0]) {
      group('${size.width.toInt()}dp · 글자 $scale배에서 넘치지 않아야 한다', () {
        for (final screen in _screens) {
          testWidgets(screen.name, (tester) async {
            final errors = await pumpScreen(
              tester,
              screen.widget,
              size: size,
              textScale: scale,
            );

            expect(errors, isEmpty);
            expect(screen.content, findsOneWidget);
          });
        }
      });
    }
  }
}
