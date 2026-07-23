package com.example.automark
import android.content.Intent
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Bundle
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.automark/media_scanner"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call: MethodCall, result ->
            if (call.method == "scanFile") {
                val filePath = call.argument<String>("path")
                if (filePath != null) {
                    scanMedia(filePath)
                    result.success(null)
                } else {
                    result.error("FILE_ERROR", "File path is null", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun scanMedia(filePath: String) {
        val fileUri = Uri.fromFile(java.io.File(filePath))
        MediaScannerConnection.scanFile(this, arrayOf(filePath), null, null)

        // Optional: Broadcast an intent to refresh file explorers
        val intent = Intent(Intent.ACTION_MEDIA_SCANNER_SCAN_FILE, fileUri)
        sendBroadcast(intent)
    }
}
