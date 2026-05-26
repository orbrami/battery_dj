import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:volume_controller/volume_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:latlong2/latlong2.dart';

import '../core/ai_engine.dart';

class DjController extends GetxController {
  final AiEngine _aiEngine = AiEngine();

  var headphoneName = "SCANNING FOR EARBUDS...".obs;
  var headphoneBattery = 100.obs;
  var isBluetoothConnected = false.obs;
  var showManualForm = false.obs;

  var targetMinutesRemaining = 0.obs;
  var currentSystemVolumeCeiling = 1.0.obs;
  var audioProfileState = "STANDBY MODE".obs;
  var isDjActive = false.obs;
  var kilometersToDestination = 0.0.obs;

  var selectedDeviceModel = "Sony WH-1000XM4".obs;

  final List<String> hardwareModels = [
    "Lenovo HQ08 Gaming",
    "Sony WH-1000XM4",
    "Bose QuietComfort",
    "JBL Tune 510BT",
    "AirPods Pro",
    "Generic Earbuds"
  ];

  var savedRoutines = <Map<String, dynamic>>[].obs;
  Timer? _optimizationLoopTimer;
  double _lastUserVolume = 0.7;

  double? _lastLat;
  double? _lastLng;

  var currentLocation = Rxn<LatLng>();

  @override
  void onInit() {
    super.onInit();
    _getCurrentLocation();
    initBluetoothScan();
    loadSavedRoutinesWidgets();

    VolumeController().listener((volume) {
      if (isDjActive.value && volume > currentSystemVolumeCeiling.value) {
        VolumeController().setVolume(currentSystemVolumeCeiling.value);
      } else {
        _lastUserVolume = volume;
      }
    });
  }

  void _getCurrentLocation() async {
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        currentLocation.value = const LatLng(31.2518, 34.7913);
        return;
      }

      Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      currentLocation.value = LatLng(pos.latitude, pos.longitude);
    } catch (e) {
      currentLocation.value = const LatLng(31.2518, 34.7913);
    }
  }

  // Strong Bluetooth Filter
  void initBluetoothScan() async {
    showManualForm.value = false;
    isBluetoothConnected.value = false;
    headphoneName.value = "SCANNING FOR EARBUDS...";

    try {
      List<BluetoothDevice> connected = await FlutterBluePlus.connectedSystemDevices;

      for (var device in connected) {
        String name = device.platformName.toLowerCase();
        if (name.contains("tv") || name.contains("television") || name.contains("samsung") || name.contains("lg")) continue; // Ignore TVs
        if (name.contains("bud") || name.contains("air") || name.contains("head") || name.contains("ear") ||
            name.contains("sony") || name.contains("bose") || name.contains("jbl")) {
          _applyDeviceMetrics(device.platformName, 90);
          return;
        }
      }

      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));
      var subscription = FlutterBluePlus.scanResults.listen((results) {
        for (var r in results) {
          String name = r.device.platformName.toLowerCase();
          if (name.contains("tv") || name.contains("television")) continue;
          if (name.contains("bud") || name.contains("air") || name.contains("head") || name.contains("ear") ||
              name.contains("sony") || name.contains("bose") || name.contains("jbl")) {
            _applyDeviceMetrics(r.device.platformName, 85);
            FlutterBluePlus.stopScan();
            return;
          }
        }
      });

      Future.delayed(const Duration(seconds: 9), () {
        subscription.cancel();
        FlutterBluePlus.stopScan();
        if (!isBluetoothConnected.value) _triggerScanFailure();
      });
    } catch (e) {
      _triggerScanFailure();
    }
  }

  void _triggerScanFailure() {
    isBluetoothConnected.value = false;
    headphoneName.value = "DETECTION FAILED";
    showManualForm.value = true;
  }

  void _applyDeviceMetrics(String name, int battery) {
    headphoneName.value = name.toUpperCase();
    headphoneBattery.value = battery;
    isBluetoothConnected.value = true;
    showManualForm.value = false;
  }

  // Keep all your other methods the same from here down...
  void calculateManualAiProfile(String model, int months, int batteryPercent) { ... }
  void setDestinationRouteCoordinates(double lat, double lng) async { ... }
  void loadSavedRoutinesWidgets() async { ... }
  void saveCurrentLocationAsRoutineWidget(String title) async { ... }
  void removeRoutineWidget(int index) async { ... }
  void startHardwareVolumeLock(int minutesGoal) { ... }
  void _runOptimizationCycle() { ... }
  void shutdownEngine() { ... }
}