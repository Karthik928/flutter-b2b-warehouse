import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class HomeShell extends StatefulWidget {
  final Widget child;

  const HomeShell({super.key, required this.child});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _tabs = [
    '/home/products',
    '/home/cart',
    '/home/categories',
    '/home/account',
  ];

  final Color themeColor = const Color(0xFFFE9F43);

  void _onNav(int idx) {
    context.go(_tabs[idx]);
  }

  int _indexForLocation(String location) {
    final match = _tabs.indexWhere((path) => location.startsWith(path));
    return match >= 0 ? match : 0;
  }

  bool _shouldHideBottomNav(String location) {
    return (location.startsWith('/home/products/') &&
            location != '/home/products') ||
        location.startsWith('/home/orders') ||
        location.startsWith('/home/profile');
  }

  bool _isHome(String location) {
    return location == '/home' || location == '/home/products';
  }

  bool _isTabRoot(String location) {
    return location == '/home/cart' ||
        location == '/home/categories' ||
        location == '/home/account';
  }

  Future<bool> _showExitDialog() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            final theme = Theme.of(context);

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: themeColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.exit_to_app_rounded,
                        size: 36,
                        color: themeColor,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Title
                    Text(
                      'Exit App?',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Message
                    Text(
                      'Are you sure you want to close the application?',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context, false),
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: themeColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Exit'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final hideBottomNav = _shouldHideBottomNav(location);
    final selectedIndex = _indexForLocation(location);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final currentLocation = GoRouterState.of(this.context).uri.toString();

        /// 1️⃣ If on Home → show exit dialog
        if (_isHome(currentLocation)) {
          final shouldExit = await _showExitDialog();
          if (!mounted) return;
          if (shouldExit) {
            SystemNavigator.pop();
          }
          return;
        }

        /// 2️⃣ If on Cart / Categories / Account → go to Home
        if (_isTabRoot(currentLocation)) {
          context.go('/home/products');
          return;
        }

        /// 3️⃣ Any other screen → POP
        final router = GoRouter.of(this.context);

        if (router.canPop()) {
          router.pop();
        }
      },
      child: Scaffold(
        extendBody: true,
        body: widget.child,
        bottomNavigationBar: hideBottomNav
            ? null
            : SafeArea(
                minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: NavigationBar(
                    selectedIndex: selectedIndex,
                    onDestinationSelected: _onNav,
                    height: 70,
                    backgroundColor: Colors.transparent,
                    indicatorColor: Colors.transparent,
                    labelBehavior:
                        NavigationDestinationLabelBehavior.alwaysHide,
                    destinations: [
                      _modernNavItem(
                        icon: Icons.home_outlined,
                        selectedIcon: Icons.home,
                        label: 'Home',
                      ),
                      _modernNavItem(
                        icon: Icons.shopping_cart_outlined,
                        selectedIcon: Icons.shopping_cart,
                        label: 'Cart',
                      ),
                      _modernNavItem(
                        icon: Icons.category_outlined,
                        selectedIcon: Icons.category,
                        label: 'Categories',
                      ),
                      _modernNavItem(
                        icon: Icons.person_outline,
                        selectedIcon: Icons.person,
                        label: 'Account',
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  NavigationDestination _modernNavItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
  }) {
    return NavigationDestination(
      label: label,

      // unselected
      icon: Icon(icon, color: Colors.grey.shade600),

      // selected (custom layout, NO GAP)
      selectedIcon: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 3,
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: themeColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Icon(selectedIcon, color: themeColor, size: 24),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: themeColor,
            ),
          ),
        ],
      ),
    );
  }
}
