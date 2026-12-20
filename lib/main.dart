import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'core/storage/local_repository.dart';
import 'core/theme/mudi_logo.dart';
import 'core/theme/mudi_theme.dart';
import 'core/widgets/apple_ui.dart';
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
      title: 'MUDI · Cotizaciones',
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

    final currentPage = AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final offset = Tween<Offset>(
          begin: const Offset(0, 0.02),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: offset,
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey(_index),
        child: pages[_index],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;

        if (isWide) {
          return Scaffold(
            backgroundColor: MudiColors.canvas,
            body: Row(
              children: [
                _MacSidebar(
                  selectedIndex: _index,
                  onSelect: (v) => setState(() => _index = v),
                ),
                Expanded(child: currentPage),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: MudiColors.canvas,
          extendBody: true,
          body: currentPage,
          bottomNavigationBar: _IosBottomBar(
            selectedIndex: _index,
            onSelect: (v) => setState(() => _index = v),
          ),
        );
      },
    );
  }
}

class _MacSidebar extends StatelessWidget {
  const _MacSidebar({
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 248,
      decoration: const BoxDecoration(
        color: MudiColors.sidebarBg,
        border: Border(
          right: BorderSide(color: MudiColors.hairline, width: 0.8),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 26, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Encabezado con logotipo oficial horizontal
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MudiWordmark(height: 28),
                    const SizedBox(height: 8),
                    Text(
                      'Cotizaciones · v1.0.2',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: MudiColors.textTertiary,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'MENÚ',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
              const SizedBox(height: 10),
              _SidebarItem(
                label: 'Tickets',
                icon: CupertinoIcons.doc_text,
                selectedIcon: CupertinoIcons.doc_text_fill,
                selected: selectedIndex == 0,
                onTap: () => onSelect(0),
              ),
              const SizedBox(height: 6),
              _SidebarItem(
                label: 'Marca MUDI',
                icon: CupertinoIcons.slider_horizontal_3,
                selectedIcon: CupertinoIcons.slider_horizontal_3,
                selected: selectedIndex == 1,
                onTap: () => onSelect(1),
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: MudiColors.fillSoft.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const MudiIsotipo(size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MUDI',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontSize: 12.5),
                          ),
                          Text(
                            'Tecnología que responde.',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontSize: 10.5),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ApplePressable(
      onTap: onTap,
      pressedScale: 0.97,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? MudiColors.tealSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            Icon(
              selected ? selectedIcon : icon,
              size: 19,
              color: selected ? MudiColors.teal : MudiColors.textSecondary,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color:
                        selected ? MudiColors.tealDeep : MudiColors.graphite,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IosBottomBar extends StatelessWidget {
  const _IosBottomBar({
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: MudiColors.white.withValues(alpha: 0.86),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: MudiColors.hairline, width: 0.8),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _IosTabItem(
                    label: 'Tickets',
                    icon: CupertinoIcons.doc_text,
                    selectedIcon: CupertinoIcons.doc_text_fill,
                    selected: selectedIndex == 0,
                    onTap: () => onSelect(0),
                  ),
                  _IosTabItem(
                    label: 'Marca MUDI',
                    icon: CupertinoIcons.slider_horizontal_3,
                    selectedIcon: CupertinoIcons.slider_horizontal_3,
                    selected: selectedIndex == 1,
                    onTap: () => onSelect(1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IosTabItem extends StatelessWidget {
  const _IosTabItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ApplePressable(
        onTap: onTap,
        pressedScale: 0.94,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? MudiColors.tealSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? selectedIcon : icon,
                size: 18,
                color: selected ? MudiColors.teal : MudiColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected
                            ? MudiColors.tealDeep
                            : MudiColors.textSecondary,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
