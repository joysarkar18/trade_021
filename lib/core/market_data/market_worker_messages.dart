/// Lifecycle status of the background market simulation isolate.
enum MarketFeedStatus {
  stopped,
  starting,
  running,
  paused,
  error,
}

/// Sendable startup payload passed to the background isolate.
class MarketWorkerBootstrapPayload {
  const MarketWorkerBootstrapPayload._();

  static Map<String, Object?> build({
    required Object mainSendPort,
    required List<Map<String, Object?>> instruments,
    required List<Map<String, Object?>> indices,
    required int perStockTicksPerSecond,
    required int batchFlushIntervalMs,
  }) {
    return <String, Object?>{
      'mainSendPort': mainSendPort,
      'instruments': instruments,
      'indices': indices,
      'perStockTicksPerSecond': perStockTicksPerSecond,
      'batchFlushIntervalMs': batchFlushIntervalMs,
    };
  }
}
