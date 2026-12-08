import 'dart:math' as math;

enum SoundGroup { binaural, noise, ambient }

class SoundTrack {
  const SoundTrack({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.group,
    this.beatHz,
  });

  final String id;
  final String name;
  final String subtitle;
  final SoundGroup group;
  final int? beatHz;
}

const soundTracks = <SoundTrack>[
  SoundTrack(id: 'alpha', name: 'Alpha', subtitle: 'Gelombang 10 Hz', group: SoundGroup.binaural, beatHz: 10),
  SoundTrack(id: 'beta', name: 'Beta', subtitle: 'Gelombang 18 Hz', group: SoundGroup.binaural, beatHz: 18),
  SoundTrack(id: 'theta', name: 'Theta', subtitle: 'Gelombang 6 Hz', group: SoundGroup.binaural, beatHz: 6),
  SoundTrack(id: 'white', name: 'White Noise', subtitle: 'Hiss rata, menutup suara sekitar', group: SoundGroup.noise),
  SoundTrack(id: 'brown', name: 'Brown Noise', subtitle: 'Dengung dalam dan berat', group: SoundGroup.noise),
  SoundTrack(id: 'pink', name: 'Pink Noise', subtitle: 'Lebih lembut dari white noise', group: SoundGroup.noise),
  SoundTrack(id: 'rain', name: 'Hujan', subtitle: 'Rintik di jendela', group: SoundGroup.ambient),
  SoundTrack(id: 'forest', name: 'Hutan', subtitle: 'Dedaunan dan burung jauh', group: SoundGroup.ambient),
  SoundTrack(id: 'ocean', name: 'Laut', subtitle: 'Ombak lambat', group: SoundGroup.ambient),
  SoundTrack(id: 'fireplace', name: 'Perapian', subtitle: 'Kayu retak, hangat', group: SoundGroup.ambient),
];

SoundTrack? trackById(String? id) {
  if (id == null) return null;
  for (final t in soundTracks) {
    if (t.id == id) return t;
  }
  return null;
}

/// Generator audio prosedural: tidak butuh aset, tidak ada masalah lisensi.
/// 20 detik stereo 44.1 kHz, ~3.5 MB per track, di-cache di direktori temp.
class WavSynth {
  const WavSynth._();

  static const sampleRate = 44100;
  static const seconds = 20;

  static String fileName(String id) => 'nook_${id}_v1.wav';

