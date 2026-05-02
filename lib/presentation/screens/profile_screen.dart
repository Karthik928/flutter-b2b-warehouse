// profile_screens_variants.dart
// This file contains two UI-only profile screen variants:
//  - ProfileScreenMaterial3(): clean Material 3 layout
//  - ProfileScreenStylized(): stylized version with gradients & avatar overlap
// Both use the same provider and logout logic.

// ---------------- Imports ----------------
import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api/api_constants.dart';
import '../providers/auth_provider.dart';
import '../providers/network_providers.dart';

const Color themeColor = Color(0xFFFE9F43);

// Image picker instance
final ImagePicker _imagePicker = ImagePicker();

// Simple family-based provider for uploading (no StateNotifier complexity)
class UploadProfilePhotoController {
  final WidgetRef ref;
  bool isLoading = false;
  String? error;

  UploadProfilePhotoController(this.ref);

  Future<void> upload() async {
    isLoading = true;
    error = null;

    try {
      final auth = ref.read(authNotifierProvider);
      if (auth == null || auth.token.isEmpty) {
        throw Exception('User not authenticated');
      }

      // Pick image from gallery
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );

      if (pickedFile == null) {
        isLoading = false;
        return;
      }

      // Create form data with file
      final formData = FormData.fromMap({
        'profile_photo': await MultipartFile.fromFile(
          pickedFile.path,
          filename: pickedFile.name,
        ),
      });

      // Upload via API
      final dio = ref.read(dioProvider);
      final url = '$apiBaseUrl$warehouseApiRoot/update-profile-photo.php';

      final response = await dio.post(
        url,
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer ${auth.token}'}),
      );

      final data = response.data;
      if (data?['success'] == true) {
        // Refresh customer details to get updated photo URL
        ref.invalidate(customerDetailsProvider);
      } else {
        throw Exception(data?['message'] ?? 'Failed to upload photo');
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
    }
  }
}

// ---------------- Provider: Fetches customer details ----------------
final customerDetailsProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
      // Watch authentication provider
      final auth = ref.watch(authNotifierProvider);

      // If no user or no token → throw
      if (auth == null || auth.token.isEmpty) {
        throw Exception('User not logged in');
      }

      // Use the app-wide Dio (with interceptors) so 401 handling works
      final dio = ref.read(dioProvider);
      try {
        // Use API root path (dio's baseUrl is already apiBaseUrl)
        final path = '$warehouseApiRoot/customer-details.php';
        final response = await dio
            .get(path)
            .timeout(const Duration(seconds: 10));

        final data = response.data;

        // Basic validations
        if (data == null) throw Exception('Empty response from server');

        // Check API success format
        if (data['success'] == true && data['data'] != null) {
          return Map<String, dynamic>.from(data['data']);
        } else {
          throw Exception(
            data['message'] ?? 'Failed to fetch customer details',
          );
        }
      } on TimeoutException {
        throw Exception('Request timed out. Please try again.');
      } on DioException catch (e) {
        // Extract cleaner error message
        final msg =
            e.response?.data?['message'] ??
            e.message ??
            'Network error occurred';
        throw Exception(msg);
      } catch (e) {
        throw Exception('Failed to load profile: ${e.toString()}');
      }
    });

// ====================================================================
// ==================== VARIANT 1: MATERIAL 3 UI =======================
// ====================================================================

// class ProfileScreenMaterial3 extends ConsumerWidget {
//   const ProfileScreenMaterial3({super.key});

//   // -------- Helper: Builds a ListTile-like info row --------
//   Widget _infoRow({
//     required BuildContext context,
//     required IconData icon,
//     required String label,
//     required String? value,
//   }) {
//     final theme = Theme.of(context);

