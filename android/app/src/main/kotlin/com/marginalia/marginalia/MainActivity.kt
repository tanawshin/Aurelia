package com.marginalia.marginalia

import android.app.WallpaperManager
import android.content.ContentValues
import android.graphics.BitmapFactory
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.util.concurrent.TimeUnit

class MainActivity : FlutterActivity() {
    private val channelName = "com.aurelia/wallpaper"
    private val ocrChannelName = "com.aurelia/ocr"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        configureOcrChannel(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "saveToGallery" -> {
                        val filePath = call.argument<String>("filePath")
                        val displayName = call.argument<String>("displayName")
                        val mimeType = call.argument<String>("mimeType") ?: "image/png"

                        if (filePath.isNullOrEmpty() || displayName.isNullOrEmpty()) {
                            result.error("INVALID_ARGS", "Missing wallpaper file path or name", null)
                            return@setMethodCallHandler
                        }
                        val sourceFile = File(filePath)
                        if (!sourceFile.exists() || sourceFile.length() == 0L) {
                            result.error("INVALID_FILE", "Rendered wallpaper file is missing or empty", null)
                            return@setMethodCallHandler
                        }

                        Thread {
                            try {
                                val response = saveImageToPictures(sourceFile, displayName, mimeType)
                                runOnUiThread { result.success(response) }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error(
                                        "SAVE_ERROR",
                                        e.localizedMessage ?: "Failed to save wallpaper to Pictures/Aurelia",
                                        null
                                    )
                                }
                            }
                        }.start()
                    }

