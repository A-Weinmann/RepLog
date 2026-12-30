import 'dart:async';
import 'package:flutter/material.dart';
import '../core/model.dart';
import '../core/scope.dart';
import '../core/storage.dart';
import '../core/notification_bridge.dart';
import 'reminders.dart';
import '../design/theme.dart';
import '../design/widgets.dart';
import 'catalog.dart';
import 'tutorial.dart';

class PlanEditor extends StatefulWidget {
 final Json? plan;const PlanEditor({super.key,this.plan});
 @override State<PlanEditor> createState()=>_PlanEditorState();
}
class _PlanEditorState extends State<PlanEditor>{
 final form=GlobalKey<FormState>();
 late TextEditingController name,description;late List<Json> items;
 @override void initState(){super.initState();name=TextEditingController(text:widget.plan?['name']??'');description=TextEditingController(text:widget.plan?['description']??'');items=widget.plan==null?[]:rows(clone(widget.plan!)['items']);}
 @override void dispose(){name.dispose();description.dispose();super.dispose();}
 @override Widget build(BuildContext context){final a=AppScope.of(context);
 return Scaffold(appBar:AppBar(title:Text(widget.plan==null?'Neuer Trainingsplan':'Plan bearbeiten')),body:Form(key:form,child:ScreenBody(children:[
 TextFormField(controller:name,decoration:const InputDecoration(labelText:'Name'),validator:(t)=>t==null||t.trim().isEmpty?'Name erforderlich':null),const Gap(),
 TextFormField(controller:description,decoration:const InputDecoration(labelText:'Beschreibung'),maxLines:2),
 const Section('Übungen'),if(items.isEmpty)const EmptyNotice('Noch keine Übungen im Plan.'),
 for(var i=0;i<items.length;i++)...[
 ListTile(contentPadding:EdgeInsets.zero,title:Text(findById(rows(a.snapshot['exercises']),items[i]['exerciseId'])?['name']??'Archivierte Übung'),subtitle:Text(items[i]['setTargets']!=null?rows(items[i]['setTargets']).map((t)=>'${kg(t["weight"])} kg × ${t["reps"]}').join(' · '):'${items[i]["sets"]} × ${items[i]["reps"]} · ${kg(items[i]["weight"])} kg · ${items[i]["restSeconds"]} s Pause'),onTap:() async {final result=await showDialog<Json>(context:context,builder:(_)=>PlanTargetsEditor(value:items[i]));if(result!=null&&mounted)setState(()=>items[i]=result);},trailing:PopupMenuButton<String>(tooltip:'Übung sortieren oder entfernen',onSelected:(v)=>setState((){if(v=='remove'){items.removeAt(i);}else{final to=v=='up'?i-1:i+1;items.insert(to,items.removeAt(i));}}),itemBuilder:(_)=>[PopupMenuItem(value:'up',enabled:i>0,child:const Text('Nach oben')),PopupMenuItem(value:'down',enabled:i<items.length-1,child:const Text('Nach unten')),const PopupMenuItem(value:'remove',child:Text('Entfernen'))])),const Divider(height:1)
 ],
 OutlinedButton.icon(onPressed:() async {final ids=await Navigator.push<List<String>>(context,MaterialPageRoute(builder:(_)=>const CatalogScreen(select:true)));if(ids!=null&&mounted)setState(()=>items.addAll(ids.map((id)=>item(id))));},icon:const Icon(Icons.add),label:const Text('Übung hinzufügen')),
 if(widget.plan!=null)TextButton(onPressed:() async {if(await confirm(context,'Plan löschen?','Bereits gespeicherte Trainings bleiben unverändert.',action:'Löschen')&&context.mounted){await perform(context,() async {await a.edit((s)=>rows(s['plans']).removeWhere((p)=>p['id']==widget.plan!['id']));if(context.mounted)Navigator.pop(context);});}},child:const Text('Plan löschen'))
 ],bottom:FilledButton(onPressed:a.saving?null:() async{
 if(!form.currentState!.validate())return;
 await perform(context,() async {await a.edit((s){final plan={'id':widget.plan?['id']??uid(),'name':name.text.trim(),'description':description.text,'items':items};final plans=rows(s['plans']);final i=plans.indexWhere((p)=>p['id']==plan['id']);if(i<0){plans.add(plan);}else{plans[i]=plan;}});if(context.mounted)Navigator.pop(context);});
 },child:const Text('Plan speichern')))));
 }
}
class NumberEditor extends StatefulWidget {
 final Json value;final bool plan;
 const NumberEditor({super.key,required this.value,this.plan=false});
 @override State<NumberEditor> createState()=>_NumberEditorState();
}
class _NumberEditorState extends State<NumberEditor>{
 final form=GlobalKey<FormState>();late TextEditingController weight,reps,sets,rest,rpe;
 @override void initState(){super.initState();final v=widget.value;weight=TextEditingController(text:kg(v['weight']));reps=TextEditingController(text:v['reps'].toString());sets=TextEditingController(text:(v['sets']??3).toString());rest=TextEditingController(text:(v['restSeconds']??90).toString());rpe=TextEditingController(text:v['rpe']?.toString()??'');}
 @override void dispose(){for(final c in [weight,reps,sets,rest,rpe]){c.dispose();}super.dispose();}
 Widget field(TextEditingController c,String label,num min,num max,{bool integer=false,bool optional=false})=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextFormField(controller:c,keyboardType:TextInputType.numberWithOptions(decimal:!integer),decoration:InputDecoration(labelText:label),validator:(v){if(optional&&(v??'').isEmpty)return null;final n=integer?int.tryParse(v??''):double.tryParse((v??'').replaceAll(',','.'));return n==null||!n.isFinite||n<min||n>max?'Wert von $min bis $max erforderlich':null;}));
 @override Widget build(BuildContext context)=>AlertDialog(title:Text(widget.plan?'Planwerte':'Satz bearbeiten'),content:Form(key:form,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[field(weight,'Gewicht (kg)',0,5000),field(reps,'Wiederholungen',1,1000,integer:true),if(widget.plan)...[field(sets,'Sätze',1,30,integer:true),field(rest,'Pause (s)',0,3600,integer:true)]else field(rpe,'RPE (optional)',1,10,optional:true)]))),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Abbrechen')),FilledButton(onPressed:(){if(!form.currentState!.validate())return;final out={...widget.value,'weight':double.parse(weight.text.replaceAll(',','.')),'reps':int.parse(reps.text)};if(widget.plan){out.remove('setTargets');out['sets']=int.parse(sets.text);out['restSeconds']=int.parse(rest.text);}else if(rpe.text.isNotEmpty){out['rpe']=double.parse(rpe.text.replaceAll(',','.'));}else{out.remove('rpe');}Navigator.pop(context,out);},child:const Text('Übernehmen'))]);
}
class PlanTargetsEditor extends StatefulWidget {
 final Json value;const PlanTargetsEditor({super.key,required this.value});
 @override State<PlanTargetsEditor> createState()=>_PlanTargetsEditorState();
}
class _PlanTargetsEditorState extends State<PlanTargetsEditor>{
 late List<Json> targets;late final TextEditingController rest;late bool individual;
 @override void initState(){super.initState();final v=widget.value;rest=TextEditingController(text:v['restSeconds'].toString());individual=v['setTargets']!=null;targets=v['setTargets']==null?List.generate(v['sets'],(_)=>{'weight':v['weight'],'reps':v['reps']}):rows(clone(v)['setTargets']);}
 @override void dispose(){rest.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>AlertDialog(title:const Text('Satzvorgaben'),content:SizedBox(width:420,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
 for(var i=0;i<targets.length;i++)ListTile(contentPadding:EdgeInsets.zero,title:Text('Satz ${i+1}'),subtitle:Text('${kg(targets[i]["weight"])} kg × ${targets[i]["reps"]} Wdh.'),onTap:() async{
 final edited=await showDialog<Json>(context:context,builder:(_)=>NumberEditor(value:targets[i]));if(edited!=null&&mounted)setState((){targets[i]={'weight':edited['weight'],'reps':edited['reps']};individual=true;});
 },trailing:IconButton(tooltip:'Satz entfernen',onPressed:targets.length<=1?null:()=>setState((){targets.removeAt(i);individual=true;}),icon:const Icon(Icons.remove_circle_outline))),
 OutlinedButton.icon(onPressed:targets.length>=30?null:()=>setState((){targets.add(clone(targets.last));individual=true;}),icon:const Icon(Icons.add),label:const Text('Satz ergänzen')),
 const Gap(8),TextField(controller:rest,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Pause (Sekunden)')),
 TextButton(onPressed:() async{final result=await showDialog<Json>(context:context,builder:(_)=>NumberEditor(value:{...widget.value,'restSeconds':int.tryParse(rest.text)??90},plan:true));if(result!=null&&context.mounted&&await confirm(context,'Einheitliche Werte übernehmen?','Individuelle Satzwerte werden durch die einheitliche Vorgabe ersetzt.')&&mounted)setState((){rest.text=result['restSeconds'].toString();targets=List.generate(result['sets'],(_)=>{'weight':result['weight'],'reps':result['reps']});individual=false;});},child:const Text('Einheitliche Satzwerte einstellen')),
 ]))),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Abbrechen')),FilledButton(onPressed:(){final seconds=int.tryParse(rest.text);if(seconds==null||seconds<0||seconds>3600){message(context,'Pause: 0 bis 3600 Sekunden erforderlich.');return;}final result={...widget.value,'sets':targets.length,'weight':targets.first['weight'],'reps':targets.first['reps'],'restSeconds':seconds};if(individual){result['setTargets']=targets;}else{result.remove('setTargets');}Navigator.pop(context,result);},child:const Text('Übernehmen'))]);
}
class WorkoutOrderScreen extends StatefulWidget{
 final List<Json> entries;const WorkoutOrderScreen({super.key,required this.entries});
 @override State<WorkoutOrderScreen> createState()=>_WorkoutOrderScreenState();
}
class _WorkoutOrderScreenState extends State<WorkoutOrderScreen>{
 late final List<Json> entries=List.of(widget.entries);
 void move(int from,int to)=>setState(()=>entries.insert(to,entries.removeAt(from)));
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Übungsreihenfolge')),body:SafeArea(top:false,child:Column(children:[
 Expanded(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:920),child:ReorderableListView.builder(padding:const EdgeInsets.all(20),buildDefaultDragHandles:false,itemCount:entries.length,onReorder:(from,to)=>move(from,to>from?to-1:to),itemBuilder:(c,i){
 final e=entries[i];return ListTile(key:ValueKey(e['id']),leading:ReorderableDragStartListener(index:i,child:const Icon(Icons.drag_handle)),title:Text(e['name']),subtitle:Text('${doneSets(e).length} von ${rows(e["sets"]).length} Sätzen abgeschlossen'),trailing:PopupMenuButton<String>(tooltip:'Position ändern',onSelected:(v)=>move(i,v=='up'?i-1:i+1),itemBuilder:(_)=>[PopupMenuItem(value:'up',enabled:i>0,child:const Text('Nach oben')),PopupMenuItem(value:'down',enabled:i<entries.length-1,child:const Text('Nach unten'))]));
 })))),
 Padding(padding:const EdgeInsets.fromLTRB(20,8,20,16),child:SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>Navigator.pop(context,entries.map((e)=>e['id'] as String).toList()),child:const Text('Reihenfolge übernehmen'))))
 ])));
}
class WorkoutScreen extends StatefulWidget {
 const WorkoutScreen({super.key});
 @override State<WorkoutScreen> createState()=>_WorkoutScreenState();
}
class _WorkoutScreenState extends State<WorkoutScreen>{
 final now=ValueNotifier<DateTime>(DateTime.now());
 Timer? ticker;
 AppState? app;
 DateTime? checkedPause;
 @override void didChangeDependencies(){super.didChangeDependencies();app=AppScope.of(context);}
 @override void initState(){
  super.initState();ticker=Timer.periodic(const Duration(seconds:1),(_){
   now.value=DateTime.now();
   final deadline=app?.pauseUntil;
   if(deadline!=null&&deadline!=checkedPause&&!deadline.isAfter(now.value)){
    checkedPause=deadline;unawaited(NotificationBridge.checkRest());
   }
  });
 }
 @override void dispose(){ticker?.cancel();now.dispose();super.dispose();}
 Future<void> add(BuildContext context) async{
  final a=AppScope.of(context);
  final ids=await Navigator.push<List<String>>(context,MaterialPageRoute(builder:(_)=>const CatalogScreen(select:true)));
  if(ids!=null&&ids.isNotEmpty&&context.mounted)await perform(context,() async {
   await a.edit((s){final entries=rows(s['active']['exercises']);if(entries.length+ids.length>100)throw const FormatException('Maximal 100 Übungen pro Training.');for(final id in ids){final e=findById(rows(s['exercises']),id);if(e!=null&&e['archived']!=true)entries.add(makeEntry(s,e));}});
  });
 }
 Future<void> order(BuildContext context) async{
  final a=AppScope.of(context);final entries=rows(a.snapshot['active']['exercises']);
  final ids=await Navigator.push<List<String>>(context,MaterialPageRoute(builder:(_)=>WorkoutOrderScreen(entries:entries)));
  if(ids!=null&&context.mounted)await perform(context,()=>a.edit((s)=>reorderEntries(s['active'],ids)));
 }
 @override Widget build(BuildContext context){
  final a=AppScope.of(context);final w=a.snapshot['active'] as Json?;
  if(w==null)return const Scaffold(body:Center(child:Text('Kein aktives Training.')));
  final entries=rows(w['exercises']);
  final done=completedSets(w).length;
  final complete=entries.where((e)=>rows(e['sets']).isNotEmpty&&doneSets(e).length==rows(e['sets']).length).length;
  return Scaffold(
   extendBody:true,
   appBar:AppBar(title:Text(w['name']),actions:[
    IconButton(tooltip:'Übungen hinzufügen',onPressed:a.saving?null:()=>add(context),icon:const Icon(Icons.add)),
    IconButton(tooltip:'Übungsreihenfolge ändern',onPressed:a.saving||entries.length<2?null:()=>order(context),icon:const Icon(Icons.reorder)),
    IconButton(tooltip:'Training verwerfen',onPressed:a.saving?null:()=>_discard(context),icon:const Icon(Icons.close))
   ]),
   body:ScreenBody(
    top:ValueListenableBuilder<DateTime>(valueListenable:now,builder:(context,time,_)=>Panel(padding:const EdgeInsets.all(Space.m),child:Wrap(
     alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,spacing:12,runSpacing:4,children:[
      Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
       Text('Trainingsdauer',style:context.typography.labelSmall),
       Text(clock(workoutElapsedSeconds(w,time:time)),style:context.typography.headlineMedium)
      ]),
      Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
       Text('$complete / ${entries.length} Übungen',style:context.typography.labelMedium),
       Text('$done Sätze abgeschlossen',style:context.typography.bodySmall)
      ])
     ]
    ))),
    children:[
     if(entries.isEmpty)EmptyNotice('Wähle die erste Übung für dein Training.',action:FilledButton.icon(onPressed:a.saving?null:()=>add(context),icon:const Icon(Icons.add),label:const Text('Übung hinzufügen')))else...[
      for(final entry in entries)Column(key:ValueKey(entry['id']),crossAxisAlignment:CrossAxisAlignment.stretch,children:[
       ExpansionTile(
        key:PageStorageKey('workout-entry-${entry['id']}'),
        tilePadding:EdgeInsets.zero,childrenPadding:const EdgeInsets.only(bottom:16),
        leading:EquipmentImage(findById(rows(a.snapshot['exercises']),entry['exerciseId'])??entry,height:48),
        title:Text(entry['name'],style:context.typography.titleMedium),
        subtitle:Text('${doneSets(entry).length} / ${rows(entry['sets']).length} Sätze${rows(entry['sets']).isNotEmpty&&doneSets(entry).length==rows(entry['sets']).length?' · Fertig':''}'),
        expandedCrossAxisAlignment:CrossAxisAlignment.stretch,
        children:[_WorkoutExerciseDetails(entry:entry,onNotes:()=>_notes(context,entry))]
       ),
       const Divider(height:1)
      ]),
      const Gap(),
      OutlinedButton.icon(onPressed:a.saving?null:()=>add(context),icon:const Icon(Icons.add),label:const Text('Weitere Übung'))
     ],
     TextButton(onPressed:a.saving?null:()=>_notes(context,null),child:const Text('Trainingsnotiz bearbeiten'))
    ],
   ),
   bottomNavigationBar:SafeArea(top:false,minimum:const EdgeInsets.fromLTRB(12,4,12,8),child:Center(heightFactor:1,child:ConstrainedBox(
    constraints:const BoxConstraints(maxWidth:920),
    child:GlassSurface(padding:const EdgeInsets.all(8),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
     ValueListenableBuilder<DateTime>(valueListenable:now,builder:(context,_,_){
      final left=remainingPauseSeconds(a.pauseUntil,time:DateTime.now());
      return Padding(padding:const EdgeInsets.symmetric(horizontal:8,vertical:4),child:Wrap(
       alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,spacing:8,children:[
        Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
         Text(left>0?'Pause läuft':'Pause',style:context.typography.labelSmall),
         Text(clock(left),style:context.typography.titleLarge)
        ]),
        Row(mainAxisSize:MainAxisSize.min,children:[
         TextButton(key:const ValueKey('rest-minus'),onPressed:a.saving||left==0?null:()=>_adjustPause(context,-15),child:const Text('−15 s')),
         TextButton(key:const ValueKey('rest-plus'),onPressed:a.saving||left==0?null:()=>_adjustPause(context,15),child:const Text('+15 s')),
         IconButton(tooltip:'Pause überspringen',onPressed:a.saving||left==0?null:()=>perform(context,()=>a.setPause(0)),icon:const Icon(Icons.skip_next_outlined))
        ])
       ]
      ));
     }),
     if(NotificationBridge.supported&&a.notificationError!=null)Text(a.notificationError!,style:context.typography.bodySmall),
     if(NotificationBridge.supported)Align(alignment:Alignment.centerRight,child:TextButton.icon(
      onPressed:()=>push(context,const ReminderScreen()),icon:const Icon(Icons.notifications_outlined),label:const Text('Pausen-Benachrichtigung')
     )),
     const Gap(8),
     FilledButton(onPressed:a.saving||done==0?null:() async{
      if(!await confirm(context,'Training abschließen?','Nur abgeschlossene Sätze werden in der Historie gespeichert.',action:'Speichern')||!context.mounted)return;
      await perform(context,() async {await a.edit((s){rows(s['workouts']).add(finishWorkout(s['active']));s['active']=null;});if(context.mounted)Navigator.pop(context);});
     },child:const Text('Training beenden'))
    ])))))
  );
 }
 Future<void> _adjustPause(BuildContext context,int delta) async {
  final a=AppScope.of(context);
  final seconds=remainingPauseSeconds(a.pauseUntil);
  if(seconds>0)await perform(context,()=>a.setPause((seconds+delta).clamp(0,3600).toInt()));
 }
 Future<void> _discard(BuildContext context) async {
  final a=AppScope.of(context);
  if(await confirm(context,'Training verwerfen?','Die aktuelle, nicht abgeschlossene Einheit wird entfernt. Gespeicherte Einheiten bleiben erhalten.',action:'Verwerfen')&&context.mounted){
   await perform(context,() async {await a.edit((s)=>s['active']=null);if(context.mounted)Navigator.pop(context);});
  }
 }
 Future<void> _notes(BuildContext context,Json? entry) async{
  final a=AppScope.of(context);final controller=TextEditingController(text:entry?['notes']??a.snapshot['active']['notes']);
  final text=await showDialog<String>(context:context,builder:(c)=>AlertDialog(title:const Text('Notiz'),content:TextField(controller:controller,maxLines:4,decoration:const InputDecoration(labelText:'Notiz')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(c,controller.text),child:const Text('Speichern'))]));controller.dispose();
  if(text!=null&&context.mounted)await perform(context,()=>a.edit((s){if(entry==null){s['active']['notes']=text;}else{findById(rows(s['active']['exercises']),entry['id'])!['notes']=text;}}));
 }
}
class _WorkoutExerciseDetails extends StatelessWidget {
 final Json entry;
 final VoidCallback onNotes;
 const _WorkoutExerciseDetails({required this.entry,required this.onNotes});
 @override Widget build(BuildContext context){
  final a=AppScope.of(context);
  final sets=rows(entry['sets']);
  final previous=history(a.snapshot,entry['exerciseId']);
  final last=previous.isEmpty?<Json>[]:rows(previous.last['sets']);
  Json chosen(Json snapshot)=>findById(rows(snapshot['active']['exercises']),entry['id'])!;
  Future<void> toggle(Json set) async {
   final completing=set['done']!=true;
   await perform(context,()=>a.edit((s){findById(rows(chosen(s)['sets']),set['id'])!['done']=completing;},pauseSeconds:completing?entry['restSeconds'] as int:null));
  }
  Future<void> editRest() async {
   final seconds=await showDialog<int>(context:context,builder:(_)=>_RestDurationDialog(seconds:entry['restSeconds']));
   if(seconds!=null&&context.mounted)await perform(context,()=>a.edit((s)=>chosen(s)['restSeconds']=seconds));
  }
  return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Row(children:[
    Expanded(child:OutlinedButton.icon(onPressed:a.saving?null:editRest,icon:const Icon(Icons.edit_outlined),label:Text('Pause: ${entry['restSeconds']} s'))),
    IconButton(tooltip:'Pause starten',onPressed:a.saving?null:()=>perform(context,()=>a.setPause(entry['restSeconds'])),icon:const Icon(Icons.timer_outlined))
   ]),
   const Gap(8),
   TutorialButton({...?findById(rows(a.snapshot['exercises']),entry['exerciseId']),...entry}),
   const Gap(8),
   Row(children:[SizedBox(width:36,child:Text('Satz',style:context.typography.labelSmall)),Expanded(child:Text('Letztes',style:context.typography.labelSmall)),Expanded(child:Text('kg / Wdh.',style:context.typography.labelSmall)),const SizedBox(width:48)]),
   for(var i=0;i<sets.length;i++)...[
    Row(children:[
     SizedBox(width:36,child:Text('${i+1}')),
     Expanded(child:Text(i<last.length?'${kg(last[i]['weight'])} × ${last[i]['reps']}':'–',style:context.typography.bodySmall)),
     Expanded(child:OutlinedButton(
      style:OutlinedButton.styleFrom(padding:const EdgeInsets.symmetric(horizontal:4)),
      onPressed:a.saving?null:() async {
       final set=sets[i];final result=await showDialog<Json>(context:context,builder:(_)=>NumberEditor(value:set));
       if(result!=null&&context.mounted)await perform(context,()=>a.edit((s){final current=rows(chosen(s)['sets']);current[current.indexWhere((x)=>x['id']==set['id'])]=result;}));
      },
      child:Text('${kg(sets[i]['weight'])} × ${sets[i]['reps']}',textAlign:TextAlign.center)
     )),
     SizedBox(width:48,height:48,child:Checkbox(key:ValueKey(sets[i]['id']),semanticLabel:'${entry['name']}, Satz ${i+1} abgeschlossen',value:sets[i]['done']==true,onChanged:a.saving?null:(_)=>toggle(sets[i])))
    ]),const Divider(height:1)
   ],
   const Gap(8),
   FilledButton(onPressed:a.saving||!sets.any((s)=>s['done']!=true)?null:()=>toggle(sets.firstWhere((s)=>s['done']!=true)),child:const Text('Satz abschließen')),
   Wrap(alignment:WrapAlignment.spaceBetween,children:[
    TextButton.icon(onPressed:a.saving?null:()=>perform(context,()=>a.edit((s){final current=rows(chosen(s)['sets']);if(current.length>=100)throw const FormatException('Maximal 100 Sätze.');current.add(newSet(current.isEmpty?0:current.last['weight'],current.isEmpty?10:current.last['reps']));})),icon:const Icon(Icons.add),label:const Text('Satz hinzufügen')),
    TextButton(onPressed:a.saving?null:onNotes,child:const Text('Übungsnotiz'))
   ])
  ]);
 }
}
class _RestDurationDialog extends StatefulWidget {
 final int seconds;
 const _RestDurationDialog({required this.seconds});
 @override State<_RestDurationDialog> createState()=>_RestDurationDialogState();
}
class _RestDurationDialogState extends State<_RestDurationDialog>{
 final form=GlobalKey<FormState>();
 late final controller=TextEditingController(text:widget.seconds.toString());
 @override void dispose(){controller.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>AlertDialog(
  title:const Text('Pausendauer'),scrollable:true,
  content:Form(key:form,child:Column(mainAxisSize:MainAxisSize.min,children:[
   const Text('Gilt für die nächsten Sätze dieser Übung im laufenden Training.'),
   const Gap(8),
   TextFormField(controller:controller,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Sekunden'),validator:(v){final n=int.tryParse(v??'');return n==null||n<0||n>3600?'0 bis 3600 Sekunden eingeben':null;})
  ])),
  actions:[
   TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Abbrechen')),
   FilledButton(onPressed:(){if(form.currentState!.validate())Navigator.pop(context,int.parse(controller.text));},child:const Text('Übernehmen'))
  ]
 );
}
class WorkoutDetail extends StatelessWidget{
 final Json workout;const WorkoutDetail({super.key,required this.workout});
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(workout['name'])),body:ScreenBody(children:[Text(dateLabel(workout['date']),style:context.typography.bodySmall),const Gap(),Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Metric('Trainingsdauer',duration(workout['durationSeconds'])),Text('${completedSets(workout).length} Sätze · ${kg(volume(workout))} kg Volumen')])),if(workout['notes']!='')...[const Section('Notiz'),Text(workout['notes'])],for(final e in rows(workout['exercises']))...[Section(e['name']),for(final s in doneSets(e))ListTile(contentPadding:EdgeInsets.zero,title:Text('${kg(s['weight'])} kg × ${s['reps']}'),subtitle:s['rpe']==null?null:Text('RPE ${s['rpe']}')),if(e['notes']!='')Text(e['notes'])]]));
}
