import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_colors.dart';

/// Checks real internet reachability without extra third-party packages.
class ConnectivityService {
  ConnectivityService._();

  static Future<bool> hasInternet() async {
    if (kIsWeb) return true;
    try {
      final result = await InternetAddress.lookup('firestore.googleapis.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      try {
        final fallback = await InternetAddress.lookup('dns.google')
            .timeout(const Duration(seconds: 3));
        return fallback.isNotEmpty && fallback.first.rawAddress.isNotEmpty;
      } catch (_) {
        return false;
      }
    }
  }

  /// Checks internet before any write/update. Shows a clear Bangla dialog
  /// if offline and returns `false` so the caller can abort the update.
  static Future<bool> ensureOnline(BuildContext context) async {
    final online = await hasInternet();
    if (online) return true;

    if (!context.mounted) return false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(
          Icons.wifi_off_rounded,
          color: Color(0xFFC62828),
          size: 40,
        ),
        title: const Text(
          'ইন্টারনেট সংযোগ নেই',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'ইন্টারনেট না থাকায় এখন কোনো তথ্য আপডেট বা সেভ করা যাবে না। অনুগ্রহ করে ইন্টারনেট চালু করে আবার চেষ্টা করুন।',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('ঠিক আছে'),
          ),
        ],
      ),
    );
    return false;
  }
}

final isOnlineProvider =
    StateNotifierProvider<OnlineStatusNotifier, bool>((ref) {
  return OnlineStatusNotifier();
});

class OnlineStatusNotifier extends StateNotifier<bool> {
  Timer? _timer;

  OnlineStatusNotifier() : super(true) {
    refresh();
    _timer = Timer.periodic(const Duration(seconds: 8), (_) => refresh());
  }

  Future<void> refresh() async {
    final online = await ConnectivityService.hasInternet();
    if (mounted && state != online) {
      state = online;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
