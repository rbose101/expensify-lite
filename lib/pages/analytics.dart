import 'package:expensify_lite/constants/constants.dart';
import 'package:expensify_lite/models/category.dart';
import 'package:expensify_lite/providers/finance_provider.dart';
import 'package:expensify_lite/widgets/add_category.dart';
import 'package:expensify_lite/widgets/app_drawer.dart';
import 'package:expensify_lite/widgets/custom_floating_button.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _analysisType = 'Expense'; // 'Expense' or 'Income'

  // Null means "All Time"; otherwise filters by selected month & year
  DateTime? _selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );

  static const List<Color> _fallbackPalette = [
    Color(0xFF14D990),
    Color(0xFFFF7256),
    Color(0xFF20C9C9),
    Color(0xFF9B5DE5),
    Color(0xFFF5B041),
    Color(0xFF30D5F3),
  ];

  void _showCategoryOptionsSheet(
    Map<String, dynamic> item,
    String currencySymbol,
  ) {
    final Color accentColor = item['color'] as Color;
    final IconData icon = item['icon'] as IconData;
    final String name = item['name'] as String;
    final double amount = item['amount'] as double;
    final CategoryModel? category = item['category'] as CategoryModel?;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E273B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalContext) {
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
                          name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$_analysisType • $currencySymbol${amount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              if (category == null || category.isSystemCategory)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Uncategorized entries cannot be edited or deleted.',
                    style: TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                )
              else ...[
                // Edit Category Option
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  tileColor: const Color(0xFF121929),
                  leading: const Icon(
                    Icons.edit_rounded,
                    color: Color(0xFF24D19B),
                  ),
                  title: const Text(
                    'Edit Category',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Change name, icon, or accent color',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(modalContext);
                    _showEditCategoryDialog(category);
                  },
                ),
                const SizedBox(height: 10),

                // Delete Category Option
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  tileColor: const Color(0xFFFF7256).withValues(alpha: 0.12),
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFFFF7256),
                  ),
                  title: const Text(
                    'Delete Category',
                    style: TextStyle(
                      color: Color(0xFFFF7256),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Remove this category from your list',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  onTap: () => _confirmDeleteCategory(modalContext, category),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showEditCategoryDialog(CategoryModel category) {
    final nameController = TextEditingController(text: category.name);
    String selectedHex = category.colorHex.isNotEmpty
        ? category.colorHex
        : '#20C9C9';
    String selectedIcon = category.iconName.isNotEmpty
        ? category.iconName
        : 'category';
    bool isSaving = false;

    const List<String> colorHexOptions = [
      '#14D990',
      '#20C9C9',
      '#FF7256',
      '#9B5DE5',
      '#F5B041',
      '#30D5F3',
    ];

    const List<String> iconOptions = [
      'restaurant',
      'directions_car',
      'shopping_bag',
      'home',
      'receipt',
      'movie',
      'wallet',
      'category',
    ];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E273B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Edit Category',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Category Name',
                        labelStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: const Color(0xFF121929),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Icon',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: iconOptions.map((iconKey) {
                        final isSelected = selectedIcon == iconKey;
                        return GestureDetector(
                          onTap: () =>
                              setDialogState(() => selectedIcon = iconKey),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF24D19B)
                                        .withValues(alpha: 0.2)
                                  : const Color(0xFF121929),
                              borderRadius: BorderRadius.circular(10),
                              border: isSelected
                                  ? Border.all(
                                      color: const Color(0xFF24D19B),
                                      width: 1.5,
                                    )
                                  : null,
                            ),
                            child: Icon(
                              mapIconName(iconKey),
                              color: isSelected
                                  ? const Color(0xFF24D19B)
                                  : Colors.white70,
                              size: 20,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Accent Color',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: colorHexOptions.map((hex) {
                        final color = _parseHexColor(hex, 0);
                        final isSelected =
                            selectedHex.toUpperCase() == hex.toUpperCase();
                        return GestureDetector(
                          onTap: () => setDialogState(() => selectedHex = hex),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(color: Colors.white, width: 2.5)
                                  : null,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF24D19B),
                    foregroundColor: const Color(0xFF0E1624),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          final updatedName = nameController.text.trim();
                          if (updatedName.isEmpty || !mounted) return;

                          // Look these up before the async gap
                          final provider = context.read<FinanceProvider>();
                          final messenger = ScaffoldMessenger.of(context);

                          setDialogState(() => isSaving = true);
                          try {
                            await provider.editCategory(
                              id: category.id,
                              name: updatedName,
                              type: category.type,
                              iconName: selectedIcon,
                              colorHex: selectedHex,
                            );

                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }
                          } catch (e) {
                            if (dialogContext.mounted) {
                              setDialogState(() => isSaving = false);
                            }
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Failed to update category'),
                              ),
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF0E1624),
                          ),
                        )
                      : const Text(
                          'Save Changes',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showMonthPickerDialog(List<DateTime> availableMonths) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E273B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalContext) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Period',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  leading: const Icon(
                    Icons.all_inclusive_rounded,
                    color: Color(0xFF24D19B),
                  ),
                  title: const Text(
                    'All Time',
                    style: TextStyle(color: Colors.white),
                  ),
                  trailing: _selectedMonth == null
                      ? const Icon(Icons.check, color: Color(0xFF24D19B))
                      : null,
                  onTap: () {
                    setState(() => _selectedMonth = null);
                    Navigator.pop(modalContext);
                  },
                ),
                ...availableMonths.map((dt) {
                  final isSelected =
                      _selectedMonth != null &&
                      _selectedMonth!.year == dt.year &&
                      _selectedMonth!.month == dt.month;
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    leading: const Icon(
                      Icons.calendar_month_outlined,
                      color: Colors.white70,
                    ),
                    title: Text(
                      _formatMonthYear(dt),
                      style: const TextStyle(color: Colors.white),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check, color: Color(0xFF24D19B))
                        : null,
                    onTap: () {
                      setState(() => _selectedMonth = dt);
                      Navigator.pop(modalContext);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final financeProvider = context.watch<FinanceProvider>();
    final allTransactions = financeProvider.transactions;
    final categories = financeProvider.categories;

    // Collect distinct months present in transactions (plus current month)
    final now = DateTime.now();
    final Set<String> monthKeys = {'${now.year}-${now.month}'};
    final List<DateTime> availableMonths = [DateTime(now.year, now.month)];

    for (final tx in allTransactions) {
      final local = tx.date.toLocal();
      final key = '${local.year}-${local.month}';
      if (monthKeys.add(key)) {
        availableMonths.add(DateTime(local.year, local.month));
      }
    }
    availableMonths.sort((a, b) => b.compareTo(a));

    // Filter transactions by type ('expense' / 'income') and selected month
    final filteredTx = allTransactions.where((tx) {
      if (tx.type.toLowerCase() != _analysisType.toLowerCase()) return false;
      if (_selectedMonth != null) {
        final local = tx.date.toLocal();
        if (local.year != _selectedMonth!.year ||
            local.month != _selectedMonth!.month) {
          return false;
        }
      }
      return true;
    }).toList();

    // Group totals by category and resolve CategoryModel by ID or name
    final Map<String, double> totalsByCategory = {};
    final Map<String, CategoryModel?> metaByCategory = {};

    for (final tx in filteredTx) {
      final matchedById = categories
          .where((c) => c.id.isNotEmpty && c.id == tx.categoryId)
          .firstOrNull;

      final String catName =
          (tx.categoryName.isNotEmpty && tx.categoryName != 'Uncategorized')
          ? tx.categoryName
          : (matchedById?.name ?? 'Uncategorized');

      final matchedCat =
          matchedById ??
          categories
              .where((c) => c.name.toLowerCase() == catName.toLowerCase())
              .firstOrNull;

      totalsByCategory[catName] =
          (totalsByCategory[catName] ?? 0.0) + tx.amount;
      metaByCategory[catName] ??= matchedCat;
    }

    // Include categories of this type that have no transactions (shown as 0)
    final shownNames = totalsByCategory.keys
        .map((n) => n.toLowerCase())
        .toSet();

    for (final cat in categories) {
      if (cat.type.toLowerCase() != _analysisType.toLowerCase()) continue;

      if (shownNames.add(cat.name.toLowerCase())) {
        totalsByCategory[cat.name] = 0.0;
        metaByCategory[cat.name] = cat;
      }
    }

    final sortedEntries = totalsByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final List<Map<String, dynamic>> currentList = List.generate(
      sortedEntries.length,
      (i) {
        final entry = sortedEntries[i];
        final cat = metaByCategory[entry.key];
        return {
          'name': entry.key,
          'amount': entry.value,
          'category': cat,
          'color': cat != null
              ? _parseHexColor(cat.colorHex, i)
              : _fallbackPalette[i % _fallbackPalette.length],
          'icon': mapIconName(cat?.iconName ?? ''),
        };
      },
    );

    final double totalAmount = currentList.fold<double>(
      0.0,
      (sum, item) => sum + (item['amount'] as double),
    );

    // Previous month comparison for the banner pill (when a specific month is selected)
    double prevMonthTotal = 0.0;
    if (_selectedMonth != null) {
      final prevMonth = _selectedMonth!.month == 1
          ? 12
          : _selectedMonth!.month - 1;
      final prevYear = _selectedMonth!.month == 1
          ? _selectedMonth!.year - 1
          : _selectedMonth!.year;

      prevMonthTotal = allTransactions
          .where((tx) {
            final local = tx.date.toLocal();
            return tx.type.toLowerCase() == _analysisType.toLowerCase() &&
                local.year == prevYear &&
                local.month == prevMonth;
          })
          .fold<double>(0.0, (sum, tx) => sum + tx.amount);
    }

    return Scaffold(
      floatingActionButton: GradientFAB(
        onPressed: () => showAddCategoryDialog(context, _analysisType),
      ),
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF121929),
      drawer: const AppDrawer(currentIndex: 3),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(availableMonths),
            if (financeProvider.isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Summary Overview Card
                      _buildSummaryBanner(totalAmount, prevMonthTotal),
                      const SizedBox(height: 18),

                      // 2. Donut Chart Card with Income/Expense Dropdown
                      _buildChartCard(
                        currentList
                            .where((item) => (item['amount'] as double) > 0)
                            .toList(),
                      ),
                      const SizedBox(height: 22),

                      // 3. Category Breakdown Header
                      Text(
                        '$_analysisType Breakdown',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 4. Category Breakdown List
                      _buildCategoryBreakdownList(currentList, totalAmount),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(List<DateTime> availableMonths) {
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
            'Analytics',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.calendar_month_outlined,
              color: Colors.white,
              size: 24,
            ),
            onPressed: () => _showMonthPickerDialog(availableMonths),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBanner(double totalAmount, double prevMonthTotal) {
    final financeProvider = context.watch<FinanceProvider>();
    final symbol = financeProvider.currencySymbol;
    final bool isExpense = _analysisType == 'Expense';
    final String periodLabel = _selectedMonth == null
        ? 'All Time'
        : _formatShortMonthYear(_selectedMonth!);

    final double diff = totalAmount - prevMonthTotal;
    final bool isIncrease = diff >= 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF177E89), Color(0xFF1D4E89), Color(0xFF3A2D80)],
        ),
      ),
      child: Row(
        children: [
          // Expanded keeps large totals from overflowing the row
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total $_analysisType ($periodLabel)',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$symbol${totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (_selectedMonth != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isIncrease ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 15,
                    color: isExpense
                        ? (isIncrease
                              ? const Color(0xFFFF7256)
                              : const Color(0xFF24D19B))
                        : (isIncrease
                              ? const Color(0xFF24D19B)
                              : const Color(0xFFFF7256)),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${diff >= 0 ? '+' : '-'}$symbol${diff.abs().toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChartCard(List<Map<String, dynamic>> currentList) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E273B),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          // Header with Income / Expense Dropdown Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Category Overview',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A354D),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _analysisType,
                    dropdownColor: const Color(0xFF2A354D),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF24D19B),
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    items: ['Expense', 'Income'].map((String type) {
                      return DropdownMenuItem<String>(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() => _analysisType = newValue);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Donut Chart + Legend
          Row(
            children: [
              SizedBox(
                width: 145,
                height: 145,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 3,
                    centerSpaceRadius: 40,
                    startDegreeOffset: -90,
                    sections: currentList.isEmpty
                        ? [
                            PieChartSectionData(
                              color: Colors.white12,
                              value: 1,
                              showTitle: false,
                              radius: 26,
                            ),
                          ]
                        : currentList.map((item) {
                            return PieChartSectionData(
                              color: item['color'] as Color,
                              value: item['amount'] as double,
                              showTitle: false,
                              radius: 26,
                            );
                          }).toList(),
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: currentList.isEmpty
                    ? Text(
                        'No ${_analysisType.toLowerCase()} data for this period.',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: currentList.map((item) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: item['color'] as Color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item['name'] as String,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdownList(
    List<Map<String, dynamic>> currentList,
    double totalAmount,
  ) {
    final financeProvider = context.watch<FinanceProvider>();
    final symbol = financeProvider.currencySymbol;
    if (currentList.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF1E273B),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Text(
          'No ${_analysisType.toLowerCase()} transactions recorded for this period.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white54, fontSize: 14),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E273B),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      // Material lets the InkWell ripple show above the card color
      child: Material(
        type: MaterialType.transparency,
        child: ListView.separated(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: currentList.length,
          separatorBuilder: (_, _) =>
              Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
          itemBuilder: (context, index) {
            final item = currentList[index];
            final Color color = item['color'] as Color;
            final double amount = item['amount'] as double;
            final double percentage = totalAmount > 0
                ? (amount / totalAmount) * 100
                : 0.0;

            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _showCategoryOptionsSheet(item, symbol),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        color: color,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name'] as String,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${percentage.toStringAsFixed(1)}% of total',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '$symbol${amount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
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
    );
  }

  String _formatMonthYear(DateTime dt) {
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
    return '${months[dt.month - 1]} ${dt.year}';
  }

  String _formatShortMonthYear(DateTime dt) {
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
    return '${months[dt.month - 1]} ${dt.year}';
  }

  Color _parseHexColor(String hex, int fallbackIndex) {
    final cleaned = hex.replaceAll('#', '');
    final value = cleaned.length == 6
        ? int.tryParse('FF$cleaned', radix: 16)
        : null;
    return value != null
        ? Color(value)
        : _fallbackPalette[fallbackIndex % _fallbackPalette.length];
  }

  Future<void> _confirmDeleteCategory(
    BuildContext sheetContext,
    CategoryModel category,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: sheetContext,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1E273B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Category?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Delete "${category.name}"? Existing transactions will remain as Uncategorized.',
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7256),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || !sheetContext.mounted) return;

    // Look these up before the async gap
    final provider = context.read<FinanceProvider>();
    final messenger = ScaffoldMessenger.of(context);

    // Close the options sheet so the deleted category can't be tapped again
    Navigator.pop(sheetContext);

    try {
      await provider.removeCategory(category.id);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Error deleting category')),
      );
    }
  }
}
