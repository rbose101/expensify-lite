import 'package:expensify_lite/pages/auth.dart';
import 'package:expensify_lite/pages/home.dart';
import 'package:expensify_lite/providers/finance_provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main(List<String> args) async {
  await dotenv.load(fileName: ".env");
  runApp(
    ChangeNotifierProvider(
      create: (_) => FinanceProvider()..tryAutoLogin(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final financeProvider = context.watch<FinanceProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      builder: (context, child) {
        return Localizations.override(
          context: context,
          delegates: const [
            DefaultMaterialLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          child: child,
        );
      },
      home: financeProvider.isAuthChecking
          ? const Scaffold(
              backgroundColor: Color(0xFF121929),
              body: Center(
                child: CircularProgressIndicator(color: Color(0xFF24D19B)),
              ),
            )
          : (financeProvider.isAuthenticated
                ? const Home()
                : const AuthScreen()),
    );
  }
}
