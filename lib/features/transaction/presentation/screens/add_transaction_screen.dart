import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../providers/app_providers.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  final String initialType;
  final int? editId;
  const AddTransactionScreen({super.key, this.initialType = 'Expense', this.editId});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  late String _type;
  int? _selectedCategoryId;
  DateTime _date = DateTime.now();
  String? _receiptImagePath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(categoriesNotifierProvider.notifier).load(type: _type);
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _receiptImagePath = image.path);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn danh mục')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final data = {
        'categoryId': _selectedCategoryId,
        'amount': double.parse(_amountCtrl.text.replaceAll(',', '')),
        'type': _type,
        'note': _noteCtrl.text.isEmpty ? null : _noteCtrl.text,
        'receiptImageUrl': _receiptImagePath,
        'transactionDate': _date.toIso8601String(),
      };
      if (widget.editId != null) {
        await ref.read(transactionsProvider.notifier).update(widget.editId!, data);
      } else {
        await ref.read(transactionsProvider.notifier).create(data);
      }
      ref.invalidate(dashboardProvider);
      if (mounted) context.go('/transactions');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.expense));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEditing = widget.editId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Chỉnh sửa giao dịch' : 'Thêm giao dịch'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.go('/transactions'),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Type toggle
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.cardDark2 : const Color(0xFFF3F4FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    _TypeButton(
                      label: 'Chi tiêu',
                      icon: Icons.arrow_upward_rounded,
                      selected: _type == 'Expense',
                      color: AppTheme.expense,
                      onTap: () => setState(() {
                        _type = 'Expense';
                        _selectedCategoryId = null;
                        ref.read(categoriesNotifierProvider.notifier).load(type: 'Expense');
                      }),
                    ),
                    _TypeButton(
                      label: 'Thu nhập',
                      icon: Icons.arrow_downward_rounded,
                      selected: _type == 'Income',
                      color: AppTheme.income,
                      onTap: () => setState(() {
                        _type = 'Income';
                        _selectedCategoryId = null;
                        ref.read(categoriesNotifierProvider.notifier).load(type: 'Income');
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Amount input
              TextFormField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                decoration: InputDecoration(
                  labelText: 'Số tiền',
                  prefixText: '₫ ',
                  prefixStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600,
                      color: _type == 'Income' ? AppTheme.income : AppTheme.expense),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Vui lòng nhập số tiền';
                  final amt = double.tryParse(v.replaceAll(',', ''));
                  if (amt == null || amt <= 0) return 'Số tiền không hợp lệ';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // Category selector
              Text('Danh mục', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 10),
              categoriesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text(e.toString()),
                data: (categories) => Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: categories.map((c) {
                    final selected = _selectedCategoryId == c.id;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategoryId = c.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? Color(c.colorValue)
                              : Color(c.colorValue).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? Color(c.colorValue)
                                : Color(c.colorValue).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.circle, size: 8,
                                color: selected ? Colors.white : Color(c.colorValue)),
                            const SizedBox(width: 6),
                            Text(c.name,
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: selected ? Colors.white : Color(c.colorValue))),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
              // Date picker
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.cardDark2 : const Color(0xFFF3F4FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDark ? AppTheme.borderDark : AppTheme.borderLight),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, size: 18, color: AppTheme.primary),
                      const SizedBox(width: 12),
                      Text(AppUtils.formatDate(_date),
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                      const Spacer(),
                      const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Note
              TextFormField(
                controller: _noteCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú (tùy chọn)',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 16),
              // Receipt image
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.cardDark2 : const Color(0xFFF3F4FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _receiptImagePath != null
                          ? AppTheme.primary
                          : (isDark ? AppTheme.borderDark : AppTheme.borderLight),
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _receiptImagePath != null
                            ? Icons.check_circle_rounded
                            : Icons.camera_alt_outlined,
                        color: _receiptImagePath != null ? AppTheme.income : Colors.grey,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _receiptImagePath != null ? 'Đã chọn ảnh hóa đơn' : 'Thêm ảnh hóa đơn',
                        style: TextStyle(color: _receiptImagePath != null ? AppTheme.primary : Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _type == 'Income' ? AppTheme.income : AppTheme.expense,
                  ),
                  child: _isLoading
                      ? const SizedBox(width: 22, height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(isEditing ? 'Cập nhật' : 'Lưu giao dịch',
                          style: const TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _TypeButton({required this.label, required this.icon, required this.selected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: selected ? Colors.white : color),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : color)),
            ],
          ),
        ),
      ),
    );
  }
}