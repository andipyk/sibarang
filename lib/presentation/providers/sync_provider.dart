import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/sync_service.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../data/repositories/product_repository.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../providers/transaction_provider.dart';

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    ref.read(transactionRepositoryProvider),
    ref.read(productRepositoryProvider),
    ref.read(connectivityProvider),
  );
});

final isOnlineProvider = StreamProvider<bool>((ref) {
  final syncService = ref.read(syncServiceProvider);
  return syncService.connectivityStream();
});

final syncStatusProvider = StateProvider<String>((ref) => 'idle'); // 'idle', 'syncing', 'success', 'error'

