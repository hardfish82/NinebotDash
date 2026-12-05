// SPDX-License-Identifier: GPL-3.0-only

package com.zyfzsi.ninebotdash.nav

import android.content.Context
import android.media.AudioAttributes
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import java.util.Locale

/** All calls are made on the main thread. During startup only the latest prompt is retained. */
internal class AndroidNavigationSpeech(
    private val context: Context,
    private val onUnavailable: () -> Unit
) {
    private val main = Handler(Looper.getMainLooper())
    private var engine: TextToSpeech? = null
    private var ready = false
    private var failed = false
    private var generation = 0
    private var promptId = 0L
    private var pending: String? = null

    fun speak(text: String) {
        if (failed) return
        if (ready) {
            play(text)
            return
        }
        pending = text
        if (engine != null) return

        val attempt = ++generation
        engine = TextToSpeech(context) { status ->
            main.post {
                if (attempt != generation) return@post
                val speech = engine ?: return@post
                val language = if (status == TextToSpeech.SUCCESS) {
                    speech.setLanguage(Locale.SIMPLIFIED_CHINESE)
                } else {
                    TextToSpeech.LANG_NOT_SUPPORTED
                }
                if (language < TextToSpeech.LANG_AVAILABLE) {
                    shutdown()
                    failed = true
                    onUnavailable()
                    return@post
                }
                speech.setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ASSISTANCE_NAVIGATION_GUIDANCE)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                        .build()
                )
                ready = true
                pending?.let(::play)
                pending = null
            }
        }
    }

    private fun play(text: String) {
        if (engine?.speak(text, TextToSpeech.QUEUE_FLUSH, null, "nav-${++promptId}") == TextToSpeech.ERROR) {
            shutdown()
            failed = true
            onUnavailable()
        }
    }

    fun stop() {
        pending = null
        engine?.stop()
    }

    fun shutdown() {
        generation++
        stop()
        engine?.shutdown()
        engine = null
        ready = false
        failed = false
    }
}
