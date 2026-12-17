import 'package:flutter/material.dart';

import 'core/storage/local_repository.dart';
import 'core/theme/mudi_logo.dart';
import 'core/theme/mudi_theme.dart';
import 'features/brand_settings/presentation/brand_settings_screen.dart';
import 'features/tickets/presentation/tickets_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = await LocalRepository.create();
  runApp(MudiApp(repo: repo));
}

class MudiApp extends StatelessWidget {
  const MudiApp({super.key, required this.repo});

  final LocalRepository repo;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MUDI · Cotizaciones y Tickets',
      debugShowCheckedModeBanner: false,
      theme: MudiTheme.light(),
      home: MudiShell(repo: repo),
    );
  }
}

class MudiShell extends StatefulWidget {
  const MudiShell({super.key, required this.repo});

  final LocalRepository repo;

  @override
  State<MudiShell> createState() => _MudiShellState();
}

class _MudiShellState extends State<MudiShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      TicketsListScreen(repo: widget.repo),
      BrandSettingsScreen(repo: widget.repo),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 760;

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  backgroundColor: MudiColors.graphite,
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: MudiIsotipo(size: 30, color: MudiColors.white),
                  ),
                  selectedIndex: _index,
                  onDestinationSelected: (v) => setState(() => _index = v),
                  labelType: NavigationRailLabelType.all,
                  selectedIconTheme: const IconThemeData(
                    color: MudiColors.teal,
                  ),
                  unselectedIconTheme: const IconThemeData(
                    color: MudiColors.arena300,
                  ),
                  selectedLabelTextStyle: const TextStyle(
                    color: MudiColors.white,
                    fontSize: 12,
                  ),
                  unselectedLabelTextStyle: const TextStyle(
                    color: MudiColors.arena300,
                    fontSize: 12,
                  ),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.receipt_long_outlined),
                      selectedIcon: Icon(Icons.receipt_long),
                      label: Text('Tickets'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.tune_outlined),
                      selectedIcon: Icon(Icons.tune),
                      label: Text('Marca MUDI'),
                    ),
                  ],
                ),
                Expanded(child: pages[_index]),
              ],
            ),
          );
        }

        return Scaffold(
          body: pages[_index],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (v) => setState(() => _index = v),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Tickets',
              ),
              NavigationDestination(
                icon: Icon(Icons.tune_outlined),
                selectedIcon: Icon(Icons.tune),
                label: 'Marca MUDI',
              ),
            ],
          ),
        );
      },
    );
  }
}
