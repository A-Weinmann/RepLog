import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as native;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'model.dart';
import 'exercise_catalog.dart';
import 'reminders.dart';
import 'notification_bridge.dart';
import 'launcher_icon_bridge.dart';
import 'body_model.dart';

class AppearanceSettings {
 final String theme, mode, glass;
 final bool reduceMotion;
 const AppearanceSettings({this.theme='sage',this.mode='system',this.glass='subtle',this.reduceMotion=false});
 factory AppearanceSettings.fromJson(Json x)=>AppearanceSettings(
 theme: ['sage','concrete','olive','terracotta','lavender','indigo','iceblue','graphite'].contains(x['theme'])?x['theme']:'sage',
 mode: ['light','dark','system'].contains(x['appearance'])?x['appearance']:'system',
 glass: ['off','subtle','enhanced'].contains(x['glass'])?x['glass']:'subtle', reduceMotion:x['reduceMotion']==true);
 Json toJson()=>{'theme':theme,'appearance':mode,'glass':glass,'reduceMotion':reduceMotion};
 AppearanceSettings copy({String? theme,String? mode,String? glass,bool? reduceMotion})=>AppearanceSettings(theme:theme??this.theme,mode:mode??this.mode,glass:glass??this.glass,reduceMotion:reduceMotion??this.reduceMotion);
}
class Store {
 final Database db;
 Store(this.db);
 static Future<Store> open({DatabaseFactory? factory,String? path}) async {
  if(factory==null) {
   if(Platform.isWindows||Platform.isLinux||Platform.isMacOS){sqfliteFfiInit();factory=databaseFactoryFfi;}
   else {factory=native.databaseFactory;}
  }
  path??=p.join((await getApplicationSupportDirectory()).path,'replog.sqlite');
  if(path!=inMemoryDatabasePath){
   final dir=await Directory(p.dirname(path)).create(recursive:true);
   if(Platform.isIOS)await const MethodChannel('replog/privacy').invokeMethod<void>('protectLocalDirectory',{'path':dir.path});
  }
  final db=await factory.openDatabase(path, options:OpenDatabaseOptions(version:1,onCreate:(db,_) async{
    await db.execute('CREATE TABLE state (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
  }));
  return Store(db);
 }
 Future<Json?> read(String key) async{
  final r=await db.query('state',where:'key = ?',whereArgs:[key]);
  return r.isEmpty?null:jsonDecode(r.first['value'] as String) as Json;
 }
 Future<void> write(String key,Json value) async {
  await db.transaction((tx) async { await tx.insert('state',{'key':key,'value':jsonEncode(value)},conflictAlgorithm:ConflictAlgorithm.replace); });
 }
 Future<void> writeSnapshot(Json next,Json? expected,{int? seedVersion,Json? timer}) async {
  await db.transaction((tx) async {
   final r=await tx.query('state',where:'key = ?',whereArgs:['snapshot']);
   final current=r.isEmpty?null:r.first['value'];
   if(current!=(expected==null?null:jsonEncode(expected))) {
    throw const FormatException('Lokaler Datenbestand wurde inzwischen geändert. App neu starten und erneut versuchen.');
   }
   await tx.insert('state',{'key':'snapshot','value':jsonEncode(next)},conflictAlgorithm:ConflictAlgorithm.replace);
   if(timer!=null)await tx.insert('state',{'key':'timer','value':jsonEncode(timer)},conflictAlgorithm:ConflictAlgorithm.replace);
   if(seedVersion!=null)await tx.insert('state',{'key':'catalog_version','value':jsonEncode({'version':seedVersion})},conflictAlgorithm:ConflictAlgorithm.replace);
  });
 }
 Future<void> writeReminders(Json value,Json? expected) async {
  await db.transaction((tx) async{
   final r=await tx.query('state',where:'key = ?',whereArgs:['reminders']);
   if((r.isEmpty?null:r.first['value'])!=(expected==null?null:jsonEncode(expected)))throw const FormatException('Erinnerungen wurden inzwischen geändert. App neu starten.');
   await tx.insert('state',{'key':'reminders','value':jsonEncode(value)},conflictAlgorithm:ConflictAlgorithm.replace);
  });
 }
 Future<void> close()=>db.close();
}
class AppState extends ChangeNotifier {
 final Store store;
 Json snapshot;
 AppearanceSettings appearance;
 String? bodyModel;
 bool savingBodyModel=false;
 DateTime? pauseUntil;
 ReminderSettings reminderSettings=ReminderSettings();
 Json? _reminderRecord;
 bool savingReminders=false;
 String? remindersError,notificationError,launcherIconError;
 bool saving=false;
 AppState._(this.store,this.snapshot,this.appearance);
 static Future<AppState> load(Store store) async {
  final saved=await store.read('snapshot');
  final snapshot=saved==null?initialSnapshot():clone(validateSnapshot(saved));
  final installed=(await store.read('catalog_version'))?['version'] as int? ?? 0;
  if(saved==null||installed<catalogVersion){mergeStarterCatalog(snapshot);validateSnapshot(snapshot);await store.writeSnapshot(snapshot,saved,seedVersion:catalogVersion);}
  final app=AppState._(store,snapshot,AppearanceSettings.fromJson(await store.read('appearance')??{}));
  try{app.bodyModel=validBodyModel((await store.read('body_model'))?['model']);}catch(_){/* Optional visual preference; training data remains available. */}
  final timer=await store.read('timer');
  final activeId=snapshot['active']?['id'];
  if(activeId!=null&&timer?['until'] is String&&(timer?['workoutId']==null||timer?['workoutId']==activeId)){
   app.pauseUntil=DateTime.tryParse(timer!['until']);
  }
  try{
   app._reminderRecord=await store.read('reminders');
   app.reminderSettings=ReminderSettings.fromJson(app._reminderRecord);
  }catch(_){app.remindersError='Erinnerungen konnten nicht gelesen werden. Gespeicherte Einträge bleiben unverändert.';}
  await app.syncNotifications();
  await app.syncLauncherIcon();
  return app;
 }
 Future<void> edit(void Function(Json) mutation,{int? pauseSeconds}) async {
  if(saving) throw StateError('Speichern läuft bereits. Bitte erneut versuchen.');
  saving=true;notifyListeners();
  try{
   final next=clone(snapshot);mutation(next);validateSnapshot(next);
   final activeId=next['active']?['id'];
   final changedWorkout=activeId!=snapshot['active']?['id'];
   final updateTimer=changedWorkout||pauseSeconds!=null;
   final until=pauseSeconds!=null?_pauseDeadline(pauseSeconds,activeId):null;
   await store.writeSnapshot(next,snapshot,timer:updateTimer?_timerRecord(until,activeId):null);
   snapshot=next;if(updateTimer){pauseUntil=until;await syncNotifications();}
  }finally{saving=false;notifyListeners();}
 }
 Future<void> replace(Json incoming)=>edit((x){x.clear();x.addAll(clone(validateSnapshot(incoming)));});
 Future<void> setAppearance(AppearanceSettings value) async {
  final previous=appearance;appearance=value;notifyListeners();
  try {await store.write('appearance',value.toJson());if(identical(appearance,value)){await syncLauncherIcon();notifyListeners();}}
  catch(_){if(identical(appearance,value)){appearance=previous;notifyListeners();}rethrow;}
 }
 Future<void> setBodyModel(String model) async {
  if(validBodyModel(model)==null)throw const FormatException('Unbekannte Körperdarstellung.');
  if(savingBodyModel)throw StateError('Speichern läuft bereits.');
  savingBodyModel=true;notifyListeners();
  try{await store.write('body_model',{'model':model});bodyModel=model;}
  finally{savingBodyModel=false;notifyListeners();}
 }
 Future<void> syncLauncherIcon() async{
  try{await LauncherIconBridge.apply(appearance.theme);launcherIconError=null;}
  catch(_){launcherIconError='Das Android-App-Symbol konnte nicht geändert werden. Bitte App erneut öffnen.';}
 }
 Future<void> syncNotifications() async {
  if(remindersError!=null)return;
  try{await NotificationBridge.sync(reminderSettings,pauseUntil);notificationError=null;}
  catch(e){notificationError=e is PlatformException&&e.code=='schedule'?(e.message??'Termine konnten nicht aktualisiert werden.'):'Systembenachrichtigungen konnten nicht aktualisiert werden. Bitte App erneut öffnen.';}
 }
 Future<void> editReminders(ReminderSettings Function(ReminderSettings) mutation) async{
  if(savingReminders||remindersError!=null)throw const FormatException('Erinnerungen können gerade nicht gespeichert werden.');
  savingReminders=true;notifyListeners();
  try{
   final record=mutation(reminderSettings).toJson();
   final validated=ReminderSettings.fromJson(record);
   if(Platform.isIOS&&validated.iosRoutineSlots>63)throw const FormatException('iOS: maximal 63 aktive Erinnerungs-Termine (täglich = 1, einzelne Wochentage je 1).');
   await store.writeReminders(record,_reminderRecord);
   _reminderRecord=record;reminderSettings=validated;
   await syncNotifications();
  }finally{savingReminders=false;notifyListeners();}
 }
 DateTime? _pauseDeadline(int seconds,dynamic workoutId){
  if(seconds<0||seconds>3600)throw const FormatException('Pause: 0 bis 3600 Sekunden erforderlich.');
  if(seconds>0&&workoutId==null)throw const FormatException('Kein aktives Training.');
  return seconds==0?null:DateTime.now().toUtc().add(Duration(seconds:seconds));
 }
 Json _timerRecord(DateTime? until,dynamic workoutId)=>{'until':until?.toUtc().toIso8601String(),'workoutId':workoutId};
 Future<void> setPause(int seconds) async {
  if(saving)throw StateError('Speichern läuft bereits. Bitte erneut versuchen.');
  final activeId=snapshot['active']?['id'];
  final next=_pauseDeadline(seconds,activeId);
  saving=true;notifyListeners();
  try{await store.write('timer',_timerRecord(next,activeId));pauseUntil=next;await syncNotifications();}
  finally{saving=false;notifyListeners();}
 }
}
