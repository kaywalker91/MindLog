import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindlog/core/utils/responsive_utils.dart';

/// 지정한 너비의 화면에서 [read]를 실행한 값을 돌려준다.
Future<T> _readAt<T>(
  WidgetTester tester,
  double width,
  T Function(BuildContext context) read,
) async {
  late T value;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(size: Size(width, 800)),
      child: Builder(
        builder: (context) {
          value = read(context);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return value;
}

void main() {
  group('ResponsiveUtils.contentSidePadding', () {
    const cases = <(double, double)>[
      (280, 12), // 초소형: 여백을 줄여 본문 폭 확보
      (359, 12),
      (360, 16), // 일반 휴대폰: 기본 여백 유지
      (600, 16),
      (834, 133), // 넓은 화면: 본문 600 중앙 정렬 (117 + 16)
    ];
    for (final (width, expected) in cases) {
      testWidgets('너비 ${width.toInt()}dp에서 좌우 여백은 $expected이어야 한다', (
        tester,
      ) async {
        final padding = await _readAt(
          tester,
          width,
          ResponsiveUtils.contentSidePadding,
        );

        expect(padding, expected);
      });
    }
  });

  testWidgets('scrollPadding은 넓은 화면에서 본문을 600dp 안에 중앙 정렬해야 한다', (tester) async {
    final padding = await _readAt(
      tester,
      834,
      (context) => ResponsiveUtils.scrollPadding(context),
    );

    expect(padding.left, 137); // 117 + 기본 20
    expect(padding.right, 137);
  });
}
