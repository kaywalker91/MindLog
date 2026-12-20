import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../core/theme/statistics_theme_tokens.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/entities/statistics.dart';

/// 감정 점수 라인 차트 위젯 (하늘색 단일 색조)
class EmotionLineChart extends StatelessWidget {
  static const double _leftAxisWidth = 28;
  static const double _labelSpace = 8;
  static const double _labelGap = 4;

  /// 마지막 날짜가 카드 안쪽 여백으로 나가도 되는 한도
  static const double _maxLabelOverhang = 16;

  final List<DailyEmotion> dailyEmotions;
  final StatisticsPeriod period;

  const EmotionLineChart({
    super.key,
    required this.dailyEmotions,
    required this.period,
  });

  @override
  Widget build(BuildContext context) {
    if (dailyEmotions.isEmpty) {
      return _buildEmptyState(context);
    }

    // Repository에서 이미 최신순 정렬됨 → 역순으로 변환 (복사+정렬 제거)
    final sortedEmotions = dailyEmotions.reversed.toList();

    return LayoutBuilder(
      builder: (context, constraints) => _buildChart(
        context,
        sortedEmotions: sortedEmotions,
        chartWidth: constraints.maxWidth - _leftAxisWidth,
      ),
    );
  }

  Widget _buildChart(
    BuildContext context, {
    required List<DailyEmotion> sortedEmotions,
    required double chartWidth,
  }) {
    final statsTokens = StatisticsThemeTokens.of(context);
    final chartAccent = statsTokens.primaryStrong;
    final axisColor = statsTokens.textSecondary;
    final gridColor = statsTokens.chartGrid;

    final lastIndex = sortedEmotions.length - 1;
    final labelStyle = TextStyle(color: axisColor, fontSize: 10);
    final labelSize = _measureLabel(context, labelStyle);
    final keepLastInside = labelSize.width / 2 > _maxLabelOverhang;
    final labelInterval = _calculateInterval(
      sortedEmotions.length,
      chartWidth: chartWidth,
      // 마지막 날짜를 안쪽으로 당기면 앞 날짜와의 간격이 반 칸 줄어든다
      labelWidth: labelSize.width * (keepLastInside ? 1.5 : 1),
    );

    // RepaintBoundary: fl_chart의 CustomPaint가 상위 위젯 rebuild 시 불필요하게 repaint되는 것 방지
    return RepaintBoundary(
      child: SizedBox(
        height: 200,
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 2,
              getDrawingHorizontalLine: (value) {
                return FlLine(color: gridColor, strokeWidth: 1);
              },
            ),
            titlesData: FlTitlesData(
              show: true,
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: math.max(30, labelSize.height + _labelSpace),
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    // 최근 날짜부터 거꾸로 세어 마지막 날짜가 항상 남게 한다
                    if (index < 0 ||
                        index > lastIndex ||
                        (lastIndex - index) % labelInterval != 0) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: _labelSpace,
                      fitInside: SideTitleFitInsideData.fromTitleMeta(
                        meta,
                        enabled: keepLastInside && index == lastIndex,
                        distanceFromEdge: 0,
                      ),
                      child: Text(
                        DateFormatter.formatChartShort(
                          sortedEmotions[index].date,
                        ),
                        style: labelStyle,
                      ),
                    );
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 2,
                  reservedSize: _leftAxisWidth,
                  getTitlesWidget: (value, meta) {
                    if (value == 0 || value > 10) {
                      return const SizedBox.shrink();
                    }
                    return Text(
                      value.toInt().toString(),
                      style: TextStyle(
                        color: axisColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            minX: 0,
            maxX: (sortedEmotions.length - 1).toDouble(),
            minY: 0,
            maxY: 10,
            lineBarsData: [
              LineChartBarData(
                spots: sortedEmotions.asMap().entries.map((entry) {
                  return FlSpot(entry.key.toDouble(), entry.value.averageScore);
                }).toList(),
                isCurved: true,
                curveSmoothness: 0.3,
                color: chartAccent,
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: FlDotData(
                  show: sortedEmotions.length <= 14,
                  getDotPainter: (spot, percent, bar, index) {
                    return FlDotCirclePainter(
                      radius: 4,
                      color: chartAccent,
                      strokeWidth: 2,
                      strokeColor: statsTokens.cardBackground,
                    );
                  },
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      chartAccent.withValues(alpha: 0.3),
                      chartAccent.withValues(alpha: 0.0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
            lineTouchData: LineTouchData(
              enabled: true,
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (touchedSpot) =>
                    statsTokens.chartTooltipBackground,
                tooltipRoundedRadius: 8,
                getTooltipItems: (touchedSpots) {
                  return touchedSpots.map((spot) {
                    final index = spot.x.toInt();
                    if (index >= 0 && index < sortedEmotions.length) {
                      final emotion = sortedEmotions[index];
                      return LineTooltipItem(
                        '${DateFormatter.formatChartTooltip(emotion.date)}\n'
                        '평균 ${emotion.averageScore.toStringAsFixed(1)}점',
                        TextStyle(
                          color: statsTokens.chartTooltipForeground,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    }
                    return null;
                  }).toList();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final statsTokens = StatisticsThemeTokens.of(context);

    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.show_chart, size: 48, color: statsTokens.textSecondary),
            const SizedBox(height: 12),
            Text(
              '아직 분석된 일기가 없어요',
              style: TextStyle(
                color: statsTokens.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              '일기를 작성하면 감정 추이를 볼 수 있어요',
              style: TextStyle(
                color: statsTokens.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// 가장 긴 날짜(12/30)가 현재 글자 크기에서 차지하는 자리
  Size _measureLabel(BuildContext context, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(
        text: DateFormatter.formatChartShort(DateTime(2000, 12, 30)),
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final size = painter.size;
    painter.dispose();
    return size;
  }

  /// 기간별 기본 간격을 쓰되, 날짜가 겹치면 겹치지 않을 만큼 넓힌다
  int _calculateInterval(
    int dataLength, {
    required double chartWidth,
    required double labelWidth,
  }) {
    final base = switch (dataLength) {
      <= 7 => 1,
      <= 14 => 2,
      <= 30 => 5,
      _ => 7,
    };
    if (dataLength < 2 || chartWidth <= 0) return base;

    final pointGap = chartWidth / (dataLength - 1);
    return math.max(base, ((labelWidth + _labelGap) / pointGap).ceil());
  }
}
