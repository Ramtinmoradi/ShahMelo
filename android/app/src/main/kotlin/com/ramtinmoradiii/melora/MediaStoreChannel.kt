package com.ramtinmoradiii.melora

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MediaStoreChannel(
    private val binaryMessenger: BinaryMessenger,
    private val permissionManager: AudioPermissionManager,
    private val mediaStoreReader: MediaStoreReader,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        const val METHOD_CHANNEL_NAME = "melora/media_store"
        const val PROGRESS_CHANNEL_NAME = "melora/media_store/scan_progress"

        const val METHOD_CHECK_PERMISSION = "checkAudioPermission"
        const val METHOD_REQUEST_PERMISSION = "requestAudioPermission"
        const val METHOD_OPEN_APP_SETTINGS = "openAppSettings"
        const val METHOD_SCAN_LOCAL_AUDIO = "scanLocalAudio"
        const val METHOD_READ_ARTWORK = "readArtwork"
        const val METHOD_CHECK_URI_READABLE = "isUriReadable"

        const val ERROR_PERMISSION_DENIED = "PERMISSION_DENIED"
        const val ERROR_SCAN_FAILED = "SCAN_FAILED"
        const val ERROR_INVALID_ARGUMENT = "INVALID_ARGUMENT"
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor()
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
        executor.shutdown()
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
                executor.execute {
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
                if (uri.isNullOrBlank()) {
                    result.error(ERROR_INVALID_ARGUMENT, "Missing contentUri argument.", null)
                    return
                }
                executor.execute {
                    val bytes = mediaStoreReader.readArtworkBytes(uri)
                    mainHandler.post { result.success(bytes) }
                }
            }

            METHOD_CHECK_URI_READABLE -> {
                val uri = call.argument<String>("contentUri")
                if (uri.isNullOrBlank()) {
                    result.error(ERROR_INVALID_ARGUMENT, "Missing contentUri argument.", null)
                    return
                }
                executor.execute {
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
