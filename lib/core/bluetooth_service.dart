import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';

class BtService {
  var connectedName = "".obs;
  var batteryLevel = 100.obs;

  Future<bool> scanAndConnect() async {
    bool isAvailable = await FlutterBluePlus.isSupported;
    if (!isAvailable) return false;

    List<BluetoothDevice> devices = await FlutterBluePlus.connectedSystemDevices;
    if (devices.isNotEmpty) {
      connectedName.value = devices.first.platformName.toUpperCase();
      batteryLevel.value = 80; 
      return true;
    }
    return false;
  }
}