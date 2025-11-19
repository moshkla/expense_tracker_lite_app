import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'services/hive_service.dart';
import 'services/category_service.dart';
import 'services/currency_service.dart';
import 'services/connectivity_service.dart';
import 'services/export_service.dart';
import 'bloc/expense_bloc.dart';
import 'bloc/expense_event.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await HiveService.init();
  
  // Initialize Category Service
  await CategoryService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<HiveService>(create: (context) => HiveService()),
        RepositoryProvider<CategoryService>(create: (context) => CategoryService()),
        RepositoryProvider<CurrencyService>(
          create: (context) => CurrencyService(),
        ),
        RepositoryProvider<ConnectivityService>(
          create: (context) => ConnectivityService(),
        ),
        RepositoryProvider<ExportService>(create: (context) => ExportService()),
      ],
      child: BlocProvider(
        create: (context) => ExpenseBloc(
          hiveService: context.read<HiveService>(),
          currencyService: context.read<CurrencyService>(),
          exportService: context.read<ExportService>(),
        ),
        child: ConnectivityWrapper(
          child: MaterialApp(
            title: 'Expense Tracker',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              primaryColor: const Color(0xFF4C6EF5),
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF4C6EF5),
                brightness: Brightness.light,
                primary: const Color(0xFF4C6EF5),
              ),
              scaffoldBackgroundColor: const Color(0xFFF5F7FA),
              appBarTheme: const AppBarTheme(
                centerTitle: true,
                elevation: 0,
                backgroundColor: Color(0xFF4C6EF5),
                foregroundColor: Colors.white,
              ),
              cardTheme: CardThemeData(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: Colors.white,
              ),
              floatingActionButtonTheme: const FloatingActionButtonThemeData(
                elevation: 4,
                backgroundColor: Color(0xFF4C6EF5),
                foregroundColor: Colors.white,
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF4C6EF5), width: 2),
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4C6EF5),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            initialRoute: '/',
            routes: {
              '/': (context) => const SplashScreen(),
              '/home': (context) => const HomeScreen(),
            },
          ),
        ),
      ),
    );
  }
}

// Wrapper widget to handle connectivity and auto-convert expenses
class ConnectivityWrapper extends StatefulWidget {
  final Widget child;

  const ConnectivityWrapper({super.key, required this.child});

  @override
  State<ConnectivityWrapper> createState() => _ConnectivityWrapperState();
}

class _ConnectivityWrapperState extends State<ConnectivityWrapper> {
  late ConnectivityService _connectivityService;
  bool _hasTriggeredConversion = false;

  @override
  void initState() {
    super.initState();
    _connectivityService = ConnectivityService();
    _listenToConnectivity();
  }

  void _listenToConnectivity() {
    _connectivityService.connectivityStream.listen((isConnected) {
      if (isConnected && !_hasTriggeredConversion) {
        // When internet is back, convert pending expenses (only once)
        _hasTriggeredConversion = true;
        if (mounted) {
          context.read<ExpenseBloc>().add(ConvertPendingExpenses());
        }
        
        // Reset flag after 5 seconds to allow future conversions
        Future.delayed(const Duration(seconds: 5), () {
          if (mounted) {
            setState(() {
              _hasTriggeredConversion = false;
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _connectivityService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
