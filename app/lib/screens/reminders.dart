import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:io';
import '../core/model.dart';
import '../core/reminders.dart';
import '../core/notification_bridge.dart';
import '../core/scope.dart';
import '../design/theme.dart';
import '../design/widgets.dart';

class ReminderScreen extends StatefulWidget {
 const ReminderScreen({super.key});
 @override State<ReminderScreen> createState()=>_ReminderScreenState();
}
class _ReminderScreenState extends State<ReminderScreen> with WidgetsBindingObserver {
 Map<String,bool>? permissions;
 bool requesting=false;
 @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);refresh();}
 @override void dispose(){WidgetsBinding.instance.removeObserver(this);super.dispose();}
 @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.resumed)refresh(reschedule:true);}
 Future<void> refresh({bool reschedule=false}) async{
  try{final result=await NotificationBridge.status();
   if(mounted&&reschedule){await AppScope.of(context).syncNotifications();}
   if(mounted)setState(()=>permissions=result);}
  catch(e){if(mounted)message(context,e);}
 }
 Future<void> permission(Future<void> Function() task) async{
  setState(()=>requesting=true);
  try{await task();await refresh(reschedule:true);}
  catch(e){if(mounted)message(context,e);}
  finally{if(mounted)setState(()=>requesting=false);}
 }
 @override Widget build(BuildContext context){
  final a=AppScope.of(context),settings=a.reminderSettings;
  final busy=a.savingReminders||a.remindersError!=null;
  final items=settings.reminders.toList()..sort((x,y)=>(x.hour*60+x.minute).compareTo(y.hour*60+y.minute));
  return Scaffold(appBar:AppBar(title:const Text('Erinnerungen')),body:ScreenBody(children:[
   if(!NotificationBridge.supported)const EmptyNotice('Einstellungen werden lokal gespeichert. Töne und Systembenachrichtigungen sind für Android und iOS verfügbar.')else...[
    if(permissions!=null&&permissions!['notifications']!=true)...[
     Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const Text('Erlaube Benachrichtigungen, damit dein Handy dich erinnern kann.'),
      const Gap(8),FilledButton(onPressed:requesting?null:()=>permission(NotificationBridge.request),child:const Text('Benachrichtigungen erlauben')),
      TextButton(onPressed:requesting?null:()=>permission(NotificationBridge.notificationSettings),child:const Text('Systemeinstellungen öffnen'))
     ])),const Gap(8)
    ],
    if(NotificationBridge.requiresExactPermission&&permissions!=null&&permissions!['exact']!=true)...[
     Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const Text('Ohne Zugriff auf genaue Alarme können Erinnerungen im Hintergrund verspätet eintreffen.'),
      const Gap(8),OutlinedButton(onPressed:requesting?null:()=>permission(NotificationBridge.exactSettings),child:const Text('Genaue Alarme erlauben'))
     ])),const Gap(8)
    ]
   ],
   if(a.remindersError!=null)Text(a.remindersError!),
   if(a.notificationError!=null)Text(a.notificationError!),
   const Section('Meine Erinnerungen'),
   if(NotificationBridge.supported&&!NotificationBridge.requiresExactPermission)Text('iOS: bis zu 63 aktive Termine (${settings.iosRoutineSlots}/63). Tägliche Erinnerung zählt einmal, einzelne Wochentage separat.',style:context.typography.bodySmall),
   if(items.isEmpty)const EmptyNotice('Noch keine Erinnerungen. Lege zum Beispiel eine Erinnerung für dein Training oder eine persönliche Routine an.'),
   for(final reminder in items)...[
    ListTile(key:ValueKey(reminder.id),contentPadding:EdgeInsets.zero,
     title:Text(reminder.timeLabel,style:context.typography.headlineMedium),
     subtitle:Text('${reminder.title}\n${reminder.dayLabel} · ${reminder.sound?'Mit Ton':'Lautlos'}'),
     isThreeLine:true,
     onTap:busy?null:()=>push(context,ReminderEditor(reminder:reminder)),
     trailing:Semantics(label:'${reminder.title} aktiv',child:Switch(value:reminder.enabled,onChanged:busy?null:(value)=>perform(context,()=>a.editReminders((s)=>s.copy(reminders:s.reminders.map((r)=>r.id==reminder.id?r.copy(enabled:value):r))))))
    ),const Divider(height:1)
   ],
   const Gap(8),OutlinedButton.icon(onPressed:busy||items.length>=100?null:()=>push(context,const ReminderEditor()),icon:const Icon(Icons.add),label:const Text('Erinnerung hinzufügen')),
   const Section('Satzpause'),
   SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Benachrichtigung bei Pausenende'),value:settings.restEnabled,onChanged:busy?null:(v)=>perform(context,()=>a.editReminders((s)=>s.copy(restEnabled:v)))),
   SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Ton bei Pausenende'),subtitle:const Text('Standard-Benachrichtigungston'),value:settings.restSound,onChanged:busy||!settings.restEnabled?null:(v)=>perform(context,()=>a.editReminders((s)=>s.copy(restSound:v)))),
   const Gap(8),Text('Lautstärke, Fokus/Nicht-stören und die Benachrichtigungseinstellungen deines Handys haben Vorrang.',style:context.typography.bodySmall)
  ]));
 }
}
class ReminderEditor extends StatefulWidget {
 final Reminder? reminder;
 const ReminderEditor({super.key,this.reminder});
 @override State<ReminderEditor> createState()=>_ReminderEditorState();
}
class _ReminderEditorState extends State<ReminderEditor> {
 final form=GlobalKey<FormState>();
 late final TextEditingController title;
 late TimeOfDay time;
 late Set<int> days;
 late bool enabled,sound;
 @override void initState(){
  super.initState();final r=widget.reminder;
  title=TextEditingController(text:r?.title??'');
  time=TimeOfDay(hour:r?.hour??8,minute:r?.minute??0);
  days=(r?.days??[1,2,3,4,5,6,7]).toSet();enabled=r?.enabled??true;sound=r?.sound??true;
 }
 @override void dispose(){title.dispose();super.dispose();}
 String get timeLabel=>'${time.hour.toString().padLeft(2,'0')}:${time.minute.toString().padLeft(2,'0')}';
 @override Widget build(BuildContext context){
  final a=AppScope.of(context);final busy=a.savingReminders||a.remindersError!=null;
  return Scaffold(appBar:AppBar(title:Text(widget.reminder==null?'Neue Erinnerung':'Erinnerung bearbeiten')),body:Form(key:form,child:ScreenBody(children:[
   TextFormField(controller:title,maxLength:120,enabled:!busy,decoration:const InputDecoration(labelText:'Name',hintText:'z. B. Training, Kreatin, Proteinpulver'),validator:(t)=>t==null||t.trim().isEmpty?'Name erforderlich':null),
   const Gap(8),
   Panel(child:Material(type:MaterialType.transparency,child:ListTile(contentPadding:EdgeInsets.zero,title:const Text('Uhrzeit'),subtitle:Text(timeLabel,style:context.typography.headlineLarge),trailing:const Icon(Icons.schedule_outlined),onTap:busy?null:()async{
    final result=Platform.isIOS?await _iosTime(context,time):await showTimePicker(context:context,initialTime:time,builder:(c,w)=>MediaQuery(data:MediaQuery.of(c).copyWith(alwaysUse24HourFormat:true),child:w!));
    if(result!=null&&mounted)setState(()=>time=result);
   }))),
   const Section('Wiederholen'),
   Wrap(spacing:8,runSpacing:8,children:[
    for(var i=1;i<=7;i++)FilterChip(label:Text(['Mo','Di','Mi','Do','Fr','Sa','So'][i-1]),selected:days.contains(i),onSelected:busy?null:(v)=>setState(()=>v?days.add(i):days.remove(i))),
   ]),
   if(days.isEmpty)const Text('Wähle mindestens einen Wochentag.'),
   const Gap(),
   SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Erinnerung aktiv'),value:enabled,onChanged:busy?null:(v)=>setState(()=>enabled=v)),
   SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Ton abspielen'),subtitle:const Text('Kurzer Standard-Benachrichtigungston'),value:sound,onChanged:busy?null:(v)=>setState(()=>sound=v)),
   if(widget.reminder!=null)TextButton(onPressed:busy?null:()async{
    if(await confirm(context,'Erinnerung löschen?','Dieser Termin und seine Wiederholungen werden entfernt.',action:'Löschen')&&context.mounted){
     await perform(context,()async{await a.editReminders((s)=>s.copy(reminders:s.reminders.where((r)=>r.id!=widget.reminder!.id)));if(context.mounted)Navigator.pop(context);});
    }
   },child:const Text('Erinnerung löschen'))
  ],bottom:FilledButton(onPressed:busy||days.isEmpty?null:()async{
   if(!form.currentState!.validate())return;
   final reminder=Reminder(id:widget.reminder?.id??uid(),title:title.text.trim(),hour:time.hour,minute:time.minute,days:days,enabled:enabled,sound:sound);
   await perform(context,()async{
    await a.editReminders((s)=>s.copy(reminders:[...s.reminders.where((r)=>r.id!=reminder.id),reminder]));
    if(context.mounted)Navigator.pop(context);
   });
  },child:const Text('Speichern')))));
 }
}

Future<TimeOfDay?> _iosTime(BuildContext context,TimeOfDay initial) {
 var value=initial;
 final now=DateTime.now();
 return showModalBottomSheet<TimeOfDay>(context:context,useSafeArea:true,builder:(c)=>SafeArea(top:false,child:Column(mainAxisSize:MainAxisSize.min,children:[
  Padding(padding:const EdgeInsets.symmetric(horizontal:16),child:Row(children:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Abbrechen')),const Spacer(),TextButton(onPressed:()=>Navigator.pop(c,value),child:const Text('Übernehmen'))])),
  SizedBox(height:216,child:CupertinoDatePicker(mode:CupertinoDatePickerMode.time,use24hFormat:true,initialDateTime:DateTime(now.year,now.month,now.day,initial.hour,initial.minute),onDateTimeChanged:(d)=>value=TimeOfDay.fromDateTime(d))),
 ])));
}
