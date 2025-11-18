# Sibarang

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

## License

[Add your license here]
