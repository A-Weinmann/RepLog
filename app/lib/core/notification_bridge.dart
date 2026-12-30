import 'dart:io';
import 'package:flutter/services.dart';
import 'reminders.dart';

/// Platform-local notifications; desktop retains local settings.
class NotificationBridge {
 static const _channel=MethodChannel('replog/notifications');
 static bool get supported=>Platform.isAndroid||Platform.isIOS;
 static bool get requiresExactPermission=>Platform.isAndroid;
 static Future<void> sync(ReminderSettings settings,DateTime? pauseUntil) async{
  if(!supported)return;
  await _channel.invokeMethod<void>('configure',{'settings':settings.toJson(),'pauseUntil':pauseUntil?.millisecondsSinceEpoch});
 }
 static Future<Map<String,bool>> status() async{
  if(!supported)return {'notifications':false,'exact':false};
  final values=await _channel.invokeMapMethod<String,bool>('status');
  return values??{'notifications':false,'exact':false};
 }
 static Future<void> request() async{if(supported)await _channel.invokeMethod<void>('request');}
 static Future<void> notificationSettings() async{if(supported)await _channel.invokeMethod<void>('notificationSettings');}
 static Future<void> exactSettings() async{if(supported)await _channel.invokeMethod<void>('exactSettings');}
 static Future<void> checkRest() async{
  if(supported){try{await _channel.invokeMethod<void>('checkRest');}catch(_){/* Timer remains usable if notification delivery fails. */}}
 }
}
