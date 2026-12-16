import 'package:expensify_lite/models/transaction.dart';
import 'package:expensify_lite/providers/finance_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<dynamic> transactionDetails(
  BuildContext context,
  TransactionModel transaction,
) {
  final financeProvider = context.read<FinanceProvider>();
  final symbol = financeProvider.currencySymbol;
  final bool isExpense = transaction.type.toLowerCase() == 'expense';
  final Color accentColor = isExpense
      ? const Color(0xFFFF7256)
      : const Color(0xFF14D990);

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF1E273B),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (modalContext) {
      final categories = modalContext.watch<FinanceProvider>().categories;
      final matchedCat = categories
          .where((c) => c.id.isNotEmpty && c.id == transaction.categoryId)
          .firstOrNull;

      final String displayCategoryName =
          matchedCat?.name ??
          ((transaction.categoryName.isNotEmpty &&
                  transaction.categoryName != 'Uncategorized')
              ? transaction.categoryName
              : 'Uncategorized');

      final String displayCategoryIcon =
          matchedCat?.iconName ?? transaction.categoryIcon;
      final Color categoryColor = _parseHexColor(
        matchedCat?.colorHex ?? transaction.categoryColor,
      );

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
            // 1. Top Drag Handle Bar
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Header Row ('Transaction Details' + Edit Icon Button)
            Row(
              children: [
                const SizedBox(width: 40), // Balances the right edit icon
                const Expanded(
                  child: Text(
                    'Transaction Details',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.edit_rounded,
                    color: Colors.white70,
                    size: 20,
                  ),
                  onPressed: () {
                    Navigator.pop(modalContext);
                    _showEditTransactionSheet(context, transaction);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 3. Centered Category Icon Badge
            Container(
              height: 62,
              width: 62,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _mapIconName(displayCategoryIcon),
                color: categoryColor,
                size: 30,
              ),
            ),
            const SizedBox(height: 14),

            // 4. Title & Large Bold Amount
            Text(
              transaction.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${isExpense ? '-' : '+'}$symbol${transaction.amount.toStringAsFixed(2)}',
              style: TextStyle(
                color: accentColor,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 22),

            // 5. Metadata Card Container (#121929)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF121929),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  // Category Row with Pill Badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Category',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _mapIconName(displayCategoryIcon),
                              color: categoryColor,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              displayCategoryName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Type Row
                  _buildDetailRow(
                    label: 'Type',
                    value: isExpense ? 'Expense' : 'Income',
                    valueColor: accentColor,
                  ),
                  const SizedBox(height: 16),

                  // Date & Time Row
                  _buildDetailRow(
                    label: 'Date & Time',
                    value: _formatDateTime(transaction.date),
                  ),

                  // Note Row (shown only if note is present)
                  if (transaction.note != null &&
                      transaction.note!.trim().isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildDetailRow(
                      label: 'Note',
                      value: transaction.note!.trim(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 6. Side-by-Side Bottom Action Buttons (Delete + Edit Transaction)
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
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
                      onPressed: () async {
                        try {
                          await modalContext
                              .read<FinanceProvider>()
                              .removeTransaction(transaction.id);
                          if (modalContext.mounted) {
                            Navigator.pop(modalContext);
                          }
                        } catch (e) {
                          if (modalContext.mounted) {
                            ScaffoldMessenger.of(modalContext).showSnackBar(
                              SnackBar(
                                content: Text('Failed to Delete Transaction'),
                              ),
                            );
                          }
                        }
                      },
                      child: const Text(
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
                      onPressed: () {
                        Navigator.pop(modalContext);
                        _showEditTransactionSheet(context, transaction);
                      },
                      child: const Text(
                        'Edit Transaction',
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
}

// =============================================================================
// EDIT TRANSACTION BOTTOM SHEET (Triggered by Edit Icon or Edit Button)
// =============================================================================

void _showEditTransactionSheet(
  BuildContext context,
  TransactionModel transaction,
) {
  final titleController = TextEditingController(text: transaction.title);
  final amountController = TextEditingController(
    text: transaction.amount.toString(),
  );
  final noteController = TextEditingController(text: transaction.note ?? '');

  String selectedType = transaction.type.toLowerCase() == 'income'
      ? 'Income'
      : 'Expense';
  String? selectedCategoryId = transaction.categoryId;
  DateTime selectedDate = transaction.date.toLocal();
  bool isSaving = false;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF1E273B),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (modalContext) {
      final financeProvider = context.read<FinanceProvider>();
      final symbol = financeProvider.currencySymbol;
      return StatefulBuilder(
        builder: (modalContext, setModalState) {
          final financeProvider = modalContext.watch<FinanceProvider>();
          final filteredCategories = financeProvider.categories
              .where(
                (cat) => cat.type.toLowerCase() == selectedType.toLowerCase(),
              )
              .toList();

          final String? effectiveCategoryId =
              filteredCategories.any((c) => c.id == selectedCategoryId)
              ? selectedCategoryId
              : (filteredCategories.isNotEmpty
                    ? filteredCategories.first.id
                    : null);

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(modalContext).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Edit Transaction',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Title',
                      labelStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: const Color(0xFF121929),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Amount ($symbol)',
                      labelStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: const Color(0xFF121929),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: noteController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Note (optional)',
                      labelStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: const Color(0xFF121929),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Date & Time Picker Row
                  Row(
                    children: [
                      // Date Picker Field
                      Expanded(
                        flex: 3,
                        child: GestureDetector(
                          onTap: () async {
                            final DateTime? picked = await showDatePicker(
                              context: modalContext,
                              initialDate: selectedDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2030),
                              builder: (context, child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: const ColorScheme.dark(
                                      primary: Color(0xFF24D19B),
                                      onPrimary: Color(0xFF0E1624),
                                      surface: Color(0xFF1E273B),
                                      onSurface: Colors.white,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );

                            if (picked != null && modalContext.mounted) {
                              setModalState(() {
                                selectedDate = DateTime(
                                  picked.year,
                                  picked.month,
                                  picked.day,
                                  selectedDate.hour,
                                  selectedDate.minute,
                                );
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 15,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF121929),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_rounded,
                                  color: Color(0xFF24D19B),
                                  size: 17,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _formatPickerDate(selectedDate),
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Time Picker Field
                      Expanded(
                        flex: 2,
                        child: GestureDetector(
                          onTap: () async {
                            final TimeOfDay? pickedTime = await showTimePicker(
                              context: modalContext,
                              initialTime: TimeOfDay.fromDateTime(selectedDate),
                              builder: (context, child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: const ColorScheme.dark(
                                      primary: Color(0xFF24D19B),
                                      onPrimary: Color(0xFF0E1624),
                                      surface: Color(0xFF1E273B),
                                      onSurface: Colors.white,
                                    ),
                                    timePickerTheme: TimePickerThemeData(
                                      backgroundColor: const Color(0xFF1E273B),
                                      hourMinuteColor: const Color(0xFF121929),
                                      hourMinuteTextColor: Colors.white,
                                      dialBackgroundColor: const Color(
                                        0xFF121929,
                                      ),
                                      dialHandColor: const Color(0xFF24D19B),
                                      dayPeriodColor: const Color(0xFF24D19B)
                                          .withValues(alpha: 0.2),
                                      dayPeriodTextColor: const Color(
                                        0xFF24D19B,
                                      ),
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );

                            if (pickedTime != null && modalContext.mounted) {
                              setModalState(() {
                                selectedDate = DateTime(
                                  selectedDate.year,
                                  selectedDate.month,
                                  selectedDate.day,
                                  pickedTime.hour,
                                  pickedTime.minute,
                                );
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 15,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF121929),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  color: Color(0xFF24D19B),
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _formatPickerTime(selectedDate),
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  const Text(
                    'Category',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: filteredCategories.map((cat) {
                      final isSelected = effectiveCategoryId == cat.id;
                      return GestureDetector(
                        onTap: () =>
                            setModalState(() => selectedCategoryId = cat.id),
                        child: Chip(
                          label: Text(cat.name),
                          backgroundColor: isSelected
                              ? const Color(0xFF24D19B)
                              : const Color(0xFF121929),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? const Color(0xFF0E1624)
                                : Colors.white70,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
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
                      onPressed: isSaving
                          ? null
                          : () async {
                              final title = titleController.text.trim();
                              final amount =
                                  double.tryParse(
                                    amountController.text.trim(),
                                  ) ??
                                  0.0;
                              if (title.isEmpty ||
                                  amount <= 0 ||
                                  effectiveCategoryId == null) {
                                return;
                              }

                              setModalState(() => isSaving = true);
                              try {
                                await modalContext
                                    .read<FinanceProvider>()
                                    .editTransaction(
                                      id: transaction.id,
                                      title: title,
                                      amount: amount,
                                      categoryId: effectiveCategoryId,
                                      date: selectedDate,
                                      note: noteController.text.trim(),
                                    );
                                if (modalContext.mounted) {
                                  Navigator.pop(modalContext);
                                }
                              } catch (e) {
                                if (modalContext.mounted) {
                                  setModalState(() => isSaving = false);
                                  ScaffoldMessenger.of(modalContext)
                                      .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Failed to Update Transaction',
                                          ),
                                        ),
                                      );
                                }
                              }
                            },
                      child: isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF0E1624),
                              ),
                            )
                          : const Text(
                              'Update Transaction',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

// =============================================================================
// HELPERS
// =============================================================================

Widget _buildDetailRow({
  required String label,
  required String value,
  Color valueColor = Colors.white,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(width: 16),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: valueColor,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ],
  );
}

String _formatDateTime(DateTime dt) {
  final local = dt.toLocal();
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final monthStr = months[local.month - 1];
  final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minuteStr = local.minute.toString().padLeft(2, '0');
  final amPm = local.hour >= 12 ? 'PM' : 'AM';
  return '$monthStr ${local.day}, ${local.year} • $hour12:$minuteStr $amPm';
}

Color _parseHexColor(String hex) {
  final cleaned = hex.replaceAll('#', '');
  if (cleaned.length == 6) {
    return Color(int.parse('FF$cleaned', radix: 16));
  }
  return const Color(0xFF20C9C9);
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
    case 'wallet':
    case 'salary':
      return Icons.account_balance_wallet_rounded;
    default:
      return Icons.category_rounded;
  }
}

String _formatPickerDate(DateTime date) {
  final now = DateTime.now();
  final isToday =
      date.year == now.year && date.month == now.month && date.day == now.day;

  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final formatted = '${months[date.month - 1]} ${date.day}, ${date.year}';
  return isToday ? 'Today, $formatted' : formatted;
}

String _formatPickerTime(DateTime date) {
  final int hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final String minute = date.minute.toString().padLeft(2, '0');
  final String period = date.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $period';
}
