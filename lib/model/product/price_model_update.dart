
import 'dart:convert';

class PriceUpdateModel {
  static const String messageType = 'price_update';

  final String productId;
  final double price;
  final DateTime timestamp;

  const PriceUpdateModel({
    required this.productId,
    required this.price,
    required this.timestamp,
  });

  factory PriceUpdateModel.fromJson(String source) {
    final decoded = jsonDecode(source);

    if (decoded is! Map) {
      throw const FormatException('Invalid WebSocket message');
    }

    return PriceUpdateModel.fromMap(
      Map<String, dynamic>.from(decoded),
    );
  }

  factory PriceUpdateModel.fromMap(Map<String, dynamic> map) {
    if (map['type'] != messageType) {
      throw const FormatException('Unknown message type');
    }

    final productId = map['productId'];
    final price = map['price'];
    final timestamp = map['timestamp'];

    if (productId is! String || productId.isEmpty) {
      throw const FormatException('Invalid productId');
    }

    if (price is! num || !price.toDouble().isFinite) {
      throw const FormatException('Invalid price');
    }

    if (timestamp is! String) {
      throw const FormatException('Invalid timestamp');
    }

    final parsedTimestamp = DateTime.tryParse(timestamp);

    if (parsedTimestamp == null) {
      throw const FormatException('Invalid timestamp format');
    }

    return PriceUpdateModel(
      productId: productId,
      price: price.toDouble(),
      timestamp: parsedTimestamp,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': messageType,
      'productId': productId,
      'price': price,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  String toJson() => jsonEncode(toMap());
}
