import 'dart:io';
import 'package:flutter/foundation.dart';

class NetworkService {
  @visibleForTesting
  static Future<bool> Function()? checkNetworkOverride;

  static Future<bool> hasNetworkInterface() async {
    if (checkNetworkOverride != null) {
      return checkNetworkOverride!();
    }
    if (kIsWeb) return true;

    try {
      final interfaces = await NetworkInterface.list();
      return interfaces.isNotEmpty;
    } catch (_) {
      return true;
    }
  }
}
