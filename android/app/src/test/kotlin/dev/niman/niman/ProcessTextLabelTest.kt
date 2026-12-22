package dev.niman.niman

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * The name an app that takes selected text is listed under: never a class's,
 * which is what Android answers for an activity with no label.
 */
class ProcessTextLabelTest {
    private fun choose(label: String?, className: String = "com.acme.words.ProcessTextActivity") =
        ProcessTextLabel.choose(label, className, "Acme Words")

    @Test
    fun anActivityWithALabelKeepsIt() {
        assertEquals("Translate", choose("Translate"))
        assertEquals("Look it up", choose("  Look it up "))
    }

    @Test
    fun aMissingLabelIsTheApps() {
        assertEquals("Acme Words", choose(null))
        assertEquals("Acme Words", choose("  "))
    }

    @Test
    fun aClassNameIsTheApps() {
        assertEquals("Acme Words", choose("com.acme.words.ProcessTextActivity"))
        assertEquals("Acme Words", choose(".ProcessTextActivity"))
        assertEquals("Acme Words", choose("ProcessTextActivity"))
        // Another class's than the one that answers: an alias's target.
        assertEquals("Acme Words", choose("com.acme.ui.text.Lookup"))
        assertEquals("Acme Words", choose("ShareToAcmeActivity"))
        assertEquals("Acme Words", choose("ProcessText", "com.acme.words.ProcessText"))
    }

    @Test
    fun aNameThatHappensToBeTheClassToo() {
        assertEquals("Translate", choose("Translate", "com.acme.words.Translate"))
        assertFalse(ProcessTextLabel.isClassName("Notion.so", "so.notion.Main"))
        assertFalse(ProcessTextLabel.isClassName("Activity log", "a.b.ActivityLog"))
        assertTrue(ProcessTextLabel.isClassName("a.b.ActivityLog", "a.b.ActivityLog"))
    }

    @Test
    fun anAppWithNoNameEitherSaysNothing() {
        val name = "com.acme.words.ProcessTextActivity"
        assertEquals("", ProcessTextLabel.choose(name, name, name))
        assertEquals("", ProcessTextLabel.choose(null, name, null))
    }
}
