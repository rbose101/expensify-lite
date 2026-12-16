import 'package:expensify_lite/providers/finance_provider.dart';
import 'package:expensify_lite/widgets/add_budget_sheet.dart';
import 'package:expensify_lite/widgets/app_drawer.dart';
import 'package:expensify_lite/widgets/budget_item_card.dart';
import 'package:expensify_lite/widgets/monthly_cap_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class BudgetsScreen extends StatefulWidget {
  const BudgetsScreen({super.key});

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final int _selectedMonth = DateTime.now().month;
  final int _selectedYear = DateTime.now().year;

  void _showAddBudgetSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E273B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) =>
          AddBudgetSheet(month: _selectedMonth, year: _selectedYear),
    );
  }

  void _showBudgetOptionsSheet(Map<String, dynamic> item) {
    final TextEditingController limitController = TextEditingController(
      text: (item['limit'] as double).toStringAsFixed(0),
    );
    final Color accentColor = item['color'] as Color;
    final IconData icon = item['icon'] as IconData;
    final String budgetId = item['id'] as String;
    final String title = item['title'] as String;
    final double spent = item['spent'] as double;
    final double currentLimit = item['limit'] as double;

    bool isProcessing = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E273B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            final double progress = currentLimit > 0
                ? (spent / currentLimit).clamp(0.0, 1.0)
                : 0.0;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                MediaQuery.of(modalContext).viewInsets.bottom + 28,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag Handle
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Category Header
                  Row(
                    children: [
                      Container(
                        height: 48,
                        width: 48,
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(icon, color: accentColor, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '\$${spent.toStringAsFixed(0)} spent of \$${currentLimit.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: const Color(0xFF121929),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        spent >= currentLimit
                            ? const Color(0xFFFF7256)
                            : accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Edit Monthly Limit Field
                  TextField(
                    controller: limitController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Monthly Limit (\$)',
                      labelStyle: const TextStyle(color: Colors.white54),
                      prefixIcon: const Icon(
                        Icons.attach_money_rounded,
                        color: Color(0xFF24D19B),
                      ),
                      filled: true,
                      fillColor: const Color(0xFF121929),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Side-by-Side Delete & Save Changes Buttons
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFFFF7256),
                                width: 1.5,
                              ),
                              foregroundColor: const Color(0xFFFF7256),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            onPressed: isProcessing
                                ? null
                                : () async {
                                    setModalState(() => isProcessing = true);
                                    try {
                                      await modalContext
                                          .read<FinanceProvider>()
                                          .removeBudget(budgetId);
                                      if (modalContext.mounted) {
                                        Navigator.pop(modalContext);
                                      }
                                    } catch (e) {
                                      if (modalContext.mounted) {
                                        setModalState(
                                          () => isProcessing = false,
                                        );
                                        ScaffoldMessenger.of(modalContext)
                                            .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Failed to delete budget',
                                                ),
                                              ),
                                            );
                                      }
                                    }
                                  },
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                            ),
                            label: const Text(
                              'Delete',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF24D19B),
                              foregroundColor: const Color(0xFF0E1624),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            onPressed: isProcessing
                                ? null
                                : () async {
                                    final newLimit =
                                        double.tryParse(
                                          limitController.text.trim(),
                                        ) ??
                                        0.0;
                                    if (newLimit <= 0) {
                                      ScaffoldMessenger.of(modalContext)
                                          .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Please enter a valid limit greater than 0',
                                              ),
                                            ),
                                          );
                                      return;
                                    }

                                    setModalState(() => isProcessing = true);
                                    try {
                                      await modalContext
                                          .read<FinanceProvider>()
                                          .editBudget(
                                            id: budgetId,
                                            limit: newLimit,
                                          );
                                      if (modalContext.mounted) {
                                        Navigator.pop(modalContext);
                                      }
                                    } catch (e) {
                                      if (modalContext.mounted) {
                                        setModalState(
                                          () => isProcessing = false,
                                        );
                                        ScaffoldMessenger.of(modalContext)
                                            .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Failed to update budget',
                                                ),
                                              ),
                                            );
                                      }
                                    }
                                  },
                            child: isProcessing
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFF0E1624),
                                    ),
                                  )
                                : const Text(
                                    'Save Limit',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final financeProvider = context.watch<FinanceProvider>();

    // Build budget items with live 'spent' totals computed from transactions
    final List computedBudgets = financeProvider.budgets.map((budget) {
      final double spent = financeProvider.transactions
          .where(
            (tx) =>
                tx.type.toLowerCase() == 'expense' &&
                tx.categoryId == budget.categoryId &&
                tx.date.month == budget.month &&
                tx.date.year == budget.year,
          )
          .fold<double>(0.0, (sum, tx) => sum + tx.amount);

      final matchedCat = financeProvider.categories
          .where((c) => c.id == budget.categoryId)
          .firstOrNull;

      final String title =
          (budget.categoryName.isNotEmpty &&
              budget.categoryName != 'Uncategorized')
          ? budget.categoryName
          : (matchedCat?.name ?? 'Uncategorized');

      final String colorHex = matchedCat?.colorHex ?? budget.categoryColor;
      final String iconName = matchedCat?.iconName ?? budget.categoryIcon;

      return {
        'id': budget.id,
        'title': title,
        'spent': spent,
        'limit': budget.limit,
        'color': _parseHexColor(colorHex),
        'icon': _mapIconName(iconName),
      };
    }).toList();

    final double totalSpent = computedBudgets.fold(
      0.0,
      (sum, b) => sum + (b['spent'] as double),
    );
    final double totalLimit = computedBudgets.fold(
      0.0,
      (sum, b) => sum + (b['limit'] as double),
    );
    final double overallProgress = totalLimit > 0
        ? (totalSpent / totalLimit).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF121929),
      drawer: const AppDrawer(currentIndex: 2),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            if (financeProvider.isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Monthly Cap Progress Ring Card
                      MonthlyCapCard(
                        spent: totalSpent,
                        limit: totalLimit,
                        progress: overallProgress,
                      ),
                      const SizedBox(height: 22),

                      // 2. Section Header + Add New Budget Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Category Budgets',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _showAddBudgetSheet,
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFF24D19B)
                                  .withValues(alpha: 0.15),
                              foregroundColor: const Color(0xFF24D19B),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text(
                              'Add New',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // 3. Budget Cards List (Tap to Edit/Delete, Swipe to Delete)
                      if (computedBudgets.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E273B),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Text(
                            'No budgets set for this month yet.\nTap "Add New Budget" below to create one.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: computedBudgets.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = computedBudgets[index];
                            return GestureDetector(
                              onTap: () => _showBudgetOptionsSheet(item),
                              child: BudgetItemCard(item: item),
                            );
                          },
                        ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: GestureDetector(
        onTap: _showAddBudgetSheet,
        child: Container(
          margin: const EdgeInsets.only(bottom: 40, left: 10, right: 10),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E273B).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFF24D19B).withValues(alpha: 0.45),
              width: 1.2,
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_circle_outline_rounded, color: Color(0xFF24D19B)),
              SizedBox(width: 8),
              Text(
                'Add New Budget',
                style: TextStyle(
                  color: Color(0xFF24D19B),
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white, size: 28),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          const Text(
            'Budgets',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
            onPressed: _showAddBudgetSheet,
          ),
        ],
      ),
    );
  }

  Color _parseHexColor(String hex) {
    final cleaned = hex.replaceAll('#', '');
    if (cleaned.length == 6) {
      return Color(int.parse('FF$cleaned', radix: 16));
    }
    return const Color(0xFF14D990);
  }

  IconData _mapIconName(String iconName) {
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
      default:
        return Icons.category_rounded;
    }
  }
}
