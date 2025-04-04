import 'package:budgetapp/providers/login_provider.dart';
import 'package:budgetapp/providers/style_provider.dart';
import 'package:budgetapp/screens/auth/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'providers/transaction_provider.dart';
import 'screens/home_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => LoginProvider()),
        ChangeNotifierProvider(create: (_) => StyleProvider(ThemeData.light()))
      ],
      child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StyleProvider>(
      builder: (context, styleProvider, child) {
        return MaterialApp(
          title: 'Budget Manager',
          theme: styleProvider.themeData,
          locale: const Locale('fr'),
          supportedLocales: const [
            Locale('en'),
            Locale('fr'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          initialRoute: '/login',
          routes: {
            '/login': (context) => const LoginScreen(),
            '/home': (context) => const HomeScreen(),
          },
        );
      },);
    // return MultiProvider(
    //   providers: [
    //     ChangeNotifierProvider(create: (_) => TransactionProvider()),
    //     ChangeNotifierProvider(create: (_) => LoginProvider())
    //   ],
    //   child: MaterialApp(
    //     title: 'Budget Manager',
    //     theme: ThemeData(
    //       useMaterial3: true,
    //       colorScheme: ColorScheme.dark(
    //         primary: Colors.blue.shade300,
    //         secondary: Colors.blueGrey.shade300,
    //         surface: const Color(0xFF1E1E1E),
    //         background: const Color(0xFF121212),
    //         error: Colors.red.shade300,
    //       ),
    //       appBarTheme: AppBarTheme(
    //         backgroundColor: const Color(0xFF1E1E1E),
    //         foregroundColor: Colors.blue.shade300,
    //         elevation: 0,
    //       ),
    //       cardTheme: CardTheme(
    //         color: const Color(0xFF2C2C2C),
    //         elevation: 4,
    //         shape: RoundedRectangleBorder(
    //           borderRadius: BorderRadius.circular(12),
    //         ),
    //       ),
    //       floatingActionButtonTheme: FloatingActionButtonThemeData(
    //         backgroundColor: Colors.blue.shade300,
    //         foregroundColor: Colors.black,
    //       ),
    //       textTheme: TextTheme(
    //         titleLarge: TextStyle(
    //           color: Colors.blue.shade300,
    //           fontSize: 20,
    //           fontWeight: FontWeight.bold,
    //         ),
    //         bodyLarge: const TextStyle(
    //           color: Colors.white,
    //           fontSize: 16,
    //         ),
    //       ),
    //     ),
    //     locale: const Locale('fr'),
    //     supportedLocales: const [
    //       Locale('en'),
    //       Locale('fr'),
    //     ],
    //     localizationsDelegates: const [
    //       GlobalMaterialLocalizations.delegate,
    //       GlobalWidgetsLocalizations.delegate,
    //       GlobalCupertinoLocalizations.delegate,
    //     ],
    //     home: const HomeScreen(),
    //   ),
    // );
  }
}