//     return ListTile(
//       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
//       leading: CircleAvatar(
//         radius: 18,
//         backgroundColor: theme.colorScheme.primaryContainer,
//         child: Icon(
//           icon,
//           size: 18,
//           color: theme.colorScheme.onPrimaryContainer,
//         ),
//       ),
//       title: Text(
//         label,
//         style: theme.textTheme.labelLarge?.copyWith(
//           color: theme.colorScheme.onSurfaceVariant,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//       subtitle: Text(
//         (value?.isNotEmpty == true) ? value! : '—',
//         style: theme.textTheme.bodyLarge?.copyWith(
//           color: theme.colorScheme.onSurface,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }

//   // -------- Helper: Card wrapper --------
//   Widget _card({required Widget child}) {
//     return Card(
//       margin: EdgeInsets.zero,
//       elevation: 3,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//       child: child,
//     );
//   }

//   // -------- Loading state UI --------
//   Widget _loadingCard(BuildContext context) {
//     final theme = Theme.of(context);

//     return Padding(
//       padding: const EdgeInsets.all(20),
//       child: _card(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 22),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               CircularProgressIndicator(
//                 valueColor: const AlwaysStoppedAnimation(themeColor),
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 'Loading profile...',
//                 style: theme.textTheme.bodyLarge?.copyWith(
//                   color: theme.colorScheme.onSurfaceVariant,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // -------- Not logged in UI --------
//   Widget _notLoggedIn(BuildContext context) {
//     final theme = Theme.of(context);

//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: _card(
//           child: Padding(
//             padding: const EdgeInsets.all(22),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(Icons.lock_outline, size: 66, color: themeColor),
//                 const SizedBox(height: 14),

//                 // Title
//                 Text(
//                   'You are not logged in',
//                   style: theme.textTheme.titleLarge?.copyWith(
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),

//                 const SizedBox(height: 8),

//                 // Description
//                 Text(
//                   'Sign in to view your profile and account details.',
//                   textAlign: TextAlign.center,
//                   style: theme.textTheme.bodyMedium?.copyWith(
//                     color: theme.colorScheme.onSurfaceVariant,
//                   ),
//                 ),

//                 const SizedBox(height: 16),

//                 // Go to login button
//                 FilledButton.icon(
//                   onPressed: () => GoRouter.of(context).go('/login'),
//                   icon: const Icon(Icons.login_rounded),
//                   label: const Padding(
//                     padding: EdgeInsets.symmetric(vertical: 10),
//                     child: Text('Go to Login'),
//                   ),
//                   style: FilledButton.styleFrom(
//                     minimumSize: const Size.fromHeight(48),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // -------- Error UI --------
//   Widget _errorCard(BuildContext context, WidgetRef ref, Object err) {
//     final theme = Theme.of(context);

//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: _card(
//           child: Padding(
//             padding: const EdgeInsets.all(22),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(
//                   Icons.error_outline,
//                   size: 56,
//                   color: theme.colorScheme.error,
//                 ),
//                 const SizedBox(height: 12),
//                 Text(
//                   'Could not load profile',
//                   style: theme.textTheme.titleMedium?.copyWith(
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   err.toString(),
//                   textAlign: TextAlign.center,
//                   style: theme.textTheme.bodyMedium?.copyWith(
//                     color: theme.colorScheme.error,
//                   ),
//                 ),
//                 const SizedBox(height: 14),

//                 // Retry button
//                 FilledButton.icon(
//                   onPressed: () => ref.refresh(customerDetailsProvider),
//                   icon: const Icon(Icons.refresh_rounded),
//                   label: const Padding(
//                     padding: EdgeInsets.symmetric(vertical: 10),
//                     child: Text('Retry'),
//                   ),
//                   style: FilledButton.styleFrom(backgroundColor: themeColor),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ----------------- Main build method -----------------
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final auth = ref.watch(authNotifierProvider); // Watch login state
//     final detailsAsync = ref.watch(
//       customerDetailsProvider,
//     ); // Watch profile fetch

