package com.adsscope.adsscope

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var smsBridgeHandler: SmsBridgeHandler? = null
    private var callBridgeHandler: CallBridgeHandler? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        smsBridgeHandler = SmsBridgeHandler(activity = this, messenger = messenger)
        callBridgeHandler = CallBridgeHandler(activity = this, messenger = messenger)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (smsBridgeHandler?.onRequestPermissionsResult(requestCode, grantResults) == true) {
            return
        }
        if (callBridgeHandler?.onRequestPermissionsResult(requestCode, grantResults) == true) {
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        smsBridgeHandler?.dispose()
        smsBridgeHandler = null
        callBridgeHandler?.dispose()
        callBridgeHandler = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
