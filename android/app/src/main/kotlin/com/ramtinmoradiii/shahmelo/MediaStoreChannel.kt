package com.ramtinmoradiii.shahmelo

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ArrayBlockingQueue
import java.util.concurrent.Executors
import java.util.concurrent.RejectedExecutionException
import java.util.concurrent.ThreadPoolExecutor
import java.util.concurrent.TimeUnit

class MediaStoreChannel(
    private val binaryMessenger: BinaryMessenger,
    private val permissionManager: AudioPermissionManager,
    private val mediaStoreReader: MediaStoreReader,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        const val METHOD_CHANNEL_NAME = "shahmelo/media_store"
        const val PROGRESS_CHANNEL_NAME = "shahmelo/media_store/scan_progress"

        const val METHOD_CHECK_PERMISSION = "checkAudioPermission"
        const val METHOD_REQUEST_PERMISSION = "requestAudioPermission"
        const val METHOD_OPEN_APP_SETTINGS = "openAppSettings"
        const val METHOD_SCAN_LOCAL_AUDIO = "scanLocalAudio"
        const val METHOD_READ_ARTWORK = "readArtwork"
        const val METHOD_CHECK_URI_READABLE = "isUriReadable"

        const val ERROR_PERMISSION_DENIED = "PERMISSION_DENIED"
        const val ERROR_SCAN_FAILED = "SCAN_FAILED"
        const val ERROR_INVALID_ARGUMENT = "INVALID_ARGUMENT"
        const val ERROR_ARTWORK_BUSY = "ARTWORK_BUSY"
        const val ERROR_ARTWORK_READ_FAILED = "ARTWORK_READ_FAILED"
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private val scanExecutor = Executors.newSingleThreadExecutor()
    private val ioExecutor = Executors.newSingleThreadExecutor()
    private val artworkExecutor = ThreadPoolExecutor(
        2,
        2,
        0L,
        TimeUnit.MILLISECONDS,
        ArrayBlockingQueue<Runnable>(64),
    )
    private var methodChannel: MethodChannel? = null
    private var progressChannel: EventChannel? = null
    private var progressSink: EventChannel.EventSink? = null

    fun attach() {
        methodChannel = MethodChannel(binaryMessenger, METHOD_CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
        progressChannel = EventChannel(binaryMessenger, PROGRESS_CHANNEL_NAME).also {
            it.setStreamHandler(this)
        }
    }

    fun detach() {
        methodChannel?.setMethodCallHandler(null)
        progressChannel?.setStreamHandler(null)
        methodChannel = null
        progressChannel = null
        progressSink = null
        scanExecutor.shutdownNow()
        ioExecutor.shutdownNow()
        artworkExecutor.shutdownNow()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            METHOD_CHECK_PERMISSION -> {
                result.success(permissionManager.getCurrentStatus())
            }

            METHOD_REQUEST_PERMISSION -> {
                permissionManager.requestAudioPermission { status ->
                    result.success(status)
                }
            }

            METHOD_OPEN_APP_SETTINGS -> {
                result.success(permissionManager.openAppSettings())
            }

            METHOD_SCAN_LOCAL_AUDIO -> {
                if (permissionManager.getCurrentStatus() != AudioPermissionManager.STATUS_GRANTED) {
                    result.error(
                        ERROR_PERMISSION_DENIED,
                        "Audio permission is required to scan local music.",
                        null,
                    )
                    return
                }
                scanExecutor.execute {
                    try {
                        val tracks = mediaStoreReader.queryLocalAudio { scannedCount ->
                            mainHandler.post {
                                progressSink?.success(
                                    mapOf(
                                        "scannedCount" to scannedCount,
                                        "isScanning" to true,
                                    ),
                                )
                            }
                        }
                        mainHandler.post {
                            progressSink?.success(
                                mapOf(
                                    "scannedCount" to tracks.size,
                                    "isScanning" to false,
                                ),
                            )
                            result.success(tracks)
                        }
                    } catch (ex: Exception) {
                        mainHandler.post {
                            result.error(
                                ERROR_SCAN_FAILED,
                                ex.localizedMessage ?: "Failed to query MediaStore.",
                                null,
                            )
                        }
                    }
                }
            }

            METHOD_READ_ARTWORK -> {
                val uri = call.argument<String>("contentUri")
                val artworkUri = call.argument<String>("artworkUri")
                if (uri.isNullOrBlank()) {
                    result.error(ERROR_INVALID_ARGUMENT, "Missing contentUri argument.", null)
                    return
                }
                try {
                    artworkExecutor.execute {
                        try {
                            val bytes = mediaStoreReader.readArtworkBytes(uri, artworkUri)
                            mainHandler.post { result.success(bytes) }
                        } catch (ex: Exception) {
                            mainHandler.post {
                                result.error(
                                    ERROR_ARTWORK_READ_FAILED,
                                    ex.localizedMessage ?: "Failed to read artwork.",
                                    null,
                                )
                            }
                        }
                    }
                } catch (_: RejectedExecutionException) {
                    result.error(
                        ERROR_ARTWORK_BUSY,
                        "Artwork queue is full. Try again after pending requests finish.",
                        null,
                    )
                }
            }

            METHOD_CHECK_URI_READABLE -> {
                val uri = call.argument<String>("contentUri")
                if (uri.isNullOrBlank()) {
                    result.error(ERROR_INVALID_ARGUMENT, "Missing contentUri argument.", null)
                    return
                }
                ioExecutor.execute {
                    val readable = mediaStoreReader.verifyUriReadable(uri)
                    mainHandler.post { result.success(readable) }
                }
            }

            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        progressSink = events
    }

    override fun onCancel(arguments: Any?) {
        progressSink = null
    }
}
