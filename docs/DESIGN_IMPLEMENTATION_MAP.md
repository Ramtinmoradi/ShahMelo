# Design Implementation Map (All 25 Screens)

| ID | Screen | Implementation | Theme Support |
|---|---|---|---|
| 01 | Home | `HomePage` | Light / Dark |
| 02 | Library | `LibraryPage` (Songs tab) | Light / Dark |
| 03 | Albums | `LibraryPage` (Albums tab) | Light / Dark |
| 04 | Artists | `LibraryPage` (Artists tab) | Light / Dark |
| 05 | Folders | `LibraryPage` (Folders tab) | Light / Dark |
| 06 | Album Detail | `AlbumDetailPage` | Light / Dark |
| 07 | Artist Detail | `ArtistDetailPage` | Light / Dark |
| 08 | Now Playing (Protected) | `NowPlayingPage` | Light / Dark |
| 09 | Queue / Up Next | `QueuePage` | Light / Dark |
| 10 | Playlists | `PlaylistsPage` | Light / Dark |
| 11 | Playlist Detail | `PlaylistDetailPage` | Light / Dark |
| 12 | Create Playlist | `CreatePlaylistPage` | Light / Dark |
| 13 | Favorites | `FavoritesPage` | Light / Dark |
| 14 | Search | `SearchPage` | Light / Dark |
| 15 | Settings | `SettingsPage` | Light / Dark |
| 16 | Appearance Settings | `AppearanceSettingsPage` | Light / Dark |
| 17 | Sleep Timer | `SleepTimerPage` | Light / Dark |
| 18 | Empty Library | `LibraryStateView` (`LibraryStatus.empty`) | Light / Dark |
| 19 | Music Permission | `LibraryStateView` (`LibraryStatus.permissionRequired`) | Light / Dark |
| 20 | Scanning Music | `LibraryStateView` (`LibraryStatus.scanning`) | Light / Dark |
| 21 | Media Controls | Native Android `AudioService` / `MediaSession` (`ShahmeloAudioHandler`) | System |
| 22 | Folder Detail | `FolderDetailPage` | Light / Dark |
| 23 | Permission Denied | `LibraryStateView` (`LibraryStatus.permissionDenied`) | Light / Dark |
| 24 | Permission Permanently Denied | `LibraryStateView` (`LibraryStatus.permissionPermanentlyDenied`) | Light / Dark |
| 25 | Music Scan Failed | `LibraryStateView` (`LibraryStatus.scanFailed`) | Light / Dark |

Protected components:
- `NowPlayingPage` (`08_now_playing_light` / `08_now_playing_dark`)
- `MiniPlayer` (persistent bar above bottom navigation)