//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
//           onPressed: () {
//             try {
//               if (GoRouter.of(context).canPop()) {
//                 context.pop();
//                 return;
//               }
//             } catch (_) {}
//             context.go('/home/account');
//           },
//         ),
//         title: const Text(
//           'Profile',
//           style: TextStyle(
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//           ),
//         ),
//         centerTitle: true,
//         toolbarHeight: 42, // <- new
//         backgroundColor: Colors.transparent,
//         systemOverlayStyle: SystemUiOverlayStyle.light,
//         flexibleSpace: ClipRect(
//           child: BackdropFilter(
//             filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
//             child: Container(color: themeColor.withValues(alpha: 0.85)),
//           ),
//         ),
//       ),

//       // Body with white background
//       backgroundColor: Colors.white,
//       body: Stack(
//         children: [
//           // Main content (even while loading)
//           auth == null
//               ? _notLoggedIn(context)
//               : detailsAsync.when(
//                   data: (data) =>
//                       SafeArea(child: _buildContent(context, ref, data)),
//                   error: (err, _) =>
//                       SafeArea(child: _errorCard(context, ref, err)),
//                   loading: () => const SizedBox.shrink(), // IMPORTANT
//                 ),

//           // 🔥 TRUE SCREEN-CENTERED LOADER
//           if (auth != null && detailsAsync.isLoading)
//             Positioned.fill(
//               child: IgnorePointer(child: Center(child: _loadingCard(context))),
//             ),
//         ],
//       ),
//     );
//   }

//   // -------- Main content UI when data is loaded --------
//   Widget _buildContent(
//     BuildContext context,
//     WidgetRef ref,
//     Map<String, dynamic> data,
//   ) {
//     // Extract values from API response
//     final name = data['name'] ?? 'Unknown User';
//     final email = data['email'] ?? '';
//     final profilePhotoUrl = data['profile_photo_url'] ?? '';
//     final phone = data['phone_number'];
//     final address = data['address'];
//     final city = data['city'];
//     final state = data['state'];
//     final country = data['country'];
//     final pincode = data['pincode'];

//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final isWide = constraints.maxWidth > 780; // Desktop vs Mobile layout
//         final horizontalPadding = isWide ? 40.0 : 20.0;
//         final contentWidth = isWide ? 960.0 : double.infinity;

//         // ------------------ Header card ------------------
//         Widget headerCard = _card(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
//             child: Row(
//               children: [
//                 // Avatar with camera button
//                 Stack(
//                   children: [
//                     CircleAvatar(
//                       radius: 44,
//                       backgroundColor: themeColor.withValues(alpha: 0.18),
//                       foregroundColor: themeColor.withValues(alpha: 0.18),
//                       backgroundImage:
//                           (profilePhotoUrl != null &&
//                               profilePhotoUrl.isNotEmpty)
//                           ? NetworkImage(profilePhotoUrl) as ImageProvider
//                           : null,
//                       child:
//                           (profilePhotoUrl == null || profilePhotoUrl.isEmpty)
//                           ? Icon(Icons.person, size: 48, color: themeColor)
//                           : null,
//                     ),
//                     // Camera button at bottom-right edge
//                     Positioned(
//                       bottom: -2,
//                       right: -2,
//                       child: Consumer(
//                         builder: (context, ref, _) {
//                           return StatefulBuilder(
//                             builder: (context, setState) {
//                               final controller = UploadProfilePhotoController(
//                                 ref,
//                               );

//                               Future<void> onCameraPressed() async {
//                                 setState(() {});
//                                 await controller.upload();
//                                 setState(() {});

//                                 if (controller.error != null &&
//                                     context.mounted) {
//                                   ScaffoldMessenger.of(context).showSnackBar(
//                                     SnackBar(
//                                       content: Text(
//                                         'Error: ${controller.error}',
//                                       ),
//                                       backgroundColor: Colors.red,
//                                     ),
//                                   );
//                                 }
//                               }

