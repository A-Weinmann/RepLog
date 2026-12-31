import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/model.dart';
import '../core/remote.dart';
import '../core/scope.dart';
import '../design/theme.dart';
import '../design/brand.dart';
import '../design/widgets.dart';
import 'reminders.dart';
import 'body_preference.dart';
import '../core/body_model.dart';
import '../core/launcher_icon_bridge.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Einstellungen')),
      body: ScreenBody(children: [
        const Section('Personalisierung'),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.palette_outlined),
          title: const Text('Erscheinungsbild'),
          subtitle: Text(
            palettes.firstWhere((p) => p.id == app.appearance.theme).name,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => push(context, const AppearanceScreen()),
        ),
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.accessibility_new_outlined),
          title: const Text('Körperdarstellung'),
          subtitle: Text(bodyModelLabel(app.bodyModel ?? 'neutral')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => push(context, const BodyPreferenceScreen()),
        ),
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.notifications_outlined),
          title: const Text('Erinnerungen'),
          subtitle: const Text('Uhrzeiten, Wiederholungen und Satzpausen'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => push(context, const ReminderScreen()),
        ),
        const Section('Daten und Integrationen'),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.backup_outlined),
          title: const Text('Datensicherung'),
          subtitle: const Text('JSON, CSV und Wiederherstellung'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => push(context, const BackupScreen()),
        ),
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.sync_outlined),
          title: const Text('Eigener Server / KI'),
          subtitle: const Text('Optionale, manuelle Synchronisierung'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => push(context, const ServerScreen()),
        ),
        const Section('Allgemein'),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.privacy_tip_outlined),
          title: const Text('Datenschutz'),
          subtitle: const Text('Lokale Daten und optionale Verbindungen'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => push(context, const DataPrivacyScreen()),
        ),
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.info_outline),
          title: const Text('Über RepLog'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => push(context, const AboutScreen()),
        ),
      ]),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Über RepLog')),
    body: ScreenBody(children: [
      const RepLogBrand(),
      const Gap(),
      Text('Version 0.2.1 · Pre-Alpha', style: context.typography.bodySmall),
      const Gap(),
      const Text('RepLog ist ein lokal nutzbares Trainingstagebuch ohne verpflichtendes Konto. Die App befindet sich in Entwicklung.'),
      const Gap(),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.description_outlined),
        title: const Text('Drittanbieter-Lizenzen'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showLicensePage(
          context: context,
          applicationName: 'RepLog',
          applicationVersion: '0.2.1',
        ),
      ),
    ]),
  );
}

