import 'dart:async';
import 'dart:isolate';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../app/providers.dart';
import '../data/sound_catalog.dart';

class SoundState {
  const SoundState({
    this.trackId,
    this.playing = false,
    this.loading = false,
    this.volume = 0.55,
    this.sleepAt,
  });

  final String? trackId;
  final bool playing;
  final bool loading;
  final double volume;
  final DateTime? sleepAt;

  SoundState copyWith({
    String? trackId,
    bool? playing,
    bool? loading,
    double? volume,
    DateTime? sleepAt,
    bool clearTrack = false,
    bool clearSleep = false,
  }) =>
      SoundState(
        trackId: clearTrack ? null : (trackId ?? this.trackId),
        playing: playing ?? this.playing,
        loading: loading ?? this.loading,
        volume: volume ?? this.volume,
        sleepAt: clearSleep ? null : (sleepAt ?? this.sleepAt),
      );
}

final soundProvider = NotifierProvider<SoundController, SoundState>(SoundController.new);

class SoundController extends Notifier<SoundState> {
  final AudioPlayer _player = AudioPlayer();
  Timer? _sleepTimer;
  String? _loadedTrackId;

  @override
  SoundState build() {
    final settings = ref.watch(settingsProvider);
    ref.onDispose(() {
      _sleepTimer?.cancel();
      _player.dispose();
    });
    _player.setVolume(settings.soundVolume);
    return SoundState(volume: settings.soundVolume);
  }

  Future<void> toggle(SoundTrack track) async {
    if (state.trackId == track.id) {
      if (state.playing) {
        await _player.pause();
        state = state.copyWith(playing: false);
      } else {
        await _player.play();
        state = state.copyWith(playing: true);
      }
      return;
    }

    state = state.copyWith(trackId: track.id, loading: true, playing: false);
    try {
      final file = await _fileFor(track);
      await _player.setFilePath(file.path);
      await _player.setLoopMode(LoopMode.one);
      await _player.setVolume(state.volume);
      _loadedTrackId = track.id;
      await _player.play();
      state = state.copyWith(loading: false, playing: true);
    } catch (_) {
      state = state.copyWith(loading: false, playing: false, clearTrack: true);
    }
  }

  /// Dipanggil timer saat masuk/keluar fase fokus. Track yang sudah dipilih
  /// ikut berhenti saat istirahat dan berbunyi lagi saat fokus berikutnya.
  Future<void> syncWithSession(bool focusActive) async {
    final track = trackById(state.trackId);
    if (track == null) return;
    if (!ref.read(settingsProvider).soundFollowsSession) return;

    if (focusActive) {
      if (state.playing) return;
      try {
        if (_loadedTrackId != track.id) {
          state = state.copyWith(loading: true);
          final file = await _fileFor(track);
          await _player.setFilePath(file.path);
          await _player.setLoopMode(LoopMode.one);
          _loadedTrackId = track.id;
        }
        await _player.setVolume(state.volume);
        await _player.play();
        state = state.copyWith(loading: false, playing: true);
      } catch (_) {
        state = state.copyWith(loading: false, playing: false);
      }
    } else if (state.playing) {
      await _player.pause();
      state = state.copyWith(playing: false);
    }
  }

  Future<void> stop() async {
    await _player.stop();
    _loadedTrackId = null;
    _sleepTimer?.cancel();
    state = state.copyWith(playing: false, clearTrack: true, clearSleep: true);
  }

  Future<void> setVolume(double v) async {
    state = state.copyWith(volume: v);
    await _player.setVolume(v);
    await ref.read(settingsProvider.notifier).update(soundVolume: v);
  }

  void setSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    if (minutes <= 0) {
      state = state.copyWith(clearSleep: true);
      return;
    }
    final at = DateTime.now().add(Duration(minutes: minutes));
    state = state.copyWith(sleepAt: at);
    _sleepTimer = Timer(Duration(minutes: minutes), () async {
      await _player.pause();
      state = state.copyWith(playing: false, clearSleep: true);
    });
  }

  Future<File> _fileFor(SoundTrack track) async {
    final dir = Directory('${Directory.systemTemp.path}/nook_sounds');
    if (!await dir.exists()) await dir.create(recursive: true);
    final file = File('${dir.path}/${WavSynth.fileName(track.id)}');
    if (await file.exists() && await file.length() > 1000) return file;

    final bytes = await Isolate.run(() => WavSynth.renderSync(track));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}
