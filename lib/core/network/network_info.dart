/// Contract for checking network connection availability.
abstract class NetworkInfo {
  Future<bool> get isConnected;
}
