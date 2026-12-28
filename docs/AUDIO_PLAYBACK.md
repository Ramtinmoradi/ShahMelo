# Audio Playback Architecture

Single authoritative playback stack:

`AudioPlayer` (just_audio) → `ShahmeloAudioHandler` (audio_service) → `PlayerRepositoryImpl` → `PlayTrackUseCase` / `PlayQueueUseCase` → `PlayerBloc` → `NowPlayingPage` / `MiniPlayer` / `QueuePage`.

- Background playback runs inside `com.ryanheise.audioservice.AudioService` with `android:foregroundServiceType="mediaPlayback"`.
- `AudioSession` configures `AudioSessionConfiguration.music()`, handles audio focus duck/pause/resume interruptions, and pauses on `becomingNoisyEventStream` (headphone disconnect).
- `SleepTimerCubit` drives a periodic timer linked directly to `PlayerRepository.pause()` and `setStopAfterCurrentTrack(true)` so it remains active across navigation.
