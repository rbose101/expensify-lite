import 'package:expensify_lite/constants/constants.dart';
import 'package:expensify_lite/widgets/cards.dart';
import 'package:expensify_lite/widgets/app_drawer.dart'; // Ensure this matches your drawer file path
import 'package:expensify_lite/widgets/custom_floating_button.dart';
import 'package:expensify_lite/widgets/transaction_bottomsheet.dart';
import 'package:expensify_lite/widgets/recent.dart';
import 'package:expensify_lite/widgets/topbar.dart';
import 'package:material_ui/material_ui.dart';

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // 1. Fixed constructor name
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: GradientFAB(
        onPressed: () => showAddTransactionBottomSheet(context),
      ),
      key: _scaffoldKey,
      drawer: const AppDrawer(currentIndex: 0),
      body: Container(
        width: double.infinity,
        height:
            double.infinity, // 4. Ensures gradient covers full screen height
        decoration: BoxDecoration(gradient: gradient3),
        child: SafeArea(
          child: Column(
            children: [
              HomeTopbar(
                onMenuTap: () => _scaffoldKey.currentState
                    ?.openDrawer(), // 2. Uses _scaffoldKey
                onNotificationTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Feature Comming Soon..."),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                onMessageTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Feature Comming Soon..."),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
              SizedBox(height: 10),
              CardsWidget(),
              SizedBox(height: 50),
              RecentHeader(),
              SizedBox(height: 20),
              Recent(),
            ],
          ),
        ),
      ),
    );
  }
}
