import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'market_data_repository.dart';
import 'market_simulation_worker.dart';
import 'market_worker_messages.dart';
import 'simulation_config.dart';
import 'stock_quote.dart';

/// Main-isolate lifecycle manager and message bridge for the single
/// long-lived market simulation isolate.
class MarketDataService {
  final InstrumentCatalog catalog;
  final MarketDataRepository repository;

  final ValueNotifier<MarketFeedStatus> status =
      ValueNotifier<MarketFeedStatus>(MarketFeedStatus.stopped);
  final ValueNotifier<int> batchesReceived = ValueNotifier<int>(0);
  final ValueNotifier<int> updatesApplied = ValueNotifier<int>(0);

  Isolate? _workerIsolate;
  ReceivePort? _mainReceivePort;
  ReceivePort? _errorPort;
  ReceivePort? _exitPort;
  SendPort? _workerCommandPort;
  StreamSubscription<Object?>? _portSubscription;
  final List<Map<String, Object?>> _pendingCommands = [];

  int _lastBatchSequence = 0;
  int _currentTickRate = 1;
  DateTime? _lastErrorLogAt;
  bool _isDisposed = false;

  int get currentTickRate => _currentTickRate;

  MarketDataService({
    required this.catalog,
    required this.repository,
  });

  Future<void> start({
    SimulationConfig config = const SimulationConfig(),
  }) async {
    if (_isDisposed) return;
    if (_workerIsolate != null) return;
    _currentTickRate = config.perStockTicksPerSecond;

    status.value = MarketFeedStatus.starting;
    _mainReceivePort = ReceivePort();
    _errorPort = ReceivePort();
    _exitPort = ReceivePort();

    _portSubscription = _mainReceivePort!.listen(_onWorkerMessage);
    _errorPort!.listen((error) {
      _logRateLimited('Market worker isolate error: $error');
      status.value = MarketFeedStatus.error;
    });
    _exitPort!.listen((_) {
      if (!_isDisposed && status.value != MarketFeedStatus.stopped) {
        status.value = MarketFeedStatus.error;
      }
    });

    final payload = MarketWorkerBootstrapPayload.build(
      mainSendPort: _mainReceivePort!.sendPort,
      instruments: catalog.all
          .map(
            (instrument) => <String, Object?>{
              'symbol': instrument.symbol,
              'initialPricePaise': instrument.initialPricePaise,
              'previousClosePaise': instrument.previousClosePaise,
            },
          )
          .toList(growable: false),
      indices: repository
          .initialIndexSeeds()
          .map(
            (index) => <String, Object?>{
              'id': index.id,
              'valueHundredths': index.valueHundredths,
              'previousCloseHundredths': index.previousCloseHundredths,
            },
          )
          .toList(growable: false),
      perStockTicksPerSecond: config.perStockTicksPerSecond,
      batchFlushIntervalMs: config.batchFlushIntervalMs,
    );

    _workerIsolate = await Isolate.spawn<Map<String, Object?>>(
      marketSimulationWorkerEntry,
      payload,
      onError: _errorPort!.sendPort,
      onExit: _exitPort!.sendPort,
      debugName: '021TradeMarketWorker',
    );
  }

  void setTickRate(int perStockTicksPerSecond) {
    _currentTickRate = perStockTicksPerSecond;
    _sendCommand(<String, Object?>{
      'type': 'setTickRate',
      'perStockTicksPerSecond': perStockTicksPerSecond,
    });
  }

  void pause() {
    _sendCommand(const <String, Object?>{'type': 'pause'});
    if (status.value == MarketFeedStatus.running) {
      status.value = MarketFeedStatus.paused;
    }
  }

  void resume() {
    _sendCommand(const <String, Object?>{'type': 'resume'});
    if (status.value == MarketFeedStatus.paused) {
      status.value = MarketFeedStatus.running;
    }
  }

  void _sendCommand(Map<String, Object?> command) {
    if (_isDisposed) return;
    final port = _workerCommandPort;
    if (port == null) {
      _pendingCommands.add(command);
      return;
    }
    port.send(command);
  }

