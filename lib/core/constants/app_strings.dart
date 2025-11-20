/// Application string constants
/// 
/// This file contains all hardcoded strings used throughout the application.
/// In the future, these should be replaced with localization (i18n).
class AppStrings {
  // App Info
  static const String appName = 'Sibarang';
  
  // Auth
  static const String login = 'Masuk';
  static const String register = 'Daftar';
  static const String logout = 'Keluar';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String name = 'Nama';
  static const String forgotPassword = 'Lupa Password?';
  
  // Common
  static const String save = 'Simpan';
  static const String cancel = 'Batal';
  static const String delete = 'Hapus';
  static const String edit = 'Edit';
  static const String add = 'Tambah';
  static const String search = 'Cari';
  static const String close = 'Tutup';
  static const String ok = 'OK';
  static const String retry = 'Coba Lagi';
  static const String loading = 'Memuat...';
  static const String noData = 'Tidak ada data';
  static const String error = 'Terjadi Kesalahan';
  
  // Products
  static const String products = 'Barang';
  static const String product = 'Barang';
  static const String productName = 'Nama Barang';
  static const String sku = 'SKU';
  static const String barcode = 'Barcode';
  static const String category = 'Kategori';
  static const String baseUnit = 'Satuan Dasar';
  static const String initialStock = 'Stok Awal';
  static const String allowDecimal = 'Izinkan Desimal';
  static const String trackExpiry = 'Lacak Tanggal Kadaluwarsa';
  static const String trackBatch = 'Lacak Nomor Batch';
  static const String units = 'Satuan';
  static const String prices = 'Harga';
  static const String addUnit = 'Tambah Satuan';
  static const String addPrice = 'Tambah Harga';
  static const String unitName = 'Nama Satuan';
  static const String conversionFactor = 'Faktor Konversi';
  static const String pricePerUnit = 'Harga per Satuan';
  static const String currentStock = 'Stok Saat Ini';
  
  // Transactions
  static const String transactions = 'Transaksi';
  static const String transaction = 'Transaksi';
  static const String pos = 'Kasir';
  static const String cart = 'Keranjang';
  static const String total = 'Total';
  static const String quantity = 'Kuantitas';
  static const String selectUnit = 'Pilih Satuan';
  static const String enterQuantity = 'Masukkan Kuantitas';
  static const String checkout = 'Checkout';
  static const String completeTransaction = 'Selesaikan Transaksi';
  
  // Stock
  static const String stock = 'Stok';
  static const String stockIn = 'Stok Masuk';
  static const String stockOut = 'Stok Keluar';
  static const String stockMovement = 'Perpindahan Stok';
  static const String expiryDate = 'Tanggal Kadaluwarsa';
  static const String batchNumber = 'Nomor Batch';
  static const String movementDate = 'Tanggal Perpindahan';
  static const String notes = 'Catatan';
  
  // Reports
  static const String reports = 'Laporan';
  static const String stockCard = 'Kartu Stok';
  static const String expiryReport = 'Laporan Kadaluwarsa';
  static const String date = 'Tanggal';
  static const String description = 'Keterangan';
  static const String inQuantity = 'Masuk';
  static const String outQuantity = 'Keluar';
  static const String finalStock = 'Stok Akhir';
  
  // Settings
  static const String settings = 'Pengaturan';
  static const String profile = 'Profil';
  static const String staffPermissions = 'Izin Staff';
  static const String sync = 'Sinkronisasi';
  static const String about = 'Tentang';
  
  // Home
  static const String home = 'Beranda';
  static const String quickActions = 'Aksi Cepat';
  static const String todaySales = 'Penjualan Hari Ini';
  static const String todayProfit = 'Untung Hari Ini';
  static const String lowStock = 'Stok Menipis';
  
  // Errors
  static const String errorGeneric = 'Terjadi kesalahan. Silakan coba lagi.';
  static const String errorNetwork = 'Gagal terhubung ke server. Periksa koneksi internet Anda.';
  static const String errorDatabase = 'Terjadi kesalahan pada database.';
  static const String errorValidation = 'Data yang dimasukkan tidak valid.';
  static const String errorAuth = 'Email atau password salah.';
  static const String errorNotFound = 'Data tidak ditemukan.';
  static const String errorSync = 'Gagal melakukan sinkronisasi.';
  
  // Validation Messages
  static const String validationRequired = 'Field ini wajib diisi';
  static const String validationEmail = 'Format email tidak valid';
  static const String validationPassword = 'Password minimal 6 karakter';
  static const String validationNumber = 'Harus berupa angka';
  static const String validationPositive = 'Harus lebih dari 0';
  static const String validationPrice = 'Harga tidak valid';
  static const String validationQuantity = 'Kuantitas tidak valid';
  
  // Success Messages
  static const String successSaved = 'Data berhasil disimpan';
  static const String successDeleted = 'Data berhasil dihapus';
  static const String successSynced = 'Data berhasil disinkronkan';
  static const String successTransaction = 'Transaksi berhasil';
  
  // Confirmations
  static const String confirmDelete = 'Apakah Anda yakin ingin menghapus data ini?';
  static const String confirmLogout = 'Apakah Anda yakin ingin keluar?';
  static const String confirmCancel = 'Apakah Anda yakin ingin membatalkan?';
}

