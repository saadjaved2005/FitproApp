import 'dart:async';

class NetworkConnectivity {
  static final NetworkConnectivity _instance = NetworkConnectivity._internal();
  final _connectionStatusController = StreamController<bool>.broadcast();

  bool _isOnline = true;
  Timer? _checkTimer;

  factory NetworkConnectivity() {
    return _instance;
  }

  NetworkConnectivity._internal();

  Stream<bool> get onConnectivityChanged => _connectionStatusController.stream;
  bool get isOnline => _isOnline;

  void startMonitoring() {
    // Check connectivity every 30 seconds
    _checkTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _checkConnectivity();
    });
    // Initial check
    _checkConnectivity();
  }

  void stopMonitoring() {
    _checkTimer?.cancel();
  }

  Future<void> _checkConnectivity() async {
    try {
      // Simulate connectivity check
      // In production, use actual connectivity package
      final isOnline = await _simulateConnectivityCheck();
      
      if (_isOnline != isOnline) {
        _isOnline = isOnline;
        _connectionStatusController.add(isOnline);
      }
    } catch (e) {
      _isOnline = false;
      _connectionStatusController.add(false);
    }
  }

  Future<bool> _simulateConnectivityCheck() async {
    // In production, replace with actual connectivity check
    await Future.delayed(const Duration(milliseconds: 100));
    return true; // Assume online for demo
  }

  void dispose() {
    _checkTimer?.cancel();
    _connectionStatusController.close();
  }
}
