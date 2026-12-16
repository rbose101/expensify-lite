import 'dart:async';
import 'dart:convert';

import 'package:expensify_lite/models/budgets.dart';
import 'package:expensify_lite/models/category.dart';
import 'package:expensify_lite/models/transaction.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Use 10.0.2.2 for Android Emulator, localhost for iOS Simulator/macOS
  static String get baseUrl {
    final url = dotenv.env['API_URL'];
    if (url == null || url.isEmpty) {
      throw Exception('API_URL is missing from .env');
    }
    return url;
  }

  static String? authToken;

  static Map<String, String> get _authHeaders => {
    'Content-Type': 'application/json',
    if (authToken != null && authToken!.isNotEmpty)
      'Authorization': 'Bearer $authToken',
  };

  // Validate stored JWT on app startup
  static Future getCurrentUser() async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/me'),
      headers: _authHeaders,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Session expired');
    }
  }

  // ===========================================================================
  // 1. USERS (Register, Login, Update)
  // ===========================================================================

  static Future<Map<String, dynamic>> registerUser({
    //Takes Name, Email, Password, Currency and Monthly Capital and sends to server to register
    //Recieves id, name, email and monthlyCap in successful registration
    required String name,
    required String email,
    required String password,
    String currency = 'INR',
    double monthlyCap = 20000,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users/register'),
      headers: _authHeaders,
      body: jsonEncode({
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
        'currency': currency,
        'monthlyCap': monthlyCap,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
        'Registration failed (error code : ${response.statusCode} : ${response.body})',
      );
    }
  }

  static Future<Map<String, dynamic>> loginUser({
    //Takes Email and Password from user and sends to server
    //Recieves id, name, email and monthlyCap in successful login
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users/login'),
      headers: _authHeaders,
      body: jsonEncode({
        'email': email.trim().toLowerCase(),
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
        'Login failed (${response.statusCode}): ${response.body}',
      );
    }
  }

  static Future<Map<String, dynamic>> updateUser({
    //Takes optional {Name, Email,Current Password, Password(if user wants tho change),Currency} and sends to server to update
    //Recieves Updated user details
    String? name,
    String? email,
    String? currency,
    String? currentPassword,
    String? password,
  }) async {
    final Map<String, dynamic> body = {
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      if (email != null && email.trim().isNotEmpty)
        'email': email.trim().toLowerCase(),
      'currency': ?currency,
      if (currentPassword != null && currentPassword.isNotEmpty)
        'currentPassword': currentPassword,
      if (password != null && password.isNotEmpty) 'password': password,
    };

    final response = await http.patch(
      Uri.parse('$baseUrl/users'),
      headers: _authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['error'] ?? error['message'] ?? 'Update failed');
    }
  }

  // ===========================================================================
  // 2. TRANSACTIONS (Get, Add, Update, Delete)
  // ===========================================================================

  static Future<List<TransactionModel>> getTransactions() async {
    //gets all transaction of user and returns it
    final response = await http.get(
      Uri.parse('$baseUrl/transactions'),
      headers: _authHeaders,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => TransactionModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load transactions: ${response.statusCode}');
    }
  }

  static Future<TransactionModel> addTransaction({
    //Takes title, amount, type, categortId, optional{date, note} and sends to server to add transaction
    //recieves _id, userId, title, amount, type, categortId, date, note
    required String title,
    required double amount,
    required String type,
    required String categoryId,
    DateTime? date,
    String? note,
  }) async {
    final Map<String, dynamic> body = {
      'title': title.trim(),
      'amount': amount,
      'type': type,
      'categoryId': categoryId,
      'date': (date ?? DateTime.now()).toIso8601String(),
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    };

    final response = await http.post(
      Uri.parse('$baseUrl/transactions'),
      headers: _authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return TransactionModel.fromJson(data);
    } else {
      throw Exception(
        'Failed to add transaction (${response.statusCode}): ${response.body}',
      );
    }
  }

  static Future<TransactionModel> updateTransaction({
    //Takes id, userId, optional{title, amount, type, categortId, date, note} and sends to server to update transaction
    //Recieves and returns updated transaction
    required String id,
    String? title,
    double? amount,
    String? type,
    String? categoryId,
    DateTime? date,
    String? note,
  }) async {
    final Map<String, dynamic> body = {
      if (title != null) 'title': title.trim(),
      'amount': ?amount,
      'type': ?type,
      'categoryId': ?categoryId,
      if (date != null) 'date': date.toIso8601String(),
      if (note != null) 'note': note.trim(),
    };

    final response = await http.patch(
      Uri.parse('$baseUrl/transactions/$id'),
      headers: _authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return TransactionModel.fromJson(data);
    } else {
      throw Exception(
        'Failed to update transaction (${response.statusCode}): ${response.body}',
      );
    }
  }

  static Future<void> deleteTransaction(String id) async {
    //takes transactionId and deletes it
    final response = await http.delete(
      Uri.parse('$baseUrl/transactions/$id'),
      headers: _authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to delete transaction (${response.statusCode}): ${response.body}',
      );
    }
  }

  // ===========================================================================
  // 3. CATEGORIES (Get, Add, Update, Delete)
  // ===========================================================================

  static Future<List<CategoryModel>> getCategories() async {
    //Gets all categories of user and reeturns it
    final response = await http.get(
      Uri.parse('$baseUrl/categories'),
      headers: _authHeaders,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => CategoryModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load categories: ${response.statusCode}');
    }
  }

  static Future<CategoryModel> addCategory({
    //Takes name, type, iconName, colorHex from user to add category
    //recieves and return new category
    required String name,
    required String type,
    required String iconName,
    required String colorHex,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/categories'),
      headers: _authHeaders,
      body: jsonEncode({
        'name': name.trim(),
        'type': type.toLowerCase(),
        'iconName': iconName,
        'colorHex': colorHex,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return CategoryModel.fromJson(data);
    } else {
      throw Exception(
        'Failed to add category (${response.statusCode}): ${response.body}',
      );
    }
  }

  static Future<CategoryModel> updateCategory({
    required String id,
    String? name,
    String? type,
    String? iconName,
    String? colorHex,
  }) async {
    final Map<String, dynamic> body = {
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      if (type != null) 'type': type.toLowerCase(),
      'iconName': ?iconName,
      'colorHex': ?colorHex,
    };

    final response = await http.patch(
      Uri.parse('$baseUrl/categories/$id'),
      headers:
          _authHeaders, // Includes Content-Type + Authorization Bearer token
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final Map<String, dynamic> categoryJson =
          data['category'] is Map<String, dynamic> ? data['category'] : data;
      return CategoryModel.fromJson(categoryJson);
    } else {
      throw Exception(
        'Failed to update category (${response.statusCode}): ${response.body}',
      );
    }
  }

  static Future<void> deleteCategory(String id) async {
    //Takes categoryId to delete category
    final response = await http.delete(
      Uri.parse('$baseUrl/categories/$id'),
      headers: _authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to delete category (${response.statusCode}): ${response.body}',
      );
    }
  }

  // ===========================================================================
  // 4. BUDGETS (Get, Add, Update, Delete)
  // ===========================================================================

  static Future<List<BudgetModel>> getBudgets(
    //takes month and year to get budget of that month of that year and returns it
    int month,
    int year,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/budgets/?month=$month&year=$year'),
      headers: _authHeaders,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => BudgetModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load budgets: ${response.statusCode}');
    }
  }

  static Future<BudgetModel> addBudget({
    //Takes values to add new budget
    //REcieves and returns new budget
    required String categoryId,
    required double limit,
    required int month,
    required int year,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/budgets'),
      headers: _authHeaders,
      body: jsonEncode({
        'categoryId': categoryId,
        'limit': limit,
        'month': month,
        'year': year,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return BudgetModel.fromJson(data);
    } else {
      throw Exception(
        'Failed to add budget (${response.statusCode}): ${response.body}',
      );
    }
  }

  static Future<BudgetModel> updateBudget({
    //takes budgetId and data to be updated in budget
    //returns updated budget
    required String id,
    String? categoryId,
    double? limit,
    int? month,
    int? year,
  }) async {
    final Map<String, dynamic> body = {
      'categoryId': ?categoryId,
      'limit': ?limit,
      'month': ?month,
      'year': ?year,
    };

    final response = await http.patch(
      Uri.parse('$baseUrl/budgets/$id'),
      headers: _authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return BudgetModel.fromJson(data);
    } else {
      throw Exception(
        'Failed to update budget (${response.statusCode}): ${response.body}',
      );
    }
  }

  static Future<void> deleteBudget(String id) async {
    //takes budgetId to delete budget
    final response = await http.delete(
      Uri.parse('$baseUrl/budgets/$id'),
      headers: _authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to delete budget (${response.statusCode}): ${response.body}',
      );
    }
  }
}
