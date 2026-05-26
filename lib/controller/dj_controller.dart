import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:volume_controller/volume_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class DjController extends GetxController {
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
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return;

      Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      _lastLat = pos.latitude;
      _lastLng = pos.longitude;
    } catch (e) {
      _lastLat = 31.2518;
      _lastLng = 34.7913;
    }
  }

  void initBluetoothScan() async {
    showManualForm.value = false;
    isBluetoothConnected.value = false;
    headphoneName.value = "SCANNING FOR EARBUDS...";

    try {
      List<BluetoothDevice> connected = await FlutterBluePlus.connectedSystemDevices;

      for (var device in connected) {
        String name = device.platformName.toLowerCase();
        if (name.contains("tv") || name.contains("television")) continue;
        if (name.contains("bud") || name.contains("air") || name.contains("head") || 
            name.contains("ear") || name.contains("sony") || name.contains("bose") || name.contains("jbl")) {
          _applyDeviceMetrics(device.platformName, 85);
          return;
        }
      }

      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));
      var subscription = FlutterBluePlus.scanResults.listen((results) {
        for (var r in results) {
          String name = r.device.platformName.toLowerCase();
          if (name.contains("tv") || name.contains("television")) continue;
          if (name.contains("bud") || name.contains("air") || name.contains("head") || 
              name.contains("ear") || name.contains("sony") || name.contains("bose") || name.contains("jbl")) {
            _applyDeviceMetrics(r.device.platformName, 80);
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

  void calculateManualAiProfile(String model, int months, int batteryPercent) {
    selectedDeviceModel.value = model;
    headphoneBattery.value = batteryPercent;
    headphoneName.value = model.toUpperCase() + " (MANUAL)";
    showManualForm.value = false;
    isBluetoothConnected.value = true;
  }

  void setDestinationRouteCoordinates(double lat, double lng) async {
    _lastLat = lat;
    _lastLng = lng;

    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied) return;
    }

    Position currentPos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    double distanceInMeters = Geolocator.distanceBetween(currentPos.latitude, currentPos.longitude, lat, lng);
    kilometersToDestination.value = double.parse((distanceInMeters / 1000).toStringAsFixed(2));

    double speed = currentPos.speed > 1.0 ? currentPos.speed : 8.5;
    targetMinutesRemaining.value = max(1, (distanceInMeters / speed / 60).round());
  }

  void loadSavedRoutinesWidgets() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? data = prefs.getStringList('saved_widgets');
    if (data != null) {
      savedRoutines.value = data.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
    }
  }

  void saveCurrentLocationAsRoutineWidget(String title) async {
    if (_lastLat == null || _lastLng == null) {
      Get.snackbar("Target Missing", "Tap a location on the map canvas first before saving.");
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> newWidget = {
      'title': title.trim().isEmpty ? "Routine" : title,
      'lat': _lastLat,
      'lng': _lastLng,
    };
    savedRoutines.add(newWidget);
    await prefs.setStringList('saved_widgets', savedRoutines.map((e) => jsonEncode(e)).toList());
    Get.snackbar("Widget Saved", "'$title' locked to quick panel array.");
  }

  void removeRoutineWidget(int index) async {
    final prefs = await SharedPreferences.getInstance();
    savedRoutines.removeAt(index);
    await prefs.setStringList('saved_widgets', savedRoutines.map((e) => jsonEncode(e)).toList());
  }

  void startHardwareVolumeLock(int minutesGoal) {
    if (minutesGoal <= 0) return;
    targetMinutesRemaining.value = minutesGoal;
    isDjActive.value = true;
    _runOptimizationCycle();

    _optimizationLoopTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!isDjActive.value) {
        timer.cancel();
        return;
      }
      if (targetMinutesRemaining.value > 1) targetMinutesRemaining.value--;
      _runOptimizationCycle();
    });
  }

  void _runOptimizationCycle() {
    int minutesSafe = targetMinutesRemaining.value > 0 ? targetMinutesRemaining.value : 1;
    currentSystemVolumeCeiling.value = 0.85;
    audioProfileState.value = "AI LOCKED CEILING: 85%";

    VolumeController().getVolume().then((vol) {
      if (vol > currentSystemVolumeCeiling.value) {
        VolumeController().setVolume(currentSystemVolumeCeiling.value);
      }
    });
  }

  void shutdownEngine() {
    isDjActive.value = false;
    _optimizationLoopTimer?.cancel();
    audioProfileState.value = "VOLUME SYSTEM UNLOCKED";
    VolumeController().setVolume(_lastUserVolume);
    Get.snackbar("Engine Offline", "Audio ceilings normalized.");
  }
}