import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Launches the system Phone Dialer or SMS app via a native MethodChannel.
class PhoneService {
  PhoneService._();

  static const MethodChannel _channel =
      MethodChannel('com.example.sbbturfzone/phone');

  static String _cleanPhone(String phone) {
    return phone.replaceAll(RegExp(r'[\s\-()]'), '').trim();
  }

  static Future<void> callNumber(
    BuildContext context,
    String phone, {
    String? customerName,
  }) async {
    final cleaned = _cleanPhone(phone);
    if (cleaned.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('সঠিক মোবাইল নম্বর পাওয়া যায়নি')),
        );
      }
      return;
    }

    try {
      final launched = await _channel.invokeMethod<bool>('dial', {
        'phone': cleaned,
      });
      if (launched != true && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'ডায়ালার খোলা যায়নি ($cleaned)',
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              customerName != null
                  ? '$customerName ($cleaned) নম্বরে কল করতে ফোনের ডায়ালার ব্যবহার করুন'
                  : '$cleaned নম্বরে কল করতে ফোনের ডায়ালার ব্যবহার করুন',
            ),
          ),
        );
      }
    }
  }

  static Future<void> sendSms(
    BuildContext context,
    String phone, {
    String body = '',
  }) async {
    final cleaned = _cleanPhone(phone);
    if (cleaned.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('সঠিক মোবাইল নম্বর পাওয়া যায়নি')),
        );
      }
      return;
    }

    try {
      final launched = await _channel.invokeMethod<bool>('sms', {
        'phone': cleaned,
        'body': body,
      });
      if (launched != true && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('মেসেজ অ্যাপ খোলা যায়নি ($cleaned)')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('মেসেজ অ্যাপ খোলা যায়নি ($cleaned)')),
        );
      }
    }
  }
}
