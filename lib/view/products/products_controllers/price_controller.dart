
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:geeta/core/services/websocket_service.dart';
import 'package:geeta/model/product/product_model.dart';
import 'package:geeta/model/product/price_model_update.dart';

class PriceController extends GetxController {
  final WebsocketService _websocketService = Get.find();

  StreamSubscription<PriceUpdateModel>? _priceSubscription;
  Future<void>? _connectionTask;

 
  final Map<String, double> _prices = {};

  double priceFor(String productId, {required double fallback}) {
    return _prices[productId] ?? fallback;
  }

  bool hasLivePrice(String productId) {
    return _prices.containsKey(productId);
  }

  
  Future<void> ensureConnected() {
    if (_connectionTask != null) {
      return _connectionTask!;
    }

    final task = _connectAndListen();
    _connectionTask = task;
    return task;
  }

  Future<void> _connectAndListen() async {
  try {
    debugPrint('Connecting to WebSocket...');

    await _websocketService.connect(
      'ws://192.168.101.13:8080',
    );

    debugPrint('WebSocket connected successfully');

    _priceSubscription = _websocketService.priceUpdates.listen(
      (priceUpdate) {
        debugPrint(
          'PRICE RECEIVED: ${priceUpdate.productId} = ${priceUpdate.price}',
        );

        _prices[priceUpdate.productId] = priceUpdate.price;
        update();
      },
      onError: (error) {
        debugPrint('Price stream error: $error');
      },
      onDone: () {
        debugPrint('Price stream disconnected');
        _priceSubscription = null;
        _connectionTask = null;
      },
    );
  } catch (e) {
    _connectionTask = null;
    debugPrint('WebSocket connection error: $e');
    rethrow;
  }
}
  Future<bool> subscribeToProducts(
    List<ProductModel> products,
  ) async {
    try {
      await ensureConnected();

      final message = {
        'type': 'subscribe',
        'products': products.map((product) {
          return {
            'id': product.id,
            'price': product.price,
          };
        }).toList(),
      };

      _websocketService.sendMessage(jsonEncode(message));
      return true;
    } catch (e) {
      debugPrint('Subscribe to products error: $e');
      return false;
    }
  }

 
  void removePrice(String productId) {
    _prices.remove(productId);
    update();
  }

  
  void retainOnlyProducts(List<ProductModel> products) {
    final productIds = products.map((product) => product.id).toSet();

    _prices.removeWhere(
      (productId, price) => !productIds.contains(productId),
    );

    update();
  }

  @override
  void onClose() {
    _priceSubscription?.cancel();
    super.onClose();
  }
}