class AppearanceScreen extends StatelessWidget{
 const AppearanceScreen({super.key});
 @override Widget build(BuildContext context){
 final a=AppScope.of(context),settings=a.appearance;
 return Scaffold(appBar:AppBar(title:const Text('Erscheinungsbild')),body:ScreenBody(children:[
 Text('Darstellungsmodus',style:context.typography.titleLarge),const Gap(8),
 SegmentedButton<String>(segments:const [ButtonSegment(value:'light',label:Text('Hell')),ButtonSegment(value:'dark',label:Text('Dunkel')),ButtonSegment(value:'system',label:Text('System'))],selected:{settings.mode},onSelectionChanged:(v)=>perform(context,()=>a.setAppearance(settings.copy(mode:v.first)))),
 const Section('Farbschema'),LayoutBuilder(builder:(c,b){
 final cols=b.maxWidth>=560?3:b.maxWidth>=340?2:1, width=(b.maxWidth-(cols-1)*12)/cols;
 return Wrap(spacing:12,runSpacing:12,children:palettes.map((p){
 final current=p.id==settings.theme,colors=context.design.dark?p.dark:p.light;
 return SizedBox(width:width,child:Semantics(button:true,selected:current,label:p.name,child:InkWell(onTap:()=>perform(context,()=>a.setAppearance(settings.copy(theme:p.id))),borderRadius:BorderRadius.circular(Space.panelRadius),child:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:context.design.elevated,border:Border.all(color:current?context.design.focus:context.design.controlBorder,width:current?2:1),borderRadius:BorderRadius.circular(Space.panelRadius)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 ClipRRect(borderRadius:Space.concentric(Space.panelRadius,Space.m),child:Row(children:colors.map((color)=>Expanded(child:Container(height:24,color:color))).toList())),const Gap(8),
 Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:Text(p.name,style:context.typography.labelMedium)),if(current)Icon(Icons.check_circle_outline,color:context.design.accentText,size:20)]),
 if(current)Text('Ausgewählt',style:context.typography.labelSmall)
 ])))));
 }).toList());}),
 const Gap(8),Text('Das Logo übernimmt dein Farbschema. Auf Android wird auch das App-Symbol aktualisiert; der Startbildschirm kann verzögert reagieren.',style:context.typography.bodySmall),
 if(Platform.isIOS)...[
  const Gap(8),OutlinedButton.icon(onPressed:()=>perform(context,()async{await LauncherIconBridge.applyIOS(settings.theme);if(context.mounted)message(context,'App-Symbol übernommen.');}),icon:const Icon(Icons.apps),label:const Text('iPhone-App-Symbol übernehmen')),
  Text('Das iPhone verwaltet sein App-Symbol separat. Der Farbschemawechsel in der App funktioniert unabhängig davon.',style:context.typography.bodySmall),
 ],
 if(a.launcherIconError!=null)Text(a.launcherIconError!,style:context.typography.bodySmall),
 const Section('Glaseffekte'),SegmentedButton<String>(segments:const [ButtonSegment(value:'off',label:Text('Aus')),ButtonSegment(value:'subtle',label:Text('Dezent')),ButtonSegment(value:'enhanced',label:Text('Verstärkt'))],selected:{settings.glass},onSelectionChanged:(v)=>perform(context,()=>a.setAppearance(settings.copy(glass:v.first)))),
 const Gap(),const GlassPreview(),
 const Gap(),SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Reduzierte Bewegung'),subtitle:const Text('Systemeinstellungen haben Vorrang.'),value:settings.reduceMotion,onChanged:(v)=>perform(context,()=>a.setAppearance(settings.copy(reduceMotion:v)))),
 const Section('Vorschau'),Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const RepLogBrand(size:64),const Gap(),MuscleBody(primary:const ['Brust'],secondary:const ['Trizeps'],bodyModel:a.bodyModel??'neutral'),const Gap(),const Metric('Beispiel für die Darstellung','65',unit:'kg'),FilledButton(onPressed:()=>message(context,'Das Erscheinungsbild ist lokal gespeichert.'),child:const Text('Vorschau') )]))
 ]));
 }
}
class BackupScreen extends StatefulWidget{
 const BackupScreen({super.key});
 @override State<BackupScreen> createState()=>_BackupScreenState();
}
class _BackupScreenState extends State<BackupScreen>{
 bool busy=false;
 Future<void> save(String extension,String content) async{
 setState(()=>busy=true);
 try{
 final bytes=Uint8List.fromList(utf8.encode(content));
 final path=await FilePicker.platform.saveFile(dialogTitle:'Sicherung speichern',fileName:'replog-${dayKey(DateTime.now())}.$extension',type:FileType.custom,allowedExtensions:[extension],bytes:bytes);
 if(path==null)return;
 if(Platform.isWindows||Platform.isLinux||Platform.isMacOS)await File(path).writeAsBytes(bytes,flush:true);
 if(mounted)message(context,'Datei gespeichert.');
 }catch(e){if(mounted)message(context,e);}finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> restore() async{
 final a=AppScope.of(context);setState(()=>busy=true);
 try{
 final picked=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['json'],withData:false,withReadStream:true);if(picked==null)return;
 final f=picked.files.single;
 const limit=100*1024*1024;
 if(f.size>limit)throw const FormatException('Sicherung ist größer als 100 MB.');
 final stream=f.readStream??(f.path==null?null:File(f.path!).openRead());
 if(stream==null)throw const FormatException('Sicherung konnte nicht geöffnet werden.');
 final buffer=BytesBuilder(copy:false);
 await for(final chunk in stream){
  if(buffer.length+chunk.length>limit)throw const FormatException('Sicherung ist größer als 100 MB.');
  buffer.add(chunk);
 }
 final bytes=buffer.takeBytes();
 final snapshot=validateSnapshot(jsonDecode(utf8.decode(bytes)));
 if(!mounted)return;
 if(await confirm(context,'Sicherung wiederherstellen?','Die lokalen Trainingsdaten werden durch ${rows(snapshot['workouts']).length} Einheiten und ${rows(snapshot['exercises']).length} Übungen aus dieser Datei ersetzt. Sichere den aktuellen Stand zuvor.',action:'Wiederherstellen')&&mounted){await a.replace(snapshot);if(mounted)message(context,'Sicherung wiederhergestellt.');}
 }catch(e){if(mounted)message(context,e);}finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context){
 final a=AppScope.of(context);
 return Scaffold(appBar:AppBar(title:const Text('Datensicherung')),body:ScreenBody(children:[
 const Text('JSON sichert Übungen, Pläne, Trainingseinheiten, laufendes Training und eingebettete Bilder. CSV dient der Auswertung und ist keine vollständige Sicherung.'),
 const Gap(),FilledButton.icon(onPressed:busy?null:()=>save('json',const JsonEncoder.withIndent('  ').convert(a.snapshot)),icon:const Icon(Icons.save_alt),label:const Text('JSON-Sicherung exportieren')),
 const Gap(8),OutlinedButton.icon(onPressed:busy?null:()=>save('csv',toCsv(a.snapshot)),icon:const Icon(Icons.table_chart_outlined),label:const Text('CSV exportieren')),
 const Section('Wiederherstellen'),OutlinedButton.icon(onPressed:busy?null:restore,icon:const Icon(Icons.restore_outlined),label:const Text('JSON importieren')),
 const Gap(),Text('Auch vorhandene RepLog-Web-Exporte (Version 1) werden geprüft. Das Erscheinungsbild wird bei einem Import nicht geändert.',style:context.typography.bodySmall)
 ]));
 }
}
class ServerScreen extends StatefulWidget{
 const ServerScreen({super.key});
 @override State<ServerScreen> createState()=>_ServerScreenState();
}
class _ServerScreenState extends State<ServerScreen>{
 final base=TextEditingController(),token=TextEditingController();final secrets=const FlutterSecureStorage();
 bool busy=true;String? status;
 @override void initState(){super.initState();load();}
 Future<void> load() async {try{final b=await secrets.read(key:'serverBase'),t=await secrets.read(key:'serverToken');if(mounted){base.text=b??'';token.text=t??'';}}catch(e){if(mounted)message(context,e);}finally{if(mounted)setState(()=>busy=false);}}
 @override void dispose(){base.dispose();token.dispose();super.dispose();}
 RemoteClient get client=>RemoteClient(base.text,token.text);
 Future<void> run(Future<void> Function() task) async{setState(()=>busy=true);try{await task();}catch(e){if(mounted)message(context,e);}finally{if(mounted)setState(()=>busy=false);}}
 Future<void> save() async{client.endpoint('sync');await secrets.write(key:'serverBase',value:base.text.trim());await secrets.write(key:'serverToken',value:token.text.trim());if(mounted)message(context,'Verbindung lokal gespeichert.');}
 Future<void> sync(bool push) async{
 final a=AppScope.of(context);final remote=await client.getRemote();if(!mounted)return;
 final revision=remote['revision'] as int;
 if(push){
 if(!await confirm(context,'Lokalen Stand hochladen?','Serverrevision $revision wird mit deinen kompletten lokalen Trainingsdaten und Bildern ersetzt. Bei einer zwischenzeitlichen Änderung wird der Vorgang abgebrochen.',action:'Hochladen')||!mounted)return;
 final result=await client.push(a.snapshot,revision);if(mounted)setState(()=>status='Hochgeladen · Revision ${result['revision']}');
 }else{
 if(remote['snapshot']==null)throw const FormatException('Server enthält noch keine Sicherung.');
 if(!await confirm(context,'Serverstand übernehmen?','Die lokalen Daten werden durch Serverrevision $revision ersetzt. Erstelle zuvor eine JSON-Sicherung.',action:'Übernehmen')||!mounted)return;
 await a.replace(remote['snapshot']);if(mounted)setState(()=>status='Übernommen · Revision $revision');
 }
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Eigener Server / KI')),body:ScreenBody(children:[
 const Text('Optional. Ohne Server funktionieren alle lokalen Trainingsfunktionen. Verwende nur einen eigenen, gesicherten RepLog-Server.'),
 const Gap(),TextField(controller:base,enabled:!busy,keyboardType:TextInputType.url,decoration:const InputDecoration(labelText:'HTTPS-Serveradresse')),const Gap(),TextField(controller:token,enabled:!busy,obscureText:true,decoration:const InputDecoration(labelText:'Server-Token')),
 const Gap(),FilledButton(onPressed:busy?null:()=>run(save),child:const Text('Verbindung speichern')),
 const Section('Manuelle Synchronisierung'),OutlinedButton.icon(onPressed:busy?null:()=>run(()=>sync(true)),icon:const Icon(Icons.cloud_upload_outlined),label:const Text('Lokalen Stand hochladen')),
 const Gap(8),OutlinedButton.icon(onPressed:busy?null:()=>run(()=>sync(false)),icon:const Icon(Icons.cloud_download_outlined),label:const Text('Serverstand übernehmen')),
 if(status!=null)...[const Gap(),Text(status!,style:context.typography.bodySmall)],
 const Section('KI-Erkennung'),const Text('Wenn der eigene Server eine lokale Bilderkennung anbietet, kannst du im Übungseditor ein Foto bewusst senden und den Vorschlag überprüfen. Eine automatische Illustrationserstellung ist noch nicht angebunden.')
 ]));
}

