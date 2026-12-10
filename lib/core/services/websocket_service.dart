
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geeta/model/product/price_model_update.dart';
import 'package:get/get.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebsocketService extends GetxService {
  WebSocketChannel? _channel;

  StreamSubscription? _socketSubscription;

  
  final StreamController<PriceUpdateModel> _priceUpdatesController =
      StreamController<PriceUpdateModel>.broadcast();

  
  Stream<PriceUpdateModel> get priceUpdates =>
      _priceUpdatesController.stream;

  Future<void> connect(String url) async {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));

      await _channel!.ready;

      _socketSubscription = _channel!.stream.listen(
        (message) {
          try {
            final priceUpdate = PriceUpdateModel.fromJson(
              message.toString(),
            );

            _priceUpdatesController.add(priceUpdate);
          } catch (e) {
            debugPrint('Message parsing error: $e');
          }
        },
        onError: (error) {
          debugPrint('WebSocket error: $error');
          
        },
        onDone: () {
          debugPrint('WebSocket connection closed');
          _socketSubscription = null;
          _channel = null;
          
        },
      );
    } catch (e) {
      debugPrint('Connection error: $e');
      rethrow;
    }
  }

  void sendMessage(String message) {
    if (_channel == null) {
      throw StateError('WebSocket is not connected');
    }

    _channel!.sink.add(message);
  }

  Future<void> disconnect() async {
    await _socketSubscription?.cancel();
    _socketSubscription = null;

    await _channel?.sink.close();
    _channel = null;
  }

  @override
  void onClose() {
    unawaited(disconnect());
    _priceUpdatesController.close();
    super.onClose();
  }
}
