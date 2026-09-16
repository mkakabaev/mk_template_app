package com.kakabaev.mk_template_app.platform_monitor

import kotlin.test.Test
import kotlin.test.assertFailsWith

internal class PlatformMonitorPluginTest {
    @Test
    fun setSamplingInterval_rejectsValuesOutsideSupportedRange() {
        val plugin = PlatformMonitorPlugin()

        assertFailsWith<IllegalArgumentException> {
            plugin.setSamplingInterval(249)
        }
        assertFailsWith<IllegalArgumentException> {
            plugin.setSamplingInterval(60_001)
        }
        plugin.setSamplingInterval(250)
        plugin.setSamplingInterval(60_000)
    }
}
