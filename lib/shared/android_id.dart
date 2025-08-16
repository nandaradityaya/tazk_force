import 'package:flutter/services.dart';

Future<String> callNativeMethod() async {
  const platform = MethodChannel('device/info');
  try {
    final String deviceId = await platform.invokeMethod('deviceId');
    return deviceId;
  } on PlatformException catch (e) {
    print("Error fetching Android ID: ${e.message}");
    return '';
  }
}
