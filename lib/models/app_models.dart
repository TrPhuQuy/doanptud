import '../core/utils/app_utils.dart';

class UserModel {
  final int id;
  final String firebaseUid;
  final String fullName;
  final String email;
  final String? avatarUrl;
  final String currency;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.firebaseUid,
    required this.fullName,
    required this.email,
    this.avatarUrl,
    required this.currency,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as int,
        firebaseUid: json['firebaseUid'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        avatarUrl: json['avatarUrl'] as String?,
        currency: json['currency'] as String? ?? 'VND',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'firebaseUid': firebaseUid,
        'fullName': fullName,
        'email': email,
        'avatarUrl': avatarUrl,
        'currency': currency,
        'createdAt': createdAt.toIso8601String(),
      };

  UserModel copyWith({
    String? fullName,
    String? avatarUrl,
    String? currency,
  }) =>
      UserModel(
        id: id,
        firebaseUid: firebaseUid,
        fullName: fullName ?? this.fullName,
        email: email,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        currency: currency ?? this.currency,
        createdAt: createdAt,
      );
}

class CategoryModel {
  final int id;
  final int userId;
  final String name;
  final String icon;
  final String color;
  final String type; // "Income" | "Expense"
  final bool isDefault;
  final DateTime createdAt;

  const CategoryModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
    required this.isDefault,
    required this.createdAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as int,
        userId: json['userId'] as int,
        name: json['name'] as String,
        icon: json['icon'] as String? ?? 'category',
        color: json['color'] as String? ?? '#6366F1',
        type: json['type'] as String,
        isDefault: json['isDefault'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'icon': icon,
        'color': color,
        'type': type,
      };

  bool get isIncome => type == 'Income';
  bool get isExpense => type == 'Expense';

  int get colorValue => AppUtils.parseColor(color);
}

class TransactionModel {
  final int id;
  final int userId;
  final int? categoryId;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final double amount;
  final String type; // "Income" | "Expense"
  final String? note;
  final String? receiptImageUrl;
  final DateTime transactionDate;
  final DateTime createdAt;

