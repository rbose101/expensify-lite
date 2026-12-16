import 'package:expensify_lite/constants/constants.dart';
import 'package:expensify_lite/models/transaction.dart';
import 'package:expensify_lite/pages/analytics.dart';
import 'package:expensify_lite/pages/transaction.dart';
import 'package:expensify_lite/providers/finance_provider.dart';
import 'package:expensify_lite/widgets/spend_line_chart.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class CardsWidget extends StatefulWidget {
  const CardsWidget({super.key});

  @override
  State<CardsWidget> createState() => _CardsWidgetState();
}

class _CardsWidgetState extends State<CardsWidget> {
  final PageController _pageController = PageController(viewportFraction: 0.95);
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactions = context.watch<FinanceProvider>().transactions;

    final cards = [
      _buildBalanceCard(context, transactions),
      _buildExpenseCard(context, transactions),
      _buildIncomeCard(context, transactions),
    ];

    return Column(
      children: [
        SizedBox(
          height: 240,
          child: PageView.builder(
            controller: _pageController,
            padEnds: false,
            itemCount: cards.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              return Container(
                margin: EdgeInsets.only(left: index == 0 ? 16 : 8, right: 8),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: _getCardGradient(index),
                ),
                child: cards[index],
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        // Page indicator dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(cards.length, (index) {
            final bool isActive = _currentPage == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 6,
              width: isActive ? 18 : 6,
              decoration: BoxDecoration(
                color: isActive ? Colors.white : Colors.white30,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }

  Gradient _getCardGradient(int index) {
    switch (index) {
      case 0:
        return blueGradient;
      case 1:
        return gradient2; // Expense gradient
      case 2:
      default:
        return const LinearGradient(
          colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ); // Income gradient
    }
  }

  // ---------------------------------------------------------------------------
  // 1. TOTAL BALANCE CARD (Live Balance + Last 7 Days Spend Line Chart)
  // ---------------------------------------------------------------------------
  Widget _buildBalanceCard(
    BuildContext context,
    List<TransactionModel> transactions,
  ) {
    final financeProvider = context.read<FinanceProvider>();
    final symbol = financeProvider.currencySymbol;
    double totalIncome = 0;
    double totalExpense = 0;

    for (final tx in transactions) {
      if (tx.type.toLowerCase() == 'income') {
        totalIncome += tx.amount;
      } else {
        totalExpense += tx.amount;
      }
    }

    final double balance = totalIncome - totalExpense;

    // Build 7-day daily expense spots (oldest 6 days ago -> today at index 6)
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final List<FlSpot> dailySpots = List.generate(7, (i) {
      final targetDay = today.subtract(Duration(days: 6 - i));
      final dayTotal = transactions
          .where(
            (tx) =>
                tx.type.toLowerCase() == 'expense' &&
                tx.date.year == targetDay.year &&
                tx.date.month == targetDay.month &&
                tx.date.day == targetDay.day,
          )
          .fold<double>(0, (sum, tx) => sum + tx.amount);
      return FlSpot(i.toDouble(), dayTotal);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Balance',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  '${balance < 0 ? '-' : ''}$symbol${balance.abs().toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Spacer(),
            _buildActionButton(
              'Check',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const Transaction()),
              ),
            ),
          ],
        ),
        const Spacer(),
        Text("Last 7 Days Expenses", style: TextStyle(color: Colors.white70)),
        SizedBox(
          height: 100,
          width: double.infinity,
          child: SpendLineChart(
            highlightedIndex: 6, // Highlight today
            spots: dailySpots,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 2. EXPENSE CARD (Live Donut Chart + Top 3 Expense Categories)
  // ---------------------------------------------------------------------------
  // ---------------------------------------------------------------------------
  // 2. EXPENSE CARD (Live Donut Chart + Top 3 Categories from Database)
  // ---------------------------------------------------------------------------
  Widget _buildExpenseCard(
    BuildContext context,
    List<TransactionModel> transactions,
  ) {
    final financeProvider = context.read<FinanceProvider>();
    final symbol = financeProvider.currencySymbol;
    final categories = context.watch<FinanceProvider>().categories;
    final expenses = transactions
        .where((tx) => tx.type.toLowerCase() == 'expense')
        .toList();
    final double totalSpent = expenses.fold(0, (sum, tx) => sum + tx.amount);

    // Group expenses by resolved category name (using FinanceProvider.categories fallback)
    final Map<String, double> categoryTotals = {};
    final Map<String, Color> categoryColors = {};

    const fallbackPalette = [
      Colors.amberAccent,
      Colors.pinkAccent,
      Colors.cyanAccent,
    ];

    for (final tx in expenses) {
      final matchedCat = categories
          .where((c) => c.id == tx.categoryId)
          .firstOrNull;

      final String catName =
          (tx.categoryName.isNotEmpty && tx.categoryName != 'Uncategorized')
          ? tx.categoryName
          : (matchedCat?.name ?? 'Uncategorized');

      categoryTotals[catName] = (categoryTotals[catName] ?? 0) + tx.amount;

      if (!categoryColors.containsKey(catName) && matchedCat != null) {
        final cleanedHex = matchedCat.colorHex.replaceAll('#', '');
        if (cleanedHex.length == 6) {
          categoryColors[catName] = Color(
            int.parse('FF$cleanedHex', radix: 16),
          );
        }
      }
    }

    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top3 = sortedCategories.take(3).toList();

    Color getColorFor(int index, String name) {
      return categoryColors[name] ??
          fallbackPalette[index % fallbackPalette.length];
    }

    return Row(
      children: [
        // Left: Donut / Pie Chart
        SizedBox(
          width: 130,
          height: 130,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 38,
                  sections: top3.isEmpty
                      ? [
                          PieChartSectionData(
                            value: 1,
                            color: Colors.white24,
                            radius: 18,
                            showTitle: false,
                          ),
                        ]
                      : List.generate(top3.length, (i) {
                          return PieChartSectionData(
                            value: top3[i].value,
                            color: getColorFor(i, top3[i].key),
                            radius: 18,
                            showTitle: false,
                          );
                        }),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Spent',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  Text(
                    '$symbol${totalSpent.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 20),
        // Right: Title & Category Legend
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Expenses',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  _buildActionButton(
                    'Details',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AnalyticsScreen(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (top3.isEmpty)
                const Text(
                  'No expenses yet',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                )
              else
                ...List.generate(top3.length, (i) {
                  final entry = top3[i];
                  final pct = totalSpent > 0
                      ? ((entry.value / totalSpent) * 100).round()
                      : 0;
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: i < top3.length - 1 ? 8 : 0,
                    ),
                    child: _buildLegendItem(
                      getColorFor(i, entry.key),
                      entry.key,
                      '$pct%',
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 3. INCOME CARD (Live Income Total + Top 2 Sources + Pie Chart)
  // ---------------------------------------------------------------------------
  Widget _buildIncomeCard(
    BuildContext context,
    List<TransactionModel> transactions,
  ) {
    final financeProvider = context.read<FinanceProvider>();
    final symbol = financeProvider.currencySymbol;
    final categories = context.watch<FinanceProvider>().categories;
    final incomes = transactions
        .where((tx) => tx.type.toLowerCase() == 'income')
        .toList();
    final double totalIncome = incomes.fold(0, (sum, tx) => sum + tx.amount);

    final Map<String, double> sourceTotals = {};
    final Map<String, Color> sourceColors = {};

    const fallbackPalette = [Colors.white, Colors.lightGreenAccent];

    for (final tx in incomes) {
      final matchedCat = categories
          .where((c) => c.id == tx.categoryId)
          .firstOrNull;

      final String catName =
          (tx.categoryName.isNotEmpty && tx.categoryName != 'Uncategorized')
          ? tx.categoryName
          : (matchedCat?.name ?? 'Uncategorized');

      sourceTotals[catName] = (sourceTotals[catName] ?? 0) + tx.amount;

      if (!sourceColors.containsKey(catName) && matchedCat != null) {
        final cleanedHex = matchedCat.colorHex.replaceAll('#', '');
        if (cleanedHex.length == 6) {
          sourceColors[catName] = Color(int.parse('FF$cleanedHex', radix: 16));
        }
      }
    }

    final sortedSources = sourceTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top2 = sortedSources.take(2).toList();

    Color getColorFor(int index, String name) {
      return sourceColors[name] ??
          fallbackPalette[index % fallbackPalette.length];
    }

    return Row(
      children: [
        // Left: Income Summary & Sources
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Total Income',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                '+$symbol${totalIncome.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (top2.isEmpty)
                const Text(
                  'No income yet',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                )
              else
                ...List.generate(top2.length, (i) {
                  final entry = top2[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildLegendItem(
                      getColorFor(i, entry.key),
                      entry.key,
                      '$symbol${entry.value.toStringAsFixed(0)}',
                    ),
                  );
                }),
              const SizedBox(height: 4),
              _buildActionButton(
                'View All',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AnalyticsScreen()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Right: Solid Pie Chart
        SizedBox(
          width: 130,
          height: 130,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 0,
              sections: top2.isEmpty
                  ? [
                      PieChartSectionData(
                        value: 1,
                        color: Colors.white24,
                        title: '0%',
                        radius: 60,
                        titleStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ]
                  : List.generate(top2.length, (i) {
                      final sliceColor = getColorFor(i, top2[i].key);
                      final pct = totalIncome > 0
                          ? ((top2[i].value / totalIncome) * 100).round()
                          : 0;
                      return PieChartSectionData(
                        value: top2[i].value,
                        color: sliceColor,
                        title: '$pct%',
                        radius: 60,
                        titleStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: sliceColor.computeLuminance() > 0.5
                              ? Colors.black87
                              : Colors.white,
                        ),
                      );
                    }),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // SHARED HELPERS
  // ---------------------------------------------------------------------------
  Widget _buildLegendItem(Color color, String label, String value) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(String text, {required VoidCallback onPressed}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        ),
        minimumSize: const WidgetStatePropertyAll(Size.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: WidgetStatePropertyAll(
          Colors.white.withValues(alpha: 0.18),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. SUMMARY CARD (Used on Transaction Screen)
// ---------------------------------------------------------------------------

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final financeProvider = context.read<FinanceProvider>();
    final symbol = financeProvider.currencySymbol;
    final transactions = context.watch<FinanceProvider>().transactions;
    final now = DateTime.now();

    // Previous month & year (handles January -> December of prior year)
    final prevMonth = now.month == 1 ? 12 : now.month - 1;
    final prevYear = now.month == 1 ? now.year - 1 : now.year;

    double totalIncome = 0;
    double totalExpense = 0;
    double currentMonthNet = 0;
    double prevMonthNet = 0;

    for (final tx in transactions) {
      final isIncome = tx.type.toLowerCase() == 'income';

      // Overall totals for Total Balance
      if (isIncome) {
        totalIncome += tx.amount;
      } else {
        totalExpense += tx.amount;
      }

      // Current month net balance
      if (tx.date.month == now.month && tx.date.year == now.year) {
        currentMonthNet += isIncome ? tx.amount : -tx.amount;
      }

      // Last month net balance
      if (tx.date.month == prevMonth && tx.date.year == prevYear) {
        prevMonthNet += isIncome ? tx.amount : -tx.amount;
      }
    }

    final double netBalance = totalIncome - totalExpense;
    final double dollarDiff = currentMonthNet - prevMonthNet;
    final bool isPositiveTrend = dollarDiff >= 0;

    return Padding(
      padding: const EdgeInsets.all(15),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: blueGradient,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Summary',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 30,
              ),
            ),
            const Divider(color: Colors.white30),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Balance',
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                    Text(
                      '${netBalance < 0 ? '-' : ''}$symbol${netBalance.abs().toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  height: 33,
                  decoration: BoxDecoration(
                    color: (isPositiveTrend ? Colors.green : Colors.redAccent)
                        .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isPositiveTrend
                            ? Icons.trending_up
                            : Icons.trending_down,
                        color: isPositiveTrend
                            ? Colors.greenAccent
                            : Colors.redAccent,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${dollarDiff >= 0 ? '+' : '-'}$symbol${dollarDiff.abs().toStringAsFixed(0)}',
                        style: TextStyle(
                          color: isPositiveTrend
                              ? Colors.greenAccent
                              : Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
