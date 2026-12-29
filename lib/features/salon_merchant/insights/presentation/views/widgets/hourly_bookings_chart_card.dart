import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/insights/data/models/booking_bar_point.dart';

/// Smooth area chart card used for hour-by-hour booking trends.
///
/// Shows a single peak summary, a readable 9 AM–9 PM window (expanded when
/// bookings fall outside those hours), and a tappable marker with a tooltip.
class HourlyBookingsChartCard extends StatefulWidget {
  const HourlyBookingsChartCard({
    super.key,
    required this.title,
    required this.dateRangeLabel,
    required this.bars,
  });

  final String title;
  final String dateRangeLabel;
  final List<BookingBarPoint> bars;

  @override
  State<HourlyBookingsChartCard> createState() =>
      _HourlyBookingsChartCardState();
}

class _HourlyBookingsChartCardState extends State<HourlyBookingsChartCard> {
  int? _selectedIndex;

  @override
  void didUpdateWidget(covariant HourlyBookingsChartCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bars != widget.bars) {
      _selectedIndex = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final series = _HourlyChartSeries.fromBars(widget.bars);
    final hasData = series.hasData;
    final selectedIndex =
        (_selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < series.points.length)
        ? _selectedIndex!
        : series.peakIndex;

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColorConstants.border),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Text(
                widget.dateRangeLabel,
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ],
          ),
          if (!hasData)
            _HourlyChartEmptyState()
          else ...[
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppColorConstants.secondaryContainer,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                'Peak: ${series.points[series.peakIndex].label}',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.espresso,
                ),
              ),
            ),
            SizedBox(height: 6.h),
            SizedBox(
              height: 204.h,
              width: double.infinity,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final plotRect = Rect.fromLTRB(
                    32.w,
                    46.h,
                    constraints.maxWidth - 18.w,
                    (204.h) - 24.h,
                  );
                  final axisStyle = TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.textSecondary,
                  );
                  final tooltipStyle = TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  );
                  final selectedPoint = series.points[selectedIndex];
                  final selectedDx = series.dxFor(selectedPoint.x, plotRect);
                  final selectedDy = series.dyForCurve(selectedIndex, plotRect);
                  final tooltipText =
                      '${selectedPoint.label}: ${selectedPoint.value} '
                      '${selectedPoint.value == 1 ? 'booking' : 'bookings'}';
                  final tooltipMeasurer = TextPainter(
                    text: TextSpan(text: tooltipText, style: tooltipStyle),
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    textScaler: MediaQuery.textScalerOf(context),
                  )..layout();
                  final tooltipWidth = tooltipMeasurer.width + 20.w;
                  final tooltipHeight = tooltipMeasurer.height + 12.h;
                  final tooltipLeft = (selectedDx - tooltipWidth / 2)
                      .clamp(
                        2.0,
                        math.max(
                          2.0,
                          constraints.maxWidth - tooltipWidth - 2.0,
                        ),
                      )
                      .toDouble();
                  final tooltipTop = math.max(
                    0.0,
                    selectedDy - 9.r - 8.h - tooltipHeight,
                  );
                  final maxValue = series.maxValue.toDouble();
                  final yTicks = [
                    (y: plotRect.top, label: _formatAxisValue(maxValue)),
                    (
                      y: plotRect.center.dy,
                      label: _formatAxisValue(maxValue / 2),
                    ),
                    (y: plotRect.bottom, label: '0'),
                  ];
                  const xLabelWidth = 44.0;

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (details) {
                      final nearestIndex = series.nearestIndexToDx(
                        details.localPosition.dx,
                        plotRect.left,
                        plotRect.right,
                      );
                      setState(() {
                        _selectedIndex = nearestIndex;
                      });
                    },
                    child: Semantics(
                      label:
                          'Hourly bookings chart. Peak at ${series.points[series.peakIndex].label}. '
                          '$tooltipText.',
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _HourlyAreaChartPainter(
                                series: series,
                                selectedIndex: selectedIndex,
                                plotRect: plotRect,
                                gridColor: AppColorConstants.dividerWarm,
                              ),
                            ),
                          ),
                          for (final tick in yTicks)
                            Positioned(
                              left: 0,
                              width: plotRect.left - 6.w,
                              top: tick.y - 9.h,
                              child: Text(
                                tick.label,
                                textAlign: TextAlign.right,
                                maxLines: 1,
                                style: axisStyle,
                              ),
                            ),
                          for (final tick in series.xTicks)
                            Positioned(
                              left:
                                  (series.dxFor(tick.x, plotRect) -
                                          xLabelWidth.w / 2)
                                      .clamp(
                                        0.0,
                                        math.max(
                                          0.0,
                                          constraints.maxWidth - xLabelWidth.w,
                                        ),
                                      )
                                      .toDouble(),
                              top: plotRect.bottom + 8.h,
                              width: xLabelWidth.w,
                              child: Text(
                                tick.label,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                style: axisStyle,
                              ),
                            ),
                          Positioned(
                            left: tooltipLeft,
                            top: tooltipTop,
                            child: _HourlyTooltip(
                              text: tooltipText,
                              style: tooltipStyle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HourlyChartEmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 26.h),
      decoration: BoxDecoration(
        color: AppColorConstants.sandBackground,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColorConstants.dividerWarm),
      ),
      child: Column(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: const BoxDecoration(
              color: AppColorConstants.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.show_chart_rounded,
              size: 20.r,
              color: AppColorConstants.primary,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            'No bookings yet today',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFontSizes.body.sp,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.textPrimary,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Your hourly booking trend will appear here once bookings come in.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              height: 1.35,
              color: AppColorConstants.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _HourlyTooltip extends StatelessWidget {
  const _HourlyTooltip({required this.text, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: AppColorConstants.border.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.black.withValues(alpha: 0.10),
            blurRadius: 8.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      child: Text(text, maxLines: 1, style: style),
    );
  }
}

class _HourlyPoint {
  const _HourlyPoint({
    required this.x,
    required this.value,
    required this.label,
  });

  final double x;
  final int value;
  final String label;
}

class _HourlyTick {
  const _HourlyTick({required this.x, required this.label});

  final double x;
  final String label;
}

class _HourlyChartSeries {
  const _HourlyChartSeries({
    required this.points,
    required this.curveValues,
    required this.xTicks,
    required this.maxValue,
    required this.peakIndex,
  });

  final List<_HourlyPoint> points;

  /// Smoothed values used only for drawing the trend line. Tooltips and the
  /// peak badge always show the real booking counts from [points].
  final List<double> curveValues;
  final List<_HourlyTick> xTicks;
  final int maxValue;
  final int peakIndex;

  bool get hasData => points.isNotEmpty && maxValue > 0;

  double get minX => points.isEmpty ? 0 : points.first.x;
  double get maxX => points.isEmpty ? 0 : points.last.x;

  double dxFor(double x, Rect plotRect) {
    final span = maxX - minX;
    if (span <= 0) return plotRect.center.dx;
    return plotRect.left + ((x - minX) / span) * plotRect.width;
  }

  double dyForCurve(int index, Rect plotRect) {
    if (maxValue <= 0 || index < 0 || index >= curveValues.length) {
      return plotRect.bottom;
    }
    final ratio = (curveValues[index] / maxValue).clamp(0.0, 1.0);
    return plotRect.bottom - ratio * plotRect.height;
  }

  static List<double> _smoothValues(
    List<_HourlyPoint> points,
    int maxValue, {
    required double bandwidth,
  }) {
    if (points.isEmpty || maxValue <= 0) {
      return [for (final point in points) point.value.toDouble()];
    }
    if (points.length == 1) return [maxValue.toDouble()];

    final raw = List<double>.filled(points.length, 0);
    for (var i = 0; i < points.length; i++) {
      for (var j = 0; j < points.length; j++) {
        if (points[j].value == 0) continue;
        final distance = (points[i].x - points[j].x) / bandwidth;
        raw[i] += points[j].value * math.exp(-0.5 * distance * distance);
      }
    }
    final maxRaw = raw.reduce(math.max);
    if (maxRaw <= 0) return List<double>.filled(points.length, 0);
    final scale = maxValue / maxRaw;
    return [for (final value in raw) value * scale];
  }

  int nearestIndexToDx(double dx, double plotLeft, double plotRight) {
    final width = plotRight - plotLeft;
    final span = maxX - minX;
    if (width <= 0 || span <= 0) return peakIndex;

    var nearestIndex = 0;
    var nearestDistance = double.infinity;
    final rect = Rect.fromLTRB(plotLeft, 0, plotRight, 1);
    for (var i = 0; i < points.length; i++) {
      final px = dxFor(points[i].x, rect);
      final distance = (px - dx).abs();
      if (distance < nearestDistance) {
        nearestDistance = distance;
        nearestIndex = i;
      }
    }
    return nearestIndex;
  }

  static _HourlyChartSeries fromBars(List<BookingBarPoint> bars) {
    if (bars.isEmpty) {
      return const _HourlyChartSeries(
        points: [],
        curveValues: [],
        xTicks: [],
        maxValue: 0,
        peakIndex: 0,
      );
    }

    final parsedHours = <int?>[];
    for (final bar in bars) {
      parsedHours.add(_parseHourLabel(bar.label));
    }
    final canUseHours =
        parsedHours.any((hour) => hour != null) &&
        ![
          for (var i = 0; i < bars.length; i++)
            if (bars[i].value > 0) parsedHours[i],
        ].any((hour) => hour == null);

    if (canUseHours) {
      final activeHours = <int>[];
      for (var i = 0; i < bars.length; i++) {
        if (bars[i].value > 0) {
          activeHours.add(parsedHours[i]!);
        }
      }

      var startHour = 9;
      var endHour = 21;
      if (activeHours.isNotEmpty) {
        startHour = math.min(startHour, activeHours.reduce(math.min));
        endHour = math.max(endHour, activeHours.reduce(math.max));
      }
      startHour = startHour.clamp(0, 23);
      endHour = endHour.clamp(0, 23);
      if (endHour <= startHour) {
        startHour = 0;
        endHour = 23;
      }

      final valuesByHour = <int, int>{};
      for (var i = 0; i < bars.length; i++) {
        final hour = parsedHours[i];
        if (hour != null && hour >= startHour && hour <= endHour) {
          valuesByHour[hour] = (valuesByHour[hour] ?? 0) + bars[i].value;
        }
      }
      // Keep the curve anchored to both edges even when the API only returns
      // the hours that have bookings.
      valuesByHour.putIfAbsent(startHour, () => 0);
      valuesByHour.putIfAbsent(endHour, () => 0);

      final sortedHours = valuesByHour.keys.toList()..sort();
      final points = [
        for (final hour in sortedHours)
          _HourlyPoint(
            x: hour.toDouble(),
            value: valuesByHour[hour]!,
            label: _formatHourLabel(hour),
          ),
      ];
      final maxValue = points.fold<int>(
        0,
        (currentMax, point) => math.max(currentMax, point.value),
      );
      final peakIndex = maxValue == 0
          ? 0
          : points.indexWhere((point) => point.value == maxValue);

      return _HourlyChartSeries(
        points: points,
        curveValues: _smoothValues(points, maxValue, bandwidth: 2.2),
        xTicks: [
          for (final hour in _axisTickHours(startHour, endHour))
            _HourlyTick(x: hour.toDouble(), label: _formatHourLabel(hour)),
        ],
        maxValue: maxValue,
        peakIndex: peakIndex,
      );
    }

    // Fallback for unexpected labels: preserve the API order and label every
    // evenly spaced point with its original text.
    final points = [
      for (var i = 0; i < bars.length; i++)
        _HourlyPoint(
          x: i.toDouble(),
          value: bars[i].value,
          label: parsedHours[i] != null
              ? _formatHourLabel(parsedHours[i]!)
              : bars[i].label,
        ),
    ];
    final maxValue = points.fold<int>(
      0,
      (currentMax, point) => math.max(currentMax, point.value),
    );
    final peakIndex = maxValue == 0
        ? 0
        : points.indexWhere((point) => point.value == maxValue);
    final tickIndices = <int>{};
    if (points.length == 1) {
      tickIndices.add(0);
    } else {
      final tickCount = math.min(5, points.length);
      for (var i = 0; i < tickCount; i++) {
        tickIndices.add((i * (points.length - 1) / (tickCount - 1)).round());
      }
    }
    return _HourlyChartSeries(
      points: points,
      curveValues: _smoothValues(points, maxValue, bandwidth: 0.9),
      xTicks: [
        for (final index in (tickIndices.toList()..sort()))
          _HourlyTick(x: index.toDouble(), label: points[index].label),
      ],
      maxValue: maxValue,
      peakIndex: peakIndex,
    );
  }
}

final RegExp _hourWithPeriod = RegExp(
  r'^(\d{1,2})(?::\d{2})?\s*([ap])\.?m?\.?$',
  caseSensitive: false,
);
final RegExp _leadingHour = RegExp(r'^(\d{1,2})');

int? _parseHourLabel(String rawLabel) {
  final label = rawLabel.trim().toLowerCase();
  final withPeriod = _hourWithPeriod.firstMatch(label);
  if (withPeriod != null) {
    var hour = int.parse(withPeriod.group(1)!);
    if (hour > 12) return null;
    final isPm = withPeriod.group(2) == 'p';
    if (isPm && hour != 12) hour += 12;
    if (!isPm && hour == 12) hour = 0;
    return hour;
  }

  final leading = _leadingHour.firstMatch(label);
  if (leading == null) return null;
  final hour = int.parse(leading.group(1)!);
  return hour >= 0 && hour <= 23 ? hour : null;
}

String _formatHourLabel(int hour) {
  final normalised = hour % 24;
  final period = normalised >= 12 ? 'PM' : 'AM';
  final hour12 = normalised % 12 == 0 ? 12 : normalised % 12;
  return '$hour12 $period';
}

List<int> _axisTickHours(int startHour, int endHour) {
  final span = endHour - startHour;
  if (span <= 0) return [startHour];
  if (startHour == 9 && endHour == 21) {
    return const [9, 12, 15, 18, 21];
  }
  final tickCount = span < 4 ? span + 1 : 5;
  final ticks = <int>{};
  for (var i = 0; i < tickCount; i++) {
    ticks.add((startHour + span * i / (tickCount - 1)).round());
  }
  return ticks.toList()..sort();
}

String _formatAxisValue(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(1);
}

class _HourlyAreaChartPainter extends CustomPainter {
  const _HourlyAreaChartPainter({
    required this.series,
    required this.selectedIndex,
    required this.plotRect,
    required this.gridColor,
  });

  final _HourlyChartSeries series;
  final int selectedIndex;
  final Rect plotRect;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final points = series.points;
    if (points.isEmpty || series.maxValue <= 0) return;

    final offsets = [
      for (var i = 0; i < points.length; i++)
        Offset(
          series.dxFor(points[i].x, plotRect),
          series.dyForCurve(i, plotRect),
        ),
    ];

    _paintGrid(canvas);
    _paintAreaAndCurve(canvas, offsets);
    _paintSelection(canvas, offsets);
  }

  void _paintGrid(Canvas canvas) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1.r;

    for (final y in [plotRect.top, plotRect.center.dy, plotRect.bottom]) {
      canvas.drawLine(
        Offset(plotRect.left, y),
        Offset(plotRect.right, y),
        gridPaint,
      );
    }
  }

  void _paintAreaAndCurve(Canvas canvas, List<Offset> offsets) {
    if (offsets.length == 1) {
      final areaPath = Path()
        ..moveTo(offsets.first.dx, plotRect.bottom)
        ..lineTo(offsets.first.dx, offsets.first.dy)
        ..lineTo(offsets.first.dx, plotRect.bottom)
        ..close();
      canvas.drawPath(
        areaPath,
        Paint()..color = AppColorConstants.primary.withValues(alpha: 0.04),
      );
      canvas.drawCircle(
        offsets.first,
        2.5.r,
        Paint()..color = AppColorConstants.primary,
      );
      return;
    }

    final tangents = _monotoneTangents(offsets);
    final curvePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (var i = 0; i < offsets.length - 1; i++) {
      final p0 = offsets[i];
      final p1 = offsets[i + 1];
      final dx = p1.dx - p0.dx;
      final cp1 = Offset(p0.dx + dx / 3, p0.dy + tangents[i] * dx / 3);
      final cp2 = Offset(p1.dx - dx / 3, p1.dy - tangents[i + 1] * dx / 3);
      curvePath.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p1.dx, p1.dy);
    }

    final areaPath = Path.from(curvePath)
      ..lineTo(offsets.last.dx, plotRect.bottom)
      ..lineTo(offsets.first.dx, plotRect.bottom)
      ..close();
    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColorConstants.primary.withValues(alpha: 0.30),
          AppColorConstants.primary.withValues(alpha: 0.02),
        ],
      ).createShader(plotRect);
    canvas.drawPath(areaPath, areaPaint);

    final strokePaint = Paint()
      ..color = AppColorConstants.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6.r
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(curvePath, strokePaint);
  }

  List<double> _monotoneTangents(List<Offset> offsets) {
    final count = offsets.length;
    if (count == 2) {
      final slope =
          (offsets[1].dy - offsets[0].dy) / (offsets[1].dx - offsets[0].dx);
      return [slope, slope];
    }

    final dx = List<double>.generate(
      count - 1,
      (i) => offsets[i + 1].dx - offsets[i].dx,
    );
    final slopes = List<double>.generate(
      count - 1,
      (i) => (offsets[i + 1].dy - offsets[i].dy) / dx[i],
    );
    final tangents = List<double>.filled(count, 0);
    tangents[0] = slopes[0];
    tangents[count - 1] = slopes[count - 2];

    for (var i = 1; i < count - 1; i++) {
      final previous = slopes[i - 1];
      final next = slopes[i];
      if (previous == 0 || next == 0 || previous.sign != next.sign) {
        tangents[i] = 0;
      } else {
        final w1 = 2 * dx[i] + dx[i - 1];
        final w2 = dx[i] + 2 * dx[i - 1];
        tangents[i] = (w1 + w2) / (w1 / previous + w2 / next);
      }
    }
    return tangents;
  }

  void _paintSelection(Canvas canvas, List<Offset> offsets) {
    final index = selectedIndex.clamp(0, offsets.length - 1);
    final selected = offsets[index];

    _drawDashedVerticalLine(
      canvas,
      Offset(selected.dx, selected.dy),
      Offset(selected.dx, plotRect.bottom),
    );

    canvas.drawCircle(
      selected,
      9.r,
      Paint()..color = AppColorConstants.primary.withValues(alpha: 0.14),
    );
    canvas.drawCircle(
      selected,
      5.5.r,
      Paint()..color = AppColorConstants.cardSurface,
    );
    canvas.drawCircle(
      selected,
      5.5.r,
      Paint()
        ..color = AppColorConstants.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6.r,
    );
  }

  void _drawDashedVerticalLine(Canvas canvas, Offset from, Offset to) {
    if (to.dy <= from.dy) return;
    final paint = Paint()
      ..color = AppColorConstants.primary.withValues(alpha: 0.35)
      ..strokeWidth = 1.2.r
      ..strokeCap = StrokeCap.round;
    final dashLength = 4.r;
    final gapLength = 4.r;
    var y = from.dy;
    while (y < to.dy) {
      final endY = math.min(y + dashLength, to.dy);
      canvas.drawLine(Offset(from.dx, y), Offset(from.dx, endY), paint);
      y += dashLength + gapLength;
    }
  }

  @override
  bool shouldRepaint(covariant _HourlyAreaChartPainter oldDelegate) {
    return oldDelegate.series != series ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.plotRect != plotRect ||
        oldDelegate.gridColor != gridColor;
  }
}
