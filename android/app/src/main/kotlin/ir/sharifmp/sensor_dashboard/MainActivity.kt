package ir.sharifmp.sensor_dashboard

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.location.Location
import android.location.LocationManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import android.nfc.NdefMessage
import android.nfc.NfcAdapter
import android.nfc.Tag
import android.nfc.tech.Ndef

class MainActivity: FlutterFragmentActivity() {
    private val lightChannelName = "sensor_dashboard/light"
    private val stepChannelName = "sensor_dashboard/steps"
    private val locationChannelName = "sensor_dashboard/location"

    private val locationRequestCode = 1404
    private var pendingLocationResult: MethodChannel.Result? = null

    private var sensorManager: SensorManager? = null

    private var lightSensor: Sensor? = null
    private var lightListener: SensorEventListener? = null

    private var stepSensor: Sensor? = null
    private var stepListener: SensorEventListener? = null

    private val nfcChannelName = "sensor_dashboard/nfc"

    private val proximityChannelName = "sensor_dashboard/proximity"
    private val pressureChannelName = "sensor_dashboard/pressure"

    private var nfcAdapter: NfcAdapter? = null
    private var pendingNfcResult: MethodChannel.Result? = null

    private var proximitySensor: Sensor? = null
    private var proximityListener: SensorEventListener? = null

