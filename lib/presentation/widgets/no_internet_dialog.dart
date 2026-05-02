import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Reusable No Internet dialog UI.
Future<void> showNoInternetDialog(BuildContext context) async {
  const Color themeColor = Color(0xFFFE9F43);

  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon circle (like login avatar style)
            CircleAvatar(
              radius: 32,
              backgroundColor: themeColor.withValues(alpha: 0.15),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 30,
                color: themeColor,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'No Internet Connection',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            const Text(
              'Please check your network settings and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                // Settings Button (Outlined style like secondary)
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: themeColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: ctx,
                        builder: (sheetCtx) => SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: const Icon(Icons.wifi),
                                title: const Text('Wi-Fi Settings'),
                                onTap: () async {
                                  Navigator.pop(sheetCtx);
                                  await _openWifiSettings();
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.data_usage),
                                title: const Text('Mobile Data Settings'),
                                onTap: () async {
                                  Navigator.pop(sheetCtx);
                                  await _openMobileDataSettings();
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      'Settings',
                      style: TextStyle(
                        color: themeColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Close Button (Primary Filled like Login button)
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                    ),
                    onPressed: () =>
                        Navigator.of(ctx, rootNavigator: true).pop(),
                    child: const Text(
                      'Close',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _openWifiSettings() async {
  try {
    if (Platform.isAndroid) {
      // Try the modern Intent URI format first
      try {
        await launchUrl(
          Uri.parse(
            'intent://androidx.fragment.app.FragmentActivity/?android:intent.action=android.intent.action.MAIN&android:intent.category=android.intent.category.LAUNCHER&android:intent.component=com.android.settings%2F.Settings&end',
          ),
          mode: LaunchMode.externalApplication,
        );
        return;
      } catch (_) {
        // Fallback: try direct settings package
        try {
          await launchUrl(
            Uri.parse('package:com.android.settings'),
            mode: LaunchMode.externalApplication,
          );
          return;
        } catch (_) {}
      }
    }

    // iOS / fallback: open app settings
    final uri = Uri.parse('app-settings:');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  } catch (_) {}
}

Future<void> _openMobileDataSettings() async {
  try {
    if (Platform.isAndroid) {
      // Try modern Intent URI format first
      try {
        await launchUrl(
          Uri.parse(
            'intent://androidx.fragment.app.FragmentActivity/?android:intent.action=android.intent.action.MAIN&android:intent.category=android.intent.category.LAUNCHER&android:intent.component=com.android.settings%2F.Settings&end',
          ),
          mode: LaunchMode.externalApplication,
        );
        return;
      } catch (_) {
        // Fallback: try direct settings package
        try {
          await launchUrl(
            Uri.parse('package:com.android.settings'),
            mode: LaunchMode.externalApplication,
          );
          return;
        } catch (_) {}
      }
    }

    // iOS / fallback: open app settings
    final uri = Uri.parse('app-settings:');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  } catch (_) {}
}
