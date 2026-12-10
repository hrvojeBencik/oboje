package dev.hrvojebencik.oboje

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition as MlKitTextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * On-device text recognition for the scan flows (receipts and shopping
 * lists), exposed to Dart over `dev.hrvojebencik.oboje/text_recognition`
 * (lib/features/scan/data/channel_text_recognizer.dart). Google ML Kit's
 * bundled Latin model does the work; the photo never leaves the phone.
 */
object TextRecognition {
    private const val CHANNEL = "dev.hrvojebencik.oboje/text_recognition"
    private const val MAX_SIDE = 2400

    fun register(context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method != "recognize") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val path = call.arguments as? String
            if (path == null) {
                result.error("bad_arguments", "Expected an image path", null)
                return@setMethodCallHandler
            }
            Thread {
                val bitmap = try {
                    decode(path)
                } catch (e: Exception) {
                    null
                }
                if (bitmap == null || bitmap.width <= 0 || bitmap.height <= 0) {
                    bitmap?.recycle()
                    runOnMain(context) { result.success(emptyList<Map<String, Any>>()) }
                    return@Thread
                }
                val recognizer = MlKitTextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
                val width = bitmap.width.toDouble()
                val height = bitmap.height.toDouble()
                recognizer.process(InputImage.fromBitmap(bitmap, 0))
                    .addOnSuccessListener { text ->
                        val lines = ArrayList<Map<String, Any>>()
                        for (block in text.textBlocks) {
                            for (line in block.lines) {
                                val box = line.boundingBox ?: continue
                                val value = line.text.trim()
                                if (value.isEmpty()) continue
                                lines.add(
                                    mapOf(
                                        "text" to value,
                                        "left" to box.left / width,
                                        "top" to box.top / height,
                                        "width" to box.width() / width,
                                        "height" to box.height() / height,
                                    )
                                )
                            }
                        }
                        lines.sortBy { (it["top"] as Double) + (it["height"] as Double) / 2.0 }
                        val rows = ArrayList<ArrayList<Map<String, Any>>>()
                        for (line in lines) {
                            val top = line["top"] as Double
                            val height = line["height"] as Double
                            val lastRow = rows.lastOrNull()
                            val anchor = lastRow?.firstOrNull()
                            if (anchor != null) {
                                val anchorTop = anchor["top"] as Double
                                val anchorHeight = anchor["height"] as Double
                                val overlap =
                                    minOf(anchorTop + anchorHeight, top + height) -
                                        maxOf(anchorTop, top)
                                val shorter = minOf(anchorHeight, height)
                                if (shorter > 0 && overlap > shorter * 0.5) {
                                    lastRow.add(line)
                                    continue
                                }
                            }
                            rows.add(arrayListOf(line))
                        }
                        val ordered = ArrayList<Map<String, Any>>(lines.size)
                        for (row in rows) {
                            row.sortBy { it["left"] as Double }
                            ordered.addAll(row)
                        }
                        recognizer.close()
                        bitmap.recycle()
                        result.success(ordered)
                    }
                    .addOnFailureListener { e ->
                        recognizer.close()
                        bitmap.recycle()
                        result.error("recognition_failed", e.message, null)
                    }
            }.start()
        }
    }

    private fun runOnMain(context: Context, block: () -> Unit) {
        android.os.Handler(context.mainLooper).post(block)
    }

    /** Decodes [path] downscaled to [MAX_SIDE] and rotated upright per EXIF. */
    private fun decode(path: String): Bitmap? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(path, bounds)
        var sample = 1
        while (maxOf(bounds.outWidth, bounds.outHeight) / sample > MAX_SIDE) sample *= 2
        val options = BitmapFactory.Options().apply { inSampleSize = sample }
        val bitmap = BitmapFactory.decodeFile(path, options) ?: return null
        val degrees = try {
            when (
                ExifInterface(path).getAttributeInt(
                    ExifInterface.TAG_ORIENTATION,
                    ExifInterface.ORIENTATION_NORMAL,
                )
            ) {
                ExifInterface.ORIENTATION_ROTATE_90 -> 90f
                ExifInterface.ORIENTATION_ROTATE_180 -> 180f
                ExifInterface.ORIENTATION_ROTATE_270 -> 270f
                else -> 0f
            }
        } catch (_: Exception) {
            0f
        }
        if (degrees == 0f) return bitmap
        val matrix = Matrix().apply { postRotate(degrees) }
        val rotated = Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
        if (rotated != bitmap) bitmap.recycle()
        return rotated
    }
}
