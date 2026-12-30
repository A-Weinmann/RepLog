import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../core/exercise_catalog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/model.dart';
import '../core/scope.dart';
import '../core/remote.dart';
import '../design/theme.dart';
import '../design/widgets.dart';
import 'training.dart';
import 'tutorial.dart';

class CatalogScreen extends StatefulWidget {
 final bool select;
 const CatalogScreen({super.key,this.select=false});
 @override State<CatalogScreen> createState()=>_CatalogScreenState();
}
class _CatalogScreenState extends State<CatalogScreen>{
 String query='',region='Alle',muscle='Alle',equipment='Alle';
 final selected=<String>{};
 bool importing=false;
 Future<void> importBundle() async{
 final a=AppScope.of(context);setState(()=>importing=true);
 try{
 final picked=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['json'],withData:true);
 if(picked==null)return;
 final file=picked.files.single;final bytes=file.bytes??await File(file.path!).readAsBytes();
 if(bytes.length>100*1024*1024)throw const FormatException('Datei ist größer als 100 MB.');
 final bundle=validateCatalogBundle(jsonDecode(utf8.decode(bytes)));
 if(!mounted)return;
 if(await confirm(context,'Übungen und Pläne ergänzen?','${rows(bundle["exercises"]).length} Übungen und ${rows(bundle["plans"]).length} Pläne. Deine vorhandenen Übungen, Trainings und Bilder bleiben erhalten.',action:'Importieren')&&mounted){
 await a.edit((s)=>mergeCatalogBundle(s,bundle));if(mounted)message(context,'Bibliothek und Pläne ergänzt.');
 }
 }catch(e){if(mounted)message(context,e);}finally{if(mounted)setState(()=>importing=false);}
 }
 Widget dropdown(String label,String current,List<String> options,ValueChanged<String> change)=>DropdownButtonFormField<String>(
 key:ValueKey('$label:$current'),initialValue:current,isExpanded:true,decoration:InputDecoration(labelText:label),
 items:options.map((x)=>DropdownMenuItem(value:x,child:Text(x,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v){if(v!=null)setState(()=>change(v));});
 @override Widget build(BuildContext context){
 final a=AppScope.of(context),all=rows(a.snapshot['exercises']);
 final equipmentOptions=['Alle',...({ ...exerciseTypes,...all.where((e)=>e['archived']!=true).map(equipmentOf)}.toList()..sort())];
 final muscleOptions=['Alle',...(region=='Alle'?regionMuscles.values.expand((x)=>x).toSet().toList():regionMuscles[region]!)];
 final exercises=matchingExercises(all,query:query,region:region,muscle:muscle,equipment:equipment);
 final items=<Object>[];
 String? last;
 for(final e in exercises){final group=groupLabel(e,region,muscle);if(group!=last){items.add(group);last=group;}items.add(e);}
 return Scaffold(appBar:AppBar(title:Text(widget.select?'Übungen auswählen':'Übungen'),actions:[
 if(!widget.select)PopupMenuButton<String>(tooltip:'Bibliothek verwalten',onSelected:(v) async{
 if(v=='import'){await importBundle();return;}
 if(v=='defaults'&&await confirm(context,'Standardbibliothek ergänzen?','Fehlende Standardübungen werden hinzugefügt. Bestehende Daten bleiben unverändert.')&&context.mounted)await perform(context,()=>a.edit(mergeStarterCatalog));
 },itemBuilder:(_)=>const [PopupMenuItem(value:'import',child:Text('Übungen und Pläne importieren')),PopupMenuItem(value:'defaults',child:Text('Standardbibliothek ergänzen'))]),
 IconButton(tooltip:'Eigene Übung anlegen',onPressed:()=>push(context,const ExerciseEditor()),icon:const Icon(Icons.add))
 ]),body:SafeArea(top:false,child:Column(children:[
 Expanded(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:920),child:ListView.builder(
 padding:const EdgeInsets.fromLTRB(20,16,20,20),itemCount:items.length+1,itemBuilder:(c,i){
 if(i==0)return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 TextField(onChanged:(v)=>setState(()=>query=v),decoration:const InputDecoration(labelText:'Übung suchen',prefixIcon:Icon(Icons.search))),
 const Gap(8),Wrap(spacing:8,runSpacing:4,children:regions.map((r)=>ChoiceChip(label:Text(r),selected:region==r,onSelected:(_)=>setState((){region=r;muscle='Alle';}))).toList()),
 const Gap(8),dropdown('Muskelgruppe',muscle,muscleOptions,(v)=>muscle=v),const Gap(8),dropdown('Ausrüstung',equipment,equipmentOptions,(v)=>equipment=v),
 const Gap(8),Text('${exercises.length} Übungen${widget.select?' · ${selected.length} ausgewählt':''}',style:context.typography.bodySmall),
 if(exercises.isEmpty)const EmptyNotice('Keine passenden Übungen. Ändere die Filter oder lege eine eigene Übung an.'),
 if(importing)const LinearProgressIndicator(),
 ]);
 final row=items[i-1];if(row is String)return Section(row);
 final e=row as Json;final id=e['id'] as String,p=primaryLabels(e),secondary=secondaryLabels(e);
 return Column(children:[ListTile(contentPadding:const EdgeInsets.symmetric(vertical:6),leading:EquipmentImage(e),minTileHeight:84,
 title:Text(e['name'],style:context.typography.titleLarge),subtitle:Text([equipmentOf(e),if(p.isNotEmpty)p.join(', '),if(muscle!='Alle'&&muscleRank(e,muscle)==1)'Sekundär: ${secondary.join(", ")}'].join(' · ')),
 selected:selected.contains(id),trailing:widget.select?Checkbox(value:selected.contains(id),semanticLabel:'${e["name"]} auswählen',onChanged:(_)=>setState(()=>selected.contains(id)?selected.remove(id):selected.add(id))):const Icon(Icons.chevron_right),
 onTap:()=>widget.select?setState(()=>selected.contains(id)?selected.remove(id):selected.add(id)):push(context,ExerciseDetail(id:id))),const Divider(height:1)]);
 })))),
 Padding(padding:const EdgeInsets.fromLTRB(20,8,20,16),child:SizedBox(width:double.infinity,child:FilledButton.icon(
 onPressed:widget.select?(selected.isEmpty?null:()=>Navigator.pop(context,selected.toList())):()=>push(context,const ExerciseEditor()),
 icon:const Icon(Icons.add),label:Text(widget.select?'Auswahl hinzufügen (${selected.length})':'Eigene Übung hinzufügen'))))
 ])));
 }
}
class ExerciseDetail extends StatefulWidget{
 final String id;const ExerciseDetail({super.key,required this.id});
 @override State<ExerciseDetail> createState()=>_ExerciseDetailState();
}
class _ExerciseDetailState extends State<ExerciseDetail>{
 bool original=false;
 @override Widget build(BuildContext context){
 final a=AppScope.of(context),s=a.snapshot;
 final e=findById(rows(s['exercises']),widget.id);
 if(e==null)return const Scaffold(body:Center(child:Text('Übung nicht gefunden.')));
 final h=history(s,widget.id);
 return Scaffold(appBar:AppBar(title:const Text('Übungsdetail'),actions:[IconButton(tooltip:'Bearbeiten',onPressed:()=>push(context,ExerciseEditor(existing:e)),icon:const Icon(Icons.edit_outlined))]),
 body:ScreenBody(children:[
 Text(e['name'],style:context.typography.headlineLarge),Text(equipmentOf(e),style:context.typography.bodySmall),const Gap(),
 EquipmentImage(e,height:205,original:original),
 if(e['photo']!=null&&e['customIllustration']!=null) TextButton(onPressed:()=>setState(()=>original=!original),child:Text(original?'Illustration ansehen':'Originalfoto ansehen')),
 const Gap(8),TutorialButton(e),
 const Section('Zielmuskeln'),Text('Primär: ${primaryLabels(e).join(", ")}'),if(secondaryLabels(e).isNotEmpty)Text('Sekundär: ${secondaryLabels(e).join(", ")}'),const Gap(8),MuscleBody(primary:strings(e['primary']),secondary:strings(e['secondary']),primaryDetails:strings(e['primaryDetails']??[]),secondaryDetails:strings(e['secondaryDetails']??[]),bodyModel:a.bodyModel??'neutral'),
 const Section('Letztes Training'),if(h.isEmpty)const EmptyNotice('Für diese Übung gibt es noch keine Sätze.')else Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Metric('Maximalgewicht',kg(h.last['max']),unit:'kg'),Text('${dateLabel(h.last['date'])} · ${rows(h.last['sets']).length} Sätze')])),
 if(e['settings']!='')...[const Section('Geräteeinstellungen'),Text(e['settings'])],if(e['notes']!='')...[const Section('Notizen'),Text(e['notes'])],
 TextButton(onPressed:() async {if(await confirm(context,'Übung archivieren?','Historische Trainingseinheiten bleiben erhalten.',action:'Archivieren')&&context.mounted){await perform(context,() async {await a.edit((x){findById(rows(x['exercises']),widget.id)!['archived']=true;});if(context.mounted)Navigator.pop(context);});}},child:const Text('Übung archivieren'))
 ],bottom:FilledButton(onPressed:a.saving?null:() async{
 await perform(context,() async {await a.edit((x){x['active']??=beginWorkout(x);rows(x['active']['exercises']).add(makeEntry(x,e));});if(context.mounted)push(context,const WorkoutScreen());});
 },child:const Text('Zum Training hinzufügen'))));
 }
}
class ExerciseEditor extends StatefulWidget{
 final Json? existing;const ExerciseEditor({super.key,this.existing});
 @override State<ExerciseEditor> createState()=>_ExerciseEditorState();
}
class _ExerciseEditorState extends State<ExerciseEditor>{
 final form=GlobalKey<FormState>();
 late final TextEditingController name,notes,settings;
 late String type;
 late Set<String> primary,secondary,primaryDetails,secondaryDetails;
 late String activity; late final TextEditingController equipment;
 String? photo,illustration;
 bool busy=false;
 @override void initState(){super.initState();final e=widget.existing;name=TextEditingController(text:e?['name']??'');notes=TextEditingController(text:e?['notes']??'');settings=TextEditingController(text:e?['settings']??'');type=e?['type']??exerciseTypes.first;primary={...strings(e?['primary']??[])};secondary={...strings(e?['secondary']??[])};primaryDetails={...strings(e?['primaryDetails']??[])};secondaryDetails={...strings(e?['secondaryDetails']??[])};activity=e?['activity']??'Kraft';equipment=TextEditingController(text:e?['equipmentDetail']??'');photo=e?['photo'];illustration=e?['customIllustration'];}
 @override void dispose(){name.dispose();notes.dispose();settings.dispose();equipment.dispose();super.dispose();}
 Future<void> image(ImageSource source,{bool art=false}) async{
 try{final file=await ImagePicker().pickImage(source:source,maxWidth:1600,maxHeight:1600,imageQuality:82);if(file==null)return;
 final bytes=await file.readAsBytes();if(bytes.length>2150000)throw const FormatException('Bild zu groß. Bitte ein kleineres Bild auswählen.');
 final mime=bytes.length>=12&&bytes[0]==82&&bytes[1]==73&&bytes[8]==87?'webp':bytes.length>2&&bytes[0]==137&&bytes[1]==80?'png':bytes.length>2&&bytes[0]==255&&bytes[1]==216?'jpeg':null;
 if(mime==null)throw const FormatException('Bitte JPEG, PNG oder WebP verwenden.');
 final data='data:image/$mime;base64,${base64Encode(bytes)}';if(mounted)setState(()=>art?illustration=data:photo=data);
 }catch(e){if(mounted)message(context,e);}
 }
 Future<void> recognize() async {
 if(photo==null||busy)return;
 final selectedPhoto=photo!;
 setState(()=>busy=true);
 try{
 final secrets=const FlutterSecureStorage();
 final base=await secrets.read(key:'serverBase')??'',token=await secrets.read(key:'serverToken')??'';
 final client=RemoteClient(base,token);
 final target=client.endpoint('recognize');
 if(!mounted)return;
 if(!await confirm(context,'Foto an eigenen KI-Dienst senden?','Empfänger: ${target.origin}. Das ausgewählte Foto wird zur Geräteerkennung an deinen konfigurierten Server gesendet; dort können eigene KI-Dienste es verarbeiten. Die Antwort ist ein Vorschlag. Es werden keine Trainingsprotokolle übertragen.',action:'Foto senden')||!mounted)return;
 final x=await client.recognize(selectedPhoto);
 if(!mounted)return;
 if(await confirm(context,'Vorschlag: ${x['name']}','${x['type']}\nPrimär: ${strings(x["primary"]).join(", ")}\nSekundär: ${strings(x["secondary"]).join(", ")}\n${x["notes"]}',action:'Übernehmen')&&mounted){setState((){name.text=x['name'];type=x['type'];primary=strings(x['primary']).toSet();secondary=strings(x['secondary']).where((m)=>!primary.contains(m)).toSet();notes.text=x['notes'];primaryDetails.clear();secondaryDetails.clear();equipment.clear();activity='Kraft';});}
 }catch(e){if(mounted)message(context,e);}finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context){final a=AppScope.of(context);final preview={'name':name.text,'type':type,'photo':photo,'customIllustration':illustration};
 return Scaffold(appBar:AppBar(title:Text(widget.existing==null?'Übung hinzufügen':'Übung bearbeiten')),body:Form(key:form,child:ScreenBody(children:[
 TextFormField(controller:name,decoration:const InputDecoration(labelText:'Übungsname'),validator:(t)=>t==null||t.trim().isEmpty?'Name erforderlich':null),const Gap(),
 DropdownButtonFormField<String>(initialValue:type,decoration:const InputDecoration(labelText:'Gerätetyp'),items:exerciseTypes.map((t)=>DropdownMenuItem(value:t,child:Text(t))).toList(),onChanged:(v)=>setState(()=>type=v??type)),
 const Gap(8),TextFormField(controller:equipment,maxLength:128,decoration:const InputDecoration(labelText:'Ausrüstung (optional)',hintText:'z. B. Smith-Maschine')),DropdownButtonFormField<String>(initialValue:activity,decoration:const InputDecoration(labelText:'Aktivität'),items:activityKinds.map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),onChanged:(v)=>setState(()=>activity=v??'Kraft')),
 const Section('Originalfoto'),EquipmentImage(preview,height:154,original:true),const Gap(8),
 Wrap(spacing:8,runSpacing:8,children:[if(Platform.isAndroid||Platform.isIOS)OutlinedButton.icon(onPressed:()=>image(ImageSource.camera),icon:const Icon(Icons.photo_camera_outlined),label:const Text('Fotografieren')),OutlinedButton.icon(onPressed:()=>image(ImageSource.gallery),icon:const Icon(Icons.photo_library_outlined),label:const Text('Foto auswählen')),if(photo!=null)TextButton(onPressed:()=>setState(()=>photo=null),child:const Text('Foto entfernen'))]),
 if(photo!=null)OutlinedButton(onPressed:busy?null:recognize,child:Text(busy?'KI-Vorschlag wird geladen…':'Gerät erkennen (optional)')),
 const Section('Illustration'),Text('Separates Bild. Das Originalfoto bleibt unverändert.',style:context.typography.bodySmall),const Gap(8),if(illustration!=null)EquipmentImage(preview,height:154),
 OutlinedButton.icon(onPressed:()=>image(ImageSource.gallery,art:true),icon:const Icon(Icons.image_outlined),label:const Text('Illustration importieren')),if(illustration!=null)TextButton(onPressed:()=>setState(()=>illustration=null),child:const Text('Illustration entfernen')),
 const Section('Primäre Muskeln'),Wrap(spacing:8,runSpacing:4,children:muscles.map((m)=>FilterChip(label:Text(m),selected:primary.contains(m),onSelected:(v)=>setState((){if(v){primary.add(m);secondary.remove(m);}else{primary.remove(m);}}))).toList()),
 const Section('Sekundäre Muskeln'),Wrap(spacing:8,runSpacing:4,children:muscles.map((m)=>FilterChip(label:Text(m),selected:secondary.contains(m),onSelected:primary.contains(m)?null:(v)=>setState((){if(v){secondary.add(m);}else{secondary.remove(m);}}))).toList()),
 const Section('Feine Muskelgruppen – primär'),Wrap(spacing:8,runSpacing:4,children:muscleDetailParents.keys.map((m)=>FilterChip(label:Text(m),selected:primaryDetails.contains(m),onSelected:(v)=>setState((){if(v){primaryDetails.add(m);secondaryDetails.remove(m);final parent=muscleDetailParents[m];if(parent!=null){primary.add(parent);secondary.remove(parent);}}else{primaryDetails.remove(m);}}))).toList()),
 const Section('Feine Muskelgruppen – sekundär'),Wrap(spacing:8,runSpacing:4,children:muscleDetailParents.keys.map((m)=>FilterChip(label:Text(m),selected:secondaryDetails.contains(m),onSelected:primaryDetails.contains(m)?null:(v)=>setState((){if(v){secondaryDetails.add(m);final parent=muscleDetailParents[m];if(parent!=null&&!primary.contains(parent))secondary.add(parent);}else{secondaryDetails.remove(m);}}))).toList()),
 const Section('Notizen'),TextFormField(controller:settings,decoration:const InputDecoration(labelText:'Geräteeinstellungen'),maxLines:2),const Gap(),TextFormField(controller:notes,decoration:const InputDecoration(labelText:'Notiz'),maxLines:3)
 ],bottom:FilledButton(onPressed:a.saving||busy?null:() async{
 if(!form.currentState!.validate())return;
 await perform(context,() async {await a.edit((x){final e=exercise(id:widget.existing?['id'],name:name.text.trim(),type:type,primary:primary.toList(),secondary:secondary.toList(),notes:notes.text,settings:settings.text);e['primaryDetails']=primaryDetails.where((m)=>muscleDetailParents[m]==null||primary.contains(muscleDetailParents[m])).toList();e['secondaryDetails']=secondaryDetails.where((m)=>muscleDetailParents[m]==null||primary.contains(muscleDetailParents[m])||secondary.contains(muscleDetailParents[m])).toList();e['activity']=activity;if(equipment.text.trim().isNotEmpty)e['equipmentDetail']=equipment.text.trim();if(widget.existing?['aliases']!=null)e['aliases']=widget.existing!['aliases'];if(widget.existing?['illustration']!=null)e['illustration']=widget.existing!['illustration'];if(photo!=null)e['photo']=photo;if(illustration!=null)e['customIllustration']=illustration;if(widget.existing?['archived']==true)e['archived']=true;final es=rows(x['exercises']);final index=es.indexWhere((v)=>v['id']==e['id']);if(index<0){es.add(e);}else{es[index]=e;}});if(context.mounted)Navigator.pop(context);});
 },child:const Text('Übung speichern')))));
 }
}
