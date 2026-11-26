import 'dart:math';

class Helpers {
  Helpers._();

  static String generateId() {
    final rand = Random();
    return DateTime.now().millisecondsSinceEpoch.toString() + rand.nextInt(9999).toString();
  }

  static double calculateDiscount(double price, double discountValue, bool isPercentage) {
    if (isPercentage) {
      return (price * discountValue / 100).roundToDouble();
    }
    return discountValue;
  }
}
