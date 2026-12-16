import 'package:expensify_lite/constants/constants.dart';
import 'package:expensify_lite/pages/analytics.dart';
import 'package:expensify_lite/pages/auth.dart';
import 'package:expensify_lite/pages/budgets.dart';
import 'package:expensify_lite/pages/settings.dart';
import 'package:expensify_lite/pages/transaction.dart';
import 'package:expensify_lite/providers/finance_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AppDrawer extends StatelessWidget {
  final int currentIndex;

  const AppDrawer({
    super.key,
    this.currentIndex = 0, // Defaults to Dashboard
  });

  @override
  Widget build(BuildContext context) {
    final financeProvider = context.watch<FinanceProvider>();
    final String displayName = financeProvider.name.isNotEmpty
        ? financeProvider.name
        : 'User';
    final String displayEmail = financeProvider.email.isNotEmpty
        ? financeProvider.email
        : '';
    return Drawer(
      backgroundColor: const Color(0xFF121929),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
            decoration: BoxDecoration(gradient: blueGradient),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person, size: 34, color: Colors.white),
                ),
                SizedBox(height: 14),
                Text(
                  displayName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  displayEmail,
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Navigation Items
          _DrawerItem(
            icon: Icons.dashboard_rounded,
            title: 'Dashboard',
            isSelected: currentIndex == 0,
            onTap: () {
              Navigator.pop(context); // Close drawer
              if (currentIndex != 0) {
                // Pop back to Dashboard if we are on another page
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            },
          ),
          _DrawerItem(
            icon: Icons.receipt_long_rounded,
            title: 'All Transactions',
            isSelected: currentIndex == 1,
            onTap: () {
              Navigator.pop(context); // Close drawer first
              if (currentIndex != 1) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Transaction()),
                );
              }
            },
          ),
          _DrawerItem(
            icon: Icons.pie_chart_rounded,
            title: 'Budgets',
            isSelected: currentIndex == 2,
            onTap: () {
              Navigator.pop(context); // Close drawer first
              if (currentIndex != 2) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BudgetsScreen(),
                  ),
                );
              }
            },
          ),
          _DrawerItem(
            icon: Icons.category_rounded,
            title: 'Analytics',
            isSelected: currentIndex == 3,
            onTap: () {
              Navigator.pop(context); // Close drawer first
              if (currentIndex != 3) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AnalyticsScreen(),
                  ),
                );
              }
            },
          ),
          _DrawerItem(
            icon: Icons.settings_rounded,
            title: 'Settings',
            isSelected: currentIndex == 4,
            onTap: () {
              Navigator.pop(context); // Close drawer first
              if (currentIndex != 4) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
              }
            },
          ),

          const Spacer(),
          const Divider(color: Colors.white12, indent: 16, endIndent: 16),

          _DrawerItem(
            icon: Icons.logout_rounded,
            title: 'Logout',
            iconColor: Colors.redAccent,
            textColor: Colors.redAccent,
            onTap: () {
              // 1. Clear user session & cached transactions/budgets in Provider
              context.read<FinanceProvider>().logout();

              // 2. Wipe navigation stack and return to AuthScreen
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const AuthScreen()),
                (route) => false,
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isSelected;
  final Color? iconColor;
  final Color? textColor;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isSelected = false,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        onTap: onTap,
        selected: isSelected,
        selectedTileColor: const Color(0xFF22B5B6).withValues(alpha: 0.15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(
          icon,
          color:
              iconColor ??
              (isSelected ? const Color(0xFF22B5B6) : Colors.white70),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textColor ?? (isSelected ? Colors.white : Colors.white70),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
