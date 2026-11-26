enum SlotPeriod {
  morning,
  midday,
  night;

  String get label {
    switch (this) {
      case SlotPeriod.morning:
        return 'সকাল';
      case SlotPeriod.midday:
        return 'দুপুর';
      case SlotPeriod.night:
        return 'রাত';
    }
  }
}
