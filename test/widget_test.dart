import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sbbturfzone/app.dart';
import 'package:sbbturfzone/core/constants/app_strings.dart';
import 'package:sbbturfzone/core/constants/slot_config.dart';
import 'package:sbbturfzone/core/enums/booking_status.dart';
import 'package:sbbturfzone/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:sbbturfzone/features/booking/data/models/booking_model.dart';
import 'package:sbbturfzone/features/booking/presentation/widgets/slot_card.dart';
import 'package:sbbturfzone/features/booking/presentation/widgets/day_strip.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SBBTurfZoneApp(),
      ),
    );
    expect(find.byType(SBBTurfZoneApp), findsOneWidget);
  });

  testWidgets('SlotCard renders without overflow on narrow width (320px)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final slot = SlotConfig.defaultSlots.first;
    final booking = BookingModel(
      id: 'test_1',
      slotIndex: 0,
      customerName: 'মোঃ তানভীর আহমেদ',
      customerPhone: '01712345678',
      date: DateTime.now(),
      startTime: '06:00 AM',
      endTime: '07:30 AM',
      slotPrice: 2500,
      payable: 2500,
      advance: 1000,
      due: 1500,
      status: BookingStatus.advance,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SlotCard(
                slot: slot,
                booking: null,
                onTap: () {},
              ),
              SlotCard(
                slot: slot,
                booking: booking,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text(slot.timeRange), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('DayStrip renders with left/right arrows and updates date', (WidgetTester tester) async {
    DateTime selectedDate = DateTime(2026, 11, 23);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return DayStrip(
                selectedDate: selectedDate,
                onDateSelected: (newDate) {
                  setState(() {
                    selectedDate = newDate;
                  });
                },
              );
            },
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    expect(find.text('23'), findsOneWidget);

    // Tap right arrow
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    expect(selectedDate.day, 24);

    // Tap left arrow
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(selectedDate.day, 23);
  });

  testWidgets('AccountsScreen renders without overflow on narrow width (320px)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: AccountsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.dailyAccounts), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
