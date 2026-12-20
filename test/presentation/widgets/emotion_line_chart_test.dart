import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindlog/core/theme/app_theme.dart';
import 'package:mindlog/core/utils/date_formatter.dart';
import 'package:mindlog/domain/entities/statistics.dart';
import 'package:mindlog/presentation/widgets/emotion_line_chart.dart';

import '../../fixtures/statistics_fixtures.dart';

void main() {
  // 카드 안쪽 여백. 날짜가 이보다 더 나가면 카드 테두리를 넘는다
  const cardPadding = 16.0;

  Future<List<Rect>> pumpDateLabels(
    WidgetTester tester, {
    required double width,
    required double textScale,
    required List<DailyEmotion> emotions,
  }) async {
    tester.view.physicalSize = const Size(900, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                child: EmotionLineChart(
                  dailyEmotions: emotions,
                  period: StatisticsPeriod.week,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final rects = [
      for (final element in find.textContaining('/').evaluate())
        tester.getRect(find.byWidget(element.widget)),
    ]..sort((a, b) => a.left.compareTo(b.left));
    return rects;
  }

  for (final days in const [7, 14, 30]) {
    final emotions = StatisticsFixtures.dailyEmotions(days: days);
    for (final width in const [216.0, 348.0, 536.0]) {
      for (final scale in const [1.0, 1.3, 2.0]) {
        testWidgets(
          '$days일 · ${width.toInt()}dp · 글자 $scale배에서 날짜가 겹치지 않아야 한다',
          (tester) async {
            final rects = await pumpDateLabels(
              tester,
              width: width,
              textScale: scale,
              emotions: emotions,
            );
            final chart = tester.getRect(find.byType(EmotionLineChart));

            expect(rects, isNotEmpty);
            for (var i = 1; i < rects.length; i++) {
              expect(rects[i].left, greaterThan(rects[i - 1].right));
            }
            expect(
              rects.last.right,
              lessThanOrEqualTo(chart.right + cardPadding),
            );
            expect(rects.last.bottom, lessThanOrEqualTo(chart.bottom));
          },
        );
      }
    }
  }

  testWidgets('자리가 충분하면 7일의 날짜를 모두 보여줘야 한다', (tester) async {
    final rects = await pumpDateLabels(
      tester,
      width: 536,
      textScale: 1,
      emotions: StatisticsFixtures.dailyEmotions(days: 7),
    );
    expect(rects, hasLength(7));
  });

  testWidgets('날짜를 줄여도 가장 최근 날짜는 남아야 한다', (tester) async {
    final emotions = StatisticsFixtures.dailyEmotions(days: 7);
    await pumpDateLabels(tester, width: 216, textScale: 2, emotions: emotions);

    expect(
      find.text(DateFormatter.formatChartShort(emotions.first.date)),
      findsOneWidget,
    );
  });
}
