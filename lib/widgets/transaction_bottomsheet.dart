import 'package:expensify_lite/providers/finance_provider.dart';
import 'package:expensify_lite/widgets/add_category.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void showAddTransactionBottomSheet(BuildContext context) {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  final financeProvider = context.read<FinanceProvider>();

  final symbol = financeProvider.currencySymbol;
  String selectedType = 'Expense'; // 'Expense' or 'Income'
  String? selectedCategoryId;
  bool isSaving = false;
  DateTime selectedDate = DateTime.now();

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
          final financeProvider = modalContext.watch<FinanceProvider>();

          // Filter categories to match the selected tab ('expense' or 'income')
          final filteredCategories = financeProvider.categories
              .where(
                (cat) => cat.type.toLowerCase() == selectedType.toLowerCase(),
              )
              .toList();

          // Sync selectedCategoryId directly if null or not in the filtered list
          if (filteredCategories.isEmpty) {
            selectedCategoryId = null;
          } else if (!filteredCategories.any(
            (c) => c.id == selectedCategoryId,
          )) {
            selectedCategoryId = filteredCategories.first.id;
          }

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
                    'Add New Transaction',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Income / Expense Segmented Picker
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF121929),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setModalState(() {
                              selectedType = 'Expense';
                              selectedCategoryId = null;
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selectedType == 'Expense'
                                    ? const Color(0xFFFF7256)
                                          .withValues(alpha: 0.2)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Expense',
                                style: TextStyle(
                                  color: selectedType == 'Expense'
                                      ? const Color(0xFFFF7256)
                                      : Colors.white54,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setModalState(() {
                              selectedType = 'Income';
                              selectedCategoryId = null;
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selectedType == 'Income'
                                    ? const Color(0xFF14D990)
                                          .withValues(alpha: 0.2)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Income',
                                style: TextStyle(
                                  color: selectedType == 'Income'
                                      ? const Color(0xFF14D990)
                                      : Colors.white54,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title Input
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

                  // Amount Input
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

                  // Optional Note Input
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

                  // Category Selection (Loaded from MongoDB)
                  const Text(
                    'Category',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  if (filteredCategories.isEmpty)
                    const Text(
                      'No categories found for this type.',
                      style: TextStyle(color: Colors.white54, fontSize: 13),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...filteredCategories.map((cat) {
                          final isSelected = selectedCategoryId == cat.id;
                          return GestureDetector(
                            onTap: () => setModalState(
                              () => selectedCategoryId = cat.id,
                            ),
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
                        }),
                      ],
                    ),
                  const SizedBox(height: 5),
                  // "+ Add" chip button at the end of the category chips
                  GestureDetector(
                    onTap: () async {
                      final newCategoryId = await showAddCategoryDialog(
                        modalContext,
                        selectedType.toLowerCase(), // 'expense' or 'income'
                      );
                      if (newCategoryId != null && modalContext.mounted) {
                        setModalState(() => selectedCategoryId = newCategoryId);
                      }
                    },
                    child: Chip(
                      avatar: const Icon(
                        Icons.add,
                        size: 16,
                        color: Color(0xFF24D19B),
                      ),
                      label: const Text('New'),
                      backgroundColor: const Color(0xFF24D19B)
                          .withValues(alpha: 0.15),
                      labelStyle: const TextStyle(
                        color: Color(0xFF24D19B),
                        fontWeight: FontWeight.bold,
                      ),
                      side: BorderSide(
                        color: const Color(0xFF24D19B).withValues(alpha: 0.45),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save Button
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
                                  selectedCategoryId == null) {
                                ScaffoldMessenger.of(modalContext).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Enter a title, valid amount, and category',
                                    ),
                                  ),
                                );
                                return;
                              }

                              setModalState(() => isSaving = true);

                              try {
                                await modalContext
                                    .read<FinanceProvider>()
                                    .createTransaction(
                                      title: title,
                                      amount: amount, // Always positive; type handles +/-
                                      type: selectedType.toLowerCase(),
                                      categoryId: selectedCategoryId!,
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
                                            'Failed to save transaction',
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
                              'Save Transaction',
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
