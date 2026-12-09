import 'dart:async';
import 'dart:isolate';
import 'dart:math';

/// Pure-Dart background isolate entry point for market price simulation.
void marketSimulationWorkerEntry(Map<String, Object?> payload) {
  final mainPort = payload['mainSendPort'] as SendPort;
  final commandPort = ReceivePort();

  final rawInstruments =
      (payload['instruments'] as List<Object?>?) ?? const <Object?>[];
  final rawIndices =
      (payload['indices'] as List<Object?>?) ?? const <Object?>[];
  final initialTicksPerSec =
      (payload['perStockTicksPerSecond'] as int?) ?? 1;
  final batchIntervalMs = (payload['batchFlushIntervalMs'] as int?) ?? 30;

  final worker = _MarketSimulationWorker(
    mainPort: mainPort,
    commandPort: commandPort,
    rawInstruments: rawInstruments,
    rawIndices: rawIndices,
    perStockTicksPerSecond: initialTicksPerSec,
    batchFlushIntervalMs: batchIntervalMs,
  );

  worker.start();
}

class _SimSymbolState {
  final String symbol;
  final int previousClose;
  final int minBound;
  final int maxBound;
  int currentPrice;
  int sequence = 0;
  String lastPublishedDirection = 'unchanged';
  int lastPublishedPrice;
  int nextTickMicros;

  _SimSymbolState({
    required this.symbol,
    required this.previousClose,
    required this.currentPrice,
    required this.nextTickMicros,
  })  : lastPublishedPrice = currentPrice,
        minBound = max(100, (previousClose * 75) ~/ 100),
        maxBound = max(200, (previousClose * 125) ~/ 100);
}

class _MarketSimulationWorker {
  final SendPort mainPort;
  final ReceivePort commandPort;
  final int batchFlushIntervalMs;

  final Random _random = Random();
  final Stopwatch _clock = Stopwatch();
  final Map<String, _SimSymbolState> _stocks = {};
  final Map<String, _SimSymbolState> _indices = {};
  final Map<String, Map<String, Object?>> _pendingQuotes = {};
  final Map<String, Map<String, Object?>> _pendingIndices = {};

  int _perStockTicksPerSecond;
  int _batchSequence = 0;
  bool _isPaused = false;
  bool _isDisposed = false;

  Timer? _tickTimer;
  Timer? _flushTimer;

  _MarketSimulationWorker({
    required this.mainPort,
    required this.commandPort,
    required List<Object?> rawInstruments,
    required List<Object?> rawIndices,
    required int perStockTicksPerSecond,
    required this.batchFlushIntervalMs,
  }) : _perStockTicksPerSecond = perStockTicksPerSecond.clamp(1, 20) {
    final intervalMicros = _tickIntervalMicros;
    var index = 0;
    for (final entry in rawInstruments) {
      if (entry is! Map) continue;
      final symbol = entry['symbol'] as String?;
      final initial = entry['initialPricePaise'] as int?;
      final prevClose = entry['previousClosePaise'] as int?;
      if (symbol == null || initial == null || prevClose == null) continue;
      final stagger = (intervalMicros * (index + 1)) ~/
          max(1, rawInstruments.length);
      _stocks[symbol] = _SimSymbolState(
        symbol: symbol,
        previousClose: prevClose,
        currentPrice: initial,
        nextTickMicros: stagger,
      );
      index++;
    }

    for (final entry in rawIndices) {
      if (entry is! Map) continue;
      final id = entry['id'] as String?;
      final initial = entry['valueHundredths'] as int?;
      final prevClose = entry['previousCloseHundredths'] as int?;
      if (id == null || initial == null || prevClose == null) continue;
      _indices[id] = _SimSymbolState(
        symbol: id,
        previousClose: prevClose,
        currentPrice: initial,
        nextTickMicros: intervalMicros ~/ 2,
      );
    }
  }

  int get _tickIntervalMicros =>
      max(20000, 1000000 ~/ max(1, _perStockTicksPerSecond));

  void start() {
    commandPort.listen(_handleCommand);
    _clock.start();

    _tickTimer = Timer.periodic(
      const Duration(milliseconds: 25),
      (_) => _onSchedulerTick(),
    );

    _flushTimer = Timer.periodic(
      Duration(milliseconds: batchFlushIntervalMs.clamp(16, 100)),
      (_) => _flushPendingBatch(),
    );

    mainPort.send(<String, Object?>{
      'type': 'ready',
      'commandPort': commandPort.sendPort,
    });
  }

