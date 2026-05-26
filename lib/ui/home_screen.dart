import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import '../controller/dj_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget _status(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
              Text(value, style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DjController());

    final manualMinutesInput = TextEditingController();
    final ageEdit = TextEditingController();
    final batEdit = TextEditingController();
    final tagEdit = TextEditingController();

    return Scaffold(
      backgroundColor: const Color(0xFF040406),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('BATTERY DJ OS', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                      Obx(() => Text(
                        controller.isDjActive.value ? '? AI ACTIVE VOLUME LOCK' : '? SYSTEM UNLOCKED',
                        style: TextStyle(color: controller.isDjActive.value ? Colors.tealAccent : Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold),
                      )),
                    ],
                  ),
                  Obx(() => Text('${controller.headphoneBattery.value}% HP', style: const TextStyle(fontSize: 18, color: Colors.tealAccent, fontWeight: FontWeight.bold))),
                ],
              ),
            ),

            Expanded(
              child: Obx(() {
                if (controller.showManualForm.value) {
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ListView(
                      children: [
                        const Icon(Icons.bluetooth_disabled_rounded, color: Colors.amber, size: 48),
                        const Text('DETECTION FAILED', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 20),
                        const Text('Select Your Earbud Model', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(color: const Color(0xFF101016), borderRadius: BorderRadius.circular(8)),
                          child: DropdownButtonFormField<String>(
                            dropdownColor: const Color(0xFF101016),
                            value: controller.selectedDeviceModel.value,
                            items: controller.hardwareModels.map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(color: Colors.white)))).toList(),
                            onChanged: (v) => controller.selectedDeviceModel.value = v ?? controller.hardwareModels.last,
                            decoration: const InputDecoration(border: InputBorder.none),
                          ),
                        ),
                        const SizedBox(height: 15),
                        TextField(controller: ageEdit, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Months Owned', filled: true, fillColor: Color(0xFF101016))),
                        const SizedBox(height: 15),
                        TextField(controller: batEdit, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Battery %', filled: true, fillColor: Color(0xFF101016))),
                        const SizedBox(height: 25),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent, foregroundColor: Colors.black, minimumSize: const Size.fromHeight(50)),
                          onPressed: () {
                            int m = int.tryParse(ageEdit.text) ?? 6;
                            int b = int.tryParse(batEdit.text) ?? 80;
                            controller.calculateManualAiProfile(controller.selectedDeviceModel.value, m, b);
                          },
                          child: const Text('GENERATE AI SPECS', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 10),
                        TextButton(onPressed: () => controller.initBluetoothScan(), child: const Text('Try Scanning Again', style: TextStyle(color: Colors.grey))),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white10)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: FlutterMap(
                            options: MapOptions(
                              initialZoom: 15.0,
                              onTap: (pos, point) {
                                controller.setDestinationRouteCoordinates(point.latitude, point.longitude);
                                manualMinutesInput.text = controller.targetMinutesRemaining.value.toString();
                              },
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.example.battery_dj',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
                      child: Text('SAVED ROUTINE WIDGETS', style: TextStyle(fontSize: 10, color: Colors.white30, fontWeight: FontWeight.bold)),
                    ),
                    Container(
                      height: 40,
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      child: Obx(() => ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.savedRoutines.length,
                        itemBuilder: (context, idx) {
                          final item = controller.savedRoutines[idx];
                          return Container(
                            margin: const EdgeInsets.only(right: 6),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF14141E)),
                              onPressed: () {
                                controller.setDestinationRouteCoordinates(item['lat'], item['lng']);
                                manualMinutesInput.text = controller.targetMinutesRemaining.value.toString();
                              },
                              onLongPress: () => controller.removeRoutineWidget(idx),
                              child: Text(item['title'].toString().toUpperCase(), style: const TextStyle(color: Colors.tealAccent, fontSize: 11)),
                            ),
                          );
                        },
                      )),
                    ),
                  ],
                );
              }),
            ),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFF0E0E14), borderRadius: BorderRadius.circular(12)),
                    child: Obx(() => Column(children: [
                      _status('HARDWARE LINK', controller.headphoneName.value, Icons.headphones, Colors.blueAccent),
                      const Divider(color: Colors.white10, height: 12),
                      _status('LOCK REGISTRY STATUS', controller.audioProfileState.value, Icons.lock_clock, Colors.orangeAccent),
                      const Divider(color: Colors.white10, height: 12),
                      _status('ROUTE METRICS BOUNDS', '${controller.targetMinutesRemaining.value} MINS (${controller.kilometersToDestination.value} KM LEFT)', Icons.directions_bus, Colors.purpleAccent),
                    ])),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: manualMinutesInput,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.tealAccent, fontSize: 14),
                          decoration: const InputDecoration(labelText: 'Lock Duration', suffixText: 'mins', filled: true, fillColor: Color(0xFF0E0E14), border: InputBorder.none),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: tagEdit,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          decoration: const InputDecoration(labelText: 'Widget Name', filled: true, fillColor: Color(0xFF0E0E14), border: InputBorder.none),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(Icons.add_location_alt_rounded, color: Colors.tealAccent),
                        onPressed: () {
                          if (tagEdit.text.isNotEmpty) {
                            controller.saveCurrentLocationAsRoutineWidget(tagEdit.text);
                            tagEdit.clear();
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Obx(() => InkWell(
                    onTap: () => controller.isDjActive.value ? controller.shutdownEngine() : controller.startHardwareVolumeLock(int.tryParse(manualMinutesInput.text) ?? 30),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), gradient: LinearGradient(colors: controller.isDjActive.value ? [Colors.redAccent, Colors.orangeAccent] : [Colors.tealAccent, Colors.blueAccent])),
                      child: Center(child: Text(controller.isDjActive.value ? 'STOP ADJUSTING & UNLOCK VOLUME' : 'ENGAGE REAL AI VOLUME LOCK', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
                    ),
                  )),
                  const SizedBox(height: 6),
                  const Text('BUILT BY OR BRAMI', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}