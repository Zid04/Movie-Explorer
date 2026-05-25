import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'providers/favorites_provider.dart';
import 'providers/catalog_provider.dart';

import 'screens/search_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/favorites_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => CatalogProvider()),
      ],
      child: const MovieExplorerApp(),
    ),
  );
}

class MovieExplorerApp extends StatelessWidget {
  const MovieExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movie Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF000000),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFFD60A),
          surface: Color(0xFF1C1C1E),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1C1C1E),
          foregroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  // ✔ Onglet "Ajouter" retiré
  final List<Widget> _screens = const [
    SearchScreen(),
    CatalogScreen(),
    FavoritesScreen(),
  ];

  final List<String> _titles = ['Recherche', 'Catalogue', 'Favoris'];

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<CatalogProvider>().loadTrending();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        centerTitle: false,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: _screens[_currentIndex],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF1C1C1E),
        indicatorColor: const Color(0xFFFFD60A).withOpacity(0.2),
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.search_rounded,
                color: _currentIndex == 0
                    ? const Color(0xFFFFD60A)
                    : const Color(0xFF636366)),
            label: 'Recherche',
          ),
          NavigationDestination(
            icon: Icon(Icons.movie_filter_rounded,
                color: _currentIndex == 1
                    ? const Color(0xFFFFD60A)
                    : const Color(0xFF636366)),
            label: 'Catalogue',
          ),
          NavigationDestination(
            icon: Consumer<FavoritesProvider>(
              builder: (_, fav, __) => Badge(
                isLabelVisible: fav.favorites.isNotEmpty,
                label: Text('${fav.favorites.length}'),
                backgroundColor: const Color(0xFFFFD60A),
                textColor: Colors.black,
                child: Icon(
                  _currentIndex == 2
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: _currentIndex == 2
                      ? const Color(0xFFFFD60A)
                      : const Color(0xFF636366),
                ),
              ),
            ),
            label: 'Favoris',
          ),
        ],
      ),
    );
  }
}
