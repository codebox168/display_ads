// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:example/main.dart';

void main() {
  testWidgets('example renders the ad controls', (WidgetTester tester) async {
    // `main` is not called, so MobileAds is never initialized. The banner slot
    // therefore collapses to a zero-height SizedBox, keeping this test offline.
    await tester.pumpWidget(const MyApp());

    expect(find.text('Example of Display Ads'), findsOneWidget);
    expect(find.text('Show Interstitial Ads'), findsOneWidget);
    expect(find.text('Show App Open Ads'), findsOneWidget);
    expect(find.text('Show Rewarded Ads'), findsOneWidget);

    // Three tappable buttons drive the ad flows.
    expect(find.byType(ElevatedButton), findsNWidgets(3));
  });
}
