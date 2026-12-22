import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:projek_uas_mobile/core/app_routes.dart';
import 'package:projek_uas_mobile/core/app_theme.dart';
import 'package:projek_uas_mobile/features/auth/auth_binding.dart';
import 'package:projek_uas_mobile/features/cashier/cashier_page.dart';
import 'package:projek_uas_mobile/features/products/product_list_page.dart';
import 'package:projek_uas_mobile/features/reports/report_page.dart';
import 'package:projek_uas_mobile/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var initialRoute = AppRoutes.login;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    if (FirebaseAuth.instance.currentUser != null) {
      initialRoute = AppRoutes.home;
    }
  } catch (_) {
    // Tetap jalankan mode offline SQLite jika Firebase gagal diinisialisasi.
  }
  runApp(LarisManisApp(initialRoute: initialRoute));
}

/// Aplikasi utama LarisManis dengan GetX (controller, binding, route).
class LarisManisApp extends StatelessWidget {
  const LarisManisApp({super.key, this.initialRoute = AppRoutes.login});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'LarisManis',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      initialRoute: initialRoute,
      initialBinding: AuthBinding(),
      getPages: AppPages.pages,
    );
  }
}

/// Kerangka navigasi tiga tab: Kasir, Produk, dan Laporan.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex = widget.initialIndex;

  static const List<Widget> _pages = [
    CashierPage(),
    ProductListPage(),
    ReportPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.point_of_sale_outlined),
            selectedIcon: Icon(Icons.point_of_sale),
            label: 'Kasir',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Produk',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),
        ],
      ),
    );
  }
}
