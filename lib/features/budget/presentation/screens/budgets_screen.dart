import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../models/app_models.dart';
import '../../../../providers/app_providers.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetsAsync = ref.watch(budgetsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ngân sách'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddBudgetSheet(context, ref),
          ),
        ],
      ),
      body: budgetsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (budgets) => budgets.isEmpty
            ? _EmptyBudgets(onAdd: () => _showAddBudgetSheet(context, ref))
            : RefreshIndicator(
                onRefresh: () async => ref.read(budgetsProvider.notifier).load(),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    ...budgets.map((b) => _BudgetCard(budget: b,
                        onDelete: () => ref.read(budgetsProvider.notifier).delete(b.id))),
                  ],
                ),
              ),
      ),
    );
  }

  void _showAddBudgetSheet(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.read(categoriesNotifierProvider);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BudgetFormSheet(
        categories: categoriesAsync.valueOrNull ?? [],
        onSave: (data) => ref.read(budgetsProvider.notifier).create(data),
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final BudgetModel budget;
  final VoidCallback onDelete;
  const _BudgetCard({required this.budget, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = budget.isExceeded
        ? AppTheme.expense
        : budget.isWarning
            ? AppTheme.accent
            : AppTheme.income;
    final progress = (budget.percentageUsed / 100).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(budget.name,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    if (budget.categoryName != null)
                      Text(budget.categoryName!,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  budget.isExceeded ? 'Vượt mức' : '${budget.percentageUsed.toStringAsFixed(0)}%',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.expense),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: color.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Đã dùng: ${AppUtils.formatCurrency(budget.spentAmount)}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
              Text('Giới hạn: ${AppUtils.formatCurrency(budget.limitAmount)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            ],
          ),
          if (budget.isExceeded)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 14, color: AppTheme.expense),
                  const SizedBox(width: 4),
                  Text(
                    'Vượt ngân sách ${AppUtils.formatCurrency(budget.spentAmount - budget.limitAmount)}',
                    style: const TextStyle(fontSize: 11, color: AppTheme.expense, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyBudgets extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyBudgets({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 100, height: 100,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(Icons.account_balance_wallet_rounded, size: 50, color: AppTheme.primary),
          ),
          const SizedBox(height: 20),
          const Text('Chưa có ngân sách',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('Tạo ngân sách để kiểm soát chi tiêu',
              style: TextStyle(color: Colors.grey.shade500)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Tạo ngân sách'),
          ),
        ],
      ),
    );
  }
}

class _BudgetFormSheet extends StatefulWidget {
  final List<CategoryModel> categories;
  final Future<void> Function(Map<String, dynamic>) onSave;
  const _BudgetFormSheet({required this.categories, required this.onSave});

  @override
  State<_BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends State<_BudgetFormSheet> {
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  int? _selectedCategoryId;
  bool _isSaving = false;
  final now = DateTime.now();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 20, left: 20, right: 20,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          const Text('Tạo ngân sách',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Tên ngân sách'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Số tiền giới hạn (₫)'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int?>(
            initialValue: _selectedCategoryId,
            decoration: const InputDecoration(labelText: 'Danh mục (tuỳ chọn)'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Tất cả')),
              ...widget.categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
            ],
            onChanged: (v) => setState(() => _selectedCategoryId = v),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isSaving ? null : () async {
              if (_nameCtrl.text.isEmpty || _amountCtrl.text.isEmpty) return;
              setState(() => _isSaving = true);
              await widget.onSave({
                'name': _nameCtrl.text,
                'limitAmount': double.tryParse(_amountCtrl.text) ?? 0,
                'categoryId': _selectedCategoryId,
                'month': now.month,
                'year': now.year,
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: _isSaving
                ? const SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Tạo ngân sách'),
          ),
        ],
      ),
    );
  }
}
