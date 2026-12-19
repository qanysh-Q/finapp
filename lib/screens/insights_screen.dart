import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaction.dart';
import '../providers/finance_provider.dart';
import '../widgets/finapp_logo.dart';
import '../widgets/remote_photo.dart';

enum _Period { week, month, year }

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  _Period _period = _Period.month;

  static const _chartColors = [
    Color(0xFF55E5E2),
    Color(0xFFFFCE57),
    Color(0xFFFF655D),
    Color(0xFF9FE56E),
    Color(0xFF7CBEFF),
    Color(0xFFBCA8FF),
    Color(0xFFFC9B62),
  ];

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final now = DateTime.now();
    final start = switch (_period) {
      _Period.week => DateUtils.dateOnly(now).subtract(const Duration(days: 6)),
      _Period.month => DateTime(now.year, now.month),
      _Period.year => DateTime(now.year),
    };
    final rows = finance.transactions
        .where((item) => !item.date.isBefore(start))
        .toList();
    final incomes = rows
        .where((item) => item.isIncome)
        .fold(0.0, (sum, item) => sum + item.amount);
    final expenses = rows
        .where((item) => !item.isIncome)
        .fold(0.0, (sum, item) => sum + item.amount);
    final byCategory = <String, double>{};
    for (final row in rows.where((item) => !item.isIncome)) {
      byCategory.update(
        row.category,
        (value) => value + row.amount,
        ifAbsent: () => row.amount,
      );
    }
    final categories = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final daily = List<double>.generate(7, (index) {
      final date = DateUtils.dateOnly(now).subtract(Duration(days: 6 - index));
      return rows
          .where(
            (item) => !item.isIncome && DateUtils.isSameDay(item.date, date),
          )
          .fold(0.0, (sum, item) => sum + item.amount);
    });
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Статистика'),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final side = math.max(18.0, (constraints.maxWidth - 780) / 2);
          return ListView(
            padding: EdgeInsets.fromLTRB(side, 4, side, 110),
            children: [
              _PeriodSelector(
                value: _period,
                onChanged: (period) => setState(() => _period = period),
              ),
              const SizedBox(height: 14),
              _OverviewCard(
                total: expenses,
                budget: FinanceProvider.monthlyBudget,
                period: _period,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.arrow_upward_rounded,
                      label: 'Доходы',
                      amount: incomes,
                      color: const Color(0xFF55E5E2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.arrow_downward_rounded,
                      label: 'Расходы',
                      amount: expenses,
                      color: const Color(0xFFFFCE57),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _Panel(
                title: 'Расходы за 7 дней',
                trailing: const Icon(
                  Icons.auto_graph_rounded,
                  color: Color(0xFF55E5E2),
                ),
                child: SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _WeekBars(
                      daily,
                      _chartColors.first,
                      theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _Panel(
                title: 'Куда уходят деньги',
                trailing: Text(
                  '${categories.length} катег.',
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
                child: categories.isEmpty
                    ? const _EmptyChart()
                    : Column(
                        children: [
                          SizedBox(
                            height: 195,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CustomPaint(
                                  size: const Size(195, 195),
                                  painter: _DonutChart(
                                    categories
                                        .map((entry) => entry.value)
                                        .toList(),
                                    _chartColors,
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'ИТОГО',
                                      style: TextStyle(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                        fontSize: 9,
                                        letterSpacing: 1.2,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _shortMoney(expenses),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 17,
                                      ),
                                    ),
                                    Text(
                                      'тг',
                                      style: TextStyle(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 9),
                          for (var i = 0; i < categories.length; i++)
                            _CategoryLegend(
                              name: categories[i].key,
                              amount: categories[i].value,
                              share: expenses == 0
                                  ? 0
                                  : categories[i].value / expenses,
                              color: _chartColors[i % _chartColors.length],
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 13),
              _InsightNote(
                text:
                    expenses > FinanceProvider.monthlyBudget &&
                        _period == _Period.month
                    ? 'Бюджет превышен. Проверь категории с самым большим сектором.'
                    : 'Хороший обзор помогает замечать траты до конца месяца.',
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const FinAppLogo(size: 25),
                  const SizedBox(width: 8),
                  Text(
                    'Отчёт экипажа',
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 10,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

String _shortMoney(double amount) {
  if (amount >= 1000000) return '${(amount / 1000000).toStringAsFixed(1)}м';
  if (amount >= 10000) return '${(amount / 1000).toStringAsFixed(0)}к';
  return amount.toStringAsFixed(0);
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.value, required this.onChanged});
  final _Period value;
  final ValueChanged<_Period> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<_Period>(
    showSelectedIcon: false,
    segments: const [
      ButtonSegment(value: _Period.week, label: Text('Неделя')),
      ButtonSegment(value: _Period.month, label: Text('Месяц')),
      ButtonSegment(value: _Period.year, label: Text('Год')),
    ],
    selected: {value},
    onSelectionChanged: (value) => onChanged(value.first),
  );
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.total,
    required this.budget,
    required this.period,
  });
  final double total;
  final double budget;
  final _Period period;

  @override
  Widget build(BuildContext context) {
    final target = switch (period) {
      _Period.week => budget / 4.33,
      _Period.month => budget,
      _Period.year => budget * 12,
    };
    final progress = (total / target).clamp(0.0, 1.0);
    final label = switch (period) {
      _Period.week => 'ЗА 7 ДНЕЙ',
      _Period.month => 'ЗА ЭТОТ МЕСЯЦ',
      _Period.year => 'ЗА ЭТОТ ГОД',
    };
    final targetLabel = switch (period) {
      _Period.week => 'недельного ориентира',
      _Period.month => 'месячного ориентира',
      _Period.year => 'годового ориентира',
    };
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        image: remoteDecoration(
          context,
          'nebula_field',
          fit: BoxFit.cover,
          colorFilter: const ColorFilter.mode(
            Color(0x99030A14),
            BlendMode.darken,
          ),
        ),
        gradient: const LinearGradient(
          colors: [Color(0xCC0B2133), Color(0xF006101D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: const Color(0xFF55E5E2).withValues(alpha: .22),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF55E5E2).withValues(alpha: .08),
            blurRadius: 24,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 9,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.radar_rounded,
                color: Color(0xFF55E5E2),
                size: 21,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${total.toStringAsFixed(0)} тг',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
              letterSpacing: -.7,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: .17),
              color: const Color(0xFF55E5E2),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '${(progress * 100).round()}% от $targetLabel ${target.toStringAsFixed(0)} тг',
            style: const TextStyle(color: Colors.white70, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.amount,
    required this.color,
  });
  final IconData icon;
  final String label;
  final double amount;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xE9121D2C),
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: color.withValues(alpha: .22)),
    ),
    child: Row(
      children: [
        Container(
          width: 35,
          height: 35,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .13),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 19, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.white60, fontSize: 10),
              ),
              const SizedBox(height: 3),
              FittedBox(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${amount.toStringAsFixed(0)} тг',
                  style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.trailing,
    required this.child,
  });
  final String title;
  final Widget trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
    decoration: BoxDecoration(
      color: const Color(0xE9121D2C),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white.withValues(alpha: .07)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
            trailing,
          ],
        ),
        const SizedBox(height: 15),
        child,
      ],
    ),
  );
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 22),
    child: Row(
      children: [
        const Text('🧑‍🚀', style: TextStyle(fontSize: 25)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'В этом периоде пока тихо. Добавь первую операцию, чтобы заполнить карту.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}

class _CategoryLegend extends StatelessWidget {
  const _CategoryLegend({
    required this.name,
    required this.amount,
    required this.share,
    required this.color,
  });
  final String name;
  final double amount;
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: .4), blurRadius: 7),
            ],
          ),
        ),
        const SizedBox(width: 9),
        Text(
          TransactionCategories.iconFor(name),
          style: const TextStyle(fontSize: 15),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          '${(share * 100).round()}%',
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '${amount.toStringAsFixed(0)} тг',
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _InsightNote extends StatelessWidget {
  const _InsightNote({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: const Color(0x5535C9D8),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0x5535C9D8)),
    ),
    child: Row(
      children: [
        const Icon(Icons.lightbulb_circle_rounded, color: Color(0xFF55E5E2)),
        const SizedBox(width: 9),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 11, height: 1.4)),
        ),
      ],
    ),
  );
}

