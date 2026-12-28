package com.ramtinmoradiii.shahmelo

import android.content.ContentUris
import android.content.Context
import android.database.Cursor
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.util.Size
import java.io.ByteArrayOutputStream
import java.nio.ByteBuffer

class MediaStoreReader(private val context: Context) {

    companion object {
        private const val UNKNOWN_ARTIST = "Unknown Artist"
        private const val UNKNOWN_ALBUM = "Unknown Album"
        private const val UNKNOWN_FOLDER = "Music"
        private const val MAX_ARTWORK_SIZE_PX = 512
        private const val MIN_DURATION_MS = 1000L
    }

    fun queryLocalAudio(onProgress: ((scannedCount: Int) -> Unit)? = null): List<Map<String, Any?>> {
        val collectionUri: Uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL)
        } else {
            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
        }

        val projection = buildList {
            add(MediaStore.Audio.Media._ID)
            add(MediaStore.Audio.Media.TITLE)
            add(MediaStore.Audio.Media.ARTIST)
            add(MediaStore.Audio.Media.ALBUM)
            add(MediaStore.Audio.Media.ALBUM_ID)
            add(MediaStore.Audio.Media.ARTIST_ID)
            add(MediaStore.Audio.Media.DURATION)
            add(MediaStore.Audio.Media.SIZE)
            add(MediaStore.Audio.Media.MIME_TYPE)
            add(MediaStore.Audio.Media.DISPLAY_NAME)
            add(MediaStore.Audio.Media.DATE_MODIFIED)
            add(MediaStore.Audio.Media.TRACK)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                add(MediaStore.Audio.Media.RELATIVE_PATH)
            } else {
                @Suppress("DEPRECATION")
                add(MediaStore.Audio.Media.DATA)
            }
        }.toTypedArray()

        val selection = "${MediaStore.Audio.Media.IS_MUSIC} != 0 AND ${MediaStore.Audio.Media.DURATION} >= ?"
        val selectionArgs = arrayOf(MIN_DURATION_MS.toString())
        val sortOrder = "${MediaStore.Audio.Media.TITLE} COLLATE NOCASE ASC"

        val results = mutableListOf<Map<String, Any?>>()
        val seenIds = HashSet<Long>()

        context.contentResolver.query(
            collectionUri,
            projection,
            selection,
            selectionArgs,
            sortOrder,
        )?.use { cursor ->
            val colId = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media._ID)
            val colTitle = cursor.getColumnIndex(MediaStore.Audio.Media.TITLE)
            val colArtist = cursor.getColumnIndex(MediaStore.Audio.Media.ARTIST)
            val colAlbum = cursor.getColumnIndex(MediaStore.Audio.Media.ALBUM)
            val colAlbumId = cursor.getColumnIndex(MediaStore.Audio.Media.ALBUM_ID)
            val colArtistId = cursor.getColumnIndex(MediaStore.Audio.Media.ARTIST_ID)
            val colDuration = cursor.getColumnIndex(MediaStore.Audio.Media.DURATION)
            val colSize = cursor.getColumnIndex(MediaStore.Audio.Media.SIZE)
            val colMimeType = cursor.getColumnIndex(MediaStore.Audio.Media.MIME_TYPE)
            val colDisplayName = cursor.getColumnIndex(MediaStore.Audio.Media.DISPLAY_NAME)
            val colDateModified = cursor.getColumnIndex(MediaStore.Audio.Media.DATE_MODIFIED)
            val colTrack = cursor.getColumnIndex(MediaStore.Audio.Media.TRACK)
            val colRelativePath = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                cursor.getColumnIndex(MediaStore.Audio.Media.RELATIVE_PATH)
            } else {
                -1
            }
            @Suppress("DEPRECATION")
            val colData = if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
                cursor.getColumnIndex(MediaStore.Audio.Media.DATA)
            } else {
                -1
            }

            while (cursor.moveToNext()) {
                val id = cursor.getLong(colId)
                if (!seenIds.add(id)) continue

                val contentUri = ContentUris.withAppendedId(collectionUri, id).toString()
                val displayName = cursor.safeString(colDisplayName).orEmpty()
                val rawTitle = cursor.safeString(colTitle)
                val title = rawTitle?.takeIf { it.isNotBlank() }
                    ?: fallbackTitleFromDisplayName(displayName)
                val rawArtist = cursor.safeString(colArtist)
                val artist = normalizePlaceholder(rawArtist, UNKNOWN_ARTIST)
                val rawAlbum = cursor.safeString(colAlbum)
                val album = normalizePlaceholder(rawAlbum, UNKNOWN_ALBUM)
                val albumId = cursor.safeLong(colAlbumId)
                val artistId = cursor.safeLong(colArtistId)
                val durationMs = cursor.safeLong(colDuration)
                val fileSize = cursor.safeLong(colSize)
                val mimeType = cursor.safeString(colMimeType).orEmpty()
                val dateModifiedSec = cursor.safeLong(colDateModified)
                val trackNumber = cursor.safeInt(colTrack) % 1000
                val relativePath = resolveRelativePath(cursor, colRelativePath, colData)

                val artworkUri = if (albumId > 0L) {
                    ContentUris.withAppendedId(
                        Uri.parse("content://media/external/audio/albumart"),
                        albumId,
                    ).toString()
                } else {
                    null
                }

                results.add(
                    mapOf(
                        "id" to id.toString(),
                        "contentUri" to contentUri,
                        "title" to title,
                        "artist" to artist,
                        "album" to album,
                        "albumId" to albumId.toString(),
                        "artistId" to artistId.toString(),
                        "durationMs" to durationMs,
                        "fileSize" to fileSize,
                        "mimeType" to mimeType,
                        "displayName" to displayName,
                        "relativePath" to relativePath,
                        "dateModifiedMs" to (dateModifiedSec * 1000L),
                        "trackNumber" to trackNumber,
                        "artworkUri" to artworkUri,
                    ),
                )

                if (results.size % 25 == 0) {
                    onProgress?.invoke(results.size)
                }
            }
        }

        onProgress?.invoke(results.size)
        return results
    }

    fun readArtworkBytes(
        contentUriString: String,
        artworkUriString: String?,
    ): ByteArray? {
        val trackUri = Uri.parse(contentUriString)
        val retriever = MediaMetadataRetriever()
        val embeddedArtwork = try {
            retriever.setDataSource(context, trackUri)
            retriever.embeddedPicture?.toCompressedJpeg()
        } catch (_: Exception) {
            null
        } finally {
            try {
                retriever.release()
            } catch (_: Exception) {
                // Ignore release errors from malformed media files.
            }
        }
        if (embeddedArtwork != null) return embeddedArtwork

        if (!artworkUriString.isNullOrBlank()) {
            try {
                val artworkUri = Uri.parse(artworkUriString)
                val albumArtwork = context.contentResolver
                    .openInputStream(artworkUri)
                    ?.use { it.readBytes() }
                    ?.toCompressedJpeg()
                if (albumArtwork != null) return albumArtwork
            } catch (_: Exception) {
                // Continue with the track thumbnail.
            }
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            try {
                val bitmap = context.contentResolver.loadThumbnail(
                    trackUri,
                    Size(MAX_ARTWORK_SIZE_PX, MAX_ARTWORK_SIZE_PX),
                    null,
                )
                return bitmap.toCompressedBytes()
            } catch (_: Exception) {
                // No thumbnail is available for this track.
            }
        }
        return null
    }

    fun verifyUriReadable(contentUriString: String): Boolean {
        return try {
            val uri = Uri.parse(contentUriString)
            context.contentResolver.openAssetFileDescriptor(uri, "r")?.use { true } ?: false
        } catch (_: Exception) {
            false
        }
    }

    private fun resolveRelativePath(
        cursor: Cursor,
        colRelativePath: Int,
        colData: Int,
    ): String {
        if (colRelativePath >= 0) {
            val rel = cursor.safeString(colRelativePath)?.trim('/')
            if (!rel.isNullOrEmpty()) return rel
        }
        if (colData >= 0) {
            val data = cursor.safeString(colData)
            if (!data.isNullOrEmpty()) {
                val lastSlash = data.lastIndexOf('/')
                if (lastSlash > 0) {
                    return data.substring(0, lastSlash).trim('/')
                }
            }
        }
        return UNKNOWN_FOLDER
    }

    private fun fallbackTitleFromDisplayName(displayName: String): String {
        if (displayName.isBlank()) return "Untitled Track"
        val dot = displayName.lastIndexOf('.')
        return if (dot > 0) displayName.substring(0, dot) else displayName
    }

    private fun normalizePlaceholder(raw: String?, fallback: String): String {
        val trimmed = raw?.trim()
        return if (trimmed.isNullOrEmpty() || trimmed.equals("<unknown>", ignoreCase = true)) {
            fallback
        } else {
            trimmed
        }
    }

    private fun Cursor.safeString(columnIndex: Int): String? {
        if (columnIndex < 0 || isNull(columnIndex)) return null
        return getString(columnIndex)
    }

    private fun Cursor.safeLong(columnIndex: Int): Long {
        if (columnIndex < 0 || isNull(columnIndex)) return 0L
        return getLong(columnIndex)
    }

    private fun Cursor.safeInt(columnIndex: Int): Int {
        if (columnIndex < 0 || isNull(columnIndex)) return 0
        return getInt(columnIndex)
    }

    private fun ByteArray.toCompressedJpeg(): ByteArray? {
        if (isEmpty()) return null

        val bitmap = try {
            val bounds = BitmapFactory.Options().apply {
                inJustDecodeBounds = true
            }
            BitmapFactory.decodeByteArray(this, 0, size, bounds)

            if (bounds.outWidth <= 0 || bounds.outHeight <= 0) {
                null
            } else {
                var sampleSize = 1
                while (maxOf(bounds.outWidth, bounds.outHeight) / sampleSize > MAX_ARTWORK_SIZE_PX) {
                    sampleSize *= 2
                }

                BitmapFactory.decodeByteArray(
                    this,
                    0,
                    size,
                    BitmapFactory.Options().apply {
                        inSampleSize = sampleSize
                    },
                )
            }
        } catch (_: Exception) {
            null
        }
        if (bitmap != null) return bitmap.toCompressedBytes()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val decodedBitmap = try {
                ImageDecoder.decodeBitmap(
                    ImageDecoder.createSource(ByteBuffer.wrap(this)),
                ) { decoder, info, _ ->
                    decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                    val width = info.size.width
                    val height = info.size.height
                    val longestSide = maxOf(width, height)
                    if (longestSide > MAX_ARTWORK_SIZE_PX) {
                        val scale = MAX_ARTWORK_SIZE_PX.toFloat() / longestSide
                        decoder.setTargetSize(
                            (width * scale).toInt().coerceAtLeast(1),
                            (height * scale).toInt().coerceAtLeast(1),
                        )
                    }
                }
            } catch (_: Exception) {
                null
            }
            return decodedBitmap?.toCompressedBytes()
        }

        return null
    }

    private fun Bitmap.toCompressedBytes(): ByteArray? {
        return try {
            val out = ByteArrayOutputStream()
            if (compress(Bitmap.CompressFormat.JPEG, 85, out) && out.size() > 0) {
                out.toByteArray()
            } else {
                null
            }
        } catch (_: Exception) {
            null
        } finally {
            if (!isRecycled) recycle()
        }
    }
}
