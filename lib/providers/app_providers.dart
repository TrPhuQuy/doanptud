import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/network/api_service.dart';
import '../core/services/storage_service.dart';
import '../core/services/firebase_auth_service.dart';
import '../models/app_models.dart';

// ─── Core Services ───────────────────────────────────────────
final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('StorageService must be overridden in ProviderScope');
});

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final firebaseAuthServiceProvider = Provider<FirebaseAuthService>((ref) {
  return FirebaseAuthService.instance;
});

// ─── Theme Mode ──────────────────────────────────────────────
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, String>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return ThemeModeNotifier(storage);
});

class ThemeModeNotifier extends StateNotifier<String> {
  final StorageService _storage;
  ThemeModeNotifier(this._storage) : super(_storage.themeMode);

  Future<void> setMode(String mode) async {
    await _storage.setThemeMode(mode);
    state = mode;
  }
}

// ─── Auth State ───────────────────────────────────────────────
final authStateProvider = StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  final storage = ref.watch(storageServiceProvider);
  final api = ref.watch(apiServiceProvider);
  final firebase = ref.watch(firebaseAuthServiceProvider);
  return AuthNotifier(storage, api, firebase);
});

class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final StorageService _storage;
  final ApiService _api;
  final FirebaseAuthService _firebase;

  AuthNotifier(this._storage, this._api, this._firebase)
      : super(const AsyncValue.loading()) {
    _checkSession();
  }

  Future<void> _checkSession() async {
    try {
      if (_storage.isLoggedIn) {
        final profile = await _api.get<UserModel>(
          '/auth/profile',
          fromJson: (data) => UserModel.fromJson(data as Map<String, dynamic>),
        );
        state = AsyncValue.data(profile);
      } else {
        state = const AsyncValue.data(null);
      }
    } catch (_) {
      await _storage.clearSession();
      state = const AsyncValue.data(null);
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final firebaseResult = await _firebase.signInWithEmail(
        email: email,
        password: password,
      );
      final authResponse = await _api.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'firebaseUid': firebaseResult.uid,
          'email': firebaseResult.email,
          'fullName': firebaseResult.displayName,
          'avatarUrl': firebaseResult.photoUrl,
        },
        fromJson: (data) => data as Map<String, dynamic>,
      );
      await _storage.setToken(authResponse['token'] as String);
      await _storage.setUserId(
          (authResponse['user'] as Map<String, dynamic>)['id'] as int);
      final user = UserModel.fromJson(
          authResponse['user'] as Map<String, dynamic>);
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> register(String email, String password, String fullName) async {
    state = const AsyncValue.loading();
    try {
      final firebaseResult = await _firebase.registerWithEmail(
        email: email,
        password: password,
        fullName: fullName,
      );
      final authResponse = await _api.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'firebaseUid': firebaseResult.uid,
          'email': firebaseResult.email,
          'fullName': fullName,
          'avatarUrl': firebaseResult.photoUrl,
        },
        fromJson: (data) => data as Map<String, dynamic>,
      );
      await _storage.setToken(authResponse['token'] as String);
      await _storage.setUserId(
          (authResponse['user'] as Map<String, dynamic>)['id'] as int);
      final user = UserModel.fromJson(
          authResponse['user'] as Map<String, dynamic>);
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> logout() async {
    await _firebase.signOut();
    await _storage.clearSession();
    state = const AsyncValue.data(null);
  }

  Future<void> updateProfile(String fullName, String? avatarUrl, String currency) async {
    try {
      final updated = await _api.put<UserModel>(
        '/auth/profile',
        data: {'fullName': fullName, 'avatarUrl': avatarUrl, 'currency': currency},
        fromJson: (data) => UserModel.fromJson(data as Map<String, dynamic>),
      );
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

// ─── Dashboard ────────────────────────────────────────────────
final dashboardProvider = FutureProvider<DashboardModel>((ref) async {
  final api = ref.watch(apiServiceProvider);
  return api.get<DashboardModel>(
    '/statistics/dashboard',
    fromJson: (data) => DashboardModel.fromJson(data as Map<String, dynamic>),
  );
});

// ─── Categories ───────────────────────────────────────────────
final categoriesProvider = FutureProvider.family<List<CategoryModel>, String?>((ref, type) async {
  final api = ref.watch(apiServiceProvider);
  final params = type != null ? {'type': type} : null;
  return api.get<List<CategoryModel>>(
    '/categories',
    queryParameters: params,
    fromJson: (data) => (data as List)
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
});

final categoriesNotifierProvider =
    StateNotifierProvider<CategoriesNotifier, AsyncValue<List<CategoryModel>>>((ref) {
  return CategoriesNotifier(ref.watch(apiServiceProvider));
});

class CategoriesNotifier extends StateNotifier<AsyncValue<List<CategoryModel>>> {
  final ApiService _api;
  CategoriesNotifier(this._api) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load({String? type}) async {
    state = const AsyncValue.loading();
    try {
      final params = type != null ? {'type': type} : null;
      final result = await _api.get<List<CategoryModel>>(
        '/categories',
        queryParameters: params,
        fromJson: (data) => (data as List)
            .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
      state = AsyncValue.data(result);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> create(Map<String, dynamic> data) async {
    await _api.post<CategoryModel>(
      '/categories',
      data: data,
      fromJson: (d) => CategoryModel.fromJson(d as Map<String, dynamic>),
    );
    await load();
  }

  Future<void> update(int id, Map<String, dynamic> data) async {
    await _api.put<CategoryModel>(
      '/categories/$id',
      data: data,
      fromJson: (d) => CategoryModel.fromJson(d as Map<String, dynamic>),
    );
    await load();
  }

  Future<void> delete(int id) async {
    await _api.delete('/categories/$id');
    await load();
  }
}

// ─── Transactions ─────────────────────────────────────────────
class TransactionFilter {
  final int page;
  final String? search;
  final int? categoryId;
  final String? type;
  final DateTime? fromDate;
  final DateTime? toDate;

  const TransactionFilter({
    this.page = 1,
    this.search,
    this.categoryId,
    this.type,
    this.fromDate,
    this.toDate,
  });

  Map<String, dynamic> toQueryParams() => {
        'page': page,
        'pageSize': 20,
        if (search != null) 'search': search,
        if (categoryId != null) 'categoryId': categoryId,
        if (type != null) 'type': type,
        if (fromDate != null) 'fromDate': fromDate!.toIso8601String(),
        if (toDate != null) 'toDate': toDate!.toIso8601String(),
      };
}

final transactionFilterProvider = StateProvider<TransactionFilter>(
    (_) => const TransactionFilter());

final transactionsProvider =
    StateNotifierProvider<TransactionsNotifier, AsyncValue<PagedResult<TransactionModel>>>((ref) {
  final api = ref.watch(apiServiceProvider);
  return TransactionsNotifier(api);
});

class TransactionsNotifier
    extends StateNotifier<AsyncValue<PagedResult<TransactionModel>>> {
  final ApiService _api;
  TransactionsNotifier(this._api) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load([TransactionFilter? filter]) async {
    state = const AsyncValue.loading();
    try {
      final f = filter ?? const TransactionFilter();
      final response = await _api.rawGet(
        '/transactions',
        queryParameters: f.toQueryParams(),
      );
      final paged = PagedResult<TransactionModel>.fromJson(
        response.data['data'] as Map<String, dynamic>,
        TransactionModel.fromJson,
      );
      state = AsyncValue.data(paged);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> create(Map<String, dynamic> data) async {
    await _api.post<TransactionModel>(
      '/transactions',
      data: data,
      fromJson: (d) => TransactionModel.fromJson(d as Map<String, dynamic>),
    );
    await load();
  }

  Future<void> update(int id, Map<String, dynamic> data) async {
    await _api.put<TransactionModel>(
      '/transactions/$id',
      data: data,
      fromJson: (d) => TransactionModel.fromJson(d as Map<String, dynamic>),
    );
    await load();
  }

  Future<void> delete(int id) async {
    await _api.delete('/transactions/$id');
    await load();
  }
}

// ─── Budgets ──────────────────────────────────────────────────
final budgetsProvider =
    StateNotifierProvider<BudgetsNotifier, AsyncValue<List<BudgetModel>>>((ref) {
  return BudgetsNotifier(ref.watch(apiServiceProvider));
});

class BudgetsNotifier extends StateNotifier<AsyncValue<List<BudgetModel>>> {
  final ApiService _api;
  BudgetsNotifier(this._api) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load({int? month, int? year}) async {
    state = const AsyncValue.loading();
    try {
      final now = DateTime.now();
      final result = await _api.get<List<BudgetModel>>(
        '/budgets',
        queryParameters: {'month': month ?? now.month, 'year': year ?? now.year},
        fromJson: (data) => (data as List)
            .map((e) => BudgetModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
      state = AsyncValue.data(result);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> create(Map<String, dynamic> data) async {
    await _api.post('/budgets', data: data,
        fromJson: (d) => BudgetModel.fromJson(d as Map<String, dynamic>));
    await load();
  }

  Future<void> delete(int id) async {
    await _api.delete('/budgets/$id');
    await load();
  }
}

// ─── Statistics ───────────────────────────────────────────────
final monthlyStatsProvider = FutureProvider<List<MonthlyStatModel>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  return api.get<List<MonthlyStatModel>>(
    '/statistics/monthly',
    fromJson: (data) => (data as List)
        .map((e) => MonthlyStatModel.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
});

final categoryStatsProvider =
    FutureProvider.family<List<CategoryStatModel>, String>((ref, type) async {
  final api = ref.watch(apiServiceProvider);
  return api.get<List<CategoryStatModel>>(
    '/statistics/categories',
    queryParameters: {'type': type},
    fromJson: (data) => (data as List)
        .map((e) => CategoryStatModel.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
});
