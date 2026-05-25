import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../models/app_models.dart';
import '../../../../providers/app_providers.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});
  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(categoriesNotifierProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh mục'),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [Tab(text: 'Chi tiêu'), Tab(text: 'Thu nhập')],
          labelColor: AppTheme.primary,
          indicatorColor: AppTheme.primary,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddCategorySheet(context),
          ),
        ],
      ),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (categories) => TabBarView(
          controller: _tabCtrl,
          children: [
            _CategoryList(
              categories: categories.where((c) => c.isExpense).toList(),
              onDelete: (id) => ref.read(categoriesNotifierProvider.notifier).delete(id),
              onEdit: (c) => _showEditCategorySheet(context, c),
            ),
            _CategoryList(
              categories: categories.where((c) => c.isIncome).toList(),
              onDelete: (id) => ref.read(categoriesNotifierProvider.notifier).delete(id),
              onEdit: (c) => _showEditCategorySheet(context, c),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCategorySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CategoryFormSheet(
        onSave: (data) => ref.read(categoriesNotifierProvider.notifier).create(data),
      ),
    );
  }

  void _showEditCategorySheet(BuildContext context, CategoryModel category) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CategoryFormSheet(
        category: category,
        onSave: (data) => ref.read(categoriesNotifierProvider.notifier).update(category.id, data),
      ),
    );
  }
}

class _CategoryList extends StatelessWidget {
  final List<CategoryModel> categories;
  final void Function(int) onDelete;
  final void Function(CategoryModel) onEdit;

  const _CategoryList({required this.categories, required this.onDelete, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (categories.isEmpty) {
      return const Center(child: Text('Chưa có danh mục nào', style: TextStyle(color: Colors.grey)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final c = categories[index];
        final color = Color(c.colorValue);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.cardDark : Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
          ),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.circle, color: color, size: 16),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(c.isDefault ? 'Mặc định' : 'Tuỳ chỉnh',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                  ],
                ),
              ),
              if (!c.isDefault) ...[
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  onPressed: () => onEdit(c),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.expense),
                  onPressed: () => onDelete(c.id),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CategoryFormSheet extends StatefulWidget {
  final CategoryModel? category;
  final Future<void> Function(Map<String, dynamic>) onSave;
  const _CategoryFormSheet({this.category, required this.onSave});

  @override
  State<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<_CategoryFormSheet> {
  final _nameCtrl = TextEditingController();
  String _selectedIcon = 'category';
  String _selectedColor = '#6366F1';
  String _type = 'Expense';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _nameCtrl.text = widget.category!.name;
      _selectedIcon = widget.category!.icon;
      _selectedColor = widget.category!.color;
      _type = widget.category!.type;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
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
          Text(widget.category == null ? 'Thêm danh mục' : 'Chỉnh sửa danh mục',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Tên danh mục', prefixIcon: Icon(Icons.label_outline)),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Loại'),
                items: const [
                  DropdownMenuItem(value: 'Expense', child: Text('Chi tiêu')),
                  DropdownMenuItem(value: 'Income', child: Text('Thu nhập')),
                ],
                onChanged: (v) => setState(() => _type = v!),
              )),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kChartColors.map((hex) {
              final selected = _selectedColor == hex;
              final color = Color(int.parse('FF${hex.substring(1)}', radix: 16));
              return GestureDetector(
                onTap: () => setState(() => _selectedColor = hex),
                child: Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: selected ? Border.all(color: Colors.white, width: 2) : null,
                    boxShadow: selected ? [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 8)] : null,
                  ),
                  child: selected ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isSaving ? null : () async {
              if (_nameCtrl.text.trim().isEmpty) return;
              setState(() => _isSaving = true);
              await widget.onSave({
                'name': _nameCtrl.text.trim(),
                'icon': _selectedIcon,
                'color': _selectedColor,
                'type': _type,
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: _isSaving
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text(widget.category == null ? 'Thêm danh mục' : 'Cập nhật'),
          ),
        ],
      ),
    );
  }
}
