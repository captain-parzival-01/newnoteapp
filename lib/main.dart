import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl_standalone.dart'
    if (dart.library.html) 'package:intl/intl_browser.dart';
import 'package:newnoteapp/database.dart';
import 'package:newnoteapp/home_page.dart';
import 'package:newnoteapp/services/noti_services.dart';

// Global Theme Controller
final themeController = ThemeController();

class ThemeController extends ValueNotifier<ThemeMode> {
  late Box _box;

  ThemeController() : super(ThemeMode.light);

  Future<void> init() async {
    _box = await Hive.openBox('settings_box');
    final isDark = _box.get('isDark', defaultValue: false);
    value = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  void toggleTheme() {
    value = value == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _box.put('isDark', value == ThemeMode.dark);
  }

  bool get isDarkMode => value == ThemeMode.dark;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TodoModelAdapter());
  Hive.registerAdapter(TodoListAdapter());
  await Hive.openBox<TodoList>('todo_list_box');

  await findSystemLocale();

  // Initialize theme controller
  await themeController.init();

  // initialize notification service
  await NotificationService().initNotifications();
  

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (context, mode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: mode,

          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color.fromARGB(255, 0, 255, 0),
              brightness: Brightness.light,
              // surface: const Color(0xFFF8F9FE),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              systemOverlayStyle: SystemUiOverlayStyle.dark,
            ),
          ),

          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color.fromARGB(255, 5, 227, 243),
              brightness: Brightness.dark,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              systemOverlayStyle: SystemUiOverlayStyle.light,
            ),
          ),

          home: HomePage(),
        );
      },
    );
  }
}