  void _onWorkerMessage(Object? message) {
    if (_isDisposed || message is! Map) return;
    final type = message['type'];

    switch (type) {
      case 'ready':
        final commandPort = message['commandPort'];
        if (commandPort is SendPort) {
          _workerCommandPort = commandPort;
          status.value = MarketFeedStatus.running;
          for (final command in _pendingCommands) {
            commandPort.send(command);
          }
          _pendingCommands.clear();
        }
      case 'quoteBatch':
        _handleQuoteBatch(message);
      case 'workerError':
        _logRateLimited('Worker error: ${message['message']}');
      case 'ack':
        break;
      default:
        _logRateLimited('Ignored unknown worker message type: $type');
    }
  }

  void _handleQuoteBatch(Map<Object?, Object?> message) {
    final batchSequence = message['batchSequence'];
    if (batchSequence is int && batchSequence <= _lastBatchSequence) {
      return;
    }
    if (batchSequence is int) {
      _lastBatchSequence = batchSequence;
    }

    final rawQuotes = message['quotes'];
    final stockUpdates = <StockQuote>[];
    if (rawQuotes is List) {
      for (final item in rawQuotes) {
        if (item is! Map) continue;
        final symbol = item['symbol'];
        final price = item['lastPricePaise'];
        final prevClose = item['previousClosePaise'];
        final sequence = item['sequence'];
        final updatedMicros = item['updatedAtMicros'];
        final dirString = item['direction'];

        if (symbol is! String || !catalog.contains(symbol)) continue;
        if (price is! int || price <= 0) continue;
        if (prevClose is! int || prevClose <= 0) continue;
        if (sequence is! int) continue;

        final direction = switch (dirString) {
          'up' => PriceDirection.up,
          'down' => PriceDirection.down,
          _ => PriceDirection.unchanged,
        };

        stockUpdates.add(
          StockQuote(
            symbol: symbol,
            lastPricePaise: price,
            previousClosePaise: prevClose,
            sequence: sequence,
            updatedAt: updatedMicros is int
                ? DateTime.fromMicrosecondsSinceEpoch(updatedMicros)
                : DateTime.now(),
            direction: direction,
            recentPricesPaise: const [],
          ),
        );
      }
    }

    final rawIndices = message['indices'];
    final indexUpdates = <MarketIndexQuote>[];
    if (rawIndices is List) {
      for (final item in rawIndices) {
        if (item is! Map) continue;
        final id = item['id'];
        final value = item['valueHundredths'];
        final prevClose = item['previousCloseHundredths'];
        final sequence = item['sequence'];
        if (id is! String ||
            value is! int ||
            value <= 0 ||
            prevClose is! int ||
            sequence is! int) {
          continue;
        }
        final label = id == 'NIFTY50' ? 'NIFTY 50' : id;
        indexUpdates.add(
          MarketIndexQuote(
            id: id,
            label: label,
            valueHundredths: value,
            previousCloseHundredths: prevClose,
            sequence: sequence,
          ),
        );
      }
    }

    final applied = repository.applyBatch(
      stockUpdates: stockUpdates,
      indexUpdates: indexUpdates,
    );
    batchesReceived.value += 1;
    updatesApplied.value += applied;
  }

  void _logRateLimited(String message) {
    final now = DateTime.now();
    if (_lastErrorLogAt != null &&
        now.difference(_lastErrorLogAt!) < const Duration(seconds: 2)) {
      return;
    }
    _lastErrorLogAt = now;
    debugPrint(message);
  }

  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    status.value = MarketFeedStatus.stopped;

    _workerCommandPort?.send(const <String, Object?>{'type': 'shutdown'});
    _workerCommandPort = null;
    _pendingCommands.clear();

    await _portSubscription?.cancel();
    _mainReceivePort?.close();
    _errorPort?.close();
    _exitPort?.close();

    _workerIsolate?.kill(priority: Isolate.immediate);
    _workerIsolate = null;

    status.dispose();
    batchesReceived.dispose();
    updatesApplied.dispose();
  }
}
