import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/models/zikr_audio_track.dart';

void main() {
  List<ZikrAudioTrack> tracks(List<String> labels) => [
    for (final label in labels) ZikrAudioTrack(url: '$label.mp3', label: label),
  ];

  test("Listen opens on the recording of the part being read", () {
    final baqi = tracks([
      'Ziyarat of the Four Imams of al-Baqi',
      'Farewell to the Four Imams',
    ]);
    expect(trackIndexForPart(baqi, 'Farewell to the Four Imams (a.s.)'), 1);
    expect(trackIndexForPart(baqi, 'Lady Fatimah bint Asad (s.a.)'), isNull);
    expect(trackIndexForPart(baqi, null), isNull);
    expect(trackIndexForPart(tracks(['Azan', 'Iqamah']), 'Azan'), 0);
  });

  test('two reciters of one text leave the choice to the reader', () {
    final kisa = tracks(['Hadith al-Kisa', 'Hadith al-Kisa']);
    expect(trackIndexForPart(kisa, 'Hadith al-Kisa'), isNull);
  });
}