    private var pressureSensor: Sensor? = null
    private var pressureListener: SensorEventListener? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        setupLightChannel(flutterEngine)
        setupStepChannel(flutterEngine)
        setupLocationChannel(flutterEngine)
        setupNfcChannel(flutterEngine)
        setupProximityChannel(flutterEngine)
        setupPressureChannel(flutterEngine)
    }

    private fun setupLightChannel(flutterEngine: FlutterEngine) {
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            lightChannelName
        ).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
                    lightSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_LIGHT)

                    if (lightSensor == null) {
                        events?.success(-1.0)
                        return
                    }

                    lightListener = object : SensorEventListener {
                        override fun onSensorChanged(event: SensorEvent?) {
                            if (event != null) {
                                events?.success(event.values[0].toDouble())
                            }
                        }

                        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
                    }

                    sensorManager?.registerListener(
                        lightListener,
                        lightSensor,
                        SensorManager.SENSOR_DELAY_NORMAL
                    )
                }

                override fun onCancel(arguments: Any?) {
                    if (lightListener != null) {
                        sensorManager?.unregisterListener(lightListener)
                    }
                }
            }
        )
    }

    private fun setupStepChannel(flutterEngine: FlutterEngine) {
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            stepChannelName
        ).setStreamHandler(
            object : EventChannel.StreamHandler {
                private var initialStepCounter = -1.0
                private var detectorSteps = 0.0
                private var lastSentSteps = 0.0

                private var stepCounterSensor: Sensor? = null
                private var stepDetectorSensor: Sensor? = null

                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager

                    stepCounterSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)
                    stepDetectorSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_STEP_DETECTOR)

                    if (stepCounterSensor == null && stepDetectorSensor == null) {
                        events?.success(-1.0)
                        return
                    }

                    initialStepCounter = -1.0
                    detectorSteps = 0.0
                    lastSentSteps = 0.0

                    stepListener = object : SensorEventListener {
                        override fun onSensorChanged(event: SensorEvent?) {
                            if (event == null || event.values.isEmpty()) {
                                return
                            }

                            if (event.sensor.type == Sensor.TYPE_STEP_COUNTER) {
                                val currentValue = event.values[0].toDouble()

                                if (initialStepCounter < 0) {
                                    initialStepCounter = currentValue
                                }

                                val counterSteps = currentValue - initialStepCounter

                                if (counterSteps > lastSentSteps) {
                                    lastSentSteps = counterSteps
                                    events?.success(lastSentSteps)
                                }
                            }

                            if (event.sensor.type == Sensor.TYPE_STEP_DETECTOR) {
                                detectorSteps = detectorSteps + 1.0

                                if (detectorSteps > lastSentSteps) {
                                    lastSentSteps = detectorSteps
                                    events?.success(lastSentSteps)
                                }
                            }
                        }

                        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
                        }
                    }

                    if (stepCounterSensor != null) {
                        sensorManager?.registerListener(
                            stepListener,
                            stepCounterSensor,
                            SensorManager.SENSOR_DELAY_NORMAL
                        )
                    }

                    if (stepDetectorSensor != null) {
                        sensorManager?.registerListener(
                            stepListener,
                            stepDetectorSensor,
                            SensorManager.SENSOR_DELAY_NORMAL
                        )
                    }

                    events?.success(0.0)
                }

                override fun onCancel(arguments: Any?) {
                    if (stepListener != null) {
                        sensorManager?.unregisterListener(stepListener)
                    }

                    stepListener = null
                    stepCounterSensor = null
                    stepDetectorSensor = null
                    initialStepCounter = -1.0
                    detectorSteps = 0.0
                    lastSentSteps = 0.0
                }
            }
        )
    }

    private fun setupLocationChannel(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            locationChannelName
        ).setMethodCallHandler { call, result ->
            if (call.method == "getCurrentLocation") {
                getCurrentLocation(result)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun getCurrentLocation(result: MethodChannel.Result) {
        val finePermission = checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION)
        val coarsePermission = checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION)

        if (
            finePermission != PackageManager.PERMISSION_GRANTED &&
            coarsePermission != PackageManager.PERMISSION_GRANTED
        ) {
            pendingLocationResult = result

            requestPermissions(
                arrayOf(
                    Manifest.permission.ACCESS_FINE_LOCATION,
                    Manifest.permission.ACCESS_COARSE_LOCATION
                ),
                locationRequestCode
            )

            return
        }

        sendLastLocation(result)
    }

    private fun sendLastLocation(result: MethodChannel.Result) {
        val locationManager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        var selectedLocation: Location? = null

        try {
            val providers = locationManager.getProviders(true)

            for (provider in providers) {
                val location = locationManager.getLastKnownLocation(provider)

                if (location != null) {
                    if (
                        selectedLocation == null ||
                        location.accuracy < selectedLocation!!.accuracy
                    ) {
                        selectedLocation = location
                    }
                }
            }
        } catch (error: SecurityException) {
            result.error("LOCATION_ERROR", "Location permission error", null)
            return
        }

        if (selectedLocation == null) {
            result.success(
                mapOf(
                    "available" to false,
                    "latitude" to 35.7036,
                    "longitude" to 51.3515,
                    "accuracy" to 0.0,
                    "message" to "Last known location is not available. Showing default location."
                )
            )
        } else {
            result.success(
                mapOf(
                    "available" to true,
                    "latitude" to selectedLocation!!.latitude,
                    "longitude" to selectedLocation!!.longitude,
                    "accuracy" to selectedLocation!!.accuracy.toDouble(),
                    "message" to "Current location received."
                )
            )
        }
    }

    private fun setupNfcChannel(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            nfcChannelName
        ).setMethodCallHandler { call, result ->
            if (call.method == "isNfcAvailable") {
                checkNfcAvailability(result)
            } else if (call.method == "startNfcScan") {
                startNfcScan(result)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun checkNfcAvailability(result: MethodChannel.Result) {
        nfcAdapter = NfcAdapter.getDefaultAdapter(this)

        if (nfcAdapter == null) {
            result.success(
                mapOf(
                    "available" to false,
                    "enabled" to false,
                    "scanned" to false,
                    "id" to "",
                    "content" to "NFC is not supported on this device."
                )
            )
            return
        }

        result.success(
            mapOf(
                "available" to true,
                "enabled" to nfcAdapter!!.isEnabled,
                "scanned" to false,
                "id" to "",
                "content" to if (nfcAdapter!!.isEnabled) {
                    "NFC is ready."
                } else {
                    "NFC is disabled."
                }
            )
        )
    }

    private fun startNfcScan(result: MethodChannel.Result) {
        nfcAdapter = NfcAdapter.getDefaultAdapter(this)

        if (nfcAdapter == null) {
            result.success(
                mapOf(
                    "available" to false,
                    "enabled" to false,
                    "scanned" to false,
                    "id" to "",
                    "content" to "NFC is not supported on this device."
                )
            )
            return
        }

        if (!nfcAdapter!!.isEnabled) {
            result.success(
                mapOf(
                    "available" to true,
                    "enabled" to false,
                    "scanned" to false,
                    "id" to "",
                    "content" to "NFC is disabled. Please enable NFC."
                )
            )
            return
        }

        pendingNfcResult = result

        nfcAdapter!!.enableReaderMode(
            this,
            { tag ->
                val tagData = readNfcTag(tag)

                runOnUiThread {
                    pendingNfcResult?.success(tagData)
                    pendingNfcResult = null
                    nfcAdapter?.disableReaderMode(this)
                }
            },
            NfcAdapter.FLAG_READER_NFC_A or
                NfcAdapter.FLAG_READER_NFC_B or
                NfcAdapter.FLAG_READER_NFC_F or
                NfcAdapter.FLAG_READER_NFC_V,
            null
        )
    }

    private fun readNfcTag(tag: Tag): Map<String, Any> {
        val tagId = bytesToHex(tag.id)
        var content = "Tag detected, but no NDEF text data was found."

        try {
            val ndef = Ndef.get(tag)
            val message = ndef?.cachedNdefMessage

            if (message != null) {
                content = readNdefMessage(message)
            }
        } catch (error: Exception) {
            content = "Tag detected, but content could not be read."
        }

        return mapOf(
            "available" to true,
            "enabled" to true,
            "scanned" to true,
            "id" to tagId,
            "content" to content,
            "technologies" to tag.techList.joinToString(", ")
        )
    }

    private fun readNdefMessage(message: NdefMessage): String {
        val texts = mutableListOf<String>()

        for (record in message.records) {
            val payload = record.payload

            if (payload.isEmpty()) {
                continue
            }

            try {
                val status = payload[0].toInt()
                val languageCodeLength = status and 0x3F
                val textStartIndex = 1 + languageCodeLength
                val textLength = payload.size - textStartIndex

                if (textLength > 0) {
                    val text = String(
                        payload,
                        textStartIndex,
                        textLength,
                        Charsets.UTF_8
                    )

                    texts.add(text)
                }
            } catch (error: Exception) {
                texts.add(String(payload, Charsets.UTF_8))
            }
        }

        if (texts.isEmpty()) {
            return "NDEF message is empty."
        }

        return texts.joinToString("\n")
    }

    private fun bytesToHex(bytes: ByteArray): String {
        val builder = StringBuilder()

        for (byte in bytes) {
            builder.append(String.format("%02X", byte))
        }

        return builder.toString()
    }

    override fun onPause() {
        super.onPause()
        nfcAdapter?.disableReaderMode(this)
    }

    private fun setupProximityChannel(flutterEngine: FlutterEngine) {
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            proximityChannelName
        ).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
                    proximitySensor = sensorManager?.getDefaultSensor(Sensor.TYPE_PROXIMITY)

                    if (proximitySensor == null) {
                        events?.success(
                            mapOf(
                                "available" to false,
                                "distance" to -1.0,
                                "maxRange" to 0.0,
                                "near" to false,
                                "message" to "Proximity sensor is not available."
                            )
                        )
                        return
                    }

                    val maxRange = proximitySensor!!.maximumRange.toDouble()

                    proximityListener = object : SensorEventListener {
                        override fun onSensorChanged(event: SensorEvent?) {
                            if (event == null) {
                                return
                            }

                            val distance = event.values[0].toDouble()
                            val isNear = distance < maxRange

                            events?.success(
                                mapOf(
                                    "available" to true,
                                    "distance" to distance,
                                    "maxRange" to maxRange,
                                    "near" to isNear,
                                    "message" to if (isNear) {
                                        "Object is near the device."
                                    } else {
                                        "No object is near the device."
                                    }
                                )
                            )
                        }

                        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
                    }

                    sensorManager?.registerListener(
                        proximityListener,
                        proximitySensor,
                        SensorManager.SENSOR_DELAY_NORMAL
                    )
                }

                override fun onCancel(arguments: Any?) {
                    if (proximityListener != null) {
                        sensorManager?.unregisterListener(proximityListener)
                    }
                }
            }
        )
    }

    private fun setupPressureChannel(flutterEngine: FlutterEngine) {
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            pressureChannelName
        ).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
                    pressureSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_PRESSURE)

                    if (pressureSensor == null) {
                        events?.success(
                            mapOf(
                                "available" to false,
                                "pressure" to -1.0,
                                "altitude" to 0.0,
                                "message" to "Barometer sensor is not available."
                            )
                        )
                        return
                    }

                    pressureListener = object : SensorEventListener {
                        override fun onSensorChanged(event: SensorEvent?) {
                            if (event == null) {
                                return
                            }

                            val pressure = event.values[0].toDouble()
                            val altitude = SensorManager.getAltitude(
                                SensorManager.PRESSURE_STANDARD_ATMOSPHERE,
                                pressure.toFloat()
                            ).toDouble()

                            events?.success(
                                mapOf(
                                    "available" to true,
                                    "pressure" to pressure,
                                    "altitude" to altitude,
                                    "message" to "Pressure sensor is active."
                                )
                            )
                        }

                        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
                    }

                    sensorManager?.registerListener(
                        pressureListener,
                        pressureSensor,
                        SensorManager.SENSOR_DELAY_NORMAL
                    )
                }

                override fun onCancel(arguments: Any?) {
                    if (pressureListener != null) {
                        sensorManager?.unregisterListener(pressureListener)
                    }
                }
            }
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)

        if (requestCode == locationRequestCode) {
            val result = pendingLocationResult
            pendingLocationResult = null

            if (result == null) {
                return
            }

            if (
                grantResults.isNotEmpty() &&
                grantResults.any { it == PackageManager.PERMISSION_GRANTED }
            ) {
                sendLastLocation(result)
            } else {
                result.error(
                    "PERMISSION_DENIED",
                    "Location permission denied",
                    null
                )
            }
        }
    }
}