//                               return Container(
//                                 width: 36,
//                                 height: 36,
//                                 decoration: BoxDecoration(
//                                   color: themeColor,
//                                   shape: BoxShape.circle,
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: Colors.black.withValues(
//                                         alpha: 0.2,
//                                       ),
//                                       blurRadius: 4,
//                                       offset: const Offset(0, 2),
//                                     ),
//                                   ],
//                                 ),
//                                 child: Material(
//                                   color: Colors.transparent,
//                                   child: InkWell(
//                                     onTap: controller.isLoading
//                                         ? null
//                                         : onCameraPressed,
//                                     customBorder: const CircleBorder(),
//                                     child: Center(
//                                       child: controller.isLoading
//                                           ? SizedBox(
//                                               width: 18,
//                                               height: 18,
//                                               child: CircularProgressIndicator(
//                                                 strokeWidth: 2,
//                                                 valueColor:
//                                                     const AlwaysStoppedAnimation<
//                                                       Color
//                                                     >(Colors.white),
//                                               ),
//                                             )
//                                           : const Icon(
//                                               Icons.camera_alt,
//                                               size: 18,
//                                               color: Colors.white,
//                                             ),
//                                     ),
//                                   ),
//                                 ),
//                               );
//                             },
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(width: 16),

//                 // Name + email + location
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         name,
//                         style: Theme.of(context).textTheme.headlineSmall
//                             ?.copyWith(fontWeight: FontWeight.bold),
//                       ),
//                       const SizedBox(height: 4),

//                       Text(
//                         email,
//                         style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                           color: Theme.of(context).colorScheme.onSurfaceVariant,
//                         ),
//                       ),
//                       const SizedBox(height: 8),

//                       // Location row
//                       Row(
//                         children: [
//                           Icon(Icons.location_on_outlined, size: 16),
//                           const SizedBox(width: 6),
//                           Expanded(
//                             child: Text(
//                               [city, state]
//                                   .whereType<String>()
//                                   .where((s) => s.isNotEmpty)
//                                   .join(', '),
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );

//         // ------------------ Details card ------------------
//         Widget detailsCard = _card(
//           child: Column(
//             children: [
//               // Section title
//               Padding(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 12,
//                 ),
//                 child: Row(
//                   children: [
//                     Text(
//                       'Account Information',
//                       style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const Divider(height: 1),

//               // List of details
//               _infoRow(
//                 context: context,
//                 icon: Icons.phone,
//                 label: 'Phone',
//                 value: phone,
//               ),
//               const Divider(height: 1),
//               _infoRow(
//                 context: context,
//                 icon: Icons.home_outlined,
//                 label: 'Address',
//                 value: address,
//               ),
//               const Divider(height: 1),
//               _infoRow(
//                 context: context,
//                 icon: Icons.location_city,
//                 label: 'City',
//                 value: city,
//               ),
//               const Divider(height: 1),
//               _infoRow(
//                 context: context,
//                 icon: Icons.map_outlined,
//                 label: 'State',
//                 value: state,
//               ),
//               const Divider(height: 1),
//               _infoRow(
//                 context: context,
//                 icon: Icons.flag_outlined,
//                 label: 'Country',
//                 value: country,
//               ),
//               const Divider(height: 1),
//               _infoRow(
//                 context: context,
//                 icon: Icons.pin_drop,
//                 label: 'Pincode',
//                 value: pincode,
//               ),
//             ],
//           ),
//         );

//         // ------------------ Actions column ------------------
//         // Widget actionsColumn = Column(
//         //   children: [
//         //     // Logout button
//         //     FilledButton.icon(
//         //       onPressed: () async {
//         //         await ref.read(authNotifierProvider.notifier).logout();
//         //         if (context.mounted) context.go('/login');
//         //       },
//         //       icon: const Icon(Icons.logout_rounded),
//         //       label: const Padding(
//         //         padding: EdgeInsets.symmetric(vertical: 12),
//         //         child: Text('Logout'),
//         //       ),
//         //       style: FilledButton.styleFrom(
//         //         minimumSize: const Size.fromHeight(52),
//         //         backgroundColor: Theme.of(context).colorScheme.errorContainer,
//         //       ),
//         //     ),
//         //     const SizedBox(height: 12),

