import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nook/app/app.dart';
import 'package:nook/app/providers.dart';

void main() {
  testWidgets('app membuka onboarding pada instalasi baru', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: const NookApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Lewati'), findsOneWidget);
    expect(find.textContaining('Fokus punya batas'), findsOneWidget);
  });
}
