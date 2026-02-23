import 'package:drift/drift.dart';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
part 'database.g.dart';

// 1. Define the table
class Devices extends Table {
  // 'id' will be our primary key (like a MAC address)
  TextColumn get id => text()();

  // The device name might be missing, so we make it nullable
  TextColumn get name => text().nullable()();

  DateTimeColumn get lastSeen => dateTime()();

  // Signal strength is usually an integer (RSSI, e.g., -75)
  IntColumn get signalStrength => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// 2. Define the Database class
@DriftDatabase(tables: [Devices])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  Future<int> addDevice(DevicesCompanion entry) {
    return into(devices).insert(entry, mode: InsertMode.insertOrReplace);
  }

  Stream<List<Device>> getDevices() {
    return select(devices).watch();
  }

  Future<void> clearDevices() => delete(devices).go();
}

// 3. Open the connection
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    // Get the device's specific folder (Sandbox)
    final dbFolder = await getApplicationDocumentsDirectory();
    // Combine folder path + filename
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    // Open the database
    return NativeDatabase.createInBackground(file);
  });
}
