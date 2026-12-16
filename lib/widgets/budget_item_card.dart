import 'package:expensify_lite/providers/finance_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class BudgetItemCard extends StatelessWidget {
  final Map<String, dynamic> item;

  const BudgetItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final financeProvider = context.read<FinanceProvider>();
    final symbol = financeProvider.currencySymbol;
    final double spent = item['spent'];
    final double limit = item['limit'];
    final double remaining = (limit - spent).clamp(0.0, limit);
    final double progress = (spent / limit).clamp(0.0, 1.0);
    final Color color = item['color'];
    final bool isNearLimit = progress >= 0.85;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E273B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item['icon'] as IconData, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$symbol${spent.toStringAsFixed(0)} of $symbol${limit.toStringAsFixed(0)} spent',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                remaining > 0
                    ? '$symbol${remaining.toStringAsFixed(0)} left'
                    : 'Limit reached',
                style: TextStyle(
                  color: isNearLimit
                      ? const Color(0xFFFF7256)
                      : const Color(0xFF24D19B),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: const Color(0xFF2D374D),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
