package com.tsumind.hopnhathinhtron

import android.content.Context
import android.content.res.AssetFileDescriptor
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import kotlin.concurrent.thread

// Phát âm thanh trong gói ở LUỒNG NỀN. Flutter chạy giao diện trên luồng chính của Android, nên một lệnh SoundPool/MediaPlayer gọi từ
// đó (tới 87 ms trên SM-M325FV) làm khựng đúng lúc vật đang rơi. Không xin quyền, không giành tiêu điểm âm thanh của app khác.
class AmThanh(private val boiCanh: Context, kenhNhi: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val kenh =
        MethodChannel(kenhNhi, "hop_nhat_hinh_tron/am_thanh", StandardMethodCodec.INSTANCE, kenhNhi.makeBackgroundTaskQueue())
    private var hieuUng: SoundPool? = null
    private val ma = HashMap<String, Int>()
    private var nen: MediaPlayer? = null
    private var phienNen = -1 // màn chơi đang giữ nhạc nền: lệnh muộn của màn cũ không được đụng tới nhạc của màn mới
    private var daDong = false

    init {
        kenh.setMethodCallHandler(this)
    }

    @Synchronized
    override fun onMethodCall(goi: MethodCall, kq: MethodChannel.Result) {
        if (daDong) return kq.success(null)
        try {
            when (goi.method) {
                "napHieuUng" -> napHieuUng(goi.arguments<List<String>>()!!)
                "hieuUng" -> ma[goi.argument<String>("tep")!!]?.let {
                    val am = goi.argument<Double>("am")!!.toFloat()
                    hieuUng?.play(it, am, am, 1, 0, goi.argument<Double>("toc")!!.toFloat().coerceIn(0.5f, 2f))
                }
                "napNen" -> napNen(goi.argument<Int>("phien")!!, goi.argument<String>("tep")!!, goi.argument<Double>("am")!!.toFloat())
                "phatNen" -> if (goi.arguments<Int>() == phienNen) nen?.start()
                "dungNen" -> if (goi.arguments<Int>() == phienNen) nen?.let { if (it.isPlaying) it.pause() }
                "dongNen" -> if (goi.arguments<Int>() == phienNen) dongNen()
                else -> return kq.notImplemented()
            }
            kq.success(null)
        } catch (loi: Exception) {
            kq.error("am_thanh", loi.javaClass.simpleName, null)
        }
    }

    private fun thuocTinh(loai: Int) =
        AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME).setContentType(loai).build()

    private fun mo(tep: String): AssetFileDescriptor =
        boiCanh.assets.openFd(FlutterInjector.instance().flutterLoader().getLookupKeyForAsset("assets/am_thanh/$tep"))

    private fun napHieuUng(cacTep: List<String>) {
        val ho = hieuUng ?: SoundPool.Builder().setMaxStreams(4)
            .setAudioAttributes(thuocTinh(AudioAttributes.CONTENT_TYPE_SONIFICATION)).build().also { hieuUng = it }
        for (tep in cacTep) if (tep !in ma) ma[tep] = mo(tep).use { ho.load(it, 1) }
    }

    private fun napNen(phien: Int, tep: String, am: Float) {
        dongNen()
        phienNen = phien
        // Luồng nền không có Looper nên MediaPlayer báo sự kiện về luồng chính, đúng luồng được phép gọi sang Dart.
        val n = MediaPlayer()
        try {
            n.setAudioAttributes(thuocTinh(AudioAttributes.CONTENT_TYPE_MUSIC))
            mo(tep).use { n.setDataSource(it.fileDescriptor, it.startOffset, it.length) }
            n.setVolume(am, am)
            // Lỗi giữa bài cũng đi qua đây (không đặt OnErrorListener): sang bài kế thay vì im luôn.
            n.setOnCompletionListener { kenh.invokeMethod("hetBai", phien) }
            n.prepare()
            nen = n
        } catch (loi: Exception) {
            n.release()
            throw loi
        }
    }

    private fun dongNen() {
        nen?.setOnCompletionListener(null)
        nen?.release()
        nen = null
    }

    // App đóng: dừng hẳn mọi âm thanh, không bắt luồng chính chờ.
    fun dong() {
        kenh.setMethodCallHandler(null)
        thread(name = "dong-am-thanh") {
            synchronized(this) {
                daDong = true
                dongNen()
                hieuUng?.release()
                hieuUng = null
                ma.clear()
            }
        }
    }
}
