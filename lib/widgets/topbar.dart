import 'package:material_ui/material_ui.dart';

//------------- HOME NAVIGATION BAR ---------------------
class HomeTopbar extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback? onMessageTap;
  final VoidCallback? onNotificationTap;
  const new({
    super.key,
    required this.onMenuTap,
    this.onNotificationTap,
    this.onMessageTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => onMenuTap(),
            icon: Icon(Icons.menu, color: Colors.white, size: 35),
          ),
          Row(
            children: [
              IconButton(
                onPressed: onMessageTap,
                icon: Icon(Icons.chat, color: Colors.white, size: 25),
              ),
              SizedBox(width: 10),
              IconButton(
                onPressed: onNotificationTap,
                icon: Icon(
                  Icons.notifications_none,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ----------- TRANSACTION NAVIGATION BAR ------------------
class TransactionTopbar extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onSeatchTap;
  const new({super.key, required this.onMenuTap, required this.onSeatchTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => onMenuTap(),
            icon: Icon(Icons.menu, color: Colors.white, size: 35),
          ),
          Text(
            "Transactions",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 22,
            ),
          ),
          IconButton(
            onPressed: () => onSeatchTap(),
            icon: Icon(Icons.search, color: Colors.white, size: 35),
          ),
        ],
      ),
    );
  }
}

// ------------- TOP NAVIGATION BAR ---------------
class BudgetTopbar extends StatelessWidget {
  final VoidCallback onMenuTap;
  const new({super.key, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white, size: 28),
            onPressed: () => onMenuTap(),
          ),
          const Text(
            'Budgets & Analytics',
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
            onPressed: () {
              // Add month picker dialog later
            },
          ),
        ],
      ),
    );
  }
}
