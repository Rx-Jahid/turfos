import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthErrorInfo {
  final String title;
  final String message;
  final IconData icon;
  final bool isRetryable;

  const AuthErrorInfo({
    required this.title,
    required this.message,
    this.icon = Icons.error_outline_rounded,
    this.isRetryable = false,
  });
}

class AuthErrorHelper {
  AuthErrorHelper._();

  static AuthErrorInfo parse(Object error) {
    final rawText = error.toString().toLowerCase();

    if (error is SocketException ||
        error is TimeoutException ||
        rawText.contains('unexpected end of stream') ||
        rawText.contains('network-request-failed') ||
        rawText.contains('network error') ||
        rawText.contains('failed host lookup') ||
        rawText.contains('connection reset') ||
        rawText.contains('timed out')) {
      return const AuthErrorInfo(
        title: 'ইন্টারনেট সংযোগ সমস্যা',
        message:
            'সার্ভারের সাথে সংযোগ বিচ্ছিন্ন হয়েছে। অনুগ্রহ করে আপনার মোবাইল ডেটা বা Wi-Fi সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।',
        icon: Icons.wifi_off_rounded,
        isRetryable: true,
      );
    }

    if (error is FirebaseAuthException) {
      final msgLower = (error.message ?? '').toLowerCase();

      if (error.code == 'network-request-failed' ||
          msgLower.contains('unexpected end of stream') ||
          msgLower.contains('network') ||
          msgLower.contains('timeout')) {
        return const AuthErrorInfo(
          title: 'ইন্টারনেট সংযোগ সমস্যা',
          message:
              'সার্ভারের সাথে সংযোগ বিচ্ছিন্ন হয়েছে। অনুগ্রহ করে আপনার মোবাইল ডেটা বা Wi-Fi সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।',
          icon: Icons.wifi_off_rounded,
          isRetryable: true,
        );
      }

      if (error.code == 'internal-error' || msgLower.contains('recaptcha')) {
        return const AuthErrorInfo(
          title: 'সার্ভার যাচাইকরণ সমস্যা',
          message:
              'নিরাপত্তা যাচাইকরণ (reCAPTCHA) সম্পন্ন করা যায়নি। ইন্টারনেট সংযোগ ঠিক আছে কিনা দেখে আবার চেষ্টা করুন।',
          icon: Icons.security_rounded,
          isRetryable: true,
        );
      }

      switch (error.code) {
        case 'wrong-password':
        case 'invalid-credential':
        case 'user-not-found':
        case 'invalid-email':
          return const AuthErrorInfo(
            title: 'লগইন তথ্য সঠিক নয়',
            message:
                'আপনার দেওয়া ইউজার আইডি বা পাসওয়ার্ড সঠিক নয়। অনুগ্রহ করে তথ্য যাচাই করে আবার চেষ্টা করুন।',
            icon: Icons.lock_outline_rounded,
          );
        case 'too-many-requests':
          return const AuthErrorInfo(
            title: 'অনেকবার চেষ্টা করা হয়েছে',
            message:
                'নিরাপত্তার কারণে কিছুক্ষণের জন্য লগইন সাময়িকভাবে বন্ধ রয়েছে। কয়েক মিনিট পর আবার চেষ্টা করুন।',
            icon: Icons.timer_outlined,
          );
        case 'user-disabled':
          return const AuthErrorInfo(
            title: 'অ্যাকাউন্ট নিষ্ক্রিয়',
            message:
                'এই অ্যাকাউন্টটি নিষ্ক্রিয় করা হয়েছে। অনুগ্রহ করে অ্যাডমিনের সাথে যোগাযোগ করুন।',
            icon: Icons.block_rounded,
          );
        case 'email-already-in-use':
          return const AuthErrorInfo(
            title: 'আইডি ইতিমধ্যেই ব্যবহৃত',
            message: 'এই ইউজার আইডি দিয়ে ইতিমধ্যেই একটি অ্যাকাউন্ট রয়েছে।',
            icon: Icons.person_off_outlined,
          );
        case 'weak-password':
          return const AuthErrorInfo(
            title: 'দুর্বল পাসওয়ার্ড',
            message: 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে।',
            icon: Icons.password_rounded,
          );
        default:
          return const AuthErrorInfo(
            title: 'লগইন ব্যর্থ হয়েছে',
            message:
                'সাময়িক সমস্যার কারণে লগইন সম্পন্ন করা যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।',
            isRetryable: true,
          );
      }
    }

    return const AuthErrorInfo(
      title: 'লগইন সমস্যা',
      message:
          'অপ্রত্যাশিত সমস্যার কারণে লগইন করা যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।',
      isRetryable: true,
    );
  }
}
