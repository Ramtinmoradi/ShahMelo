package com.ramtinmoradiii.melora

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat

class AudioPermissionManager(private val activity: Activity) {

    companion object {
        const val REQUEST_CODE_AUDIO_PERMISSION = 4102
        private const val PREFS_NAME = "melora_permission_prefs"
        private const val KEY_AUDIO_PERMISSION_REQUESTED = "audio_permission_requested"

        const val STATUS_GRANTED = "granted"
        const val STATUS_NOT_DETERMINED = "not_determined"
        const val STATUS_DENIED = "denied"
        const val STATUS_PERMANENTLY_DENIED = "permanently_denied"
    }

    private var pendingCallback: ((String) -> Unit)? = null

    private val prefs by lazy {
        activity.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    }

    fun requiredAudioPermission(): String {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            Manifest.permission.READ_MEDIA_AUDIO
        } else {
            Manifest.permission.READ_EXTERNAL_STORAGE
        }
    }

    fun getCurrentStatus(): String {
        val permission = requiredAudioPermission()
        if (ContextCompat.checkSelfPermission(activity, permission) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            return STATUS_GRANTED
        }

        val hasRequestedBefore = prefs.getBoolean(KEY_AUDIO_PERMISSION_REQUESTED, false)
        if (!hasRequestedBefore) {
            return STATUS_NOT_DETERMINED
        }

        // Android returns false for shouldShowRequestPermissionRationale both before the
        // first prompt and after "Don't ask again" / permanent denial. Persisting whether
        // the permission was previously requested resolves that ambiguity reliably.
        val shouldShowRationale =
            ActivityCompat.shouldShowRequestPermissionRationale(activity, permission)
        return if (shouldShowRationale) STATUS_DENIED else STATUS_PERMANENTLY_DENIED
    }

    fun requestAudioPermission(callback: (String) -> Unit) {
        val permission = requiredAudioPermission()
        if (ContextCompat.checkSelfPermission(activity, permission) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            callback(STATUS_GRANTED)
            return
        }

        prefs.edit().putBoolean(KEY_AUDIO_PERMISSION_REQUESTED, true).apply()
        pendingCallback = callback

        val permissionsToRequest = mutableListOf(permission)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(
                activity,
                Manifest.permission.POST_NOTIFICATIONS,
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            permissionsToRequest.add(Manifest.permission.POST_NOTIFICATIONS)
        }

        ActivityCompat.requestPermissions(
            activity,
            permissionsToRequest.toTypedArray(),
            REQUEST_CODE_AUDIO_PERMISSION,
        )
    }

    fun handlePermissionResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != REQUEST_CODE_AUDIO_PERMISSION) return false

        val audioPermission = requiredAudioPermission()
        val index = permissions.indexOf(audioPermission)
        val status = if (index >= 0 && grantResults.getOrNull(index) == PackageManager.PERMISSION_GRANTED) {
            STATUS_GRANTED
        } else {
            val shouldShowRationale =
                ActivityCompat.shouldShowRequestPermissionRationale(activity, audioPermission)
            if (shouldShowRationale) STATUS_DENIED else STATUS_PERMANENTLY_DENIED
        }

        val callback = pendingCallback
        pendingCallback = null
        callback?.invoke(status)
        return true
    }

    fun openAppSettings(): Boolean {
        return try {
            val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.fromParts("package", activity.packageName, null)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            activity.startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }
}
