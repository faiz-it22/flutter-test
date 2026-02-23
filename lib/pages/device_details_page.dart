import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'dart:convert'; // Add this at the top

class DeviceDetailsPage extends StatefulWidget {
  final BluetoothDevice device;
  final List<BluetoothService> services; // Add this line

  const DeviceDetailsPage({
    super.key,
    required this.device,
    required this.services,
  });

  @override
  State<DeviceDetailsPage> createState() => _DeviceDetailsPageState();
}

class _DeviceDetailsPageState extends State<DeviceDetailsPage> {
  List<BluetoothService> services = [];
  Map<String, String> characteristicValues = {};

  Future<void> readValue(BluetoothCharacteristic characteristic) async {
    try {
      // 1. Read the raw bytes
      var value = await characteristic.read();

      // 2. Convert bytes to a readable string or hex

      String decodedValue;
      try {
        decodedValue = utf8.decode(value); // Try to show as text
      } catch (e) {
        decodedValue = value.toString(); // If not text, show as [85, 20...]
      }

      setState(() {
        characteristicValues[characteristic.uuid.str] = decodedValue;
      });
    } catch (e) {
      print("Read Error: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    discoverServices();
  }

  void discoverServices() async {
    // After connecting, we must 'discover' what the device can do
    services = await widget.device.discoverServices();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.device.platformName.isNotEmpty
              ? widget.device.platformName
              : "Device Details",
        ),
      ),
      body: ListView.builder(
        itemCount: services.length,
        itemBuilder: (context, index) {
          final service = services[index];
          return ExpansionTile(
            title: Text("Service: ${service.uuid.str.toUpperCase()}"),
            children: service.characteristics.map((c) {
              return ListTile(
                title: Text("Characteristic: ${c.uuid.str}"),
                subtitle: Column(
                  children: [
                    Text("Value: ${characteristicValues[c.uuid.str] ?? 'N/A'}"),
                    Text("Properties: ${c.properties.toString()}"),
                  ],
                ),
                trailing:
                    c
                        .properties
                        .read // Only show button if the characteristic allows reading
                    ? IconButton(
                        icon: const Icon(Icons.download),
                        onPressed: () => readValue(c),
                      )
                    : null,
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
