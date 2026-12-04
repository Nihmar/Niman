package dev.niman.niman

import org.junit.Assert.assertEquals
import org.junit.Test

/**
 * The type a file is offered to other apps as (#1109): what lets the
 * system's PDF viewer or book reader pick itself out of the list.
 */
class OpenFileMimeTest {
    @Test
    fun aPdfAndABookSayWhatTheyAre() {
        assertEquals("application/pdf", OpenFileMime.forName("Paper.pdf"))
        assertEquals("application/epub+zip", OpenFileMime.forName("Novel.epub"))
    }

    @Test
    fun theExtensionIsReadInAnyCase() {
        assertEquals("application/pdf", OpenFileMime.forName("SCAN.PDF"))
        assertEquals("application/epub+zip", OpenFileMime.forName("Book.EpUb"))
    }

    @Test
    fun onlyTheLastExtensionCounts() {
        assertEquals("application/pdf", OpenFileMime.forName("a.epub.pdf"))
        assertEquals(OpenFileMime.ANY, OpenFileMime.forName("a.pdf.bak"))
    }

    @Test
    fun aComicSaysWhatItIs() {
        assertEquals("application/vnd.comicbook+zip", OpenFileMime.forName("a.cbz"))
        assertEquals("application/vnd.comicbook-rar", OpenFileMime.forName("a.CBR"))
        assertEquals("application/x-cb7", OpenFileMime.forName("a.cb7"))
        assertEquals("application/x-cbt", OpenFileMime.forName("a.cbt"))
    }

    @Test
    fun aComicNamedWithoutItsExtensionIsGivenOne() {
        assertEquals("msf1234.cbz", OpenFileMime.nameFor("msf1234", "application/vnd.comicbook+zip"))
        assertEquals("Saga v1.2.cbr", OpenFileMime.nameFor("Saga v1.2", "application/x-cbr"))
        assertEquals("x.cb7", OpenFileMime.nameFor("x", "APPLICATION/X-CB7"))
    }

    @Test
    fun aNameThatKeepsAComicExtensionOrAnotherTypeIsLeftAlone() {
        assertEquals("Saga.CBZ", OpenFileMime.nameFor("Saga.CBZ", "application/x-cbz"))
        assertEquals("Saga.cbr", OpenFileMime.nameFor("Saga.cbr", "application/x-cbz"))
        assertEquals("msf1234", OpenFileMime.nameFor("msf1234", "application/octet-stream"))
        assertEquals("msf1234", OpenFileMime.nameFor("msf1234", null))
    }

    @Test
    fun aFileWithoutAKnownExtensionIsOfferedAsAnything() {
        assertEquals(OpenFileMime.ANY, OpenFileMime.forName("README"))
        assertEquals(OpenFileMime.ANY, OpenFileMime.forName("trailing."))
        assertEquals(OpenFileMime.ANY, OpenFileMime.forName(".pdf"))
        assertEquals(OpenFileMime.ANY, OpenFileMime.forName("sheet.xyz"))
    }
}
