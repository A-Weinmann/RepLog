import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/exercise_catalog.dart';
import 'package:replog/core/model.dart';
import 'package:replog/core/storage.dart';
import 'package:replog/core/scope.dart';
import 'package:replog/core/tutorial_catalog.dart';
import 'package:replog/design/theme.dart';
import 'package:replog/design/tutorial_figure.dart';
import 'package:replog/design/tutorial_poses.dart';
import 'package:replog/main.dart';
import 'package:replog/screens/tutorial.dart';
import 'package:replog/screens/catalog.dart';
import 'package:replog/screens/body_preference.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:intl/date_symbol_data_local.dart';

void main(){
 test('All 166 standard exercises have exact ID, complete guidance and two valid pose frames',(){
  expect(standardTutorials.length,166);
  expect(standardTutorials.keys.toSet(),starterCatalog.map((e)=>e['id']).toSet());
  for(final e in starterCatalog){
   final m=matchTutorial(e)!;final t=m.tutorial;
   expect(m.exercise['id'],e['id']);
   for(final text in [t.setup,t.start,t.movement,t.finish,t.mistake]){expect(text.length,greaterThan(8));}
   final frames=tutorialPoses[t.pose]!;
   expect(frames.length,2);
   expect(frames.first.front,frames.last.front);
   for(final p in frames){
    expect(p.points.length,20);
    for(var i=0;i<20;i++){expect(p.points[i].isFinite,true);expect(p.points[i],inInclusiveRange(0,i.isEven?280:240));}
   }
   if(!['mountain','dead-hang'].contains(t.pose))expect(frames.first.points, isNot(equals(frames.last.points)),reason:e['id']);
  }
  expect(matchTutorial({'id':'lat','name':'Andere Bewegung','type':'Kabelzug'}),isNull);
  expect(matchTutorial({'id':'local-id','name':'Latziehen','type':'Kabelzug'})!.exercise['id'],'lat');
  expect(matchTutorial({'id':'local-id','name':'Latzug','type':'Kurzhantel'}),isNull);
 });
 test('Qualitative muscle roles honor detail regions rather than colouring every parent',(){
  expect(muscleRole(['Schultern'],[],['Vorderer Deltamuskel'],[],'Schultern','Vorderer Deltamuskel'),2);
  expect(muscleRole(['Schultern'],[],['Vorderer Deltamuskel'],[],'Schultern','Hintere Schulter'),0);
  expect(muscleRole(['Rücken'],[],['Oberer Rücken'],['Latissimus'],'Rücken','Latissimus'),1);
  expect(muscleRole([],[],['Adduktoren'],[],'Adduktoren','Adduktoren'),2);
  expect(muscleRole(['Ganzkörper'],[],[],[],'Brust','Mittlere Brust'),0);
  expect(muscleRole(['Brust'],['Trizeps'],[],[],'Brust','Obere Brust'),2);
  expect(muscleRole(['Brust'],['Trizeps'],[],[],'Trizeps'),1);
 });
 test('All 664 male/female start and end illustrations can record a display list',(){
  for(final e in starterCatalog){
   final t=standardTutorials[e['id']]!,frames=tutorialPoses[t.pose]!;
   for(final model in ['female','male']){
    for(final frame in frames){
     final recorder=ui.PictureRecorder(),canvas=Canvas(recorder);
     TutorialFigurePainter(Design(palettes.first,false,'subtle'),frame,frames.first,model,t.equipment,
      strings(e['primary']),strings(e['secondary']),strings(e['primaryDetails']??[]),strings(e['secondaryDetails']??[]),false,false).paint(canvas,const Size(280,240));
     recorder.endRecording().dispose();
    }
   }
  }
 });
 testWidgets('First run offers body preference, then stores it independently of training', (tester)async{
  tester.view.devicePixelRatio=1;tester.view.physicalSize=const Size(320,844);
  late Store db;late AppState app;
  await tester.runAsync(() async{
   await initializeDateFormatting('de_DE');sqfliteFfiInit();db=await Store.open(factory:databaseFactoryFfi,path:inMemoryDatabasePath);app=await AppState.load(db);
  });
  addTearDown(()async{tester.view.resetPhysicalSize();tester.view.resetDevicePixelRatio();await db.close();});
  expect(app.bodyModel,isNull);
  await tester.pumpWidget(RepLog(state:app));await tester.pumpAndSettle();
  expect(find.byType(BodyPreferenceScreen),findsOneWidget);
  expect(find.text('Weiblich'),findsOneWidget);expect(find.text('Männlich'),findsOneWidget);expect(find.text('Neutral'),findsOneWidget);
  expect(find.text('Später auswählen'),findsOneWidget);
  final before=clone(app.snapshot);
  await tester.runAsync(()=>app.setBodyModel('female'));await tester.pumpAndSettle();
  expect(app.snapshot,before);
  expect(find.byType(BodyPreferenceScreen),findsNothing);
  expect(find.text('Heute'),findsWidgets);
  await tester.runAsync(() async{
   final reloaded=await AppState.load(db);expect(reloaded.bodyModel,'female');reloaded.dispose();
  });
  expect(tester.takeException(),isNull);
  await tester.pumpWidget(const SizedBox.shrink());await tester.pumpAndSettle();
 });
 testWidgets('Tutorial renders from exercise details in all themes and both chosen bodies', (tester)async{
  tester.view.devicePixelRatio=1;tester.view.physicalSize=const Size(320,844);
  late Store db;late AppState app;
  await tester.runAsync(() async{
   await initializeDateFormatting('de_DE');sqfliteFfiInit();db=await Store.open(factory:databaseFactoryFfi,path:inMemoryDatabasePath);app=await AppState.load(db);await app.setBodyModel('female');
  });
  addTearDown(()async{tester.view.resetPhysicalSize();tester.view.resetDevicePixelRatio();await db.close();});
  Widget screen(AppearanceSettings settings,bool dark)=>AppScope(state:app,child:MaterialApp(theme:appTheme(settings,dark),home:const ExerciseDetail(id:'lat')));
  await tester.pumpWidget(screen(const AppearanceSettings(),false));await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Mini-Tutorial'));await tester.tap(find.text('Mini-Tutorial'));await tester.pumpAndSettle();
  expect(find.byType(TutorialScreen),findsOneWidget);
  expect(find.text('Startposition'),findsOneWidget);expect(find.text('Endposition'),findsOneWidget);
  expect(find.byType(TutorialFigure),findsNWidgets(2));
  for(final width in [320.0,430.0,1100.0]){
   tester.view.physicalSize=Size(width,900);
   for(final p in palettes){for(final dark in [false,true]){
    await tester.pumpWidget(screen(AppearanceSettings(theme:p.id),dark));await tester.pumpAndSettle();
    expect(tester.takeException(),isNull,reason:'tutorial ${p.id} $dark $width');
   }}
  }
  await tester.runAsync(()=>app.setBodyModel('male'));await tester.pumpAndSettle();
  expect(tester.widgetList<TutorialFigure>(find.byType(TutorialFigure)).every((f)=>f.bodyModel=='male'),true);
  expect(tester.takeException(),isNull);
  await tester.pumpWidget(const SizedBox.shrink());await tester.pumpAndSettle();
 });
}
