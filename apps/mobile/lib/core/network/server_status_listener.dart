/// Receives health signals from the HTTP layer.
abstract interface class ServerStatusListener {
  /// A request has been pending longer than the slow threshold, or is
  /// being retried.
  void serverSlow();

  /// A response arrived.
  void serverHealthy();

  /// Retries were exhausted for a network/timeout/5xx error.
  void serverUnreachable();
}
