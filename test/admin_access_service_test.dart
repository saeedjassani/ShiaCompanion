import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/services/admin_access_service.dart';

void main() {
  test('an admin entry reads what the registry stores', () {
    final granted = DateTime.utc(2026, 12, 8);
    final account = AdminAccount.fromMap('u1', {
      'email': 'a@example.com',
      'displayName': 'A',
      'superAdmin': false,
      'grantedBy': 'owner@example.com',
      'grantedAt': Timestamp.fromDate(granted),
    });
    expect(account.uid, 'u1');
    expect(account.email, 'a@example.com');
    expect(account.isSuperAdmin, isFalse);
    expect(account.grantedBy, 'owner@example.com');
    expect(account.grantedAt?.isAtSameMomentAs(granted), isTrue);
  });

  test('an entry missing fields still reads', () {
    final account = AdminAccount.fromMap('u2', const {});
    expect(account.email, isEmpty);
    expect(account.isSuperAdmin, isFalse);
    expect(account.grantedAt, isNull);
  });

  test('super admins list first, then by email', () {
    final admins = [
      AdminAccount.fromMap('1', const {'email': 'zed@example.com'}),
      AdminAccount.fromMap('2', const {'email': 'Bob@example.com'}),
      AdminAccount.fromMap('3', const {
        'email': 'yan@example.com',
        'superAdmin': true,
      }),
      AdminAccount.fromMap('4', const {'email': 'amy@example.com'}),
    ]..sort(AdminAccount.compare);
    expect(admins.map((a) => a.uid), ['3', '4', '2', '1']);
  });

  test('search results read what the function writes back', () {
    final matches = UserMatch.listFrom([
      {
        'uid': 'u1',
        'email': 'dad@example.com',
        'displayName': 'Dad',
        'admin': true,
      },
      {'uid': 'u2', 'email': 'sis@example.com'},
      'not a map',
    ]);
    expect(matches.map((m) => m.uid), ['u1', 'u2']);
    expect(matches.first.isAdmin, isTrue);
    expect(matches.first.displayName, 'Dad');
    expect(matches.last.isAdmin, isFalse);
    expect(matches.last.displayName, isEmpty);
  });

  test('missing or malformed results read as none', () {
    expect(UserMatch.listFrom(null), isEmpty);
    expect(UserMatch.listFrom('oops'), isEmpty);
  });
}
