# Android MediaStore & Permissions

- **API 33+ (Android 13+)**: `READ_MEDIA_AUDIO` (+ `POST_NOTIFICATIONS` for media controls).
- **API 32 and below**: `READ_EXTERNAL_STORAGE` with `android:maxSdkVersion="32"`.
- No `MANAGE_EXTERNAL_STORAGE` or `INTERNET` permission is declared.
- Permanent denial detection persists `audio_permission_requested` in `SharedPreferences` to distinguish first-time launch from "Don't ask again".
- Channel namespace: `shahmelo/media_store` (MethodChannel) and `shahmelo/media_store/scan_progress` (EventChannel).
- Queries run on a single background executor thread inside `MediaStoreChannel.kt` and return stable `content://` URIs, relative paths for scoped-storage folder grouping, and safe metadata fallbacks (`Unknown Artist`, `Unknown Album`).
- Artwork loads via `ContentResolver.loadThumbnail` (API 29+) with `MediaMetadataRetriever.embeddedPicture` fallback.
