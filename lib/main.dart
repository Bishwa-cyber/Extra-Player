import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'app.dart';
import 'core/services/service_locator.dart';
import 'core/services/secure_storage_service.dart';
void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    MediaKit.ensureInitialized();
    await MobileAds.instance.initialize();
    await Hive.initFlutter();
    final encryptionKey = await SecureStorageService.getEncryptionKey();
    await Hive.openBox('favorites', encryptionCipher: HiveAesCipher(encryptionKey));
    await Hive.openBox('playlists', encryptionCipher: HiveAesCipher(encryptionKey));
    await setupServiceLocator();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]).then((_) {
      runApp(const MyApp());
    });
  }, (error, stack) {
    debugPrint("GLOBAL ERROR CAUGHT: $error");
  });
}