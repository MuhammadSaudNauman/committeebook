import 'package:committeebook/core/utils/snack.dart';
import 'package:committeebook/features/auth/presentation/providers/auth_provider.dart';
import 'package:committeebook/features/profile/presentation/screens/profile_screen.dart';
import 'package:committeebook/features/sync/sync_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/committee_provider.dart';
import '../widgets/committee_card.dart';
import 'committee_detail_screen.dart';
import 'create_committee_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool syncing = false;

  @override
  void initState() {
    super.initState();
    // try one sync when the screen opens
    Future.microtask(dosync);
  }

  Future<void> dosync({bool show = false}) async {
    if (syncing) return;
    setState(() => syncing = true);

    final ok = await ref.read(syncProvider).run();

    if (!mounted) return;
    setState(() => syncing = false);
    if (show) snack(context, ok ? 'sync complete' : 'no internet or sync failed');
  }

  Future<void> logout() async {
    await ref.read(logoutProvider)();
    ref.read(currentUserProvider.notifier).state = null;
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox();

    final committees = ref.watch(committeesProvider);
    final online = ref.watch(connectivityProvider).value ?? false;

    // auto sync when internet comes back
    ref.listen<AsyncValue<bool>>(connectivityProvider, (prev, next) {
      if (next.value == true) dosync();
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, ${user.name}'),
        actions: [
          Icon(online ? Icons.cloud_done : Icons.cloud_off),
          IconButton(
            icon: syncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
            onPressed: () => dosync(show: true),
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          IconButton(icon: const Icon(Icons.logout), onPressed: logout),
        ],
      ),
      body: committees.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('error: $e')),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Text(user.isorganizer
                  ? 'no committees yet, tap +'
                  : 'you are not added to any committee yet'),
            );
          }
          // pull down to sync
          return RefreshIndicator(
            onRefresh: () => dosync(show: true),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(8),
              itemCount: list.length,
              itemBuilder: (context, i) {
                return CommitteeCard(
                  committee: list[i],
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CommitteeDetailScreen(committee: list[i]),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: user.isorganizer
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateCommitteeScreen()),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
