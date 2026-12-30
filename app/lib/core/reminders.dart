import 'model.dart';

/// Local wall-clock schedule, independent of the training snapshot.
class Reminder {
 final String id,title;
 final int hour,minute;
 final List<int> days;
 final bool enabled,sound;
 Reminder({required this.id,required this.title,required this.hour,required this.minute,required Iterable<int> days,this.enabled=true,this.sound=true}):days=List.unmodifiable(days.toList()..sort());
 factory Reminder.fromJson(Json x){
  final id=x['id'],title=x['title'],hour=x['hour'],minute=x['minute'],days=x['days'];
  if(id is! String||id.isEmpty||id.length>128||title is! String||title.trim().isEmpty||title.length>120||hour is! int||hour<0||hour>23||minute is! int||minute<0||minute>59||days is! List||days.isEmpty||days.any((d)=>d is! int||d<1||d>7)||days.toSet().length!=days.length||x['enabled'] is! bool||x['sound'] is! bool)throw const FormatException('Ungültige Erinnerung.');
  return Reminder(id:id,title:title,hour:hour,minute:minute,days:days.cast<int>(),enabled:x['enabled'],sound:x['sound']);
 }
 Json toJson()=>{'id':id,'title':title,'hour':hour,'minute':minute,'days':days,'enabled':enabled,'sound':sound};
 Reminder copy({bool? enabled})=>Reminder(id:id,title:title,hour:hour,minute:minute,days:days,enabled:enabled??this.enabled,sound:sound);
 String get timeLabel=>'${hour.toString().padLeft(2,'0')}:${minute.toString().padLeft(2,'0')}';
 String get dayLabel=>days.length==7?'Täglich':days.map((d)=>['Mo','Di','Mi','Do','Fr','Sa','So'][d-1]).join(', ');
}
class ReminderSettings {
 final List<Reminder> reminders;
 final bool restEnabled,restSound;
 ReminderSettings({Iterable<Reminder> reminders=const [],this.restEnabled=true,this.restSound=false}):reminders=List.unmodifiable(reminders);
 factory ReminderSettings.fromJson(Json? x){
  if(x==null)return ReminderSettings();
  final list=x['reminders'];
  if(x['version']!=1||list is! List||list.length>100||x['restEnabled'] is! bool||x['restSound'] is! bool)throw const FormatException('Ungültige Erinnerungseinstellungen.');
  final items=list.map((r)=>Reminder.fromJson(r as Json)).toList();
  if(items.map((r)=>r.id).toSet().length!=items.length)throw const FormatException('Doppelte Erinnerungs-ID.');
  return ReminderSettings(reminders:items,restEnabled:x['restEnabled'],restSound:x['restSound']);
 }
 int get iosRoutineSlots=>reminders.where((r)=>r.enabled).fold<int>(0,(total,r)=>total+(r.days.length==7?1:r.days.length));
 Json toJson()=>{'version':1,'reminders':reminders.map((r)=>r.toJson()).toList(),'restEnabled':restEnabled,'restSound':restSound};
 ReminderSettings copy({Iterable<Reminder>? reminders,bool? restEnabled,bool? restSound})=>ReminderSettings(reminders:reminders??this.reminders,restEnabled:restEnabled??this.restEnabled,restSound:restSound??this.restSound);
}
