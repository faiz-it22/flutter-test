import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_application_1/database/database.dart';
import 'device_details_page.dart';

class DevicesPage extends StatefulWidget {
  @override
  State<DevicesPage> createState() => _DevicesPageState();
}

class _DevicesPageState extends State<DevicesPage> {
  @override
  void initState() {
    super.initState();
    // This is where we will trigger the scan!
    _startScan();
  }

  @override
  Widget build(BuildContext context) {
    final database = context.watch<AppDatabase>();

    Stream<List<Device>> devices = database.getDevices();
    return Scaffold(
      appBar: AppBar(
        actions: [
          // 1. The Clear Button
          IconButton(
            icon: Icon(Icons.delete_sweep, color: Colors.red),
            onPressed: () async {
              // Access the database and call our new clear function
              await context.read<AppDatabase>().clearDevices();

              // Optional: Show a little snackbar to confirm
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("Database Cleared")));
            },
            tooltip: 'Clear Database',
          ),

          // 2. The Rescan Button
          IconButton(
            icon: StreamBuilder<bool>(
              stream: FlutterBluePlus.isScanning,
              builder: (context, snapshot) {
                bool isScanning = snapshot.data ?? false;
                return IconButton(
                  icon: isScanning
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : Icon(Icons.refresh),
                  onPressed: isScanning ? null : () => _startScan(),
                );
              },
            ),
            onPressed: () {
              // This triggers our scanning logic again
              _startScan();
            },
            tooltip: 'Scan for Devices',
          ),
          StreamBuilder<BluetoothAdapterState>(
            stream: FlutterBluePlus.adapterState,
            initialData: BluetoothAdapterState.unknown,
            builder: (context, snapshot){
              final state= snapshot.data;

              if(state == BluetoothAdapterState.on){
                return Text('Bluetooth on');
              }else {
                return Text('Bluetooth off');
              }
            },
          )
        ],
      ),
      body: StreamBuilder<List<Device>>(
        stream: database.getDevices(),
        builder: (context, snapshot) {
          final devices = snapshot.data ?? [];
          if (snapshot.hasData) {
            // TODO: Return your ListView here using 'devices'
            return ListView.builder(
              itemCount: devices.length,
              itemBuilder: (context, index) {
                final device = devices[index];
                return ListTile(
                  title: Text(device.name ?? 'Unknown Device'),
                  leading: Icon(Icons.bluetooth),
                  subtitle: Text(device.signalStrength.toString() + device.id),
                  trailing: ElevatedButton(
                    onPressed: () => _connectToDevice(device),
                    child: const Text('Connect'),
                  ),
                );
              },
            );
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            return Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.black,
              ),
            );
          }
        },
      ),
    );
  }

  void _startScan() async {
    // 1. Check if Bluetooth is actually ON
    if (await FlutterBluePlus.adapterState.first != BluetoothAdapterState.on) {
      print("DEBUG: Bluetooth is turned off on the phone.");
      return;
    }

    // 2. Start the scan inside a try/catch to catch the specific crash error
    try {
      print("DEBUG: Attempting to start scan...");
      await FlutterBluePlus.startScan(
        timeout: Duration(seconds: 15),
        androidUsesFineLocation: true, // Specific for Android
      );
      print("DEBUG: Scan started successfully!");

      FlutterBluePlus.scanResults.listen((results) {
        if (!mounted) return;
        print("DEBUG: Found ${results.length} devices!");

        for (ScanResult r in results) {
          final deviceId = r.device.remoteId.str;
          final deviceName = r.advertisementData.advName;
          final signalStrength = r.rssi;
          context.read<AppDatabase>().addDevice(
            DevicesCompanion.insert(
              id: deviceId,
              name: Value(deviceName.isNotEmpty ? deviceName : null),
              lastSeen: DateTime.now(),
              signalStrength: Value(signalStrength),
            ),
          );
        }
      });
    } catch (e) {
      print("DEBUG: The crash happened here! Error: $e");
    }
  }

  void _connectToDevice(Device deviceRecord) async {
    BluetoothDevice device = BluetoothDevice.fromId(deviceRecord.id);

    try {
      // No 'license' parameter needed in official versions
      await device.connect();

      print("Connected to ${device.remoteId}");

      // Discover services after connecting
      List<BluetoothService> services = await device.discoverServices();

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                DeviceDetailsPage(device: device, services: services),
          ),
        );
      }
    } catch (e) {
      print("Connection Error: $e");
    }
  }
}
