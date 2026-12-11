package app.capgo.file_opener

import org.junit.Assert.assertEquals
import org.junit.Test

class FileOpenerTest {

    @Test
    fun extractExtensionHandlesPathsAndSpecialCharacters() {
        assertEquals("pdf", FileOpener.extractExtension("/storage/emulated/0/Download/my report.PDF"))
        assertEquals("docx", FileOpener.extractExtension("file:///data/user/0/app/files/file%20name.docx?v=1#top"))
        assertEquals("apk", FileOpener.extractExtension("release-v1.2.3.apk"))
        assertEquals("", FileOpener.extractExtension("/tmp/README"))
        assertEquals("", FileOpener.extractExtension("/tmp/.hidden"))
    }

    @Test
    fun normalizeLocalPathDecodesFileScheme() {
        assertEquals(
            "/storage/emulated/0/Download/my report.pdf",
            FileOpener.normalizeLocalPath("file:///storage/emulated/0/Download/my%20report.pdf")
        )
        assertEquals(
            "/data/local/tmp/sample.txt",
            FileOpener.normalizeLocalPath("/data/local/tmp/sample.txt")
        )
    }
}
