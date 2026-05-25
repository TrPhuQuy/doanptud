// API base URL - change this to your backend URL
// For Android emulator: http://10.0.2.2:5128
// For physical device: http://YOUR_LOCAL_IP:5128
// For web/desktop: http://localhost:5128
const String kBaseUrl = 'http://localhost:5128';
const String kApiUrl = '$kBaseUrl/api';

// App info
const String kAppName = 'Expense Manager';
const String kAppVersion = '1.0.0';

// Hive box names
const String kUserBox = 'user_box';
const String kTransactionBox = 'transaction_box';
const String kCategoryBox = 'category_box';
const String kSettingsBox = 'settings_box';

// SharedPreferences keys
const String kTokenKey = 'auth_token';
const String kUserIdKey = 'user_id';
const String kThemeModeKey = 'theme_mode';
const String kCurrencyKey = 'currency';
const String kFirebaseUidKey = 'firebase_uid';
const String kRememberLoginKey = 'remember_login';

// Currency
const String kDefaultCurrency = 'VND';
const Map<String, String> kCurrencies = {
  'VND': '₫',
  'USD': '\$',
  'EUR': '€',
  'JPY': '¥',
};

// Pagination
const int kDefaultPageSize = 20;

// Chart colors
const List<String> kChartColors = [
  '#6366F1', '#EC4899', '#F97316', '#10B981',
  '#3B82F6', '#8B5CF6', '#F59E0B', '#EF4444',
  '#14B8A6', '#F43F5E',
];

// Category icons
const List<String> kCategoryIcons = [
  'restaurant', 'directions_car', 'shopping_bag', 'movie',
  'local_hospital', 'receipt_long', 'school', 'home',
  'flight', 'fitness_center', 'pets', 'coffee',
  'phone_android', 'wifi', 'electric_bolt', 'water_drop',
  'account_balance_wallet', 'savings', 'trending_up', 'stars',
  'card_giftcard', 'attach_money', 'work', 'child_care',
];
