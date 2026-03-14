import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
class PermissionService {
  Future<bool> requestStoragePermission() async {
    if (Platform.isIOS) {
      final status = await Permission.photos.request();
      return status.isGranted || status.isLimited;
    }
    if (Platform.isAndroid) {
      final deviceInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = deviceInfo.version.sdkInt;
      if (sdkInt >= 33) {
        final videoStatus = await Permission.videos.request();
        final audioStatus = await Permission.audio.request();
        return videoStatus.isGranted && audioStatus.isGranted;
      }
      else {
        final status = await Permission.storage.request();
        return status.isGranted;
      }
    }
    return false;
  }
  Future<bool> hasPermission() async {
     if (Platform.isIOS) return await Permission.photos.isGranted;
     if (Platform.isAndroid) {
       final info = await DeviceInfoPlugin().androidInfo;
       if (info.version.sdkInt >= 33) {
         return await Permission.videos.isGranted;
       } else {
         return await Permission.storage.isGranted;
       }
     }
     return false;
  }
}