# flutter-assessment-darshan-jolapara

# ReelFlow 🎬

A short-form media player and social feed Flutter application.

**Assessment:** DAPPUNK — Media Feed & HLS Streaming Challenge  
**Flutter:** 3.22.0 | **Dart:** 3.4.x | **Platform:** iOS & Android

---

## Information

Name: Jolapara Darshan
Submission Date: 13/04/2026

## 🚀 Setup Instructions

### Prerequisites

| Tool | Required Version |
|------|-----------------|
| Flutter SDK | `>=3.22.0` |
| Dart SDK | `>=3.4.0 <4.0.0` |
| Xcode | `>=15.0` (iOS) |
| Android Studio | `>=Hedgehog` (Android) |
| CocoaPods | `>=1.14.0` (iOS only) |

### Step 1 — Clone & Install

```bash
git clone https://github.com/DJGajjar/flutter-assessment-darshan-jolapara.git
cd reelflow

# Install all Flutter dependencies
flutter pub get

# iOS only — install CocoaPods
cd ios && pod install && cd ..
```

### Step 2 — Run the App

```bash
# Run on iOS Simulator
flutter run -d "iPhone 16 Pro Max"

# Run on Android Emulator
flutter run -d emulator-5554

# Run on any connected device
flutter run

# Build release APK (Android)
flutter build apk --release

# Build release IPA (iOS — no codesign for testing)
flutter build ios --release --no-codesign
```

### Step 3 — Run Tests

```bash
# All tests
flutter test

# Unit tests only
flutter test test/unit/

# Widget tests only
flutter test test/widget/

# With coverage report
flutter test --coverage
```

---

## 🔑 API Keys & .env Configuration

**No API keys are required to run this project.** All content is served from free public sources:

- **Videos:** Flutter's official sample MP4 files (`flutter.github.io`)
- **Images:** Picsum Photos stable CDN (`picsum.photos/id/N/`)
- **No backend required** — mock data lives in `lib/core/utils/mock_data.dart`

### Adding a Real Backend

When connecting a real API, create a `.env` file in the project root:

```env
# .env — add to .gitignore, never commit
API_BASE_URL=https://api.yourbackend.com/v1
API_KEY=your_secret_key_here
CDN_BASE_URL=https://cdn.yourbackend.com
```

Add the loader to `pubspec.yaml`:

```yaml
dependencies:
  flutter_dotenv: ^5.1.0
```

Load it in `main.dart` before `runApp`:

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  // ... rest of initialisation
  runApp(const ReelFlowApp());
}
```

Access values anywhere:

```dart
// In lib/core/network/dio_client.dart
baseUrl: dotenv.env['API_BASE_URL'] ?? 'https://fallback.api.com',
headers: {'X-Api-Key': dotenv.env['API_KEY'] ?? ''},
```

Then replace the mock return in `VideoFeedRemoteDataSourceImpl` with real `Dio` HTTP calls.

---

## 🏗️ Architecture Decisions

### Clean Architecture — 3 Layers Per Feature

```
features/
  video_feed/
    data/          ← Models, data sources, repository implementations
    domain/        ← Entities, use cases, repository interfaces (pure Dart)
    presentation/  ← Bloc, pages, widgets
```

**Why Clean Architecture?**

The `domain` layer has **zero Flutter or third-party dependencies** — it is pure Dart. This means every use case and entity is unit-testable with no widget tree, no simulator, and no mock framework needed. The `data` layer can swap its source (mock → REST → GraphQL) without touching `domain` or `presentation`. The `presentation` layer only dispatches events and reacts to states — it never knows where data comes from.

### State Management: flutter_bloc

**Chosen over Riverpod and Provider** for three reasons:

**1. Explicit event log.** Every state change requires a named event (`LoadVideoFeedEvent`, `LikeVideoEvent`, `ToggleBookmarkEvent`). This makes the data flow completely traceable — you can read a Bloc file top-to-bottom and understand every possible state transition without running the app.

**2. Surgical rebuild control.** `BlocBuilder`'s `buildWhen` parameter lets us rebuild only the widget that needs updating. For example, when a bookmark is toggled, only the action buttons column rebuilds — the `VideoPlayer` widget above it is untouched and keeps playing without interruption.

```dart
BlocBuilder<BookmarksBloc, BookmarksState>(
  buildWhen: (prev, curr) {
    // Only rebuild when THIS video's bookmark status changes
    if (curr is! BookmarksLoaded) return false;
    final wasBookmarked = prev is BookmarksLoaded &&
        prev.items.any((i) => i.mediaId == video.id);
    final isBookmarked =
        curr.items.any((i) => i.mediaId == video.id);
    return wasBookmarked != isBookmarked;
  },
  builder: (context, state) => VideoActionButtons(...),
)
```

**3. Mature testing API.** `bloc_test` provides `blocTest()` with `seed`, `act`, and `expect` — allowing complete bloc behaviour to be tested in a few lines without boilerplate.

### Dependency Injection: GetIt

- `registerLazySingleton` — repositories, use cases, and **`BookmarksBloc`** (shared between Feed and Saved tab so both see the same bookmark list)
- `registerFactory` — page-scoped blocs (`VideoFeedBloc`, `SettingsBloc`) that need a fresh instance per navigation
- `registerSingleton` — `Dio`, `SharedPreferences` (created once at startup)

### Navigation: GoRouter

- Deep link support: `reelflow://video/:id` and `/hls?url=...&title=...`
- `ShellRoute` wraps the bottom `NavigationBar` across all tabs without rebuilding it on navigation
- Type-safe route extras via `context.go('/gallery/viewer', extra: {...})`

