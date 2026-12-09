/// Configuration for the centralized market-data simulation isolate.
class SimulationConfig {
  final int perStockTicksPerSecond;
  final int batchFlushIntervalMs;

  const SimulationConfig({
    this.perStockTicksPerSecond = 1,
    this.batchFlushIntervalMs = 30,
  });
}