  void _handleCommand(Object? message) {
    if (_isDisposed || message is! Map) return;
    final type = message['type'];

    switch (type) {
      case 'setTickRate':
        final rate = message['perStockTicksPerSecond'];
        if (rate is int && rate >= 1 && rate <= 20) {
          _perStockTicksPerSecond = rate;
          final nowMicros = _clock.elapsedMicroseconds;
          final interval = _tickIntervalMicros;
          var i = 0;
          for (final stock in _stocks.values) {
            stock.nextTickMicros =
                nowMicros + (interval * (i + 1)) ~/ max(1, _stocks.length);
            i++;
          }
          for (final index in _indices.values) {
            index.nextTickMicros = nowMicros + interval;
          }
          _sendAck('setTickRate', true);
        } else {
          _sendAck('setTickRate', false);
        }
      case 'pause':
        _isPaused = true;
        _sendAck('pause', true);
      case 'resume':
        _isPaused = false;
        final nowMicros = _clock.elapsedMicroseconds;
        final interval = _tickIntervalMicros;
        for (final stock in _stocks.values) {
          stock.nextTickMicros = nowMicros + interval;
        }
        for (final index in _indices.values) {
          index.nextTickMicros = nowMicros + interval;
        }
        _sendAck('resume', true);
      case 'requestSnapshot':
        final requestId = message['requestId'];
        mainPort.send(<String, Object?>{
          'type': 'snapshot',
          'requestId': requestId,
          'quotes': _stocks.values.map(_serializeStock).toList(growable: false),
        });
      case 'shutdown':
        _shutdown();
      default:
        mainPort.send(<String, Object?>{
          'type': 'workerError',
          'message': 'Unknown command type: $type',
        });
    }
  }

  void _sendAck(String command, bool success) {
    mainPort.send(<String, Object?>{
      'type': 'ack',
      'command': command,
      'success': success,
    });
  }

  void _onSchedulerTick() {
    if (_isDisposed || _isPaused) return;
    final nowMicros = _clock.elapsedMicroseconds;
    final interval = _tickIntervalMicros;
    final updatedAtMicros = DateTime.now().microsecondsSinceEpoch;

    for (final stock in _stocks.values) {
      var ticks = 0;
      while (nowMicros >= stock.nextTickMicros && ticks < 4) {
        stock.nextTickMicros += interval;
        _stepPrice(stock, maxBasisPoints: 28);
        ticks++;
      }
      if (nowMicros >= stock.nextTickMicros) {
        stock.nextTickMicros = nowMicros + interval;
      }
      if (ticks > 0) {
        _pendingQuotes[stock.symbol] = _serializeStock(
          stock,
          updatedAtMicros: updatedAtMicros,
        );
      }
    }

    for (final index in _indices.values) {
      if (nowMicros >= index.nextTickMicros) {
        index.nextTickMicros = nowMicros + max(interval, 1500000);
        _stepPrice(index, maxBasisPoints: 10);
        _pendingIndices[index.symbol] = <String, Object?>{
          'id': index.symbol,
          'valueHundredths': index.currentPrice,
          'previousCloseHundredths': index.previousClose,
          'sequence': index.sequence,
        };
      }
    }
  }

  void _stepPrice(_SimSymbolState state, {required int maxBasisPoints}) {
    // Small signed basis-point move with mild mean reversion toward previousClose.
    final deltaBps = _random.nextInt(maxBasisPoints * 2 + 1) - maxBasisPoints;
    final rawDelta = (state.currentPrice * deltaBps) ~/ 10000;
    final delta = rawDelta == 0 && deltaBps != 0
        ? (deltaBps > 0 ? 5 : -5)
        : rawDelta;
    final nextPrice =
        (state.currentPrice + delta).clamp(state.minBound, state.maxBound);

    state.currentPrice = nextPrice;
    state.sequence += 1;
  }

  Map<String, Object?> _serializeStock(
    _SimSymbolState state, {
    int? updatedAtMicros,
  }) {
    final direction = state.currentPrice > state.lastPublishedPrice
        ? 'up'
        : state.currentPrice < state.lastPublishedPrice
            ? 'down'
            : 'unchanged';
    state.lastPublishedDirection = direction;

    return <String, Object?>{
      'symbol': state.symbol,
      'lastPricePaise': state.currentPrice,
      'previousClosePaise': state.previousClose,
      'sequence': state.sequence,
      'updatedAtMicros':
          updatedAtMicros ?? DateTime.now().microsecondsSinceEpoch,
      'direction': direction,
    };
  }

  void _flushPendingBatch() {
    if (_isDisposed) return;
    if (_pendingQuotes.isEmpty && _pendingIndices.isEmpty) return;

    _batchSequence += 1;
    final quotes = _pendingQuotes.values.toList(growable: false);
    final indices = _pendingIndices.values.toList(growable: false);

    for (final quote in quotes) {
      final symbol = quote['symbol'] as String?;
      final price = quote['lastPricePaise'] as int?;
      if (symbol != null && price != null) {
        _stocks[symbol]?.lastPublishedPrice = price;
      }
    }

    _pendingQuotes.clear();
    _pendingIndices.clear();

    mainPort.send(<String, Object?>{
      'type': 'quoteBatch',
      'batchSequence': _batchSequence,
      'quotes': quotes,
      'indices': indices,
    });
  }

  void _shutdown() {
    _isDisposed = true;
    _tickTimer?.cancel();
    _flushTimer?.cancel();
    _clock.stop();
    commandPort.close();
  }
}
