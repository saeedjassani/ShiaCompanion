import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/widgets/azan_playing_banner.dart';

void main() {
  testWidgets('looks for a playing azan only while the app is on screen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    const flag = 'azan_currently_playing';
    // A flag with no player behind it is cleared by whoever looks.
    Future<bool> looksWithin(Duration time) async {
      await prefs.setBool(flag, true);
      await tester.pump(time);
      await tester.pump();
      return !prefs.containsKey(flag) || prefs.getBool(flag) == false;
    }

    void go(List<AppLifecycleState> states) =>
        states.forEach(tester.binding.handleAppLifecycleStateChanged);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: AzanPlayingBanner(),
      ),
    );
    await tester.pump();
    expect(await looksWithin(const Duration(seconds: 5)), isTrue);

    go([
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    expect(await looksWithin(const Duration(minutes: 1)), isFalse);

    go([
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    expect(await looksWithin(const Duration(seconds: 5)), isTrue);

    await tester.pumpWidget(const SizedBox());
  });
}
