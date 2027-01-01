package com.tsumind.hopnhathinhtron

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var amThanh: AmThanh? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        amThanh = AmThanh(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        amThanh?.dong()
        amThanh = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
