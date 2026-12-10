import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geeta/core/class/root_check_exception.dart';
import 'package:get/get.dart';

class RootDetectionService extends GetxService {
  static const MethodChannel _channel =
      MethodChannel('com.example.geeta/security');
  static const String _method = 'isDeviceRooted';

  Future<bool> isRooted() async {
    try {
      final result = await _channel.invokeMethod<bool>(_method);
      if (result == null) {
        throw const RootCheckException('Null result from native');
      }
      return result;
    } on PlatformException catch (e) {
      debugPrint('Root check platform error: ${e.code} ${e.message}');
      throw RootCheckException(e.message ?? e.code);
    } on MissingPluginException {
      throw const RootCheckException('Root detection not supported');
    }
  }
}