                    "setWallpaper" -> {
                        val filePath = call.argument<String>("filePath")
                        val target = call.argument<String>("target") ?: "both"
                        if (filePath.isNullOrEmpty() || !File(filePath).exists()) {
                            result.error("INVALID_FILE", "Wallpaper file not found", null)
                            return@setMethodCallHandler
                        }

                        Thread {
                            var bitmap: android.graphics.Bitmap? = null
                            try {
                                bitmap = BitmapFactory.decodeFile(filePath)
                                if (bitmap == null) {
                                    runOnUiThread {
                                        result.error("DECODE_ERROR", "Could not decode wallpaper image", null)
                                    }
                                    return@Thread
                                }
                                val wm = WallpaperManager.getInstance(applicationContext)
                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                                    val flags = when (target) {
                                        "home" -> WallpaperManager.FLAG_SYSTEM
                                        "lock" -> WallpaperManager.FLAG_LOCK
                                        else -> WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK
                                    }
                                    wm.setBitmap(bitmap, null, true, flags)
                                } else {
                                    wm.setBitmap(bitmap)
                                }
                                runOnUiThread { result.success(true) }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error(
                                        "WALLPAPER_ERROR",
                                        e.localizedMessage ?: "Failed to apply wallpaper",
                                        null
                                    )
                                }
                            } finally {
                                bitmap?.recycle()
                            }
                        }.start()
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun saveImageToPictures(
        sourceFile: File,
        displayName: String,
        mimeType: String
    ): Map<String, Any> {
        val resolver = applicationContext.contentResolver
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val values = ContentValues().apply {
                put(MediaStore.Images.Media.DISPLAY_NAME, displayName)
                put(MediaStore.Images.Media.MIME_TYPE, mimeType)
                put(
                    MediaStore.Images.Media.RELATIVE_PATH,
                    "${Environment.DIRECTORY_PICTURES}/Aurelia"
                )
                put(MediaStore.Images.Media.IS_PENDING, 1)
            }
            val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("Android MediaStore rejected image insert")

            try {
                resolver.openOutputStream(uri)?.use { outStream ->
                    FileInputStream(sourceFile).use { inStream ->
                        inStream.copyTo(outStream)
                    }
                    outStream.flush()
                } ?: throw IllegalStateException("Could not open MediaStore output stream")

                val doneValues = ContentValues().apply {
                    put(MediaStore.Images.Media.IS_PENDING, 0)
                }
                resolver.update(uri, doneValues, null, null)
                return mapOf(
                    "saved" to true,
                    "location" to "Pictures/Aurelia/$displayName",
                    "uri" to uri.toString()
                )
            } catch (e: Exception) {
                resolver.delete(uri, null, null)
                throw e
            }
        } else {
            @Suppress("DEPRECATION")
            val picturesDir = Environment.getExternalStoragePublicDirectory(
                Environment.DIRECTORY_PICTURES
            )
            val aureliaDir = File(picturesDir, "Aurelia")
            if (!aureliaDir.exists() && !aureliaDir.mkdirs()) {
                throw IllegalStateException("Could not create Pictures/Aurelia folder")
            }
            val destFile = File(aureliaDir, displayName)
            FileInputStream(sourceFile).use { inStream ->
                FileOutputStream(destFile).use { outStream ->
                    inStream.copyTo(outStream)
                    outStream.flush()
                }
            }
            MediaScannerConnection.scanFile(
                applicationContext,
                arrayOf(destFile.absolutePath),
                arrayOf(mimeType),
                null
            )
            return mapOf(
                "saved" to true,
                "location" to "Pictures/Aurelia/$displayName",
                "uri" to destFile.absolutePath
            )
        }
    }

    private fun configureOcrChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ocrChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "recognizeText" -> {
                        val filePath = call.argument<String>("filePath")
                        if (filePath.isNullOrEmpty()) {
                            result.error("INVALID_ARGS", "Missing image file path", null)
                            return@setMethodCallHandler
                        }
                        val imageFile = File(filePath)
                        if (!imageFile.exists() || imageFile.length() == 0L) {
                            result.error("FILE_NOT_FOUND", "Scanned image file is missing or empty", null)
                            return@setMethodCallHandler
                        }

                        Thread {
                            val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
                            var sampledBitmap: android.graphics.Bitmap? = null
                            try {
                                val boundsOpts = BitmapFactory.Options().apply {
                                    inJustDecodeBounds = true
                                }
                                BitmapFactory.decodeFile(imageFile.absolutePath, boundsOpts)
                                val rawW = boundsOpts.outWidth
                                val rawH = boundsOpts.outHeight
                                if (rawW <= 0 || rawH <= 0) {
                                    runOnUiThread {
                                        result.error(
                                            "DECODE_ERROR",
                                            "The selected image is corrupted or unsupported.",
                                            null
                                        )
                                    }
                                    return@Thread
                                }

                                val maxDim = 2048
                                val inputImage = if (rawW > maxDim || rawH > maxDim) {
                                    var sample = 1
                                    while ((rawW / sample) > maxDim || (rawH / sample) > maxDim) {
                                        sample *= 2
                                    }
                                    val decodeOpts = BitmapFactory.Options().apply {
                                        inSampleSize = sample
                                        inPreferredConfig = android.graphics.Bitmap.Config.ARGB_8888
                                    }
                                    sampledBitmap = BitmapFactory.decodeFile(imageFile.absolutePath, decodeOpts)
                                    if (sampledBitmap == null) {
                                        runOnUiThread {
                                            result.error(
                                                "DECODE_ERROR",
                                                "Could not decode image for transcription.",
                                                null
                                            )
                                        }
                                        return@Thread
                                    }
                                    InputImage.fromBitmap(sampledBitmap!!, 0)
                                } else {
                                    InputImage.fromFilePath(
                                        applicationContext,
                                        Uri.fromFile(imageFile)
                                    )
                                }

                                val imgW = (sampledBitmap?.width ?: rawW).coerceAtLeast(1)
                                val imgH = (sampledBitmap?.height ?: rawH).coerceAtLeast(1)

                                val visionText = Tasks.await(
                                    recognizer.process(inputImage),
                                    25,
                                    TimeUnit.SECONDS
                                )

                                val blocksOut = visionText.textBlocks.map { block ->
                                    val box = block.boundingBox
                                    val lines = block.lines.map { line -> line.text }
                                    val confidences = block.lines.mapNotNull { it.confidence }
                                    val avgConf = if (confidences.isNotEmpty()) {
                                        confidences.average()
                                    } else {
                                        0.85
                                    }
                                    mapOf(
                                        "text" to block.text,
                                        "lines" to lines,
                                        "x" to ((box?.left ?: 0).toDouble() / imgW).coerceIn(0.0, 1.0),
                                        "y" to ((box?.top ?: 0).toDouble() / imgH).coerceIn(0.0, 1.0),
                                        "width" to ((box?.width() ?: imgW).toDouble() / imgW).coerceIn(0.05, 1.0),
                                        "height" to ((box?.height() ?: imgH).toDouble() / imgH).coerceIn(0.02, 1.0),
                                        "confidence" to avgConf
                                    )
                                }

                                val response = mapOf(
                                    "fullText" to visionText.text,
                                    "blocks" to blocksOut,
                                    "imageWidth" to imgW,
                                    "imageHeight" to imgH
                                )
                                runOnUiThread { result.success(response) }
                            } catch (e: java.util.concurrent.TimeoutException) {
                                runOnUiThread {
                                    result.error(
                                        "TIMEOUT",
                                        "Handwriting recognition timed out. Try cropping or retrying.",
                                        null
                                    )
                                }
                            } catch (e: OutOfMemoryError) {
                                runOnUiThread {
                                    result.error(
                                        "OOM_ERROR",
                                        "Image is too large to process in memory. Try a smaller or cropped photo.",
                                        null
                                    )
                                }
                            } catch (e: Throwable) {
                                runOnUiThread {
                                    result.error(
                                        "OCR_ERROR",
                                        e.localizedMessage ?: "On-device handwriting recognition failed",
                                        null
                                    )
                                }
                            } finally {
                                try {
                                    sampledBitmap?.recycle()
                                } catch (_: Throwable) {}
                                try {
                                    recognizer.close()
                                } catch (_: Throwable) {}
                            }
                        }.start()
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
