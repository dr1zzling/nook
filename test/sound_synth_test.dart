import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nook/features/sounds/data/sound_catalog.dart';

void main() {
  test('generator WAV menghasilkan header dan panjang data yang benar', () {
    final bytes = WavSynth.renderSync(
      const SoundTrack(id: 'white', name: 'White', subtitle: '', group: SoundGroup.noise),
    );

    final header = Uint8List.fromList(bytes.sublist(0, 44));
    expect(String.fromCharCodes(header.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(header.sublist(8, 12)), 'WAVE');
    expect(String.fromCharCodes(header.sublist(36, 40)), 'data');

    final dataLength = ByteData.sublistView(header).getUint32(40, Endian.little);
    expect(dataLength, bytes.length - 44);
    expect(dataLength, 44100 * 20 * 2 * 2);
  });

  test('setiap track punya id unik', () {
    final ids = soundTracks.map((t) => t.id).toSet();
    expect(ids.length, soundTracks.length);
  });
}