  static List<int> _render(SoundTrack track) {
    const n = sampleRate * seconds;
    const twoPi = math.pi * 2;
    final left = List<double>.filled(n, 0);
    final right = List<double>.filled(n, 0);
    final rng = _Rng(track.id.hashCode | 1);

    switch (track.group) {
      case SoundGroup.binaural:
        final beat = (track.beatHz ?? 10).toDouble();
        final base = switch (track.beatHz) {
          6 => 220.0,
          18 => 180.0,
          _ => 200.0,
        };
        for (var i = 0; i < n; i++) {
          final t = i / sampleRate;
          final env = 0.8 + 0.2 * math.sin(twoPi * 0.05 * t);
          left[i] = math.sin(twoPi * base * t) * 0.16 * env;
          right[i] = math.sin(twoPi * (base + beat) * t) * 0.16 * env;
        }
      case SoundGroup.noise:
        var b0 = 0.0, b1 = 0.0, b2 = 0.0, b3 = 0.0, b4 = 0.0, b5 = 0.0, b6 = 0.0;
        var brown = 0.0;
        var prev = 0.0;
        for (var i = 0; i < n; i++) {
          final w = rng.next();
          double v;
          if (track.id == 'white') {
            v = w * 0.16;
          } else if (track.id == 'brown') {
            brown = (brown + 0.02 * w) / 1.02;
            v = brown * 3.4;
          } else {
            b0 = 0.99886 * b0 + w * 0.0555179;
            b1 = 0.99332 * b1 + w * 0.0750759;
            b2 = 0.96900 * b2 + w * 0.1538520;
            b3 = 0.86650 * b3 + w * 0.3104856;
            b4 = 0.55000 * b4 + w * 0.5329522;
            b5 = -0.7616 * b5 - w * 0.0168980;
            final pink = b0 + b1 + b2 + b3 + b4 + b5 + b6 + w * 0.5362;
            b6 = w * 0.115926;
            v = pink * 0.055;
          }
          left[i] = v;
          right[i] = v * 0.94 + prev * 0.06;
          prev = v;
        }
      case SoundGroup.ambient:
        var brown = 0.0;
        var lp = 0.0;
        var drop = 0.0;
        var chirp = 0.0;
        var chirpT = 0.0;
        var nextChirp = 1.5;
        var crackle = 0.0;
        for (var i = 0; i < n; i++) {
          final t = i / sampleRate;
          final w = rng.next();
          lp += 0.12 * (w - lp);
          final hp = w - lp;
          brown = (brown + 0.02 * w) / 1.02;
          double v;

          switch (track.id) {
            case 'rain':
              if (rng.unit() > 0.99975) drop = 0.35;
              drop *= 0.997;
              v = hp * 0.22 + lp * 0.1 + drop * math.sin(twoPi * 3100 * t);
            case 'forest':
              if (chirpT <= 0) {
                nextChirp -= 1 / sampleRate;
                if (nextChirp <= 0) {
                  chirpT = 0.22;
                  nextChirp = 1.8 + rng.unit() * 2.6;
                  chirp = 2100 + rng.unit() * 900;
                }
              }
              var bird = 0.0;
              if (chirpT > 0) {
                chirpT -= 1 / sampleRate;
                final p = 1 - chirpT / 0.22;
                final freq = chirp + 500 * math.sin(p * math.pi * 3);
                bird = math.sin(twoPi * freq * t) * math.sin(p * math.pi) * 0.12;
              }
              v = lp * 0.16 + bird;
            case 'ocean':
              final swell = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(twoPi * 0.05 * t - 1.2));
              v = (brown * 2.2 + lp * 0.18) * swell * 0.6;
            default: // fireplace
              if (rng.unit() > 0.9975) crackle = 0.25 + rng.unit().abs() * 0.3;
              crackle *= 0.992;
              v = brown * 2.6 + crackle * w + lp * 0.05;
          }
          left[i] = v;
          right[i] = v * 0.92 + lp * 0.02;
        }
    }

    // Fade 25 ms di kedua ujung supaya loop tidak "klik".
    final fade = (sampleRate * 0.025).round();
    for (var i = 0; i < fade; i++) {
      final g = i / fade;
      left[i] *= g;
      right[i] *= g;
      left[n - 1 - i] *= g;
      right[n - 1 - i] *= g;
    }

    return _toWav(left, right);
  }

  static List<int> _toWav(List<double> left, List<double> right) {
    const channels = 2;
    const bits = 16;
    final dataLength = left.length * channels * (bits ~/ 8);
    final bytes = List<int>.filled(44 + dataLength, 0);
    final header = _header(dataLength);
    bytes.setRange(0, 44, header);
    var offset = 44;
    for (var i = 0; i < left.length; i++) {
      for (final sample in [left[i], right[i]]) {
        final v = (sample.clamp(-1.0, 1.0) * 32767).round();
        bytes[offset++] = v & 0xFF;
        bytes[offset++] = (v >> 8) & 0xFF;
      }
    }
    return bytes;
  }

  static List<int> _header(int dataLength) {
    final h = <int>[];
    void ascii(String s) => h.addAll(s.codeUnits);
    void u32(int v) => h.addAll([v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF]);
    void u16(int v) => h.addAll([v & 0xFF, (v >> 8) & 0xFF]);

    ascii('RIFF');
    u32(36 + dataLength);
    ascii('WAVE');
    ascii('fmt ');
    u32(16);
    u16(1);
    u16(2);
    u32(sampleRate);
    u32(sampleRate * 2 * 2);
    u16(4);
    u16(16);
    ascii('data');
    u32(dataLength);
    return h;
  }

  /// Dipanggil di isolate terpisah lewat [renderAsync].
  static List<int> renderSync(SoundTrack track) => _render(track);
}

class _Rng {
  _Rng(int seed) : _state = seed == 0 ? 0x9E3779B9 : seed & 0xFFFFFFFF;

  int _state;

  double next() {
    _state ^= (_state << 13) & 0xFFFFFFFF;
    _state ^= _state >> 17;
    _state ^= (_state << 5) & 0xFFFFFFFF;
    _state &= 0xFFFFFFFF;
    return (_state / 0xFFFFFFFF) * 2 - 1;
  }

  double unit() => (next() + 1) / 2;
}
