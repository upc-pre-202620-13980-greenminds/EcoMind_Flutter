package pe.greenminds.ecomind_parents

import android.content.ContentValues
import android.graphics.Color
import android.graphics.Paint
import android.graphics.pdf.PdfDocument
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ecomind/learning_download")
            .setMethodCallHandler { call, result ->
                if (call.method != "savePdf") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                try {
                    val title = call.argument<String>("title").orEmpty().ifBlank { "Material" }
                    val lines = listOf(title, "", call.argument<String>("description").orEmpty(), "",
                        call.argument<String>("content").orEmpty(),
                        "Video: ${call.argument<String>("videoUrl").orEmpty()}",
                        "Fuente: ${call.argument<String>("sourceName").orEmpty()}",
                        "Autor: ${call.argument<String>("author").orEmpty()}",
                        "Enlace: ${call.argument<String>("sourceUrl").orEmpty()}",
                        "Licencia/uso: ${call.argument<String>("license").orEmpty()}")
                    savePdf(title, lines)
                    result.success(null)
                } catch (error: Exception) {
                    result.error("PDF_ERROR", error.message, null)
                }
            }
    }

    private fun savePdf(title: String, paragraphs: List<String>) {
        val document = PdfDocument()
        try {
            val regular = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.BLACK; textSize = 12f }
            val heading = Paint(regular).apply { textSize = 20f; isFakeBoldText = true }
            val width = 595
            val height = 842
            val margin = 48f
            var pageNumber = 0
            var page: PdfDocument.Page? = null
            var y = margin
            fun newPage() {
                page?.let(document::finishPage)
                pageNumber++
                page = document.startPage(PdfDocument.PageInfo.Builder(width, height, pageNumber).create())
                y = margin
            }
            newPage()
            paragraphs.forEachIndexed { index, paragraph ->
                val paint = if (index == 0) heading else regular
                var line = ""
                for (word in paragraph.split(Regex("\\s+"))) {
                    val candidate = if (line.isEmpty()) word else "$line $word"
                    if (paint.measureText(candidate) > width - margin * 2 && line.isNotEmpty()) {
                        if (y > height - margin) newPage()
                        page!!.canvas.drawText(line, margin, y, paint)
                        y += if (index == 0) 30f else 18f
                        line = word
                    } else line = candidate
                }
                if (y > height - margin) newPage()
                page!!.canvas.drawText(line, margin, y, paint)
                y += if (index == 0) 30f else 18f
            }
            page?.let(document::finishPage)
            val safe = title.replace(Regex("[^A-Za-z0-9áéíóúÁÉÍÓÚñÑ _-]"), "")
                .trim().ifBlank { "material" }.take(80)
            val fileName = "$safe.pdf"
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val values = ContentValues().apply {
                    put(MediaStore.Downloads.DISPLAY_NAME, fileName)
                    put(MediaStore.Downloads.MIME_TYPE, "application/pdf")
                    put(MediaStore.Downloads.RELATIVE_PATH, "${Environment.DIRECTORY_DOWNLOADS}/EcoMind")
                }
                val uri = requireNotNull(contentResolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values))
                contentResolver.openOutputStream(uri)?.use(document::writeTo)
                    ?: error("No se pudo abrir el archivo PDF")
            } else {
                val folder = requireNotNull(getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS)).resolve("EcoMind")
                folder.mkdirs()
                File(folder, fileName).outputStream().use(document::writeTo)
            }
        } finally {
            document.close()
        }
    }
}
