import 'package:flutter/material.dart';
import '../widgets/no_internet_dialog.dart';
import '../router/app_router.dart';

class NoInternetDialogManager {
  static bool _isShown = false;
  static bool _retryScheduled = false;

  static bool get isShown => _isShown;

  static Future<void> show([BuildContext? context]) async {
    if (_isShown) {
      return;
    }

    // Wait up to ~1.5s for root navigator to be attached
    var attempts = 0;

    while (rootNavigatorKey.currentContext == null && attempts < 15) {
      await Future.delayed(const Duration(milliseconds: 100));
      attempts++;
    }

    final ctx = context ?? rootNavigatorKey.currentContext;

    if (ctx == null) {
      if (!_retryScheduled) {
        _retryScheduled = true;

        Future.delayed(const Duration(seconds: 2), () {
          _retryScheduled = false;
          show();
        });
      }

      return;
    }

    // 🔥 IMPORTANT: check if context is still mounted
    if (!ctx.mounted) {
      return;
    }

    _isShown = true;

    await showNoInternetDialog(ctx);

    _isShown = false;
  }

  static void dismiss() {
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null) {
      return;
    }
    if (_isShown) {
      try {
        if (Navigator.of(ctx, rootNavigator: true).canPop()) {
          Navigator.of(ctx, rootNavigator: true).pop();
        }
      } catch (_) {}
      _isShown = false;
    }
  }
}
