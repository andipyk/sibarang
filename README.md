# Sibarang

> **Bahasa Indonesia** | [English](#english)

Aplikasi manajemen stok dan POS (Point of Sale) dengan fitur offline-first untuk bisnis retail dan toko. Aplikasi ini menggunakan filosofi "Satuan Dasar" dimana semua stok disimpan dalam satuan terkecil (Pcs, Meter, Gram), dengan dukungan konversi satuan dan fitur manajemen stok yang lengkap.

## Fitur Utama

- **Point of Sale (POS)**: Sistem kasir dengan dukungan offline, scan barcode, dan edit harga
- **Manajemen Barang**: CRUD produk dengan satuan dasar dan konversi satuan (1 tingkat)
- **Manajemen Stok**: Stok masuk/keluar dengan tracking batch dan tanggal kadaluwarsa (opsional)
- **Laporan**: Kartu stok dan laporan stok kadaluwarsa
- **Offline-First**: Semua operasi dapat dilakukan offline, dengan sinkronisasi otomatis saat online
- **Role-based Access**: Sistem peran Owner dan Staff dengan pengaturan hak akses yang fleksibel
- **Dukungan Desimal**: Per-barang setting untuk mengizinkan kuantitas desimal (mis: 1.5 meter)

## Tech Stack

- **Framework**: Flutter
- **Database Lokal**: Drift (Moor) untuk offline support
- **State Management**: Riverpod
- **Authentication**: Email/Password
- **Barcode Scanner**: mobile_scanner atau ml_kit
- **Backend**: REST API (mock untuk development)

## Konsep Utama

### Satuan Dasar (Base Unit)

Semua stok disimpan dalam satuan terkecil (Pcs, Meter, Gram). Penjualan dalam satuan lain (mis: Lusin, Roll) akan dikonversi secara otomatis oleh sistem ke satuan dasar.

**Contoh:**
- Barang: Kabel NYM
- Satuan Dasar: Meter
- Stok: 100 Meter
- Konversi: 1 Roll = 25 Meter
- Penjualan: 1 Roll → Sistem mengurangi 25 Meter dari stok

### Dukungan Desimal

Setiap barang dapat dikonfigurasi untuk mengizinkan kuantitas desimal. Jika diizinkan, pengguna dapat memasukkan nilai seperti 1.5 meter atau 0.5 kg di POS.

### Offline-First Architecture

Aplikasi dirancang untuk bekerja tanpa koneksi internet:
- Semua data disimpan di database lokal (Drift)
- Transaksi disimpan lokal dan diantrikan untuk sinkronisasi
- Sinkronisasi otomatis saat koneksi kembali
- Indikator status koneksi di UI

### Role-based Access Control

- **Owner**: Akses penuh ke semua fitur
- **Staff**: Akses terbatas sesuai permission yang diatur oleh Owner
  - Dashboard Staff menyembunyikan Omset dan Untung
  - Permission dapat diatur untuk: ubah harga di POS, lihat laporan, stok masuk

## Struktur Project

```
lib/
├── main.dart
├── core/
│   ├── config/          # Konfigurasi aplikasi
│   ├── database/        # Schema database Drift
│   ├── models/          # Data models
│   └── utils/           # Utilities (formatter, dll)
├── data/
│   ├── repositories/    # Business logic layer
│   └── datasources/     # Data sources (local & remote)
├── presentation/
│   ├── providers/       # Riverpod providers
│   ├── screens/         # UI screens
│   └── widgets/         # Reusable widgets
└── services/            # Services (sync, barcode)
```

## Getting Started

### Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK
- Android Studio / VS Code dengan Flutter extensions
- Untuk iOS: Xcode (macOS only)

### Installation

1. Clone repository:
```bash
git clone <repository-url>
cd sibarang
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Development Setup

1. Update `pubspec.yaml` dengan dependencies yang diperlukan (lihat Development Plan)
2. Setup database schema di `lib/core/database/app_database.dart`
3. Konfigurasi API endpoint di `lib/core/config/api_config.dart`

## Development Phases

Proyek ini dikembangkan dalam 8 fase:

1. **Phase 1**: Project Setup & Core Infrastructure
2. **Phase 2**: Authentication & User Management
3. **Phase 3**: Product Management
4. **Phase 4**: POS/Cashier System
5. **Phase 5**: Stock Management
6. **Phase 6**: Reporting
7. **Phase 7**: Offline Sync & UI Polish
8. **Phase 8**: Testing & Refinement

Untuk detail lengkap implementasi, lihat [Development Plan](.cursor/plans/sibarang-app-development-plan-58ca15a9.plan.md).

## Key Implementation Details

1. **Satuan Dasar**: Semua stok disimpan dalam base unit, konversi hanya untuk display/harga
2. **Decimal Support**: Per-product setting, mempengaruhi input quantity di POS
3. **Offline First**: Semua operasi save ke local dulu, sync background
4. **Role-based Access**: Owner vs Staff dengan permission system
5. **Expiry/Batch**: Optional per product, wajib diisi saat stock in jika enabled

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Drift Documentation](https://drift.simonbinder.eu/)
- [Riverpod Documentation](https://riverpod.dev/)
- [Flutter Cookbook](https://docs.flutter.dev/cookbook)

---

# English

Stock management and POS (Point of Sale) application with offline-first features for retail businesses and stores. This application uses the "Base Unit" philosophy where all stock is stored in the smallest unit (Pcs, Meter, Gram), with unit conversion support and comprehensive stock management features.

## Main Features

- **Point of Sale (POS)**: Cashier system with offline support, barcode scanning, and price editing
- **Product Management**: Product CRUD with base units and unit conversion (1 level)
- **Stock Management**: Stock in/out with optional batch and expiry date tracking
- **Reports**: Stock card and expiry stock reports
- **Offline-First**: All operations can be performed offline, with automatic synchronization when online
- **Role-based Access**: Owner and Staff role system with flexible access control settings
- **Decimal Support**: Per-product setting to allow decimal quantities (e.g., 1.5 meters)

## Tech Stack

- **Framework**: Flutter
- **Local Database**: Drift (Moor) for offline support
- **State Management**: Riverpod
- **Authentication**: Email/Password
- **Barcode Scanner**: mobile_scanner or ml_kit
- **Backend**: REST API (mock for development)

## Key Concepts

### Base Unit

All stock is stored in the smallest unit (Pcs, Meter, Gram). Sales in other units (e.g., Dozen, Roll) will be automatically converted by the system to the base unit.

**Example:**
- Product: NYM Cable
- Base Unit: Meter
- Stock: 100 Meters
- Conversion: 1 Roll = 25 Meters
- Sale: 1 Roll → System reduces 25 Meters from stock

### Decimal Support

Each product can be configured to allow decimal quantities. If enabled, users can enter values like 1.5 meters or 0.5 kg in POS.

### Offline-First Architecture

The application is designed to work without internet connection:
- All data is stored in local database (Drift)
- Transactions are stored locally and queued for synchronization
- Automatic synchronization when connection is restored
- Connection status indicator in UI

### Role-based Access Control

- **Owner**: Full access to all features
- **Staff**: Limited access according to permissions set by Owner
  - Staff dashboard hides Revenue and Profit
  - Permissions can be set for: edit price in POS, view reports, stock in

## Project Structure

```
lib/
├── main.dart
├── core/
│   ├── config/          # Application configuration
│   ├── database/        # Drift database schema
│   ├── models/          # Data models
│   └── utils/           # Utilities (formatter, etc)
├── data/
│   ├── repositories/    # Business logic layer
│   └── datasources/     # Data sources (local & remote)
├── presentation/
│   ├── providers/       # Riverpod providers
│   ├── screens/         # UI screens
│   └── widgets/         # Reusable widgets
└── services/            # Services (sync, barcode)
```

## Getting Started

### Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- For iOS: Xcode (macOS only)

### Installation

1. Clone repository:
```bash
git clone <repository-url>
cd sibarang
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Development Setup

1. Update `pubspec.yaml` with required dependencies (see Development Plan)
2. Setup database schema in `lib/core/database/app_database.dart`
3. Configure API endpoint in `lib/core/config/api_config.dart`

## Development Phases

This project is developed in 8 phases:

1. **Phase 1**: Project Setup & Core Infrastructure
2. **Phase 2**: Authentication & User Management
3. **Phase 3**: Product Management
4. **Phase 4**: POS/Cashier System
5. **Phase 5**: Stock Management
6. **Phase 6**: Reporting
7. **Phase 7**: Offline Sync & UI Polish
8. **Phase 8**: Testing & Refinement

For complete implementation details, see [Development Plan](.cursor/plans/sibarang-app-development-plan-58ca15a9.plan.md).

## Key Implementation Details

1. **Base Unit**: All stock is stored in base unit, conversion only for display/price
2. **Decimal Support**: Per-product setting, affects quantity input in POS
3. **Offline First**: All operations save to local first, background sync
4. **Role-based Access**: Owner vs Staff with permission system
5. **Expiry/Batch**: Optional per product, required when stock in if enabled

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Drift Documentation](https://drift.simonbinder.eu/)
- [Riverpod Documentation](https://riverpod.dev/)
- [Flutter Cookbook](https://docs.flutter.dev/cookbook)

---

## License

MIT License

Copyright (c) 2024 Sibarang

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
