class CurrencyFormatter {
  CurrencyFormatter._();

  static String format(num amount) {
    final int val = amount.toInt();
    final str = val.toString();
    final buffer = StringBuffer();
    int count = 0;

    for (int i = str.length - 1; i >= 0; i--) {
      if (count == 3 || (count > 3 && (count - 3) % 2 == 0)) {
        buffer.write(',');
      }
      buffer.write(str[i]);
      count++;
    }

    return '৳${buffer.toString().split('').reversed.join()}';
  }

  static String formatPlain(num amount) {
    final int val = amount.toInt();
    final str = val.toString();
    final buffer = StringBuffer();
    int count = 0;

    for (int i = str.length - 1; i >= 0; i--) {
      if (count == 3 || (count > 3 && (count - 3) % 2 == 0)) {
        buffer.write(',');
      }
      buffer.write(str[i]);
      count++;
    }

    return buffer.toString().split('').reversed.join();
  }
}
