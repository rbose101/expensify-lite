import 'package:expensify_lite/models/category.dart';
import 'package:expensify_lite/providers/finance_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AddBudgetSheet extends StatefulWidget {
  final int month;
  final int year;

  const AddBudgetSheet({super.key, required this.month, required this.year});

  @override
  State<AddBudgetSheet> createState() => _AddBudgetSheetState();
}

class _AddBudgetSheetState extends State<AddBudgetSheet> {
  final TextEditingController _limitController = TextEditingController();
  String? _selectedCategoryId;
  bool _isSaving = false;

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _submit(List<CategoryModel> expenseCategories) async {
    final categoryId =
        _selectedCategoryId ??
        (expenseCategories.isNotEmpty ? expenseCategories.first.id : null);
    final limit = double.tryParse(_limitController.text.trim()) ?? 0;

    if (categoryId == null || limit <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category and enter a valid limit'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await context.read<FinanceProvider>().createBudget(
        categoryId: categoryId,
        limit: limit,
        month: widget.month,
        year: widget.year,
      );

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to create budget.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final financeProvider = context.watch<FinanceProvider>();
    final symbol = financeProvider.currencySymbol;
    // Budgets only apply to 'expense' categories, excluding ones that already
    // have a budget for this month/year
    final budgetedCategoryIds = financeProvider.budgets
        .where((b) => b.month == widget.month && b.year == widget.year)
        .map((b) => b.categoryId)
        .toSet();

    final availableCategories = financeProvider.categories
        .where(
          (cat) =>
              cat.type.toLowerCase() == 'expense' &&
              !budgetedCategoryIds.contains(cat.id),
        )
        .toList();

    // Ensure selected ID stays valid
    final String? effectiveCategoryId =
        availableCategories.any((c) => c.id == _selectedCategoryId)
        ? _selectedCategoryId
        : (availableCategories.isNotEmpty
              ? availableCategories.first.id
              : null);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Create New Budget',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // Category Dropdown populated from MongoDB expense categories
          if (availableCategories.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF121929),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'All expense categories already have budgets for this month.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            )
          else
            DropdownButtonFormField<String>(
              initialValue: effectiveCategoryId,
              dropdownColor: const Color(0xFF1D263B),
              style: const TextStyle(color: Colors.white, fontSize: 15),
              decoration: InputDecoration(
                labelText: 'Category',
                labelStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: const Color(0xFF121929),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              items: availableCategories.map((cat) {
                return DropdownMenuItem<String>(
                  value: cat.id,
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: _parseHexColor(cat.colorHex),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(cat.name),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (val) => setState(() => _selectedCategoryId = val),
            ),

          const SizedBox(height: 14),

          TextField(
            controller: _limitController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Monthly Limit ($symbol)',
              labelStyle: const TextStyle(color: Colors.white54),
              filled: true,
              fillColor: const Color(0xFF121929),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF24D19B),
                foregroundColor: const Color(0xFF0E1624),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: (_isSaving || availableCategories.isEmpty)
                  ? null
                  : () => _submit(availableCategories),
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF0E1624),
                      ),
                    )
                  : const Text(
                      'Save Budget',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
            ),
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
    return const Color(0xFF20C9C9);
  }
}
