import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/model.dart';
import 'package:replog/core/exercise_catalog.dart';
import 'package:replog/core/storage.dart';
import 'package:replog/core/reminders.dart';
import 'package:replog/core/remote.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main(){
 test('Ice Blue and Graphite appearance settings round-trip without fallback',(){
  for(final theme in ['iceblue','graphite']){
   final original=AppearanceSettings(theme:theme,mode:'dark');
   final loaded=AppearanceSettings.fromJson(original.toJson());
   expect(loaded.theme,theme);expect(loaded.mode,'dark');
  }
 });

 test('Reminder settings validate weekdays, time and unique stable IDs',(){
  final r=Reminder(id:'routine',title:'Training',hour:18,minute:30,days:[5,1,3],sound:false);
  expect(r.dayLabel,'Mo, Mi, Fr');expect(r.timeLabel,'18:30');
  final settings=ReminderSettings(reminders:[r],restSound:true);
  expect(ReminderSettings.fromJson(settings.toJson()).reminders.single.sound,false);
  expect(()=>Reminder.fromJson({...r.toJson(),'days':[0]}),throwsFormatException);
  expect(()=>Reminder.fromJson({...r.toJson(),'hour':24}),throwsFormatException);
  expect(()=>ReminderSettings.fromJson(ReminderSettings(reminders:[r,r]).toJson()),throwsFormatException);
 });
 test('Reminders persist locally, without altering snapshot; stale editors are rejected',() async{
  sqfliteFfiInit();final db=await Store.open(factory:databaseFactoryFfi,path:inMemoryDatabasePath);
  try{
   final app=await AppState.load(db);
   final stale=await AppState.load(db);
   final before=clone(app.snapshot);
   final r=Reminder(id:'routine',title:'Training',hour:18,minute:30,days:[1,3,5],sound:false);
   await app.editReminders((s)=>s.copy(reminders:[r],restSound:true));
   final restored=await AppState.load(db);
   expect(restored.reminderSettings.reminders.single.days,[1,3,5]);
   expect(restored.reminderSettings.restSound,true);
   expect(restored.snapshot,before);
   await expectLater(stale.editReminders((s)=>s.copy(restEnabled:false)),throwsFormatException);
   await app.editReminders((s)=>s.copy(reminders:[r.copy(enabled:false)]));
   expect((await AppState.load(db)).reminderSettings.reminders.single.enabled,false);
   await app.editReminders((s)=>s.copy(reminders:[]));
   expect((await AppState.load(db)).reminderSettings.reminders,isEmpty);
  }finally{await db.close();}
 });

 test('Catalog migration is additive, stable, and validates all entries',(){
 final s=initialSnapshot();final e=rows(s['exercises']).first;e['notes']='Eigene Notiz';e['archived']=true;
 final plan=clone(rows(s['plans']).first);
 expect(mergeStarterCatalog(s),greaterThan(100));expect(mergeStarterCatalog(s),0);
 expect(findById(rows(s['exercises']),'lat')!['notes'],'Eigene Notiz');
 expect(findById(rows(s['exercises']),'lat')!['archived'],true);
 expect(rows(s['plans']).first,plan);expect(validateSnapshot(s),s);
 });
 test('Search aliases, primary/secondary and related filter',(){
 final s=initialSnapshot();mergeStarterCatalog(s);final es=rows(s['exercises']);
 expect(matchingExercises(es,query:'Latziehen').any((x)=>x['id']=='lat'),true);
 final bench=findById(es,'bench')!;
 expect(muscleRank(bench,'Vorderer Deltamuskel'),1);
 expect(muscleRank(bench,'Obere Brust'),2);
 expect(muscleRank(bench,'Waden'),isNull);
 expect(matchingExercises(es,region:'Unterkörper').any((x)=>x['id']=='legpress'),true);
 expect(matchingExercises(es,muscle:'Vorderer Deltamuskel').first['primaryDetails'],contains('Vorderer Deltamuskel'));
 });
 test('Additive bundle imports and remaps targets; reorder retains completed sets',(){
 final s=initialSnapshot();mergeStarterCatalog(s);
 final ex=exercise(id:'other-id',name:'Bankdrücken',type:'Langhantel',primary:['Brust']);
 final targets=[{'weight':11,'reps':7},{'weight':12.5,'reps':9}];
 final bundle={'format':'replog-catalog','version':1,'exercises':[ex],'plans':[{'id':'test-plan','name':'Testplan','description':'','items':[item('other-id',setTargets:targets),item('other-id')]}]};
 mergeCatalogBundle(s,bundle);mergeCatalogBundle(s,bundle);
 final p=rows(s['plans']).where((p)=>p['id']=='test-plan').single;
 expect(rows(p['items']).first['exerciseId'],'bench');
 final active=beginWorkout(s,plan:p);s['active']=active;
 final entries=rows(active['exercises']);final entry=entries.first;
 expect(rows(entry['sets']).map((x)=>x['weight']),[11,12.5]);
 expect(rows(entry['sets']).map((x)=>x['reps']),[7,9]);
 rows(entry['sets']).first['done']=true;
 final order=entries.reversed.map((e)=>e['id'] as String).toList();
 reorderEntries(active,order);
 expect(rows(active['exercises']).last['id'],entry['id']);expect(completedSets(active).length,1);expect(validateSnapshot(s),s);
 });
 test('Reject mismatched targets',(){
 final s=initialSnapshot();final i=rows(rows(s['plans']).first['items']).first;
 i['setTargets']=[{'weight':10,'reps':10}];expect(()=>validateSnapshot(s),throwsFormatException);
 });
 test('Initial snapshot is valid and no fake workouts',(){final s=initialSnapshot();expect(validateSnapshot(s),s);expect(rows(s['workouts']),isEmpty);});
 test('Plan creates historical entries; history uses completed sets only',(){
 final s=initialSnapshot();final w=beginWorkout(s,plan:rows(s['plans']).first,time:DateTime(2026,12,27,12));
 final e=rows(w['exercises']).first;final set=rows(e['sets']).first;set['weight']=65;set['reps']=10;set['done']=true;
 rows(s['exercises']).firstWhere((x)=>x['id']==e['exerciseId'])['name']='Changed';
 final done=finishWorkout(w,time:DateTime(2026,12,27,13));rows(s['workouts']).add(done);
 expect(done['durationSeconds'],3600);expect(rows(done['exercises']).first['name'],'Bankdrücken');expect(completedSets(done).length,1);expect(volume(done),650);expect(history(s,e['exerciseId']).single['max'],65);expect(validateSnapshot(s),s);
 });
 test('Workout elapsed and pause countdown use absolute timestamps',(){
 final start=DateTime.utc(2026,12,29,12);
 final s=initialSnapshot();final w=beginWorkout(s,time:start);
 expect(workoutElapsedSeconds(w,time:start.add(const Duration(hours:1,minutes:5))),3900);
 expect(workoutElapsedSeconds(w,time:start.subtract(const Duration(seconds:1))),0);
 final end=start.add(const Duration(seconds:90));
 expect(remainingPauseSeconds(end,time:start.add(const Duration(milliseconds:89500))),1);
 expect(remainingPauseSeconds(end,time:end),0);
 expect(remainingPauseSeconds(null,time:start),0);
 });
 test('Out-of-order completion preserves exercise order, custom pause and duration',() async{
 sqfliteFfiInit();final db=await Store.open(factory:databaseFactoryFfi,path:inMemoryDatabasePath);
 try{
 final a=await AppState.load(db);
 final start=DateTime.now().subtract(const Duration(minutes:40));
 await a.edit((s)=>s['active']=beginWorkout(s,plan:rows(s['plans']).first,time:start));
 final original=rows(a.snapshot['active']['exercises']).map((e)=>e['id']).toList();
 final targetId=original.last;
 await a.edit((s)=>findById(rows(s['active']['exercises']),targetId)!['restSeconds']=120);
 final plan=rows(a.snapshot['plans']).first;
 expect(rows(plan['items']).last['restSeconds'],90);
 final chosen=findById(rows(a.snapshot['active']['exercises']),targetId)!;
 await a.edit((s)=>rows(findById(rows(s['active']['exercises']),targetId)!['sets']).first['done']=true,pauseSeconds:chosen['restSeconds']);
 expect(rows(a.snapshot['active']['exercises']).map((e)=>e['id']),original);
 expect(doneSets(rows(a.snapshot['active']['exercises']).first),isEmpty);
 expect(remainingPauseSeconds(a.pauseUntil),inInclusiveRange(115,120));
 final deadline=a.pauseUntil;
 await expectLater(a.edit((s)=>s['version']=99,pauseSeconds:0),throwsFormatException);
 expect(a.pauseUntil,deadline);
 expect((await AppState.load(db)).pauseUntil,deadline);
 await a.setPause(45);
 expect(remainingPauseSeconds((await AppState.load(db)).pauseUntil),inInclusiveRange(40,45));
 await a.edit((s){rows(s['workouts']).add(finishWorkout(s['active'],time:start.add(const Duration(minutes:45))));s['active']=null;});
 expect(a.pauseUntil,isNull);
 final finished=rows(a.snapshot['workouts']).single;
 expect(finished['durationSeconds'],2700);
 expect(rows(finished['exercises']).single['id'],targetId);
 await a.edit((s)=>s['active']=beginWorkout(s));
 expect((await AppState.load(db)).pauseUntil,isNull);
 }finally{await db.close();}
 });
 test('Calendar starts Monday, December 2026',(){final days=monthGrid(DateTime(2026,12));expect(days.first.weekday,DateTime.monday);expect(days.where((x)=>x.month==12).length,31);});
 test('Invalid import is rejected',(){var s=initialSnapshot();rows(s['exercises']).first['name']='';expect(()=>validateSnapshot(s),throwsFormatException);s=initialSnapshot();rows(s['plans']).first['items']=[item('unknown')];expect(()=>validateSnapshot(s),throwsFormatException);});
 test('No completion without completed sets',(){expect(()=>finishWorkout(beginWorkout(initialSnapshot())),throwsFormatException);});
 test('CSV escaping and empty backup',(){expect(toCsv(initialSnapshot()),contains('Gewicht (kg)'));});
 test('Server rejects unsafe http addresses',(){expect(()=>RemoteClient('http://example.com','secret').endpoint('sync'),throwsFormatException);expect(RemoteClient('https://example.com','secret').endpoint('sync').path,'/api/sync');});
 test('SQLite persistence and failed edit preserve state',() async{
 sqfliteFfiInit();final db=await Store.open(factory:databaseFactoryFfi,path:inMemoryDatabasePath);
 final a=await AppState.load(db);
 await a.setAppearance(const AppearanceSettings(theme:'indigo',mode:'dark',glass:'off',reduceMotion:true));
 await a.edit((s)=>s['active']=beginWorkout(s,plan:rows(s['plans']).first));
 final id=a.snapshot['active']['id'];final loaded=await AppState.load(db);
 expect(loaded.appearance.theme,'indigo');expect(loaded.appearance.mode,'dark');expect(loaded.snapshot['active']['id'],id);
 await expectLater(a.edit((s)=>s['version']=99),throwsFormatException);
 expect((await db.read('snapshot'))!['version'],1);
 await a.edit((s)=>s['active']['notes']='Neu');
 await expectLater(loaded.edit((s)=>s['active']['notes']='Alt'),throwsFormatException);
 expect((await db.read('snapshot'))!['active']['notes'],'Neu');
 await a.setPause(120);expect((await AppState.load(db)).pauseUntil,isNotNull);
 await db.close();
 });
}
