import 'package:expensify_lite/constants/constants.dart';
import 'package:expensify_lite/models/transaction.dart';
import 'package:expensify_lite/providers/finance_provider.dart';
import 'package:expensify_lite/widgets/app_drawer.dart';
import 'package:expensify_lite/widgets/cards.dart';
import 'package:expensify_lite/widgets/custom_floating_button.dart';
import 'package:expensify_lite/widgets/filter_chips.dart';
import 'package:expensify_lite/widgets/topbar.dart';
import 'package:expensify_lite/widgets/transaction_bottomsheet.dart';
import 'package:expensify_lite/widgets/transaction_details.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class Transaction extends StatefulWidget {
  const Transaction({super.key}); // Fixed constructor name

  @override
  State<Transaction> createState() => _TransactionState();
}

class _TransactionState extends State<Transaction> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final financeProvider = context.watch<FinanceProvider>();
    final List<String> filterChips = [
      'All',
      'Income',
      'Expenses',
      ...{for (final cat in financeProvider.categories) cat.name},
    ];
    final String activeCategory = filterChips.contains(_selectedCategory)
        ? _selectedCategory
        : 'All';
    return Scaffold(
      floatingActionButton: GradientFAB(
        onPressed: () => showAddTransactionBottomSheet(context),
      ),
      key: _scaffoldKey,
      drawer: const AppDrawer(currentIndex: 1),
      body: Container(
        decoration: BoxDecoration(gradient: gradient3),
        child: SafeArea(
          child: Column(
            children: [
              TransactionTopbar(
                onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                onSeatchTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Feature Comming Soon..."),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
              const SummaryCard(),
              CategoryFilterChips(
                categories: filterChips,
                selectedCategory: activeCategory,
                onSelected: (category) {
                  setState(() => _selectedCategory = category);
                },
              ),
              const SizedBox(height: 15),
              // Pass the selected filter chip to TransactionList
              TransactionList(selectedCategory: _selectedCategory),
            ],
          ),
        ),
      ),
    );
  }
}

class TransactionList extends StatelessWidget {
  final String selectedCategory;

  const TransactionList({super.key, this.selectedCategory = 'All'});

  @override
  Widget build(BuildContext context) {
    final financeProvider = context.watch<FinanceProvider>();
    final symbol = financeProvider.currencySymbol;
    if (financeProvider.isLoading) {
      return const Expanded(child: Center(child: CircularProgressIndicator()));
    }

    if (financeProvider.errorMessage != null) {
      return Expanded(
        child: Center(
          child: Text(
            'Error: ${financeProvider.errorMessage}',
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      );
    }

    // 1. Filter transactions based on the selected chip
    final List<TransactionModel> filteredTransactions =
        financeProvider.transactions.where((tx) {
            if (selectedCategory == 'All') return true;
            if (selectedCategory == 'Income') {
              return tx.type.toLowerCase() == 'income';
            }
            if (selectedCategory == 'Expenses') {
              return tx.type.toLowerCase() == 'expense';
            }
            final categoryName = _getCategoryName(tx, financeProvider);
            return categoryName.toLowerCase() == selectedCategory.toLowerCase();
          }).toList()
          // 2. Sort newest first so months appear in descending order (Dec 2026 -> Nov 2026 -> ...)
          ..sort((a, b) => b.date.compareTo(a.date));

    if (filteredTransactions.isEmpty) {
      return const Expanded(
        child: Center(
          child: Text(
            'No transactions found',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    // 3. Group sorted transactions by "Month Year" (Dart Maps preserve insertion order)
    final Map<String, List<TransactionModel>> groupedByMonth = {};
    for (final tx in filteredTransactions) {
      final monthHeader = _formatMonthYear(tx.date);
      groupedByMonth.putIfAbsent(monthHeader, () => []).add(tx);
    }

    final monthEntries = groupedByMonth.entries.toList();

    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(15, 0, 15, 24),
        itemCount: monthEntries.length,
        itemBuilder: (context, sectionIndex) {
          final monthTitle = monthEntries[sectionIndex].key;
          final monthTransactions = monthEntries[sectionIndex].value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Month Section Header (e.g., "December 2026")
              Padding(
                padding: EdgeInsets.only(
                  top: sectionIndex == 0 ? 4 : 20,
                  bottom: 10,
                  left: 4,
                ),
                child: Text(
                  monthTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Rounded Card Container for that month's transactions
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1D263B),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: monthTransactions.length,
                  separatorBuilder: (_, _) =>
                      const Divider(color: Colors.white12, height: 1),
                  itemBuilder: (context, index) {
                    final item = monthTransactions[index];
                    final isExpense = item.type.toLowerCase() == 'expense';
                    final Color baseColor = isExpense
                        ? Colors.redAccent
                        : Colors.greenAccent;
                    final String categoryName = _getCategoryName(
                      item,
                      financeProvider,
                    );

                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => transactionDetails(context, item),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              height: 48,
                              width: 48,
                              decoration: BoxDecoration(
                                color: baseColor.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isExpense
                                    ? Icons.arrow_upward
                                    : Icons.arrow_downward,
                                color: baseColor,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    categoryName,
                                    style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${isExpense ? '-' : '+'}$symbol${item.amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: baseColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatMonthYear(DateTime date) {
    final local = date.toLocal();
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[local.month - 1]} ${local.year}';
  }

  String _getCategoryName(TransactionModel item, FinanceProvider provider) {
    if (item.categoryName.isNotEmpty && item.categoryName != 'Uncategorized') {
      return item.categoryName;
    }
    try {
      return provider.categories
          .firstWhere((cat) => cat.id == item.categoryId)
          .name;
    } catch (_) {
      return 'Uncategorised';
    }
  }
}
