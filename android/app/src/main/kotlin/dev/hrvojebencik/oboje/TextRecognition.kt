package dev.hrvojebencik.oboje

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.os.Handler
import android.os.Looper
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.Text
import com.google.mlkit.vision.text.TextRecognition as MlKitTextRecognition
import com.google.mlkit.vision.text.TextRecognizer
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicBoolean

/**
 * On-device text recognition for the scan flows (receipts and shopping
 * lists), exposed to Dart over `dev.hrvojebencik.oboje/text_recognition`
 * (lib/features/scan/data/channel_text_recognizer.dart). Google ML Kit's
 * bundled Latin model does the work; the photo never leaves the phone.
 */
object TextRecognition {
    private const val CHANNEL = "dev.hrvojebencik.oboje/text_recognition"
    private const val MAX_SIDE = 2400

    private val mainHandler = Handler(Looper.getMainLooper())

    fun register(@Suppress("UNUSED_PARAMETER") context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method != "recognize") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            // Receipts send the bare path; lists send {"path", "mode": "list"}.
            val args = call.arguments
            val path = when (args) {
                is String -> args
                is Map<*, *> -> args["path"] as? String
                else -> null
            }
            val listMode = args is Map<*, *> && args["mode"] == "list"
            if (path == null) {
                result.error("bad_arguments", "Expected an image path", null)
                return@setMethodCallHandler
            }
            val answered = AtomicBoolean(false)
            fun replySuccess(lines: List<Map<String, Any>>) {
                if (answered.compareAndSet(false, true)) {
                    mainHandler.post { result.success(lines) }
                }
            }
            fun replyError(code: String, message: String?) {
                if (answered.compareAndSet(false, true)) {
                    mainHandler.post { result.error(code, message, null) }
                }
            }

