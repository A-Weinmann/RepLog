import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:replog/core/storage.dart';
import 'package:replog/core/model.dart';
import 'package:replog/core/scope.dart';
import 'package:replog/screens/training.dart';
import 'package:replog/screens/tutorial.dart';
import 'package:replog/screens/reminders.dart';
import 'package:replog/core/reminders.dart';
import 'package:replog/design/theme.dart';
import 'package:replog/design/widgets.dart';
import 'package:replog/design/brand.dart';
import 'package:replog/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main(){
 test('Glass layers preserve text and control contrast over black and white in all themes',(){
  for(final p in palettes){for(final dark in [false,true]){
   final subtle=Design(p,dark,'subtle'),enhanced=Design(p,dark,'enhanced'),off=Design(p,dark,'off');
   expect(enhanced.glassFill.a,lessThan(subtle.glassFill.a));
   expect(enhanced.blur,greaterThan(subtle.blur));
   expect(off.glassFill.a,1);expect(off.blur,0);
   for(final d in [subtle,enhanced,off]){
    for(final backdrop in [Colors.black,Colors.white]){
     for(final layer in [d.glassFill,d.glassSheen]){
      final surface=Color.alphaBlend(layer,backdrop);
      for(final text in [d.ink,d.secondary,d.accentText]){
       expect(contrast(text,surface),greaterThanOrEqualTo(4.5),reason:'${p.id} $dark ${d.glass}');
      }
      for(final edge in [d.controlBorder,d.focus]){
       expect(contrast(edge,surface),greaterThanOrEqualTo(3),reason:'${p.id} $dark ${d.glass}');
      }
     }
    }
   }
  }}
 });

 testWidgets('Material preview has an actual clipped filter; off and high contrast skip it',(tester)async{
  for(final glass in ['off','subtle','enhanced']){
   for(final highContrast in [false,true]){
    await tester.pumpWidget(MaterialApp(
     theme:appTheme(AppearanceSettings(glass:glass),false),
     home:Scaffold(body:MediaQuery(
      data:MediaQueryData(highContrast:highContrast),
      child:const GlassPreview(),
     )),
    ));
    await tester.pumpAndSettle();
    final filter=find.descendant(of:find.byType(GlassSurface),matching:find.byType(BackdropFilter));
    expect(filter,glass!='off'&&!highContrast?findsOneWidget:findsNothing);
    if(glass!='off'&&!highContrast){
     expect(find.ancestor(of:filter,matching:find.byType(ClipRRect)),findsWidgets);
    }
    expect(tester.takeException(),isNull);
   }
  }
 });

 testWidgets('Glass dock overlaps the scroll viewport while its last action clears the dock',(tester)async{
  tester.view.devicePixelRatio=1;tester.view.physicalSize=const Size(320,680);
  addTearDown(tester.view.resetDevicePixelRatio);addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(MaterialApp(
   theme:appTheme(const AppearanceSettings(),false),
   home:Scaffold(extendBody:true,
    body:ScreenBody(children:[
     for(var i=0;i<20;i++) SizedBox(height:64,child:Text('Row $i')),
     const SizedBox(height:48,child:Text('Last action')),
    ]),
    bottomNavigationBar:const SafeArea(top:false,minimum:EdgeInsets.all(8),child:GlassSurface(child:SizedBox(height:64,child:Text('Dock')))),
   ),
  ));
  await tester.pumpAndSettle();
  final dock=tester.getRect(find.byType(GlassSurface));
  final list=find.byType(ListView);
  expect(tester.getRect(list).bottom,greaterThan(dock.top));
  final scroll=tester.state<ScrollableState>(find.descendant(of:list,matching:find.byType(Scrollable)));
  scroll.position.jumpTo(scroll.position.maxScrollExtent);
  await tester.pumpAndSettle();
  expect(tester.getRect(find.text('Last action')).bottom,lessThan(dock.top));
  expect(tester.takeException(),isNull);
 });

 test('RepLog mark is monochrome, uses eight themes and maintains shape contrast',(){
  expect(palettes.length,8);
  for(final p in palettes){for(final dark in [false,true]){
   final d=Design(p,dark,'subtle'),mark=RepLogMarkPainter(Design(p,dark,'subtle'));
   expect(mark.field,d.tint);expect(mark.main,d.ink);
   expect(contrast(mark.main,mark.field),greaterThanOrEqualTo(3));
  }}
 });

 testWidgets('Reminder list and editor are reachable and use all weekdays',(tester)async{
  tester.view.devicePixelRatio=1;tester.view.physicalSize=const Size(320,844);
  late AppState app;late Store db;
  await tester.runAsync(()async{
   sqfliteFfiInit();db=await Store.open(factory:databaseFactoryFfi,path:inMemoryDatabasePath);app=await AppState.load(db);
   await app.editReminders((s)=>s.copy(reminders:[Reminder(id:'routine',title:'Training',hour:18,minute:30,days:[1,3,5],sound:false)]));
  });
  addTearDown(()async{tester.view.resetPhysicalSize();tester.view.resetDevicePixelRatio();await db.close();});
  await tester.pumpWidget(AppScope(state:app,child:MaterialApp(theme:appTheme(const AppearanceSettings(),false),home:const ReminderScreen())));
  await tester.pumpAndSettle();
  expect(find.text('18:30'),findsOneWidget);
  expect(find.text('Benachrichtigung bei Pausenende'),findsOneWidget);
  await tester.ensureVisible(find.text('18:30'));await tester.tap(find.text('18:30'));await tester.pumpAndSettle();
  expect(find.byType(FilterChip),findsNWidgets(7));
  expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip,'Mo')).selected,true);
  expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip,'Di')).selected,false);
  await tester.ensureVisible(find.widgetWithText(FilterChip,'Di'));await tester.tap(find.widgetWithText(FilterChip,'Di'));await tester.pumpAndSettle();
  expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip,'Di')).selected,true);
  expect(tester.takeException(),isNull);
  await tester.pumpWidget(const SizedBox.shrink());await tester.pumpAndSettle();
 });

 testWidgets('Workout keeps every exercise selectable and timers visible at supported widths',(tester)async{
 tester.view.devicePixelRatio=1;tester.view.physicalSize=const Size(390,844);
 late AppState app;late Store db;
 await tester.runAsync(() async{
  sqfliteFfiInit();db=await Store.open(factory:databaseFactoryFfi,path:inMemoryDatabasePath);app=await AppState.load(db);
  await app.edit((s)=>s['active']=beginWorkout(s,plan:rows(s['plans']).first));
  await app.setPause(120);
 });
 addTearDown(() async {tester.view.resetPhysicalSize();tester.view.resetDevicePixelRatio();await db.close();});
 Widget screen(AppearanceSettings appearance,bool dark)=>AppScope(state:app,child:MaterialApp(theme:appTheme(appearance,dark),home:const WorkoutScreen()));
 await tester.pumpWidget(screen(const AppearanceSettings(),false));await tester.pumpAndSettle();
 final entries=rows(app.snapshot['active']['exercises']);
 final first=entries.first,last=entries.last;
 expect(find.byType(ExpansionTile),findsNWidgets(entries.length));
 expect(find.text('Trainingsdauer'),findsOneWidget);
 expect(find.text('Pause läuft'),findsOneWidget);
 expect(tester.getRect(find.byType(ListView)).bottom,greaterThan(tester.getRect(find.byType(GlassSurface)).top));
 await tester.ensureVisible(find.text(last['name']));await tester.tap(find.text(last['name']));await tester.pumpAndSettle();
 expect(find.byKey(ValueKey(rows(last['sets']).first['id'])),findsOneWidget);
 await tester.ensureVisible(find.text('Mini-Tutorial'));await tester.tap(find.text('Mini-Tutorial'));await tester.pumpAndSettle();
 expect(find.byType(TutorialScreen),findsOneWidget);
 await tester.pageBack();await tester.pumpAndSettle();
 // Returning from the tutorial restores the previous exercise scroll offset.
 // Scroll back to the first exercise before tapping its title.
 final workoutScroll=tester.state<ScrollableState>(find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)));
 workoutScroll.position.jumpTo(workoutScroll.position.minScrollExtent);await tester.pumpAndSettle();
 await tester.ensureVisible(find.text(first['name']));await tester.pumpAndSettle();
 await tester.tap(find.text(first['name']));await tester.pumpAndSettle();
 expect(find.byKey(ValueKey(rows(first['sets']).first['id'])),findsOneWidget);
 expect(rows(app.snapshot['active']['exercises']).first['id'],first['id']);
 expect(find.text('Trainingsdauer'),findsOneWidget);
 expect(find.byKey(const ValueKey('rest-plus')),findsOneWidget);
 for(final width in [320.0,360.0,390.0,430.0,1100.0]){
  tester.view.physicalSize=Size(width,900);
  for(final p in palettes){for(final dark in [false,true]){
   await tester.pumpWidget(screen(AppearanceSettings(theme:p.id),dark));await tester.pumpAndSettle();
   expect(tester.takeException(),isNull,reason:'Workout ${p.id} $dark $width');
  }}
 }
 await tester.pumpWidget(const SizedBox.shrink());await tester.pumpAndSettle();
 });

 test('All palette text tokens meet contrast on main surfaces',(){
 for(final p in palettes){for(final dark in [false,true]){
  final d=Design(p,dark,'subtle');
  for(final s in [d.background,d.surface,d.elevated]){expect(contrast(d.ink,s),greaterThanOrEqualTo(4.5));expect(contrast(d.secondary,s),greaterThanOrEqualTo(4.5));expect(contrast(d.accentText,s),greaterThanOrEqualTo(4.5));expect(contrast(d.controlBorder,s),greaterThanOrEqualTo(3));}
 }}
 });
 testWidgets('Eight schemes and light/dark render through settings at small and wide sizes',(tester)async{
 tester.view.devicePixelRatio=1;tester.view.physicalSize=const Size(390,844);
 AppState? a;Store? db;
 await tester.runAsync(() async{await initializeDateFormatting('de_DE');sqfliteFfiInit();db=await Store.open(factory:databaseFactoryFfi,path:inMemoryDatabasePath);a=await AppState.load(db!);await a!.setBodyModel('neutral');});
 addTearDown(() async {tester.view.resetPhysicalSize();tester.view.resetDevicePixelRatio();await db?.close();});
 await tester.pumpWidget(RepLog(state:a!));await tester.pumpAndSettle();
 expect(find.text('Heute'),findsWidgets);expect(find.byType(RepLogMark),findsWidgets);expect(tester.takeException(),isNull);
 expect(tester.getRect(find.byType(ListView)).bottom,greaterThan(tester.getRect(find.byType(GlassSurface)).top));
 await tester.tap(find.byTooltip('Einstellungen'));await tester.pumpAndSettle();
 await tester.tap(find.text('Erscheinungsbild'));await tester.pumpAndSettle();
 expect(find.text('Farbschema'),findsOneWidget);
 for(final width in [320.0,390.0,430.0,1100.0]){
 tester.view.physicalSize=Size(width,900);
 for(final p in palettes){for(final mode in ['light','dark']){
  await tester.runAsync(()=>a!.setAppearance(AppearanceSettings(theme:p.id,mode:mode)));
  await tester.pumpAndSettle();
  expect(tester.takeException(),isNull,reason:'${p.id} $mode $width');
  final context=tester.element(find.text('Farbschema'));
  expect(Theme.of(context).extension<Design>()!.palette.id,p.id);
 }}
 }
 });
}
