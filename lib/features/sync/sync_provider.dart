import 'package:committeebook/core/network/connectivity_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/presentation/providers/auth_provider.dart';
import '../committee/presentation/providers/committee_provider.dart';
import '../payment/presentation/providers/payment_provider.dart';
import 'sync_service.dart';

final syncServiceProvider = Provider((ref) => SyncService());

// true when online, false when offline
final connectivityProvider = StreamProvider<bool>((ref) async* {
  final net = ConnectivityService();
  yield await net.isOnline(); // current state first, then every change
  yield* net.onlineStream();
});

// to run sync from screens: ref.read(syncProvider).run()
final syncProvider = Provider((ref) => SyncController(ref));

class SyncController {
  final Ref ref;

  SyncController(this.ref);

  Future<bool> run() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return false;

    final ok = await ref.read(syncServiceProvider).sync(user);

    // refresh so screens show the new data after sync
    ref.invalidate(committeesProvider);
    ref.invalidate(membersProvider);
    ref.invalidate(paymentsProvider);
    return ok;
  }
}
