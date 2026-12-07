package com.example.dragon_arcade

import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.SoundPool
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val attributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_GAME)
        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build()
    private var music: MediaPlayer? = null
    private var pool: SoundPool? = null
    private val samples = mutableMapOf<String, Int>()
    private val ready = mutableSetOf<Int>()
    private var requested = false
    private var foreground = false
    private val root = "flutter_assets/assets/audio/run47/"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "dragon_lunaryvell/audio").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "start" -> { requested = true; resumeMusic(); result.success(null) }
                    "stop" -> { requested = false; music?.pause(); releasePool(); result.success(null) }
                    "cue" -> {
                        val name = call.arguments as? String
                        if (name != null && foreground && requested) playCue(name)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (_: Exception) { result.success(null) }
        }
    }

    private fun resumeMusic() {
        if (!foreground || !requested) return
        if (music == null) {
            val player = MediaPlayer()
            try {
                player.setAudioAttributes(attributes)
                assets.openFd(root + "sky_ledger_theme.ogg").use {
                    player.setDataSource(it.fileDescriptor, it.startOffset, it.length)
                }
                player.isLooping = true
                player.setVolume(.27f, .27f)
                player.prepare()
                music = player
            } catch (_: Exception) { player.release(); return }
        }
        music?.start()
        ensurePool()
    }

    private fun ensurePool(): SoundPool {
        pool?.let { return it }
        val created = SoundPool.Builder().setMaxStreams(4)
            .setAudioAttributes(attributes).build()
        pool = created
        created.setOnLoadCompleteListener { source, id, status ->
            if (source === pool && status == 0) ready.add(id)
        }
        for (file in assets.list(root.removeSuffix("/")) ?: emptyArray<String>()) {
            if (!file.endsWith(".ogg") || file == "sky_ledger_theme.ogg") continue
            try {
                val id = assets.openFd(root + file).use { created.load(it, 1) }
                if (id != 0) samples[file.removeSuffix(".ogg")] = id
            } catch (_: Exception) {}
        }
        return created
    }

    private fun playCue(name: String) {
        val soundPool = ensurePool()
        val id = samples[name] ?: return
        if (!ready.contains(id)) return
        val volume = when {
            name.startsWith("fire_") -> .13f
            name.startsWith("boss_") -> .46f
            else -> .40f
        }
        val priority = when {
            name.startsWith("special_") -> 3
            name.startsWith("boss_") -> 2
            else -> 1
        }
        soundPool.play(id, volume, volume, priority, 0, 1f)
    }

    private fun releasePool() {
        pool?.release()
        pool = null
        samples.clear()
        ready.clear()
    }

    override fun onResume() {
        super.onResume()
        foreground = true
        try { resumeMusic() } catch (_: Exception) {}
    }

    override fun onPause() {
        foreground = false
        try { music?.pause() } catch (_: Exception) {}
        releasePool()
        super.onPause()
    }

    override fun onDestroy() {
        releasePool()
        music?.release()
        music = null
        super.onDestroy()
    }
}
