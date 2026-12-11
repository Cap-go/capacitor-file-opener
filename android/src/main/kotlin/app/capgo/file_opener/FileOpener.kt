package app.capgo.file_opener

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.webkit.MimeTypeMap
import androidx.core.content.FileProvider
import java.io.File
import java.io.FileNotFoundException
import java.net.URLDecoder
import java.nio.charset.StandardCharsets
import java.util.Locale

class FileOpenerException(
    val code: String,
    override val message: String,
    cause: Throwable? = null
) : Exception(message, cause)

class FileOpener(private val context: Context) {

    companion object {
        const val CODE_INVALID_FILE_PATH = "INVALID_FILE_PATH"
        const val CODE_FILE_NOT_FOUND = "FILE_NOT_FOUND"
        const val CODE_FILE_PROVIDER_ERROR = "FILE_PROVIDER_ERROR"
        const val CODE_NO_APP_FOUND = "NO_APP_FOUND"

        internal fun extractExtension(pathOrUri: String): String {
            val withoutFragment = pathOrUri.substringBefore('#')
            val withoutQuery = withoutFragment.substringBefore('?')
            val fileName = withoutQuery.substringAfterLast('/')
            val dotIndex = fileName.lastIndexOf('.')
            if (dotIndex <= 0 || dotIndex == fileName.length - 1) {
                return ""
            }
            return fileName.substring(dotIndex + 1).lowercase(Locale.ROOT)
        }

        internal fun normalizeLocalPath(filePath: String): String {
            val trimmed = filePath.trim()
            if (!trimmed.startsWith("file://", ignoreCase = true)) {
                return trimmed
            }

            val withoutScheme = trimmed.substring("file://".length)
            return try {
                URLDecoder.decode(withoutScheme, StandardCharsets.UTF_8.name())
            } catch (_: IllegalArgumentException) {
                withoutScheme
            }
        }
    }

    fun open(
        filePath: String,
        contentType: String?,
        openWithDefault: Boolean,
        activity: Activity?
    ) {
        val trimmedPath = filePath.trim()
        if (trimmedPath.isEmpty()) {
            throw FileOpenerException(CODE_INVALID_FILE_PATH, "filePath must be provided.")
        }

        val resolvedUri: Uri
        val resolvedMimeType: String

        if (trimmedPath.startsWith("content://", ignoreCase = true)) {
            resolvedUri = Uri.parse(trimmedPath)
            verifyContentUriExists(resolvedUri, trimmedPath)
            resolvedMimeType = resolveMimeType(
                explicitContentType = contentType,
                contentUri = resolvedUri,
                pathForExtension = trimmedPath
            )
        } else {
            if (trimmedPath.contains("://") && !trimmedPath.startsWith("file://", ignoreCase = true)) {
                throw FileOpenerException(
                    CODE_INVALID_FILE_PATH,
                    "Unsupported URI scheme for local file opening: $trimmedPath"
                )
            }

            val localPath = normalizeLocalPath(trimmedPath)
            val file = File(localPath)
            if (!file.exists()) {
                throw FileOpenerException(
                    CODE_FILE_NOT_FOUND,
                    "File does not exist at path: ${file.absolutePath}"
                )
            }

            resolvedUri = getFileProviderUri(file)
            resolvedMimeType = resolveMimeType(
                explicitContentType = contentType,
                contentUri = null,
                pathForExtension = file.name
            )
        }

        val viewIntent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(resolvedUri, resolvedMimeType)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
            clipData = ClipData.newRawUri(null, resolvedUri)
        }

        val launchIntent = if (openWithDefault) {
            viewIntent
        } else {
            if (viewIntent.resolveActivity(context.packageManager) == null) {
                throw FileOpenerException(
                    CODE_NO_APP_FOUND,
                    "No application found to open this file ($resolvedMimeType)."
                )
            }
            Intent.createChooser(viewIntent, null).apply {
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
            }
        }

        try {
            if (activity != null) {
                activity.startActivity(launchIntent)
            } else {
                context.startActivity(launchIntent)
            }
        } catch (ex: ActivityNotFoundException) {
            throw FileOpenerException(
                CODE_NO_APP_FOUND,
                "No application found to open this file ($resolvedMimeType).",
                ex
            )
        }
    }

    private fun verifyContentUriExists(uri: Uri, rawUri: String) {
        try {
            context.contentResolver.openAssetFileDescriptor(uri, "r")?.use { }
                ?: throw FileOpenerException(
                    CODE_FILE_NOT_FOUND,
                    "File does not exist at URI: $rawUri"
                )
        } catch (ex: FileNotFoundException) {
            throw FileOpenerException(
                CODE_FILE_NOT_FOUND,
                "File does not exist at URI: $rawUri",
                ex
            )
        } catch (_: SecurityException) {
            // Some external providers restrict direct opening while still allowing ACTION_VIEW delegation.
        }
    }

    private fun getFileProviderUri(file: File): Uri {
        val authority = "${context.packageName}.fileprovider"
        return try {
            FileProvider.getUriForFile(context, authority, file)
        } catch (ex: IllegalArgumentException) {
            throw FileOpenerException(
                CODE_FILE_PROVIDER_ERROR,
                "Failed to resolve FileProvider URI for path '${file.absolutePath}' using authority '$authority'. " +
                    "Verify that res/xml/file_paths.xml includes this directory.",
                ex
            )
        }
    }

    internal fun resolveMimeType(
        explicitContentType: String?,
        contentUri: Uri?,
        pathForExtension: String
    ): String {
        val trimmedExplicit = explicitContentType?.trim()
        if (!trimmedExplicit.isNullOrEmpty()) {
            return trimmedExplicit
        }

        if (contentUri != null) {
            val resolverType = context.contentResolver.getType(contentUri)?.trim()
            if (!resolverType.isNullOrEmpty()) {
                return resolverType
            }
        }

        val ext = extractExtension(pathForExtension)
        if (ext.isNotEmpty()) {
            val fromExt = MimeTypeMap.getSingleton().getMimeTypeFromExtension(ext)
            if (!fromExt.isNullOrEmpty()) {
                return fromExt
            }
        }

        val urlExt = MimeTypeMap.getFileExtensionFromUrl(pathForExtension)?.lowercase(Locale.ROOT)
        if (!urlExt.isNullOrEmpty()) {
            val fromUrlExt = MimeTypeMap.getSingleton().getMimeTypeFromExtension(urlExt)
            if (!fromUrlExt.isNullOrEmpty()) {
                return fromUrlExt
            }
        }

        return "*/*"
    }
}
