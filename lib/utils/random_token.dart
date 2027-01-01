import 'dart:math';

final Random _random = Random.secure();

/// [length] random letters and digits, for an id or a key nobody could guess.
String randomToken(int length) {
  const letters =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  return String.fromCharCodes([
    for (var i = 0; i < length; i++)
      letters.codeUnitAt(_random.nextInt(letters.length)),
  ]);
}