### Error Handling: dartz Either

All repository methods return `Either<Failure, T>`. Typed failure classes (`NetworkFailure`, `CacheFailure`, `StreamFailure`) are matched in the presentation layer:

```dart
result.fold(
  (failure) => emit(VideoFeedError(failure.message)),
  (videos)  => emit(VideoFeedLoaded(videos: videos)),
);
```

---

## 📡 HLS Implementation Notes

### Package Used

**`video_player`** (Flutter official, `^2.9.5`) — delegates to:
- **Android:** ExoPlayer (HLS + ABR built in)
- **iOS:** AVPlayer (HLS + ABR built in)

No third-party HLS library is needed. Both platform players handle `.m3u8` master playlists natively.

### Adaptive Bitrate (ABR)

ABR is handled automatically by the platform layer — no manual code required.

- **Android (ExoPlayer):** `DefaultBandwidthMeter` measures download speed per segment and selects the highest quality rendition that fits within available bandwidth.
- **iOS (AVPlayer):** `AVAssetDownloadURLSession` monitors network throughput and switches renditions from the master playlist transparently.

For a manual quality picker: parse the master `.m3u8` with `dart_hls_parser`, show a bottom sheet with rendition options (360p / 720p / 1080p), then feed the selected variant URL directly to `VideoPlayerController.networkUrl()`.

### Player Lifecycle

```
Page opens        → VideoPlayerManager initialised in initState()
Data arrives      → getController(0, url) → controller.initialize() → play()
User scrolls      → onPageChanged(index):
                      previous → pause()
                      current  → play()
                      next     → pre-initialize silently
                      far away → dispose()
App backgrounds   → didChangeAppLifecycleState(paused) → pauseAll()
App foregrounds   → didChangeAppLifecycleState(resumed) → resumeCurrent()
Page disposed     → disposeAll() → every controller released
```

### Error Recovery (HLS Player Screen)

`HlsPlayerBloc` retries failed streams up to 3 times with exponential back-off:

```
Attempt 1 → 300ms delay → retry
Attempt 2 → 600ms delay → retry
Attempt 3 → 900ms delay → retry
→ Emit HlsPlayerError → show Retry button to user
```

### Live vs VOD Detection

```dart
final isLive = controller.value.duration == Duration.zero ||
               controller.value.duration.inSeconds > 86000;
```

Live streams omit `EXT-X-ENDLIST` in the HLS spec so their duration reports as zero or indefinite. When detected, a red `LIVE` badge is shown and the seek bar is hidden.

### Buffered Range in Seek Bar

The seek bar renders two overlapping widgets:
1. `LinearProgressIndicator` — buffered range from `controller.value.buffered`
2. `Slider` — current playback position

### iOS Simulator Requirements

Add these keys to `ios/Runner/Info.plist`:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
    <key>NSAllowsArbitraryLoadsForMedia</key>  <!-- Required for AVPlayer -->
    <true/>
</dict>
<key>UIBackgroundModes</key>
<array>
    <string>audio</string>  <!-- Required for background playback -->
