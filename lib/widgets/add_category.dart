import 'package:expensify_lite/constants/constants.dart';
import 'package:expensify_lite/providers/finance_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<String?> showAddCategoryDialog(
  BuildContext context,
  String categoryType, // 'expense' or 'income'
) {
  final TextEditingController nameController = TextEditingController();
  String selectedHex = '#20C9C9';
  String selectedIcon = 'category';
  bool isCreating = false;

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

  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF1E273B),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              'New ${categoryType[0].toUpperCase()}${categoryType.substring(1)} Category',
              style: const TextStyle(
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
                    autofocus: true,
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
                                ? const Color(0xFF24D19B).withValues(alpha: 0.2)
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
                      final color = _parseHexColor(hex);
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
                onPressed: isCreating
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
                onPressed: isCreating
                    ? null
                    : () async {
                        final name = nameController.text.trim();
                        if (name.isEmpty) return;

                        setDialogState(() => isCreating = true);
                        try {
                          final provider = dialogContext
                              .read<FinanceProvider>();
                          await provider.createCategory(
                            name: name,
                            type: categoryType,
                            iconName: selectedIcon,
                            colorHex: selectedHex,
                          );

                          // Grab the newly added category's ID to auto-select it
                          final createdId = provider.categories.last.id;
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext, createdId);
                          }
                        } catch (e) {
                          if (dialogContext.mounted) {
                            setDialogState(() => isCreating = false);
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text('Failed to Create Category.'),
                              ),
                            );
                          }
                        }
                      },
                child: isCreating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF0E1624),
                        ),
                      )
                    : const Text(
                        'Create',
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

Color _parseHexColor(String hex) {
  final cleaned = hex.replaceAll('#', '');
  final value = cleaned.length == 6
      ? int.tryParse('FF$cleaned', radix: 16)
      : null;
  return value != null ? Color(value) : const Color(0xFF20C9C9);
}