//         //     // Help text
//         //     TextButton(
//         //       onPressed: () {},
//         //       child: Text(
//         //         'Need help? Contact admin',
//         //         style: TextStyle(color: themeColor),
//         //       ),
//         //     ),
//         //   ],
//         // );

//         // ------------------ Responsive Layout ------------------
//         // if (isWide) {
//         //   // Desktop/tablet layout
//         //   return SingleChildScrollView(
//         //     padding: EdgeInsets.symmetric(
//         //       horizontal: horizontalPadding,
//         //       vertical: 24,
//         //     ),
//         //     child: Center(
//         //       child: ConstrainedBox(
//         //         constraints: BoxConstraints(maxWidth: contentWidth),
//         //         child: Row(
//         //           crossAxisAlignment: CrossAxisAlignment.start,
//         //           children: [
//         //             // Left side: header + details
//         //             Expanded(
//         //               flex: 2,
//         //               child: Column(
//         //                 children: [
//         //                   headerCard,
//         //                   const SizedBox(height: 18),
//         //                   detailsCard,
//         //                 ],
//         //               ),
//         //             ),

//         //             const SizedBox(width: 20),

//         //             // Right side: Logout section
//         //             // ConstrainedBox(
//         //             //   constraints: const BoxConstraints(maxWidth: 260),
//         //             //   child: actionsColumn,
//         //             // ),
//         //           ],
//         //         ),
//         //       ),
//         //     ),
//         //   );
//         // }

//         // Mobile layout
//         return SingleChildScrollView(
//           padding: EdgeInsets.symmetric(
//             horizontal: horizontalPadding,
//             vertical: 20,
//           ),
//           child: Center(
//             child: ConstrainedBox(
//               constraints: BoxConstraints(maxWidth: contentWidth),
//               child: Column(
//                 children: [
//                   headerCard,
//                   const SizedBox(height: 14),
//                   detailsCard,
//                   //const SizedBox(height: 20),
//                   //actionsColumn,
//                   //const SizedBox(height: 20),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// ====================================================================
// ==================== VARIANT 2: STYLIZED UI ========================
// ====================================================================

class ProfileScreenStylized extends ConsumerWidget {
  const ProfileScreenStylized({super.key});

