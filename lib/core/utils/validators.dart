class Validators {
  Validators._();

  static String? required(String? val, [String field = 'ফিল্ড']) {
    if (val == null || val.trim().isEmpty) {
      return '$field আবশ্যক';
    }
    return null;
  }

  static String? phone(String? val) {
    if (val == null || val.trim().isEmpty) return 'ফোন নাম্বার দিন';
    final cleaned = val.replaceAll(RegExp(r'[\s\-]'), '');
    if (cleaned.length < 11) return '১১ ডিজিটের সঠিক ফোন নাম্বার দিন';
    return null;
  }

  static String? password(String? val) {
    if (val == null || val.length < 6) return 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে';
    return null;
  }
}
