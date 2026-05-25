import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../providers/app_providers.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});
  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê'),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [Tab(text: 'Tổng quan'), Tab(text: 'Danh mục')],
          labelColor: AppTheme.primary,
          indicatorColor: AppTheme.primary,
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: const [
          _OverviewTab(),
          _CategoryTab(),
        ],
      ),
    );
  }
}

class _OverviewTab extends ConsumerWidget {
  const _OverviewTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monthlyAsync = ref.watch(monthlyStatsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return monthlyAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(e.toString())),
      data: (months) {
        final totalIncome = months.fold<double>(0, (s, m) => s + m.totalIncome);
        final totalExpense = months.fold<double>(0, (s, m) => s + m.totalExpense);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Summary cards
              Row(
                children: [
                  _SummaryCard(label: 'Tổng thu', amount: totalIncome, color: AppTheme.income),
                  const SizedBox(width: 12),
                  _SummaryCard(label: 'Tổng chi', amount: totalExpense, color: AppTheme.expense),
                ],
              ),
              const SizedBox(height: 20),
              // Line chart
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.cardDark : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Xu hướng 6 tháng',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 200,
                      child: LineChart(
                        LineChartData(
                          lineBarsData: [
                            LineChartBarData(
                              spots: months.asMap().entries
                                  .map((e) => FlSpot(e.key.toDouble(), e.value.totalIncome))
                                  .toList(),
                              isCurved: true,
                              color: AppTheme.income,
                              barWidth: 3,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: AppTheme.income.withValues(alpha: 0.1),
                              ),
                            ),
                            LineChartBarData(
                              spots: months.asMap().entries
                                  .map((e) => FlSpot(e.key.toDouble(), e.value.totalExpense))
                                  .toList(),
                              isCurved: true,
                              color: AppTheme.expense,
                              barWidth: 3,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: AppTheme.expense.withValues(alpha: 0.1),
                              ),
                            ),
                          ],
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, _) {
                                  final i = v.toInt();
                                  if (i >= 0 && i < months.length) {
                                    return Text(months[i].label,
                                        style: TextStyle(fontSize: 10, color: Colors.grey.shade500));
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                            ),
                          ),
                          gridData: FlGridData(
                            show: true, drawVerticalLine: false,
                            getDrawingHorizontalLine: (_) => FlLine(color: Colors.grey.withValues(alpha: 0.1)),
                          ),
                          borderData: FlBorderData(show: false),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Monthly table
              Container(
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.cardDark : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12)],
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(child: Text('Tháng', style: TextStyle(color: Colors.grey.shade500, fontSize: 12))),
                          const Expanded(child: Text('Thu', style: TextStyle(color: AppTheme.income, fontSize: 12))),
                          const Expanded(child: Text('Chi', style: TextStyle(color: AppTheme.expense, fontSize: 12))),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    ...months.map((m) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(child: Text('T${m.month}/${m.year}', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13))),
                          Expanded(child: Text(AppUtils.formatCompact(m.totalIncome),
                              style: const TextStyle(color: AppTheme.income, fontSize: 13, fontWeight: FontWeight.w600))),
                          Expanded(child: Text(AppUtils.formatCompact(m.totalExpense),
                              style: const TextStyle(color: AppTheme.expense, fontSize: 13, fontWeight: FontWeight.w600))),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  const _SummaryCard({required this.label, required this.amount, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            const SizedBox(height: 8),
            Text(AppUtils.formatCompact(amount),
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }
}

class _CategoryTab extends ConsumerStatefulWidget {
  const _CategoryTab();
  @override
  ConsumerState<_CategoryTab> createState() => _CategoryTabState();
}

class _CategoryTabState extends ConsumerState<_CategoryTab> {
  String _type = 'Expense';

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(categoryStatsProvider(_type));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _TypeChip(label: 'Chi tiêu', selected: _type == 'Expense',
                  onTap: () => setState(() => _type = 'Expense')),
              const SizedBox(width: 10),
              _TypeChip(label: 'Thu nhập', selected: _type == 'Income',
                  color: AppTheme.income, onTap: () => setState(() => _type = 'Income')),
            ],
          ),
        ),
        Expanded(
          child: statsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(e.toString())),
            data: (stats) {
              if (stats.isEmpty) {
                return const Center(child: Text('Không có dữ liệu', style: TextStyle(color: Colors.grey)));
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    SizedBox(
                      height: 220,
                      child: PieChart(
                        PieChartData(
                          sections: stats.map((s) => PieChartSectionData(
                            value: s.percentage,
                            color: Color(s.colorValue),
                            title: '${s.percentage.toStringAsFixed(0)}%',
                            titleStyle: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold),
                            radius: 80,
                          )).toList(),
                          sectionsSpace: 3,
                          centerSpaceRadius: 40,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ...stats.map((s) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.cardDark : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 12, height: 12,
                            decoration: BoxDecoration(
                              color: Color(s.colorValue),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Text(s.categoryName,
                              style: const TextStyle(fontWeight: FontWeight.w500))),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(AppUtils.formatCurrency(s.totalAmount),
                                  style: TextStyle(fontWeight: FontWeight.w700,
                                      color: _type == 'Income' ? AppTheme.income : AppTheme.expense)),
                              Text('${s.percentage.toStringAsFixed(1)}%',
                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                            ],
                          ),
                        ],
                      ),
                    )),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;
  const _TypeChip({required this.label, required this.selected, this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.expense;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c : c.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                color: selected ? Colors.white : c)),
      ),
    );
  }
}