  // -------- Helper: label + value row with icon --------
  Widget _labelValue(
    BuildContext context,
    String label,
    String? value,
    IconData icon,
  ) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: themeColor),
          const SizedBox(width: 10),

          // Text section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Label
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),

                // Value or dash
                Text(
                  (value?.isNotEmpty == true) ? value! : '—',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------- Loading Card --------
  Widget _loadingCard(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          width: 340,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            child: Column(
              children: [
                CircularProgressIndicator(
                  valueColor: const AlwaysStoppedAnimation(themeColor),
                ),
                const SizedBox(height: 14),
                Text(
                  'Loading profile...',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // -------- Not Logged In Card --------
  Widget _notLoggedIn(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: 360,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    themeColor.withValues(alpha: 0.18),
                    theme.colorScheme.surface,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Icon(Icons.lock_outline, size: 62, color: themeColor),
                    const SizedBox(height: 12),

                    Text(
                      'You are not logged in',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Sign in to view your profile and account details.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 14),

                    FilledButton.icon(
                      onPressed: () => GoRouter.of(context).go('/login'),
                      icon: const Icon(Icons.login_rounded),
                      label: const Text('Go to Login'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------- Error Card --------
  Widget _errorCard(BuildContext context, WidgetRef ref, Object err) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          width: 360,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Icon(
                  Icons.error_outline,
                  size: 56,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 12),

                Text(
                  'Could not load profile',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  err.toString(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),

                const SizedBox(height: 12),

                FilledButton.icon(
                  onPressed: () => ref.refresh(customerDetailsProvider),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- Main build ----------------
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    final detailsAsync = ref.watch(customerDetailsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            try {
              if (GoRouter.of(context).canPop()) {
                context.pop();
                return;
              }
            } catch (_) {}
            context.go('/home/account');
          },
        ),
        title: const Text(
          'Profile',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        toolbarHeight: 42,
        backgroundColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(color: themeColor.withValues(alpha: 0.85)),
          ),
        ),
      ),

      body: SizedBox.expand(
        child: SafeArea(
          child: auth == null
              ? _notLoggedIn(context)
              : detailsAsync.when(
                  loading: () => SizedBox.expand(
                    child: Center(child: _loadingCard(context)),
                  ),

                  error: (err, _) => _errorCard(context, ref, err),
                  data: (data) => _buildStylized(context, ref, data),
                ),
        ),
      ),
    );
  }

  // -------- Stylized main content UI --------
  Widget _buildStylized(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> data,
  ) {
    final theme = Theme.of(context);

    // Extract profile values
    final name = data['name'] ?? 'Unknown User';
    final email = data['email'] ?? '';
    final profilePhotoUrl = data['profile_photo_url'] ?? '';
    final phone = data['phone_number'];
    final address = data['address'];
    final city = data['city'];
    final state = data['state'];
    final country = data['country'];
    final pincode = data['pincode'];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 780;
        final horizontalPadding = isWide ? 40.0 : 16.0;

        // Dynamic visual sizing
        final headerHeight = isWide ? 70.0 : 50.0;
        final overlap = isWide ? 48.0 : 36.0;
        final avatarRadius = isWide ? 56.0 : 44.0;

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // -------- Gradient header band --------
              // Container(
              //   height: headerHeight,
              //   decoration: BoxDecoration(
              //     gradient: LinearGradient(
              //       colors: [
              //         theme.colorScheme.primaryContainer,
              //         theme.colorScheme.primary,
              //       ],
              //     ),
              //     borderRadius: BorderRadius.circular(6),
              //   ),
              // ),
              SizedBox(height: headerHeight),

              // -------- Profile card overlapping the header --------
              Transform.translate(
                offset: Offset(0, -overlap),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isWide ? 920 : double.infinity,
                    ),

                    // Main card
                    child: Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          avatarRadius + 12,
                          16,
                          16,
                        ),
                        child: Column(
                          children: [
                            // -------- Avatar + user info --------
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Avatar overlap effect with camera button
                                Stack(
                                  children: [
                                    // Avatar overlap effect with camera button
                                    Transform.translate(
                                      offset: Offset(4, -avatarRadius / 2),
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          CircleAvatar(
                                            radius: avatarRadius,
                                            backgroundColor: themeColor
                                                .withValues(alpha: 0.8),
                                            backgroundImage:
                                                (profilePhotoUrl != null &&
                                                    profilePhotoUrl.isNotEmpty)
                                                ? NetworkImage(profilePhotoUrl)
                                                : null,
                                            child:
                                                (profilePhotoUrl == null ||
                                                    profilePhotoUrl.isEmpty)
                                                ? Icon(
                                                    Icons.person,
                                                    size: avatarRadius * 0.9,
                                                    color: theme
                                                        .colorScheme
                                                        .primaryContainer,
                                                  )
                                                : null,
                                          ),

                                          // 🔥 Perfectly aligned camera button
                                          Positioned(
                                            right: 0,
                                            bottom: 0,
                                            child: Consumer(
                                              builder: (context, ref, _) {
                                                return StatefulBuilder(
                                                  builder: (context, setState) {
                                                    final controller =
                                                        UploadProfilePhotoController(
                                                          ref,
                                                        );
                                                    final cameraSize =
                                                        avatarRadius * 0.6;

                                                    Future<void>
                                                    onCameraPressed() async {
                                                      setState(() {});
                                                      await controller.upload();
                                                      setState(() {});

                                                      if (controller.error !=
                                                              null &&
                                                          context.mounted) {
                                                        ScaffoldMessenger.of(
                                                          context,
                                                        ).showSnackBar(
                                                          SnackBar(
                                                            content: Text(
                                                              'Error: ${controller.error}',
                                                            ),
                                                            backgroundColor:
                                                                Colors.red,
                                                          ),
                                                        );
                                                      }
                                                    }

                                                    return Container(
                                                      width: cameraSize,
                                                      height: cameraSize,
                                                      decoration: BoxDecoration(
                                                        color: themeColor,
                                                        shape: BoxShape.circle,
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors.black
                                                                .withValues(
                                                                  alpha: 0.3,
                                                                ),
                                                            blurRadius: 6,
                                                            offset:
                                                                const Offset(
                                                                  0,
                                                                  3,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                      child: Material(
                                                        color:
                                                            Colors.transparent,
                                                        child: InkWell(
                                                          onTap:
                                                              controller
                                                                  .isLoading
                                                              ? null
                                                              : onCameraPressed,
                                                          customBorder:
                                                              const CircleBorder(),
                                                          child: Center(
                                                            child:
                                                                controller
                                                                    .isLoading
                                                                ? SizedBox(
                                                                    width:
                                                                        cameraSize *
                                                                        0.5,
                                                                    height:
                                                                        cameraSize *
                                                                        0.5,
                                                                    child: const CircularProgressIndicator(
                                                                      strokeWidth:
                                                                          2,
                                                                      valueColor:
                                                                          AlwaysStoppedAnimation<
                                                                            Color
                                                                          >(
                                                                            Colors.white,
                                                                          ),
                                                                    ),
                                                                  )
                                                                : Icon(
                                                                    Icons
                                                                        .camera_alt,
                                                                    size:
                                                                        cameraSize *
                                                                        0.55,
                                                                    color: Colors
                                                                        .white,
                                                                  ),
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 16),

                                // Name + email + city
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color:
                                                  theme.colorScheme.onSurface,
                                            ),
                                      ),

                                      const SizedBox(height: 6),

                                      Text(
                                        email,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),

                                      const SizedBox(height: 8),

                                      Row(
                                        children: [
                                          Icon(
                                            Icons.location_on_outlined,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              [city, state]
                                                  .whereType<String>()
                                                  .where((s) => s.isNotEmpty)
                                                  .join(', '),
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: theme
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const Divider(height: 28),

                            // -------- Details list --------
                            _labelValue(context, 'Phone', phone, Icons.phone),
                            const Divider(height: 1),

                            _labelValue(
                              context,
                              'Address',
                              address,
                              Icons.home_outlined,
                            ),
                            const Divider(height: 1),

                            _labelValue(
                              context,
                              'City',
                              city,
                              Icons.location_city,
                            ),
                            const Divider(height: 1),

                            _labelValue(
                              context,
                              'State',
                              state,
                              Icons.map_outlined,
                            ),
                            const Divider(height: 1),

                            _labelValue(
                              context,
                              'Country',
                              country,
                              Icons.flag_outlined,
                            ),
                            const Divider(height: 1),

                            _labelValue(
                              context,
                              'Pincode',
                              pincode,
                              Icons.pin_drop,
                            ),

                            //const SizedBox(height: 18),

                            // -------- Logout Button --------
                            // FilledButton.icon(
                            //   onPressed: () async {
                            //     await ref
                            //         .read(authNotifierProvider.notifier)
                            //         .logout();
                            //     if (context.mounted) {
                            //       GoRouter.of(context).go('/login');
                            //     }
                            //   },
                            //   icon: const Icon(Icons.logout_rounded),
                            //   label: const Text('Logout'),
                            //   style: FilledButton.styleFrom(
                            //     minimumSize: const Size.fromHeight(52),
                            //     backgroundColor:
                            //         theme.colorScheme.errorContainer,
                            //     foregroundColor:
                            //         theme.colorScheme.onErrorContainer,
                            //   ),
                            // ),
                            //const SizedBox(height: 6),

                            // Help link
                            // Center(
                            //   child: TextButton(
                            //     onPressed: () {},
                            //     child: Text(
                            //       'Need help? Contact admin',
                            //       style: theme.textTheme.labelLarge?.copyWith(
                            //         color: theme.colorScheme.primary,
                            //       ),
                            //     ),
                            //   ),
                            // ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}
