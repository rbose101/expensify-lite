import 'package:expensify_lite/api/api_services.dart';
import 'package:expensify_lite/models/budgets.dart';
import 'package:expensify_lite/models/category.dart';
import 'package:expensify_lite/models/transaction.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FinanceProvider extends ChangeNotifier {
  static const String _tokenKey = 'jwt_token';

  String userId = '';
  String name = "";
  String email = "";
  String? token;
  Map<String, dynamic>? currentUser;

  List<TransactionModel> transactions = [];
  List<CategoryModel> categories = [];
  List<BudgetModel> budgets = [];

  bool isLoading = false;
  bool isAuthChecking = true;
  String? errorMessage;

  bool get isAuthenticated =>
      token != null && token!.isNotEmpty && userId.isNotEmpty;

  String get currency =>
      (currentUser?['currency'] ?? 'INR').toString().toUpperCase();

  String get currencySymbol {
    switch (currency) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'JPY':
        return '¥';
      case 'INR':
      default:
        return '₹';
    }
  }

  // ===========================================================================
  // 1. AUTO-LOGIN CHECK ON STARTUP
  // ===========================================================================

  Future<void> tryAutoLogin() async {
    try {
      isAuthChecking = true;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString(_tokenKey);
      if (savedToken == null || savedToken.isEmpty) {
        isAuthChecking = false;
        notifyListeners();
        return;
      }

      token = savedToken;
      ApiService.authToken = savedToken;

      // Verify token with backend & fetch user profile
      final res = await ApiService.getCurrentUser();
      currentUser = res['user'] ?? res;
      userId = currentUser?['_id'] ?? '';
      name = currentUser?["name"] ?? "";
      email = currentUser?["email"] ?? "";

      if (userId.isNotEmpty) {
        await loadInitialData();
      }
    } catch (_) {
      // Token expired or invalid — clear storage and fall back to AuthScreen
      await logout();
    } finally {
      isAuthChecking = false;
      notifyListeners();
    }
  }

  // ===========================================================================
  // 2. INITIAL DATA LOAD
  // ===========================================================================

  Future<void> loadInitialData() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final now = DateTime.now();
      final results = await Future.wait([
        ApiService.getTransactions(userId),
        ApiService.getCategories(userId),
        ApiService.getBudgets(userId, now.month, now.year),
      ]);

      transactions = results[0] as List<TransactionModel>;
      categories = results[1] as List<CategoryModel>;
      budgets = results[2] as List<BudgetModel>;
      isLoading = false;
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      isLoading = false;
      notifyListeners();
    }
  }

  // ===========================================================================
  // 3. USER ACTIONS
  // ===========================================================================

  Future<void> _saveSession(Map<String, dynamic> res) async {
    final receivedToken = res['token'] as String?;
    currentUser = res['user'] ?? res;
    if (currentUser?['_id'] != null) {
      userId = currentUser!['_id'];
      name = currentUser?["name"] ?? "";
      email = currentUser?["email"] ?? "";
    }

    if (receivedToken != null && receivedToken.isNotEmpty) {
      token = receivedToken;
      ApiService.authToken = receivedToken;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, receivedToken);
    }
  }

  Future<void> registerUser({
    required String name,
    required String email,
    required String password,
    String currency = 'INR',
  }) async {
    final res = await ApiService.registerUser(
      name: name,
      email: email,
      password: password,
      currency: currency,
    );
    await _saveSession(res);
    await loadInitialData();
  }

  Future<void> loginUser({
    required String email,
    required String password,
  }) async {
    final res = await ApiService.loginUser(email: email, password: password);
    await _saveSession(res);
    await loadInitialData();
  }

  Future<void> updateUser({
    String? name,
    String? email,
    String? currency,
    String? currentPassword,
    String? password,
  }) async {
    final updated = await ApiService.updateUser(
      userId: userId,
      name: name,
      email: email,
      currency: currency,
      currentPassword: currentPassword,
      password: password,
    );

    final Map<String, dynamic> userMap = updated['user'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(updated['user'])
        : Map<String, dynamic>.from(updated);

    currentUser = {
      ...?currentUser,
      ...userMap,
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
      'currency': ?currency,
    };

    this.name = (currentUser?['name'] ?? this.name).toString();
    this.email = (currentUser?['email'] ?? this.email).toString();
    notifyListeners();
  }

  Future<void> logout() async {
    token = null;
    userId = '';
    currentUser = null;
    transactions = [];
    categories = [];
    budgets = [];
    errorMessage = null;
    ApiService.authToken = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    notifyListeners();
  }

  // ===========================================================================
  // 4. TRANSACTION ACTIONS (Create, Update, Delete)
  // ===========================================================================

  Future<void> createTransaction({
    required String title,
    required double amount,
    required String type,
    required String categoryId,
    DateTime? date,
    String? note,
  }) async {
    final newTx = await ApiService.addTransaction(
      userId: userId,
      title: title,
      amount: amount,
      type: type,
      categoryId: categoryId,
      date: date,
      note: note,
    );
    transactions.insert(0, newTx);
    transactions.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  Future<void> editTransaction({
    required String id,
    String? title,
    double? amount,
    String? type,
    String? categoryId,
    DateTime? date,
    String? note,
  }) async {
    final updatedTx = await ApiService.updateTransaction(
      id: id,
      userId: userId,
      title: title,
      amount: amount,
      type: type,
      categoryId: categoryId,
      date: date,
      note: note,
    );

    final index = transactions.indexWhere((tx) => tx.id == id);
    if (index != -1) {
      transactions[index] = updatedTx;
      transactions.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
    }
  }

  Future<void> removeTransaction(String id) async {
    await ApiService.deleteTransaction(id);
    transactions.removeWhere((tx) => tx.id == id);
    notifyListeners();
  }

  // ===========================================================================
  // 5. CATEGORY ACTIONS (Create, Update, Delete)
  // ===========================================================================

  Future<void> createCategory({
    required String name,
    required String type,
    required String iconName,
    required String colorHex,
  }) async {
    final newCat = await ApiService.addCategory(
      userId: userId,
      name: name,
      type: type,
      iconName: iconName,
      colorHex: colorHex,
    );
    categories.add(newCat);
    notifyListeners();
  }

  Future<void> editCategory({
    required String id,
    String? name,
    String? type,
    String? iconName,
    String? colorHex,
  }) async {
    final updatedCat = await ApiService.updateCategory(
      id: id,
      userId: userId,
      name: name,
      type: type,
      iconName: iconName,
      colorHex: colorHex,
    );

    final index = categories.indexWhere((cat) => cat.id == id);
    if (index != -1) {
      categories[index] = updatedCat;
    }

    transactions = transactions.map((tx) {
      if (tx.categoryId == id) {
        return TransactionModel(
          id: tx.id,
          title: tx.title,
          amount: tx.amount,
          type: tx.type,
          categoryId: updatedCat.id,
          categoryName: updatedCat.name,
          categoryIcon: updatedCat.iconName,
          categoryColor: updatedCat.colorHex,
          date: tx.date,
          note: tx.note,
          userId: tx.userId,
        );
      }
      return tx;
    }).toList();

    notifyListeners();
  }

  Future<void> removeCategory(String id) async {
    await ApiService.deleteCategory(id, userId);
    categories.removeWhere((cat) => cat.id == id);

    // Update cached transactions so Analytics & Transaction Details show 'Uncategorized' immediately
    transactions = transactions.map((tx) {
      if (tx.categoryId == id) {
        return TransactionModel(
          id: tx.id,
          title: tx.title,
          amount: tx.amount,
          type: tx.type,
          categoryId: '',
          categoryName: 'Uncategorized',
          categoryIcon: 'category',
          categoryColor: '#888888',
          date: tx.date,
          note: tx.note,
          userId: tx.userId,
        );
      }
      return tx;
    }).toList();

    // Also remove any cached budget linked to the deleted category
    budgets.removeWhere((b) => b.categoryId == id);

    notifyListeners();
  }

  // ===========================================================================
  // 6. BUDGET ACTIONS (Fetch by Month, Create, Update, Delete)
  // ===========================================================================

  Future<void> fetchBudgetsForMonth(int month, int year) async {
    budgets = await ApiService.getBudgets(userId, month, year);
    notifyListeners();
  }

  Future<void> createBudget({
    required String categoryId,
    required double limit,
    required int month,
    required int year,
  }) async {
    final newBudget = await ApiService.addBudget(
      userId: userId,
      categoryId: categoryId,
      limit: limit,
      month: month,
      year: year,
    );
    budgets.add(newBudget);
    notifyListeners();
  }

  Future<void> editBudget({
    required String id,
    String? categoryId,
    double? limit,
    int? month,
    int? year,
  }) async {
    final updatedBudget = await ApiService.updateBudget(
      id: id,
      userId: userId,
      categoryId: categoryId,
      limit: limit,
      month: month,
      year: year,
    );

    final index = budgets.indexWhere((b) => b.id == id);
    if (index != -1) {
      budgets[index] = updatedBudget;
      notifyListeners();
    }
  }

  Future<void> removeBudget(String id) async {
    await ApiService.deleteBudget(id);
    budgets.removeWhere((b) => b.id == id);
    notifyListeners();
  }
}
