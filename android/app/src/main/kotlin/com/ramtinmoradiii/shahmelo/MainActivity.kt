package com.ramtinmoradiii.shahmelo

import android.content.Intent
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : AudioServiceActivity() {
    private lateinit var permissionManager: AudioPermissionManager
    private lateinit var mediaStoreChannel: MediaStoreChannel

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        permissionManager = AudioPermissionManager(this)
        val mediaStoreReader = MediaStoreReader(applicationContext)
        mediaStoreChannel = MediaStoreChannel(
            binaryMessenger = flutterEngine.dartExecutor.binaryMessenger,
            permissionManager = permissionManager,
            mediaStoreReader = mediaStoreReader,
        )
        mediaStoreChannel.attach()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (permissionManager.handlePermissionResult(requestCode, permissions, grantResults)) {
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onDestroy() {
        if (::mediaStoreChannel.isInitialized) {
            mediaStoreChannel.detach()
        }
        super.onDestroy()
    }
}
