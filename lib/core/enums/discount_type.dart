enum DiscountType {
  amount,
  percentage;

  String get label {
    switch (this) {
      case DiscountType.amount:
        return '৳ টাকা';
      case DiscountType.percentage:
        return '% শতাংশ';
    }
  }
}
