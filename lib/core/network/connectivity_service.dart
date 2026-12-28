import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final conn = Connectivity();

  bool hasnet(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }

  Future<bool> isOnline() async {
    final results = await conn.checkConnectivity();
    return hasnet(results);
  }

  Stream<bool> onlineStream() {
    return conn.onConnectivityChanged.map((results) => hasnet(results));
  }
}
