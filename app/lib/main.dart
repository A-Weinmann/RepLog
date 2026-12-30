import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'design/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/storage.dart';
import 'core/scope.dart';
import 'design/theme.dart';
import 'screens/home.dart';
import 'screens/body_preference.dart';

bool _licensesRegistered=false;

Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 if(!_licensesRegistered){
  LicenseRegistry.addLicense(() async* {
   final text=await rootBundle.loadString('assets/fonts/OFL.txt');
   yield LicenseEntryWithLineBreaks(const ['Manrope'],text);
  });
  _licensesRegistered=true;
 }
 await initializeDateFormatting('de_DE');
 try {final state=await AppState.load(await Store.open());runApp(RepLog(state:state));}
 catch(e){runApp(MaterialApp(theme:appTheme(const AppearanceSettings(),false),home:Scaffold(body:SafeArea(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Lokale Daten konnten nicht geöffnet werden.'),const Text('Es wurden keine Daten absichtlich zurückgesetzt. Bitte App erneut starten oder Speicherzugriff prüfen.'),const SizedBox(height:16),FilledButton(onPressed:main,child:const Text('Erneut versuchen'))]))))));}
}
final _reduceTransparency=const EventChannel('replog/reduceTransparency').receiveBroadcastStream();
class RepLog extends StatelessWidget {
 final AppState state;
 const RepLog({super.key,required this.state});
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:state,builder:(c,_){
  final a=state.appearance;
  return AppScope(state:state,child:MaterialApp(title:'RepLog',debugShowCheckedModeBanner:false,
  locale:const Locale('de','DE'),supportedLocales:const [Locale('de','DE')],
  localizationsDelegates:const [GlobalMaterialLocalizations.delegate,GlobalWidgetsLocalizations.delegate,GlobalCupertinoLocalizations.delegate],
  theme:appTheme(a,false),darkTheme:appTheme(a,true),
  themeMode:switch(a.mode){'light'=>ThemeMode.light,'dark'=>ThemeMode.dark,_=>ThemeMode.system},
  themeAnimationDuration:Duration(milliseconds:a.reduceMotion?0:160),
  builder:(context,child){
   final m=MediaQuery.of(context);
   final content=MediaQuery(data:m.copyWith(disableAnimations:m.disableAnimations||a.reduceMotion),child:child!);
   return Platform.isIOS?StreamBuilder<dynamic>(stream:_reduceTransparency,builder:(c,snapshot)=>OpaqueMaterials(enabled:snapshot.data==true||snapshot.hasError,child:content)):content;
  },
  home:const _EntryGate()));
 });
}

/// Rebuild the first-run gate from the persisted preference, not the route.
class _EntryGate extends StatelessWidget{
 const _EntryGate();
 @override Widget build(BuildContext context)=>AppScope.of(context).bodyModel==null?const BodyPreferenceScreen(firstRun:true):const HomeShell();
}
