package app.capgo.file_opener

import com.getcapacitor.JSObject
import com.getcapacitor.Plugin
import com.getcapacitor.PluginCall
import com.getcapacitor.PluginMethod
import com.getcapacitor.annotation.CapacitorPlugin

@CapacitorPlugin(name = "FileOpener")
class FileOpenerPlugin : Plugin() {

    private val pluginVersion = "9.0.0"
    private lateinit var implementation: FileOpener

    override fun load() {
        implementation = FileOpener(context)
    }

    @PluginMethod
    fun open(call: PluginCall) {
        val filePath = call.getString("filePath")?.trim()
        if (filePath.isNullOrEmpty()) {
            call.reject("filePath must be provided.", FileOpener.CODE_INVALID_FILE_PATH)
            return
        }

        val contentType = call.getString("contentType")
        val openWithDefault = call.getBoolean("openWithDefault", true) ?: true

        try {
            implementation.open(
                filePath = filePath,
                contentType = contentType,
                openWithDefault = openWithDefault,
                activity = activity
            )
            call.resolve()
        } catch (ex: FileOpenerException) {
            call.reject(ex.message, ex.code, ex)
        } catch (ex: Exception) {
            call.reject(ex.localizedMessage ?: "Failed to open file.", ex)
        }
    }

    @PluginMethod
    fun getPluginVersion(call: PluginCall) {
        val ret = JSObject().apply {
            put("version", pluginVersion)
        }
        call.resolve(ret)
    }
}
