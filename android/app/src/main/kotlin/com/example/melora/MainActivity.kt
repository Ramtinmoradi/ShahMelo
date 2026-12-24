package com.ramtinmoradiii.melora

import android.content.ContentUris
import android.provider.MediaStore
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : AudioServiceActivity() {
    private val channelName = "melora/media_store"
    private val executor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "queryAudioTracks" -> executor.execute {
                    try {
                        result.success(queryAudioTracks())
                    } catch (error: Exception) {
                        result.error("MEDIA_STORE_QUERY_FAILED", error.message, null)
                    }
                }
                "getAudioTrackArtwork" -> result.notImplemented()
                else -> result.notImplemented()
            }
        }
    }

    private fun queryAudioTracks(): List<Map<String, Any?>> {
        val projection = arrayOf(
            MediaStore.Audio.Media._ID,
            MediaStore.Audio.Media.TITLE,
            MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.ALBUM,
            MediaStore.Audio.Media.ALBUM_ID,
            MediaStore.Audio.Media.DURATION,
            MediaStore.Audio.Media.SIZE,
            MediaStore.Audio.Media.DATE_ADDED,
            MediaStore.Audio.Media.MIME_TYPE,
            MediaStore.Audio.Media.DISPLAY_NAME,
            MediaStore.Audio.Media.IS_MUSIC,
        )
        val selection = "${MediaStore.Audio.Media.IS_MUSIC} != 0 AND ${MediaStore.Audio.Media.DURATION} > 0"
        val sortOrder = "${MediaStore.Audio.Media.TITLE} COLLATE NOCASE ASC, ${MediaStore.Audio.Media._ID} ASC"
        val tracks = mutableListOf<Map<String, Any?>>()
        val collection = MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL)

        contentResolver.query(collection, projection, selection, null, sortOrder)?.use { cursor ->
            val idColumn = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media._ID)
            val titleColumn = cursor.getColumnIndex(MediaStore.Audio.Media.TITLE)
            val artistColumn = cursor.getColumnIndex(MediaStore.Audio.Media.ARTIST)
            val albumColumn = cursor.getColumnIndex(MediaStore.Audio.Media.ALBUM)
            val albumIdColumn = cursor.getColumnIndex(MediaStore.Audio.Media.ALBUM_ID)
            val durationColumn = cursor.getColumnIndex(MediaStore.Audio.Media.DURATION)
            val sizeColumn = cursor.getColumnIndex(MediaStore.Audio.Media.SIZE)
            val dateAddedColumn = cursor.getColumnIndex(MediaStore.Audio.Media.DATE_ADDED)
            val mimeColumn = cursor.getColumnIndex(MediaStore.Audio.Media.MIME_TYPE)
            val displayNameColumn = cursor.getColumnIndex(MediaStore.Audio.Media.DISPLAY_NAME)

            while (cursor.moveToNext()) {
                val mediaId = cursor.getLong(idColumn)
                val displayName = value(cursor, displayNameColumn)
                val title = value(cursor, titleColumn).ifBlank { displayName.substringBeforeLast('.', displayName) }
                val contentUri = ContentUris.withAppendedId(collection, mediaId).toString()
                tracks += mapOf(
                    "mediaId" to mediaId.toString(),
                    "volumeName" to MediaStore.VOLUME_EXTERNAL,
                    "title" to title,
                    "artist" to value(cursor, artistColumn),
                    "album" to value(cursor, albumColumn),
                    "albumId" to nullableValue(cursor, albumIdColumn),
                    "durationMs" to number(cursor, durationColumn),
                    "sizeBytes" to number(cursor, sizeColumn),
                    "dateAddedMs" to number(cursor, dateAddedColumn) * 1000,
                    "mimeType" to value(cursor, mimeColumn),
                    "displayName" to displayName,
                    "contentUri" to contentUri,
                )
            }
        }
        return tracks
    }

    private fun value(cursor: android.database.Cursor, column: Int): String = if (column >= 0 && !cursor.isNull(column)) cursor.getString(column) ?: "" else ""
    private fun nullableValue(cursor: android.database.Cursor, column: Int): String? = value(cursor, column).ifBlank { null }
    private fun number(cursor: android.database.Cursor, column: Int): Long = if (column >= 0 && !cursor.isNull(column)) cursor.getLong(column) else 0L

    override fun onDestroy() {
        executor.shutdown()
        super.onDestroy()
    }
}
