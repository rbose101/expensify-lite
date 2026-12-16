import 'package:expensify_lite/pages/transaction.dart';
import 'package:expensify_lite/providers/finance_provider.dart';
import 'package:expensify_lite/widgets/transaction_details.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class RecentHeader extends StatelessWidget {
  const RecentHeader({super.key}); // Fixed constructor name

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Recent Transactions',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const Transaction()),
            ),
            child: const Text(
              'Show all',
              style: TextStyle(color: Colors.blueAccent),
            ),
          ),
        ],
      ),
    );
  }
}

class Recent extends StatelessWidget {
  const Recent({super.key}); // Fixed constructor name

  @override
  Widget build(BuildContext context) {
    // 1. Listen to FinanceProvider
    final financeProvider = context.watch<FinanceProvider>();
    final symbol = financeProvider.currencySymbol;
    final transactions = financeProvider.transactions;

    // 2. Show loading indicator while fetching
    if (financeProvider.isLoading) {
      return const Expanded(child: Center(child: CircularProgressIndicator()));
    }

    // 3. Handle empty state so ListView doesn't crash on fewer than 5 items
    if (transactions.isEmpty) {
      return const Expanded(
        child: Center(
          child: Text(
            'No recent transactions',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    // 4. Safely show up to 5 recent items (prevents RangeError if list has < 5 items)
    final itemCount = transactions.length > 5 ? 5 : transactions.length;

    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          final item = transactions[index];
          final isExpense = item.type.toLowerCase() == 'expense';

          return TextButton(
            style: ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.zero),
            ),
            onPressed: () => transactionDetails(context, item),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 25),
              child: Row(
                children: [
                  Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      color: isExpense
                          ? Colors.redAccent.withValues(alpha: 0.2)
                          : Colors.greenAccent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isExpense ? Icons.arrow_upward : Icons.arrow_downward,
                      color: isExpense ? Colors.redAccent : Colors.greenAccent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          item.categoryName,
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
                      color: isExpense ? Colors.redAccent : Colors.greenAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
