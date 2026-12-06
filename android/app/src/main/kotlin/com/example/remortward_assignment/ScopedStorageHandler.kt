package com.example.remortward_assignment

import android.content.ContentValues
import android.content.Context
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import androidx.annotation.RequiresApi
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.util.concurrent.Executors

/**
 * Saves files into the public Downloads folder.
 *
 * Android 10+ uses MediaStore (no storage permission needed); older versions
 * write to the public directory directly and register the file with the
 * media scanner.
 */
class ScopedStorageHandler(private val context: Context) : MethodChannel.MethodCallHandler {

    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "sdkInt" -> result.success(Build.VERSION.SDK_INT)
            "saveToDownloads" -> {
                val source = File(call.argument<String>("sourcePath")!!)
                val fileName = call.argument<String>("fileName")!!
                val relativeDir = call.argument<String>("relativeDir")!!
                val mimeType = call.argument<String>("mimeType")!!
                executor.execute {
                    try {
                        val saved = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                            saveWithMediaStore(source, fileName, relativeDir, mimeType)
                        } else {
                            saveLegacy(source, fileName, relativeDir, mimeType)
                        }
                        mainHandler.post { result.success(saved) }
                    } catch (e: Exception) {
                        mainHandler.post { result.error("SAVE_FAILED", e.message, null) }
                    }
                }
            }
            else -> result.notImplemented()
        }
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun saveWithMediaStore(
        source: File,
        fileName: String,
        relativeDir: String,
        mimeType: String,
    ): Map<String, String> {
        val resolver = context.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, fileName)
            put(MediaStore.Downloads.MIME_TYPE, mimeType)
            put(MediaStore.Downloads.RELATIVE_PATH, "${Environment.DIRECTORY_DOWNLOADS}/$relativeDir")
            put(MediaStore.Downloads.IS_PENDING, 1)
        }
        val collection = MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        val uri = resolver.insert(collection, values)
            ?: throw IOException("Could not create $fileName in Downloads")

        try {
            val output = resolver.openOutputStream(uri)
                ?: throw IOException("Could not open $fileName for writing")
            output.use { out -> source.inputStream().use { it.copyTo(out) } }
            values.clear()
            values.put(MediaStore.Downloads.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }

        // MediaStore renames the file if the name is already taken.
        val finalName = resolver.query(uri, arrayOf(MediaStore.Downloads.DISPLAY_NAME), null, null, null)
            ?.use { cursor -> if (cursor.moveToFirst()) cursor.getString(0) else null }
            ?: fileName
        return mapOf("uri" to uri.toString(), "name" to finalName)
    }

    private fun saveLegacy(
        source: File,
        fileName: String,
        relativeDir: String,
        mimeType: String,
    ): Map<String, String> {
        @Suppress("DEPRECATION")
        val downloads = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        val dir = File(downloads, relativeDir)
        if (!dir.exists() && !dir.mkdirs()) throw IOException("Could not create ${dir.path}")

        var target = File(dir, fileName)
        var copy = 1
        while (target.exists()) {
            target = File(dir, "${target.nameWithoutExtension.substringBefore(" (")} ($copy).${target.extension}")
            copy++
        }
        source.copyTo(target)
        MediaScannerConnection.scanFile(context, arrayOf(target.absolutePath), arrayOf(mimeType), null)
        return mapOf("uri" to Uri.fromFile(target).toString(), "name" to target.name)
    }
}
