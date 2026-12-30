import 'dart:io';
import 'package:flutter/services.dart';

class LauncherIconBridge {
 static const _channel=MethodChannel('replog/appearance');
 static Future<void> apply(String theme) async{
  if(!Platform.isAndroid)return;
  await _channel.invokeMethod<void>('launcherIcon',{'theme':theme});
 }
 static Future<void> applyIOS(String theme) async{
  if(Platform.isIOS)await _channel.invokeMethod<void>('launcherIcon',{'theme':theme});
 }
}
