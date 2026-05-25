import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../models/app_models.dart';
import '../../../../providers/app_providers.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() =>
      _TransactionsScreenState();
}

class _TransactionsScreenState
    extends ConsumerState<TransactionsScreen> {
  final _searchCtrl = TextEditingController();

  String? _selectedType;
  DateTime? _fromDate;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(transactionsProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applyFilter() {
    ref.read(transactionsProvider.notifier).load(
          TransactionFilter(
            search:
                _searchCtrl.text.isEmpty ? null : _searchCtrl.text,
            type: _selectedType,
            fromDate: _fromDate,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final transAsync = ref.watch(transactionsProvider);

    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Giao dịch'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.go('/transactions/add'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm giao dịch...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                    ),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear_rounded,
                              size: 18,
                            ),
                            onPressed: () {
                              _searchCtrl.clear();
                              _applyFilter();
                            },
                          )
                        : null,
                    contentPadding:
                        const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 16,
                    ),
                  ),
                  onChanged: (_) => _applyFilter(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _FilterChip(
                      label: 'Tất cả',
                      selected: _selectedType == null,
                      onTap: () => setState(() {
                        _selectedType = null;
                        _applyFilter();
                      }),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Thu',
                      selected: _selectedType == 'Income',
                      color: AppTheme.income,
                      onTap: () => setState(() {
                        _selectedType = 'Income';
                        _applyFilter();
                      }),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Chi',
                      selected: _selectedType == 'Expense',
                      color: AppTheme.expense,
                      onTap: () => setState(() {
                        _selectedType = 'Expense';
                        _applyFilter();
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: transAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (e, _) =>
                  Center(child: Text(e.toString())),
              data: (paged) => paged.items.isEmpty
                  ? _EmptyState(
                      onAdd: () =>
                          context.go('/transactions/add'),
                    )
                  : ListView.builder(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      itemCount: paged.items.length,
                      itemBuilder: (context, index) =>
                          _TransactionTile(
                        transaction: paged.items[index],
                        isDark: isDark,
                        onDelete: () async {
                          final confirm =
                              await _showDeleteDialog(
                            context,
                          );

                          if (confirm == true) {
                            await ref
                                .read(
                                  transactionsProvider
                                      .notifier,
                                )
                                .delete(
                                  paged.items[index].id,
                                );
                          }
                        },
                        onEdit: () => context.go(
                          '/transactions/edit/${paged.items[index].id}',
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showDeleteDialog(
    BuildContext context,
  ) =>
      showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Xóa giao dịch'),
          content: const Text(
            'Bạn có chắc muốn xóa giao dịch này không?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, true),
              child: const Text(
                'Xóa',
                style: TextStyle(
                  color: AppTheme.expense,
                ),
              ),
            ),
          ],
        ),
      );
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: selected
              ? c
              : c.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : c,
          ),
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final bool isDark;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _TransactionTile({
    required this.transaction,
    required this.isDark,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(transaction.categoryColorValue);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.cardDark
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.04,
            ),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.category_rounded,
            color: color,
            size: 22,
          ),
        ),
        title: Text(
          transaction.categoryName ??
              transaction.note ??
              'Giao dịch',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            if (transaction.note != null &&
                transaction.categoryName != null)
              Text(
                transaction.note!,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            Text(
              AppUtils.formatRelativeDate(
                transaction.transactionDate,
              ),
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${transaction.isIncome ? '+' : '-'}${AppUtils.formatCurrency(transaction.amount)}',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: transaction.isIncome
                    ? AppTheme.income
                    : AppTheme.expense,
                fontSize: 14,
              ),
            ),
            PopupMenuButton<String>(
              iconSize: 18,
              onSelected: (v) {
                if (v == 'edit') onEdit();

                if (v == 'delete') onDelete();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Text('Chỉnh sửa'),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(
                    'Xóa',
                    style: TextStyle(
                      color: AppTheme.expense,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyState({
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(
                alpha: 0.1,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              size: 50,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Chưa có giao dịch nào',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Thêm giao dịch đầu tiên của bạn',
            style: TextStyle(
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Thêm giao dịch'),
          ),
        ],
      ),
    );
  }
}