class _DonutChart extends CustomPainter {
  _DonutChart(this.values, this.colors);
  final List<double> values;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold(0.0, (sum, value) => sum + value);
    if (total <= 0) return;
    final width = math.min(size.width, size.height);
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: width * .82,
      height: width * .82,
    );
    final base = Paint()
      ..color = const Color(0xFF273346)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * math.pi * 2;
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        rect,
        start + .018,
        math.max(0, sweep - .036),
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChart oldDelegate) =>
      oldDelegate.values != values || oldDelegate.colors != colors;
}

class _WeekBars extends CustomPainter {
  _WeekBars(this.values, this.color, this.labelColor);
  final List<double> values;
  final Color color;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 8.0;
    const bottom = 22.0;
    final chartHeight = size.height - top - bottom;
    final maxValue = values.fold(0.0, math.max).clamp(1.0, double.infinity);
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: .07)
      ..strokeWidth = 1;
    for (var line = 0; line < 3; line++) {
      final y = top + chartHeight * line / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    const labels = ['пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'вс'];
    final slot = size.width / 7;
    for (var index = 0; index < 7; index++) {
      final date = DateUtils.dateOnly(DateTime.now())
          .subtract(Duration(days: 6 - index));
      final weekday = labels[date.weekday - 1];
      final value = values[index];
      final barHeight = chartHeight * value / maxValue;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          slot * index + slot * .22,
          top + chartHeight - barHeight,
          slot * .56,
          math.max(4, barHeight),
        ),
        const Radius.circular(7),
      );
      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color, color.withValues(alpha: .2)],
        ).createShader(rect.outerRect);
      canvas.drawRRect(rect, paint);
      final text = TextPainter(
        text: TextSpan(
          text: weekday,
          style: TextStyle(color: labelColor, fontSize: 9),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(
        canvas,
        Offset(slot * index + (slot - text.width) / 2, size.height - 15),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeekBars oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}