/// Product-specific explanation; public legal/privacy metadata still needs review.
class DataPrivacyScreen extends StatelessWidget{
 const DataPrivacyScreen({super.key});
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Datenschutz')),body:ScreenBody(children:[
  const Text('RepLog funktioniert ohne Konto und ohne verpflichtende Cloud.'),
  const Section('Lokale Daten'),
  const Text('Deine Trainings, Pläne, eigenen Übungen, Bilder und Einstellungen werden auf dem Gerät gespeichert. Benachrichtigungen werden vom Betriebssystem geplant.'),
  const Section('Optionale Verbindung'),
  const Text('Nur nach deiner Aktion werden Daten an deinen konfigurierten Server synchronisiert oder ein ausgewähltes Foto zur Geräteerkennung gesendet. Server und KI-Dienst werden von dir eingerichtet; ihre Speicherung und Verarbeitung hängt von dieser Konfiguration ab.'),
  const Section('Berechtigungen'),
  const Text('Kamera, Fotos und Benachrichtigungen sind optional. Du kannst Zugriffe in den Systemeinstellungen ändern. Training ohne diese Zugriffe bleibt möglich.'),
  const Section('Deine Daten sichern'),
  const Text('Exportiere JSON-Backups oder CSV zur Auswertung. Wiederherstellung ersetzt nach Bestätigung lokale Trainingsdaten. Extern gespeicherte Dateien und Serverdaten werden durch Entfernen der App nicht gelöscht.'),
  const Gap(8),OutlinedButton.icon(onPressed:()=>push(context,const BackupScreen()),icon:const Icon(Icons.backup_outlined),label:const Text('Datensicherung öffnen')),
 ]));
}
