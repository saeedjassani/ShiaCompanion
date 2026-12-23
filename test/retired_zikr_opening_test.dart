import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/models/zikr_reminder.dart';
import 'package:shia_companion/pages/zikr/zikr_page.dart';
import 'package:shia_companion/services/deep_link_resolver.dart';
import 'package:shia_companion/services/zikr_reminder_service.dart';
import 'package:shia_companion/utils/deep_links.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart' as wakelock;
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

import 'ui/firebase_test_doubles.dart';

class _FakeWakelock extends WakelockPlusPlatformInterface {
  @override
  Future<void> toggle({required bool enable}) async {}

  @override
  Future<bool> get enabled async => false;
}

/// G8 was folded into G76 ("Ziyarat after Namaz"), but links and reminders
/// made before that still name it.
void main() {
  setUpAll(() async {
    await setUpFirebaseForRenderTests();
    wakelock.wakelockPlusPlatformInstance = _FakeWakelock();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    rootBundle.clear();
    items = {'G76': 'Ziyarat after Namaz'};
  });

  tearDown(() => items = {});

  test('a link to a retired zikr opens the one it was folded into', () async {
    final target = parseDeepLinkUri(
      Uri.parse('https://shiacompanion.app/#/0/G8'),
    )!;
    final item = await DeepLinkResolver.resolveZikrItem(target);
    // The retired uid itself, which the reader opens at the right tab.
    expect(item?.uid, 'G8');
    expect(item?.title, 'Ziyarat after Namaz');
  });

  test('a link to nothing still resolves to nothing', () async {
    final target = parseDeepLinkUri(
      Uri.parse('https://shiacompanion.app/#/0/ZZ9'),
    )!;
    expect(await DeepLinkResolver.resolveZikrItem(target), isNull);
  });

  testWidgets('a reminder on a retired zikr opens it when tapped', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(navigatorKey: appNavigatorKey, home: const Scaffold()),
    );
    final reminder = await ZikrReminderService.instance.addReminder(
      title: 'Ziyarat',
      zikrUid: 'G8',
      daysOfWeek: {DateTime.friday},
      mode: ZikrReminderTimeMode.fixedTime,
    );
    await handlePrayerNotificationResponse(
      NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotification,
        id: 40000,
        payload: '${ZikrReminderService.payloadPrefix}${reminder.id}',
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ZikrPage), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
