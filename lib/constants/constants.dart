import 'package:material_ui/material_ui.dart';

const Color teal = Color(0xFF22B5B6);
const Color oceanBlue = Color(0xFF1E6AA8);
const Color deepIndigo = Color(0xFF372B86);

Gradient blueGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    teal,
    oceanBlue, // Ocean Blue
    deepIndigo, // Deep Indigo
  ],
);
Gradient gradient2 = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    Color(0xFF3AD29F), // Mint Green
    Color(0xFF30D5F3), // Bright Cyan
    Color.fromARGB(255, 100, 140, 232),
  ],
);

Gradient gradient3 = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [
    Color(0xFF182B3A), // Dark Teal-Slate
    Color(0xFF121929), // Midnight Navy
  ],
);
IconData mapIconName(String iconName) {
  switch (iconName.toLowerCase()) {
    case 'restaurant':
    case 'food':
      return Icons.restaurant;
    case 'movie':
    case 'entertainment':
      return Icons.movie_rounded;
    case 'home':
    case 'rent':
    case 'housing':
      return Icons.home_rounded;
    case 'shopping_bag':
    case 'shopping':
      return Icons.shopping_bag_rounded;
    case 'directions_car':
    case 'transport':
      return Icons.directions_car_rounded;
    case 'receipt':
    case 'bills':
      return Icons.receipt_long_rounded;
    case 'wallet':
    case 'salary':
      return Icons.account_balance_rounded;
    default:
      return Icons.category_rounded;
  }
}

const List currencies = [
  {'code': 'INR', 'label': 'INR (₹) - Indian Rupee'},
  {'code': 'USD', 'label': 'USD (\$) - US Dollar'},
  {'code': 'EUR', 'label': 'EUR (€) - Euro'},
  {'code': 'GBP', 'label': 'GBP (£) - British Pound'},
  {'code': 'JPY', 'label': 'JPY (¥) - Japanese Yen'},
];