  const TransactionModel({
    required this.id,
    required this.userId,
    this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    required this.amount,
    required this.type,
    this.note,
    this.receiptImageUrl,
    required this.transactionDate,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        id: json['id'] as int,
        userId: json['userId'] as int,
        categoryId: json['categoryId'] as int?,
        categoryName: json['categoryName'] as String?,
        categoryIcon: json['categoryIcon'] as String?,
        categoryColor: json['categoryColor'] as String?,
        amount: (json['amount'] as num).toDouble(),
        type: json['type'] as String,
        note: json['note'] as String?,
        receiptImageUrl: json['receiptImageUrl'] as String?,
        transactionDate: DateTime.parse(json['transactionDate'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  bool get isIncome => type == 'Income';
  bool get isExpense => type == 'Expense';

  int get categoryColorValue =>
      AppUtils.parseColor(categoryColor ?? '#6366F1');
}

class BudgetModel {
  final int id;
  final int userId;
  final int? categoryId;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final String name;
  final double limitAmount;
  final double spentAmount;
  final double remainingAmount;
  final double percentageUsed;
  final int month;
  final int year;
  final DateTime createdAt;

  const BudgetModel({
    required this.id,
    required this.userId,
    this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    required this.name,
    required this.limitAmount,
    required this.spentAmount,
    required this.remainingAmount,
    required this.percentageUsed,
    required this.month,
    required this.year,
    required this.createdAt,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) => BudgetModel(
        id: json['id'] as int,
        userId: json['userId'] as int,
        categoryId: json['categoryId'] as int?,
        categoryName: json['categoryName'] as String?,
        categoryIcon: json['categoryIcon'] as String?,
        categoryColor: json['categoryColor'] as String?,
        name: json['name'] as String,
        limitAmount: (json['limitAmount'] as num).toDouble(),
        spentAmount: (json['spentAmount'] as num).toDouble(),
        remainingAmount: (json['remainingAmount'] as num).toDouble(),
        percentageUsed: (json['percentageUsed'] as num).toDouble(),
        month: json['month'] as int,
        year: json['year'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  bool get isExceeded => percentageUsed >= 100;
  bool get isWarning => percentageUsed >= 80 && percentageUsed < 100;
}

class SavingsGoalModel {
  final int id;
  final int userId;
  final String goalName;
  final double targetAmount;
  final double currentAmount;
  final double remainingAmount;
  final double percentageCompleted;
  final DateTime? deadline;
  final String? icon;
  final String? color;
  final bool isCompleted;
  final DateTime createdAt;

  const SavingsGoalModel({
    required this.id,
    required this.userId,
    required this.goalName,
    required this.targetAmount,
    required this.currentAmount,
    required this.remainingAmount,
    required this.percentageCompleted,
    this.deadline,
    this.icon,
    this.color,
    required this.isCompleted,
    required this.createdAt,
  });

  factory SavingsGoalModel.fromJson(Map<String, dynamic> json) =>
      SavingsGoalModel(
        id: json['id'] as int,
        userId: json['userId'] as int,
        goalName: json['goalName'] as String,
        targetAmount: (json['targetAmount'] as num).toDouble(),
        currentAmount: (json['currentAmount'] as num).toDouble(),
        remainingAmount: (json['remainingAmount'] as num).toDouble(),
        percentageCompleted: (json['percentageCompleted'] as num).toDouble(),
        deadline: json['deadline'] != null
            ? DateTime.parse(json['deadline'] as String)
            : null,
        icon: json['icon'] as String?,
        color: json['color'] as String?,
        isCompleted: json['isCompleted'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class DashboardModel {
  final double totalBalance;
  final double monthlyIncome;
  final double monthlyExpense;
  final double monthlyBalance;
  final List<MonthlyStatModel> last6Months;
  final List<CategoryStatModel> topExpenseCategories;
  final List<RecentTransactionModel> recentTransactions;
  final int unreadNotifications;

  const DashboardModel({
    required this.totalBalance,
    required this.monthlyIncome,
    required this.monthlyExpense,
    required this.monthlyBalance,
    required this.last6Months,
    required this.topExpenseCategories,
    required this.recentTransactions,
    required this.unreadNotifications,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) => DashboardModel(
        totalBalance: (json['totalBalance'] as num).toDouble(),
        monthlyIncome: (json['monthlyIncome'] as num).toDouble(),
        monthlyExpense: (json['monthlyExpense'] as num).toDouble(),
        monthlyBalance: (json['monthlyBalance'] as num).toDouble(),
        last6Months: (json['last6Months'] as List)
            .map((e) => MonthlyStatModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        topExpenseCategories: (json['topExpenseCategories'] as List)
            .map((e) => CategoryStatModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        recentTransactions: (json['recentTransactions'] as List)
            .map((e) =>
                RecentTransactionModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        unreadNotifications: json['unreadNotifications'] as int? ?? 0,
      );
}

class MonthlyStatModel {
  final int month;
  final int year;
  final double totalIncome;
  final double totalExpense;
  final double balance;

  const MonthlyStatModel({
    required this.month,
    required this.year,
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
  });

  factory MonthlyStatModel.fromJson(Map<String, dynamic> json) =>
      MonthlyStatModel(
        month: json['month'] as int,
        year: json['year'] as int,
        totalIncome: (json['totalIncome'] as num).toDouble(),
        totalExpense: (json['totalExpense'] as num).toDouble(),
        balance: (json['balance'] as num).toDouble(),
      );

  String get label => 'T$month';
}

class CategoryStatModel {
  final int categoryId;
  final String categoryName;
  final String categoryIcon;
  final String categoryColor;
  final String type;
  final double totalAmount;
  final int transactionCount;
  final double percentage;

  const CategoryStatModel({
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    required this.type,
    required this.totalAmount,
    required this.transactionCount,
    required this.percentage,
  });

  factory CategoryStatModel.fromJson(Map<String, dynamic> json) =>
      CategoryStatModel(
        categoryId: json['categoryId'] as int,
        categoryName: json['categoryName'] as String,
        categoryIcon: json['categoryIcon'] as String,
        categoryColor: json['categoryColor'] as String,
        type: json['type'] as String,
        totalAmount: (json['totalAmount'] as num).toDouble(),
        transactionCount: json['transactionCount'] as int,
        percentage: (json['percentage'] as num).toDouble(),
      );

  int get colorValue => AppUtils.parseColor(categoryColor);
}

class RecentTransactionModel {
  final int id;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final double amount;
  final String type;
  final String? note;
  final DateTime transactionDate;

  const RecentTransactionModel({
    required this.id,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    required this.amount,
    required this.type,
    this.note,
    required this.transactionDate,
  });

  factory RecentTransactionModel.fromJson(Map<String, dynamic> json) =>
      RecentTransactionModel(
        id: json['id'] as int,
        categoryName: json['categoryName'] as String?,
        categoryIcon: json['categoryIcon'] as String?,
        categoryColor: json['categoryColor'] as String?,
        amount: (json['amount'] as num).toDouble(),
        type: json['type'] as String,
        note: json['note'] as String?,
        transactionDate: DateTime.parse(json['transactionDate'] as String),
      );

  bool get isIncome => type == 'Income';
  int get categoryColorValue =>
      AppUtils.parseColor(categoryColor ?? '#6366F1');
}

/// Pagination wrapper
class PagedResult<T> {
  final List<T> items;
  final int totalCount;
  final int page;
  final int pageSize;
  final int totalPages;
  final bool hasNext;
  final bool hasPrevious;

  const PagedResult({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrevious,
  });

  factory PagedResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) =>
      PagedResult(
        items: (json['items'] as List)
            .map((e) => fromJson(e as Map<String, dynamic>))
            .toList(),
        totalCount: json['totalCount'] as int,
        page: json['page'] as int,
        pageSize: json['pageSize'] as int,
        totalPages: json['totalPages'] as int,
        hasNext: json['hasNext'] as bool,
        hasPrevious: json['hasPrevious'] as bool,
      );
}
