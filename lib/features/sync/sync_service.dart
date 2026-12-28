import 'package:committeebook/core/network/connectivity_service.dart';
import 'package:flutter/foundation.dart';

import '../auth/domain/entities/app_user.dart';
import '../committee/data/datasources/committee_local_source.dart';
import '../committee/data/datasources/committee_remote_source.dart';
import '../committee/data/models/committee_model.dart';
import '../committee/data/models/member_model.dart';
import '../payment/data/datasources/payment_local_source.dart';
import '../payment/data/datasources/payment_remote_source.dart';
import 'conflict_resolver.dart';

// keeps local (sqlite) and online (firestore) data equal
class SyncService {
  final cl = CommitteeLocalSource();
  final cr = CommitteeRemoteSource();
  final pl = PaymentLocalSource();
  final pr = PaymentRemoteSource();
  final net = ConnectivityService();
  final resolver = ConflictResolver();

  bool busy = false;

  // true: synced, false: no internet or an error happened
  Future<bool> sync(AppUser user) async {
    if (busy) return false;
    if (!await net.isOnline()) return false;

    busy = true;
    try {
      await uploadCommitteesAndMembers();
      await download(user);
      await uploadPayments();
      return true;
    } catch (e) {
      debugPrint('sync failed: $e');
      return false;
    } finally {
      busy = false;
    }
  }

  // step 1: upload committees/members that exist only on the phone
  Future<void> uploadCommitteesAndMembers() async {
    for (final c in await cl.getUnsyncedCommittees()) {
      await cr.saveCommittee(c);
      await cl.saveCommittee(CommitteeModel.fromEntity(c, isSynced: true));
    }
    for (final m in await cl.getUnsyncedMembers()) {
      await cr.saveMember(m);
      await cl.saveMember(MemberModel.fromEntity(m, isSynced: true));
    }
  }

  // step 2: download my committees, members and payments from firestore
  Future<void> download(AppUser user) async {
    final ids = await cr.myCommitteeIds(user.id, user.phone);
    if (ids.isEmpty) return;

    for (final c in await cr.getCommittees(ids)) {
      await cl.saveCommittee(c);
    }
    for (final m in await cr.getMembers(ids)) {
      await cl.saveMember(m);
    }

    for (final remote in await pr.getPayments(ids)) {
      final local = await pl.getPayment(remote.id);

      if (local == null || local.isSynced) {
        // nothing new locally, just keep the online one
        await pl.save(remote);
      } else {
        // changed on both sides: the conflict resolver decides
        await pl.save(resolver.resolve(local, remote));
      }
    }
  }

  // step 3: upload payments that are not uploaded yet
  Future<void> uploadPayments() async {
    for (final p in await pl.getUnsynced()) {
      await pr.save(p);
      await pl.save(p.copyWith(isSynced: true));
    }
  }
}
