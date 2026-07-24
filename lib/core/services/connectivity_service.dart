import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:rxdart/rxdart.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  // İnternet durumunu yayınlayan ve son değeri hatırlayan akış
  final BehaviorSubject<bool> _connectionStatus = BehaviorSubject<bool>.seeded(true);

  // Dışarıya sadece dinlenebilir akış sun
  Stream<bool> get connectionStream => _connectionStatus.stream;

  // Anlık "şu an bağlı mı?" değeri (tek seferlik soru için)
  bool get isConnected => _connectionStatus.value;

  ConnectivityService() {
    // Servis yaratılınca dinlemeye başla
    _connectivity.onConnectivityChanged.listen((results) {
      final connected = !results.contains(ConnectivityResult.none);
      _connectionStatus.add(connected);
    });
  }

  void dispose() {
    _connectionStatus.close();
  }
}