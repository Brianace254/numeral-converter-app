// This is an updated test file that checks for our new app's title.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:num_converter_app/main.dart'; // Make sure this matches your project name

void main() {
  testWidgets('Converter UI has a title and input fields', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const NumConverterApp());

    // Verify that our app has a title.
    expect(find.text('Numeral System Converter'), findsOneWidget);

    // Verify that one of the input fields is present.
    expect(find.widgetWithText(TextField, 'Decimal'), findsOneWidget);
  });
}