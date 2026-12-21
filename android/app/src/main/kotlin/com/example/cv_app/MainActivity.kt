package com.example.cv_app

import android.content.ActivityNotFoundException
import android.content.Intent
import android.provider.CalendarContract
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : AudioServiceActivity() {
    private var calendario: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        calendario = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "cv_app/calendario")
        calendario?.setMethodCallHandler { call, result ->
            if (call.method != "agregar") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val inicio = call.argument<Number>("inicio")?.toLong()
            val fin = call.argument<Number>("fin")?.toLong()
            if (inicio == null || fin == null) {
                result.error("datos", "Faltan las fechas", null)
                return@setMethodCallHandler
            }
            val intent = Intent(Intent.ACTION_INSERT, CalendarContract.Events.CONTENT_URI).apply {
                putExtra(CalendarContract.Events.TITLE, call.argument<String>("titulo"))
                putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, inicio)
                putExtra(CalendarContract.EXTRA_EVENT_END_TIME, fin)
                putExtra(CalendarContract.Events.EVENT_LOCATION, call.argument<String>("lugar"))
                putExtra(CalendarContract.Events.DESCRIPTION, call.argument<String>("descripcion"))
            }
            try {
                startActivity(intent)
                result.success(null)
            } catch (_: ActivityNotFoundException) {
                result.error("no_disponible", "Sin calendario", null)
            } catch (_: SecurityException) {
                result.error("permiso", "Acceso denegado", null)
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        calendario?.setMethodCallHandler(null)
        calendario = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
