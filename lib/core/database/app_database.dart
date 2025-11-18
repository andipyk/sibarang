import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../config/app_config.dart';

part 'app_database.g.dart';

// Users Table
class Users extends Table {
  TextColumn get id => text()();
  TextColumn get email => text()();
  TextColumn get name => text()();
  TextColumn get role => text()(); // 'owner' or 'staff'
  TextColumn get phoneNumber => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Products Table
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get sku => text().nullable()();
  TextColumn get barcode => text().nullable()();
  TextColumn get category => text().nullable()();
  TextColumn get baseUnit => text()(); // Satuan dasar
  RealColumn get initialStock => real()(); // Stok awal
  BoolColumn get allowDecimal => boolean()();
  BoolColumn get trackExpiry => boolean()();
  BoolColumn get trackBatch => boolean()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Product Units Table (Konversi satuan)
class ProductUnits extends Table {
  TextColumn get id => text()();
  TextColumn get productId => text()();
  TextColumn get name => text()(); // Nama satuan (Roll, Lusin, dll)
  RealColumn get conversionFactor => real()(); // Faktor konversi ke satuan dasar

  @override
  Set<Column> get primaryKey => {id};
}

// Product Prices Table
class ProductPrices extends Table {
  TextColumn get id => text()();
  TextColumn get productId => text()();
  TextColumn get unitName => text()(); // Nama satuan
  RealColumn get price => real()(); // Harga jual

  @override
  Set<Column> get primaryKey => {id};
}

// Stock Movements Table
class StockMovements extends Table {
  TextColumn get id => text()();
  TextColumn get productId => text()();
  TextColumn get type => text()(); // 'in', 'out', 'adjustment'
  RealColumn get quantity => real()(); // Dalam satuan dasar
  TextColumn get unitName => text()(); // Satuan yang digunakan saat input
  RealColumn get conversionFactor => real()(); // Faktor konversi
  TextColumn get referenceId => text().nullable()(); // ID transaksi
  TextColumn get notes => text().nullable()();
  DateTimeColumn get expiryDate => dateTime().nullable()();
  TextColumn get batchNumber => text().nullable()();
  DateTimeColumn get movementDate => dateTime()();
  TextColumn get userId => text()();
  DateTimeColumn get createdAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Transactions Table
class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  DateTimeColumn get transactionDate => dateTime()();
  TextColumn get status => text()(); // 'pending', 'completed', 'cancelled'
  RealColumn get totalAmount => real()();
  TextColumn get syncStatus => text()(); // 'synced', 'pending', 'failed'
  TextColumn get notes => text().nullable()();
  DateTimeColumn get syncedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Transaction Items Table
class TransactionItems extends Table {
  TextColumn get id => text()();
  TextColumn get transactionId => text()();
  TextColumn get productId => text()();
  TextColumn get productName => text()();
  TextColumn get unitName => text()(); // Satuan yang digunakan
  RealColumn get quantity => real()(); // Kuantitas dalam satuan yang dipilih
  RealColumn get pricePerUnit => real()(); // Harga per satuan
  RealColumn get totalPrice => real()(); // quantity * pricePerUnit
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Sync Queue Table (untuk offline transactions)
class SyncQueue extends Table {
  TextColumn get id => text()();
  TextColumn get entityType => text()(); // 'transaction', 'stock_movement'
  TextColumn get entityId => text()();
  TextColumn get action => text()(); // 'create', 'update', 'delete'
  TextColumn get data => text()(); // JSON data
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastRetryAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Staff Permissions Table
class StaffPermissions extends Table {
  TextColumn get id => text()();
  TextColumn get staffId => text()();
  BoolColumn get canEditPrice => boolean().withDefault(const Constant(false))();
  BoolColumn get canViewReports => boolean().withDefault(const Constant(false))();
  BoolColumn get canStockIn => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  Users,
  Products,
  ProductUnits,
  ProductPrices,
  StockMovements,
  Transactions,
  TransactionItems,
  SyncQueue,
  StaffPermissions,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle migrations here
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, AppConfig.databaseName));
    return NativeDatabase(file);
  });
}

