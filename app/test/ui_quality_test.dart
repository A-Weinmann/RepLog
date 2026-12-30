import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/reminders.dart';
import 'package:replog/core/storage.dart';
import 'package:replog/design/color_space.dart';
import 'package:replog/design/theme.dart';
import 'package:replog/design/widgets.dart';

void main(){
 test('Concentric radii, adaptive borders and dark elevation across all palettes',(){
  expect(Space.innerRadius(24,8),16);
  expect(Space.innerRadius(16,4),12);
  expect(Space.innerRadius(4,8),0);
  for(final p in palettes){
   final d=Design(p,true,'subtle'),light=Design(p,false,'subtle');
   expect(d.background.computeLuminance(),lessThan(d.surface.computeLuminance()));
   expect(d.surface.computeLuminance(),lessThan(d.elevated.computeLuminance()));
   expect(d.borderSubtle.a,closeTo(.17,.001));
   expect(light.borderSubtle.a,closeTo(.12,.001));
   expect(d.shadow.a,0);
   for(final design in [d,light]){
    expect(contrast(design.borderStrong,design.elevated),greaterThanOrEqualTo(3));
    expect(contrast(design.ink,design.selectedSurface),greaterThanOrEqualTo(4.5));
   }
  }
 });
 test('OKLab preserves endpoints, finite gamut and alpha',(){
  const a=Color(0xFFFF0000),b=Color(0xFF0000FF);
  expect(perceptualMix(a,b,0),a);expect(perceptualMix(a,b,1),b);
  final middle=perceptualMix(a,b,.5);
  expect(middle.r,greaterThan(.4));expect(middle.b,greaterThan(.4));
  for(final p in palettes){for(final values in [p.light,p.dark]){
   for(var i=0;i<=10;i++){final mixed=perceptualMix(values[2],values[3],i/10);
    for(final channel in [mixed.r,mixed.g,mixed.b]){expect(channel.isFinite,isTrue);expect(channel,inInclusiveRange(0,1));}
   }
  }}
 });
 test('iOS daily and selected-weekday reminder capacity',(){
  final r=ReminderSettings(reminders:[
   Reminder(id:'daily',title:'Training',hour:12,minute:0,days:[1,2,3,4,5,6,7]),
   Reminder(id:'days',title:'Routine',hour:10,minute:0,days:[1,3,5]),
   Reminder(id:'off',title:'Pause',hour:10,minute:0,days:[2],enabled:false)
  ]);
  expect(r.iosRoutineSlots,4);
 });
 testWidgets('Native reduced transparency skips the backdrop filter',(tester)async{
  await tester.pumpWidget(MaterialApp(theme:appTheme(const AppearanceSettings(glass:'enhanced'),false),
   home:const Scaffold(body:OpaqueMaterials(enabled:true,child:GlassPreview()))));
  expect(find.descendant(of:find.byType(GlassSurface),matching:find.byType(BackdropFilter)),findsNothing);
  expect(tester.takeException(),isNull);
 });
}
