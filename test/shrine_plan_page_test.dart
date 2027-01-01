import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shia_companion/models/ziyarat_guide.dart';
import 'package:shia_companion/utils/geo_utils.dart';
import 'package:shia_companion/pages/ziyarat_guide/shrine_plan_view.dart';
import 'package:shia_companion/widgets/page_chrome.dart';

void main() {
  testWidgets('a plan that cannot be read still has a way back, and Retry', (
    tester,
  ) async {
    final region = GuideRegion(
      id: 'r',
      name: 'Region',
      englishName: 'Region',
      cities: [],
    );
    final city = GuideCity(
      id: 'c',
      region: region,
      name: 'City',
      englishName: 'City',
      tips: const [],
      sites: [],
      plans: [],
    );
    final site = GuideSite(
      id: 's',
      city: city,
      name: 'Shrine',
      englishName: 'Shrine',
      kind: GuideSiteKind.values.first,
      location: const GeoPoint(0, 0),
      ziyarat: const [],
      buried: const [],
      tips: const [],
    );
    final plan = GuidePlan(
      id: 'no_such_plan',
      city: city,
      siteIds: const ['s'],
      features: const [],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: ShrinePlanPage(plan: plan, site: site),
      ),
    );
    expect(find.byType(PageBackButton), findsOneWidget);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PageBackButton), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
