import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../router/app_router.dart';

/// Main Account screen widget using Riverpod (ConsumerWidget)
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context); // Access theme colors and typography
    const Color themeColor = Color(0xFFFE9F43);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Account',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ), // Title of the screen
        centerTitle: true, // Center-align the title
        elevation: 1, // Light shadow under app bar
        toolbarHeight: 42, // <- new
        backgroundColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(color: themeColor.withValues(alpha: 0.85)),
          ),
        ),
      ),

      // Background container with white background
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16), // Outer padding for content

          child: Column(
            children: [
              // Scrollable list of account actions
              Expanded(
                child: ListView(
                  children: [
                    // Profile navigation card
                    _AccountSection(
                      title: 'Profile',
                      icon: Icons.person_outline,
                      onTap: () => context.push('/home/profile'),
                    ),

                    const SizedBox(height: 12), // Spacing
                    // Order history navigation card
                    _AccountSection(
                      title: 'Order History',
                      icon: Icons.list_alt_outlined,
                      onTap: () => context.push('/home/orders'),
                    ),

                    const SizedBox(height: 20), // Extra bottom spacing
                  ],
                ),
              ),

              // Logout button pinned at bottom
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                  ), // tighter spacing
                  child: Material(
                    color: themeColor.withValues(alpha: 0.18),

                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _showLogoutPopup(context, ref),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            // Circular soft-red icon background
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: themeColor.withValues(alpha: 0.18),

                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.logout,
                                size: 20,
                                color: themeColor,
                              ),
                            ),

                            const SizedBox(width: 12),

                            // Logout text
                            Expanded(
                              child: Text(
                                "Logout",
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: themeColor,
                                ),
                              ),
                            ),

                            // Arrow icon (optional)
                            Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: themeColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Shows a confirmation popup before logging out
  void _showLogoutPopup(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: true, // Allows tap outside to close

      builder: (context) {
        final theme = Theme.of(context);
        const Color themeColor = Color(0xFFFE9F43);
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20), // Rounded dialog shape
          ),
          child: Padding(
            padding: const EdgeInsets.all(20), // Inner spacing
            child: Column(
              mainAxisSize: MainAxisSize.min, // Wrap content vertically
              children: [
                Icon(Icons.logout, size: 50, color: themeColor),

                const SizedBox(height: 16),

                Text(
                  'Logout?',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Are you sure you want to logout?',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 24),

                // Row of Cancel and Logout buttons
                Row(
                  children: [
                    // Cancel button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context), // Close dialog
                        child: const Text('Cancel'),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Confirm logout button
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: themeColor,
                        ),
                        onPressed: () async {
                          Navigator.pop(context); // Close the dialog

                          // Call logout function from auth provider
                          try {
                            await ref
                                .read(authNotifierProvider.notifier)
                                .logout();
                          } catch (e) {
                            // If logout fails, show a snackbar with error
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Logout failed: $e')),
                              );
                            }
                          }

                          // Navigate to login screen using the root router to
                          // avoid nested navigator contexts interfering.
                          try {
                            ref.read(appRouterProvider).go('/login');
                          } catch (_) {
                            // Fallback to context-based navigation if provider isn't available
                            if (context.mounted) context.go('/login');
                          }
                        },
                        child: const Text('Logout'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Reusable card widget for an account menu section
class _AccountSection extends StatelessWidget {
  const _AccountSection({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title; // Section title text
  final IconData icon; // Icon to display
  final VoidCallback onTap; // Action when tapped

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const Color themeColor = Color(0xFFFE9F43);
    return Card(
      elevation: 4, // Depth shadow
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16), // Rounded corners
      ),
      child: ListTile(
        // Left icon inside colored container
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: themeColor.withValues(alpha: 0.2),

            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: themeColor),
        ),

        // Title text
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),

        // Right arrow icon
        trailing: Icon(
          Icons.chevron_right,
          color: theme.colorScheme.onSurfaceVariant,
        ),

        // Trigger provided onTap action
        onTap: onTap,
      ),
    );
  }
}
