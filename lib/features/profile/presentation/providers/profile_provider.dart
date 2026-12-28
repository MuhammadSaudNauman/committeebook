import 'package:committeebook/features/auth/presentation/providers/auth_provider.dart';
import 'package:committeebook/features/committee/presentation/providers/committee_provider.dart';
import 'package:committeebook/features/payment/presentation/providers/payment_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/profile_stats.dart';
import '../../domain/usecases/get_profile_stats.dart';

final getProfileStatsProvider = Provider((ref) => GetProfileStats(
      ref.read(committeeRepoProvider),
      ref.read(paymentRepoProvider),
    ));

// autoDispose: numbers are calculated again every time the screen opens
final profileStatsProvider =
    FutureProvider.autoDispose<ProfileStats>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return const ProfileStats(
      committees: 0,
      members: 0,
      collected: 0,
      waiting: 0,
      disputed: 0,
      myPaid: 0,
      myDue: 0,
      history: [],
    );
  }
  return ref.read(getProfileStatsProvider)(user);
});