            Thread {
                var bitmap: Bitmap? = null
                var recognizer: TextRecognizer? = null
                var handedOff = false
                val cleaned = AtomicBoolean(false)
                fun cleanup() {
                    if (cleaned.compareAndSet(false, true)) {
                        try {
                            recognizer?.close()
                        } catch (_: Throwable) {
                        }
                        try {
                            val bmp = bitmap
                            if (bmp != null && !bmp.isRecycled) {
                                bmp.recycle()
                            }
                        } catch (_: Throwable) {
                        }
                    }
                }

                try {
                    bitmap = decode(path)
                    val bmp = bitmap
                    if (bmp == null || bmp.width <= 0 || bmp.height <= 0) {
                        replySuccess(emptyList())
                        return@Thread
                    }
                    val width = bmp.width.toDouble()
                    val height = bmp.height.toDouble()
                    val client = MlKitTextRecognition.getClient(
                        TextRecognizerOptions.DEFAULT_OPTIONS,
                    )
                    recognizer = client
                    if (listMode) {
                        replySuccess(recognizeList(client, bmp, width, height))
                        return@Thread
                    }
                    val input = InputImage.fromBitmap(bmp, 0)
                    val task = client.process(input)
                    task
                        .addOnSuccessListener { text ->
                            try {
                                replySuccess(extractOrderedLines(text, width, height))
                            } catch (t: Throwable) {
                                replyError("recognition_failed", t.message)
                            } finally {
                                cleanup()
                            }
                        }
                        .addOnFailureListener { e ->
                            cleanup()
                            replyError("recognition_failed", e.message)
                        }
                        .addOnCanceledListener {
                            cleanup()
                            replyError("recognition_canceled", "Text recognition was canceled")
                        }
                    handedOff = true
                } catch (t: Throwable) {
                    replyError("recognition_failed", t.message)
                } finally {
                    if (!handedOff) {
                        cleanup()
                    }
                }
            }.start()
        }
    }

    /**
     * Handwritten shopping lists: the photo is read as it is (pass 0) and
     * again as a high-contrast grey image (pass 1), which pulls faint pen
     * and pencil off squared or lined paper. Every line carries its pass
     * and ML Kit's confidence; Dart (list_recognition.dart) lines the
     * passes up and keeps the reading that is a real grocery word. Runs on
     * the caller's background thread.
     */
    private fun recognizeList(
        client: TextRecognizer,
        bitmap: Bitmap,
        width: Double,
        height: Double,
    ): List<Map<String, Any>> {
        val out = ArrayList<Map<String, Any>>()
        val first = Tasks.await(client.process(InputImage.fromBitmap(bitmap, 0)))
        out.addAll(extractOrderedLines(first, width, height, pass = 0))
        var enhanced: Bitmap? = null
        try {
            enhanced = enhanceForHandwriting(bitmap)
            val second = Tasks.await(client.process(InputImage.fromBitmap(enhanced, 0)))
            out.addAll(extractOrderedLines(second, width, height, pass = 1))
        } catch (_: Throwable) {
            // The plain pass is still a full answer.
        } finally {
            enhanced?.recycle()
        }
        return out
    }

    /**
     * Grey, with the darkest 1% stretched to black and the lightest 4% to
     * white, so ink stands out from paper, shadows and the lines of a
     * notebook.
     */
    internal fun enhanceForHandwriting(source: Bitmap): Bitmap {
        val w = source.width
        val h = source.height
        val pixels = IntArray(w * h)
        source.getPixels(pixels, 0, w, 0, 0, w, h)
        val histogram = IntArray(256)
        for (i in pixels.indices) {
            val p = pixels[i]
            val r = (p shr 16) and 0xff
            val g = (p shr 8) and 0xff
            val b = p and 0xff
            val y = (r * 299 + g * 587 + b * 114) / 1000
            pixels[i] = y
            histogram[y]++
        }
        val total = pixels.size
        var low = 0
        var seen = 0
        while (low < 255 && seen + histogram[low] < total / 100) {
            seen += histogram[low]
            low++
        }
        var high = 255
        seen = 0
        while (high > low + 1 && seen + histogram[high] < total * 4 / 100) {
            seen += histogram[high]
            high--
        }
        val range = maxOf(1, high - low)
        for (i in pixels.indices) {
            val v = ((pixels[i] - low) * 255 / range).coerceIn(0, 255)
            pixels[i] = (0xff shl 24) or (v shl 16) or (v shl 8) or v
        }
        return Bitmap.createBitmap(pixels, w, h, Bitmap.Config.ARGB_8888)
    }

    private fun extractOrderedLines(
        text: Text,
        width: Double,
        height: Double,
        pass: Int? = null,
    ): List<Map<String, Any>> {
        val lines = ArrayList<Map<String, Any>>()
        for (block in text.textBlocks) {
            for (line in block.lines) {
                val box = line.boundingBox ?: continue
                val value = line.text.trim()
                if (value.isEmpty()) continue
                val entry = hashMapOf<String, Any>(
                    "text" to value,
                    "left" to box.left / width,
                    "top" to box.top / height,
                    "width" to box.width() / width,
                    "height" to box.height() / height,
                )
                if (pass != null) {
                    entry["pass"] = pass
                    entry["confidence"] = line.confidence.toDouble()
                }
                lines.add(entry)
            }
        }
        lines.sortBy { (it["top"] as Double) + (it["height"] as Double) / 2.0 }
        val rows = ArrayList<ArrayList<Map<String, Any>>>()
        for (line in lines) {
            val top = line["top"] as Double
            val lineHeight = line["height"] as Double
            val lastRow = rows.lastOrNull()
            val anchor = lastRow?.firstOrNull()
            if (anchor != null) {
                val anchorTop = anchor["top"] as Double
                val anchorHeight = anchor["height"] as Double
                val overlap =
                    minOf(anchorTop + anchorHeight, top + lineHeight) -
                        maxOf(anchorTop, top)
                val shorter = minOf(anchorHeight, lineHeight)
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
        return ordered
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
        } catch (_: Throwable) {
            0f
        }
        if (degrees == 0f) return bitmap
        val matrix = Matrix().apply { postRotate(degrees) }
        val rotated = try {
            Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
        } catch (t: Throwable) {
            bitmap.recycle()
            throw t
        }
        if (rotated != bitmap) bitmap.recycle()
        return rotated
    }
}