</array>
```

Without `NSAllowsArbitraryLoadsForMedia`, all video URLs fail silently on iOS with "network connection was lost" even over HTTPS.

---

## ⚡ Performance Notes

### Ensuring 60fps Feed Scroll

| Technique | Applied Where | Effect |
|-----------|--------------|--------|
| `const` constructors | All stateless leaf widgets | Widget skipped entirely during rebuild pass |
| `PageView.builder` | Video feed | Only the visible page + 1 adjacent page is built |
| `BlocBuilder` with `buildWhen` | Action buttons only | Bookmark toggle never rebuilds `VideoPlayer` |
| `SliverGrid` / `SliverList` | Gallery, Explore | Never `Column` inside `SingleChildScrollView` |
| Isolated `_VideoPlayerView` widget | Video player | Prevents parent rebuilds from recreating the player |
| `shimmer` package | Image placeholders | Smooth animation, no layout jump on image load |
| `cached_network_image` | All network images | Memory + disk cache — no re-download on scroll back |
| `ValueKey` on PageView items | Feed items | Flutter reuses existing widgets instead of rebuilding |

### Memory Leak Prevention

`VideoPlayerManager` is the **single owner** of all `VideoPlayerController` instances. The disposal window is `current index ± 3`:

```
Current page: 4
Controllers kept: [2, 3, 4, 5, 6]
Controllers disposed: [0, 1] and [7+]
```

Every `controller.addListener(_onUpdate)` in `VideoFeedItem` is paired with `controller.removeListener(_onUpdate)` in `dispose()`. `WidgetsBindingObserver` pauses all controllers when the app backgrounds. `VideoPlayerManager.disposeAll()` is called in `VideoFeedPage.dispose()` — no controller survives past the page lifecycle.

### Pre-loading Strategy

While video `N` plays, `onPageChanged()` silently calls `getController(N+1, url)`. The next video is fully initialised and buffered before the user reaches it — eliminating the loading spinner in most scrolls.

### Stable Thumbnails (Bookmark Fix)

Thumbnails use `picsum.photos/id/N/` (numeric ID format) instead of `/seed/name/`. The `/id/` format **always returns the same image** for a given ID, so the thumbnail shown in the Feed exactly matches the one shown in the Saved tab — regardless of network conditions or cache state.

### Estimated Memory (iPhone 16 Pro Max)

| Component | RAM |
|-----------|-----|
| Active `VideoPlayerController` | 15–35 MB |
| Pre-loaded `VideoPlayerController` | 5–15 MB |
| `CachedNetworkImage` memory cache | 20–50 MB |
| Hive boxes (bookmarks + settings) | < 1 MB |
| **Total steady-state** | **~60–120 MB** |

---

## ⚠️ Known Limitations & Future Improvements

### Current Limitations

| Area | Limitation |
|------|-----------|
| **Video content** | Uses Flutter's public sample clips (bee, butterfly). Not real social content. |
| **No real backend** | `VideoFeedRemoteDataSourceImpl` returns `MockData`. No real API call. |
| **HLS on iOS Simulator** | Apple and Akamai HLS streams can fail on the simulator. Flutter's MP4 fallbacks are used instead. |
| **Manual quality selector** | ABR is fully automatic. No UI to manually choose 360p / 720p / 1080p. |
| **Video download** | `background_downloader` is wired in DI but the full UI (progress bar, file management) is not complete. |
| **No authentication** | No login / signup. All content is public mock data. |
| **Picture-in-Picture** | Requires a native platform channel. Not implemented. |
| **Accessibility** | `Semantics` labels missing on media controls. |
| **Localisation** | English only. |
| **Cache size display** | Settings shows hardcoded "47.3 MB" instead of real measured value. |

### Future Improvements (Priority Order)

1. **Real API integration** — Replace `MockData` with `Dio` HTTP calls. Add cursor-based pagination. Wire up `VideoFeedRemoteDataSourceImpl` to a real endpoint.

2. **Authentication** — Firebase Auth or JWT. Store tokens with `flutter_secure_storage`. Gate all feeds behind login.

3. **Manual HLS quality selector** — Parse master `.m3u8` with `dart_hls_parser`. Bottom sheet with 360p / 720p / 1080p / Auto options.

4. **Complete download flow** — Finish `background_downloader` integration. Per-item progress bars. Offline-capable playback from local file path.

5. **Picture-in-Picture** — `pip_view` package or native channel for iOS `AVPictureInPictureController` and Android `PictureInPictureParams`.

6. **Accessibility** — `Semantics` labels on all controls. Dynamic text size support. Minimum 4.5:1 contrast on all overlays.

7. **Localisation** — Extract to ARB files. Add Hindi and Gujarati alongside English.

8. **Real cache management** — Walk `path_provider` directories. Report actual disk usage. Selective clear (thumbnails vs video buffers).

9. **Push notifications** — Firebase Cloud Messaging. Like / comment / follow events.

10. **Analytics** — Firebase Analytics. Track `video_play`, `video_complete`, `bookmark_add`, `share` events for engagement insight.
