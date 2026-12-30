import 'dart:convert';
import 'package:uuid/uuid.dart';

typedef Json = Map<String, dynamic>;
const muscles = ['Brust','Rücken','Schultern','Bizeps','Trizeps','Quadrizeps','Beinbeuger','Gesäß','Waden','Bauch','Unterarme','Ganzkörper'];
const exerciseTypes = ['Maschine','Kabelzug','Langhantel','Kurzhantel','Körpergewicht','Sonstiges'];
const muscleDetailParents = <String,String?>{
 'Obere Brust':'Brust','Mittlere Brust':'Brust','Untere Brust':'Brust',
 'Vorderer Deltamuskel':'Schultern','Mittlerer Deltamuskel':'Schultern','Hintere Schulter':'Schultern',
 'Trapezmuskeln':'Rücken','Oberer Rücken':'Rücken','Latissimus':'Rücken','Unterer Rücken':'Rücken',
 'Bauchmuskeln':'Bauch','Schrägbauchmuskeln':'Bauch','Abduktoren':'Gesäß','Adduktoren':null,
};
const activityKinds = ['Kraft','Cardio','Mobilität','Sport','Andere'];
String uid() => const Uuid().v4();
Json clone(Json x) => jsonDecode(jsonEncode(x)) as Json;
List<Json> rows(dynamic x) => (x as List).cast<Json>();
List<String> strings(dynamic x) => (x as List).cast<String>();
String dayKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
String clock(int seconds) {
 final s = seconds < 0 ? 0 : seconds;
 return [s ~/ 3600, s ~/ 60 % 60, s % 60].map((n)=>n.toString().padLeft(2,'0')).join(':');
}
String duration(int s) => s >= 3600 ? '${s ~/ 3600} h ${s ~/ 60 % 60} min' : '${s ~/ 60} min ${s % 60} s';
Json exercise({String? id, required String name, required String type, List<String> primary=const [], List<String> secondary=const [], String notes='', String settings=''}) =>
 {'id':id??uid(),'name':name,'type':type,'primary':primary,'secondary':secondary,'notes':notes,'settings':settings};
Json item(String id,{int sets=3,int reps=10,double weight=0,int rest=90,List<Json>? setTargets}) => {'exerciseId':id,'sets':setTargets?.length??sets,'reps':reps,'weight':weight,'restSeconds':rest,if(setTargets!=null)'setTargets':setTargets};
Json newSet(num weight,int reps) => {'id':uid(),'weight':weight,'reps':reps,'done':false};
Json initialSnapshot() {
 final exercises = [
 exercise(id:'lat',name:'Latzug',type:'Kabelzug',primary:['Rücken'],secondary:['Bizeps']),
 exercise(id:'bench',name:'Bankdrücken',type:'Langhantel',primary:['Brust'],secondary:['Trizeps','Schultern']),
 exercise(id:'legpress',name:'Beinpresse',type:'Maschine',primary:['Quadrizeps','Gesäß'],secondary:['Beinbeuger']),
 exercise(id:'row',name:'Rudern am Kabel',type:'Kabelzug',primary:['Rücken'],secondary:['Bizeps']),
 exercise(id:'curl',name:'Bizepscurls',type:'Kurzhantel',primary:['Bizeps'],secondary:['Unterarme']),
 exercise(id:'press',name:'Schulterdrücken',type:'Maschine',primary:['Schultern'],secondary:['Trizeps']),
 exercise(id:'extension',name:'Beinstrecker',type:'Maschine',primary:['Quadrizeps']),
 exercise(id:'legcurl',name:'Beinbeuger',type:'Maschine',primary:['Beinbeuger']),
 exercise(id:'triceps',name:'Trizepsdrücken',type:'Kabelzug',primary:['Trizeps']),
 exercise(id:'calf',name:'Wadenheben',type:'Maschine',primary:['Waden']),
 exercise(id:'crunch',name:'Crunch',type:'Körpergewicht',primary:['Bauch'])
 ];
 Json plan(String id,String name,String desc,List<String> ids)=>{'id':id,'name':name,'description':desc,'items':ids.map((x)=>item(x)).toList()};
 return {'version':1,'exercises':exercises,'plans':[
 plan('push','Push','Brust, Schulter und Trizeps',['bench','press','triceps']),
 plan('pull','Pull','Rücken und Bizeps',['lat','row','curl']),
 plan('legs','Legs','Beine und Waden',['legpress','extension','legcurl','calf'])],
 'workouts':<Json>[],'active':null};
}
Json? findById(List<Json> xs,String id) {
 for(final x in xs) {if(x['id']==id) return x;}
 return null;
}
void reorderEntries(Json active,List<String> orderedIds){
 final entries=rows(active['exercises']);
 if(orderedIds.length!=entries.length||orderedIds.toSet().length!=entries.length||orderedIds.any((id)=>findById(entries,id)==null))throw const FormatException('Die Übungsliste wurde verändert. Bitte erneut versuchen.');
 active['exercises']=orderedIds.map((id)=>findById(entries,id)!).toList();
}
List<Json> doneSets(Json entry) => rows(entry['sets']).where((s)=>s['done']==true).toList();
List<Json> completedSets(Json workout)=>rows(workout['exercises']).expand(doneSets).toList();
double volume(Json workout)=>completedSets(workout).fold(0.0,(a,s)=>a+(s['weight'] as num)*(s['reps'] as num));
List<Json> history(Json snapshot, String exerciseId) {
 final result=<Json>[];
 for(final w in rows(snapshot['workouts'])) {
  for(final e in rows(w['exercises']).where((e)=>e['exerciseId']==exerciseId)) {
   final sets=doneSets(e);
   if(sets.isNotEmpty) {
    final max=sets.map((x)=>(x['weight'] as num).toDouble()).reduce((a,b)=>a>b?a:b);
    result.add({'date':w['date'],'startedAt':w['startedAt'],'sets':sets,'max':max,
    'volume':sets.fold(0.0,(a,s)=>a+(s['weight'] as num)*(s['reps'] as num))});
   }
  }
 }
 result.sort((a,b)=>(a['startedAt'] as String).compareTo(b['startedAt'] as String));
 return result;
}
Json makeEntry(Json snapshot,Json e,[Json? planItem]) {
 final h=history(snapshot,e['id'] as String);
 final last=h.isEmpty?<Json>[]:rows(h.last['sets']);
 final targets=planItem?['setTargets']==null?<Json>[]:rows(planItem!['setTargets']);
 return {'id':uid(),'exerciseId':e['id'],'name':e['name'],'type':e['type'],'primary':List.of(e['primary'] as List),
 'secondary':List.of(e['secondary'] as List),'notes':'','restSeconds':planItem?['restSeconds']??90,
 'sets':List.generate(planItem?['sets'] as int? ?? 3,(i)=>newSet(i<targets.length?targets[i]['weight'] as num:i<last.length?last[i]['weight'] as num : planItem?['weight'] as num? ?? 0,
 i<targets.length?targets[i]['reps'] as int:i<last.length?last[i]['reps'] as int : planItem?['reps'] as int? ?? 10))};
}
Json beginWorkout(Json snapshot, {Json? plan,DateTime? time}) {
 final now=time??DateTime.now();
 final entries=<Json>[];
 if(plan!=null){for(final i in rows(plan['items'])){
  final e=findById(rows(snapshot['exercises']),i['exerciseId'] as String);
  if(e!=null&&e['archived']!=true) entries.add(makeEntry(snapshot,e,i));
 }}
 return {'id':uid(),'name':plan?['name']??'Freies Training',if(plan!=null)'planId':plan['id'],
 'date':dayKey(now),'startedAt':now.toUtc().toIso8601String(),'durationSeconds':0,'notes':'','exercises':entries};
}
int workoutElapsedSeconds(Json workout,{DateTime? time}) {
 final elapsed=(time??DateTime.now()).difference(DateTime.parse(workout['startedAt'])).inSeconds;
 return elapsed<0?0:elapsed;
}
int remainingPauseSeconds(DateTime? until,{DateTime? time}) {
 if(until==null)return 0;
 final micros=until.difference(time??DateTime.now()).inMicroseconds;
 return micros<=0?0:(micros+999999)~/1000000;
}
Json finishWorkout(Json active,{DateTime? time}) {
 final w=clone(active);
 final list=rows(w['exercises']).map((e)=>{...e,'sets':doneSets(e)}).where((e)=>(e['sets'] as List).isNotEmpty).toList();
 if(list.isEmpty) throw const FormatException('Mindestens einen Satz abschließen.');
 final now=(time??DateTime.now()).toUtc();
 w['exercises']=list;w['endedAt']=now.toIso8601String();w['durationSeconds']=workoutElapsedSeconds(w,time:now);
 return w;
}
List<DateTime> monthGrid(DateTime month) {
 final start=DateTime(month.year,month.month);
 final days=DateTime(month.year,month.month+1,0).day;
 final offset=start.weekday-1;
 return List.generate(((offset+days+6)~/7)*7,(i)=>DateTime(start.year,start.month,1-offset+i));
}
Map<String,int> muscleStats(List<Json> workouts) {
 final result=<String,int>{};
 for(final w in workouts){for(final e in rows(w['exercises'])){
 for(final m in strings(e['primary']).toSet()){result.update(m,(x)=>x+doneSets(e).length,ifAbsent:()=>doneSets(e).length);}
 }}
 return result;
}
bool _str(dynamic x)=>x is String && x.length<=20000;
bool _id(dynamic x)=>x is String&&x.isNotEmpty&&x.length<=128;
bool _num(dynamic x,num min,num max,{bool integer=false})=>x is num&&x.isFinite&&x>=min&&x<=max&&(!integer||x is int);
bool _list(dynamic x,bool Function(dynamic) test,int max)=>x is List&&x.length<=max&&x.every(test);
bool _muscles(dynamic x)=>_list(x,(m)=>muscles.contains(m),muscles.length);
bool _details(dynamic x)=>x==null||_list(x,(m)=>muscleDetailParents.containsKey(m),muscleDetailParents.length);
bool _metadata(Json e)=>_details(e['primaryDetails'])&&_details(e['secondaryDetails'])&&(e['aliases']==null||_list(e['aliases'],(x)=>x is String&&x.length<=200,20))&&(e['equipmentDetail']==null||e['equipmentDetail'] is String&&(e['equipmentDetail'] as String).length<=128)&&(e['activity']==null||activityKinds.contains(e['activity']));
bool _targets(Json i)=>i['setTargets']==null||(_list(i['setTargets'],(t)=>t is Json&&_num(t['weight'],0,5000)&&_num(t['reps'],1,1000,integer:true),30)&&(i['setTargets'] as List).length==i['sets']);
bool _image(dynamic x)=>x==null||(x is String&&x.length<3000000&&RegExp(r'^data:image/(jpeg|png|webp);base64,[A-Za-z0-9+/=]+$').hasMatch(x));
bool _time(dynamic x)=>x is String&&DateTime.tryParse(x)!=null;
bool _date(dynamic x)=>x is String&&RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(x)&&DateTime.tryParse(x)!=null&&dayKey(DateTime.parse(x))==x;
bool _set(dynamic s)=>s is Json&&_id(s['id'])&&_num(s['weight'],0,5000)&&_num(s['reps'],1,1000,integer:true)&&s['done'] is bool&&(s['rpe']==null||_num(s['rpe'],1,10));
bool _entry(dynamic e)=>e is Json&&_id(e['id'])&&_id(e['exerciseId'])&&_str(e['name'])&&exerciseTypes.contains(e['type'])&&_muscles(e['primary'])&&_muscles(e['secondary'])&&_str(e['notes'])&&_num(e['restSeconds'],0,3600,integer:true)&&_list(e['sets'],_set,100)&&_unique(rows(e['sets']));
bool _unique(List<Json> xs)=>xs.map((e)=>e['id']).toSet().length==xs.length;
bool _workout(dynamic w,bool active)=>w is Json&&_id(w['id'])&&_str(w['name'])&&_date(w['date'])&&_time(w['startedAt'])&&(active?w['endedAt']==null:_time(w['endedAt'])&&!DateTime.parse(w['endedAt']).isBefore(DateTime.parse(w['startedAt'])))&&_num(w['durationSeconds'],0,1000000000,integer:true)&&_str(w['notes'])&&_list(w['exercises'],_entry,100)&&_unique(rows(w['exercises']))&&(w['planId']==null||_id(w['planId']))&&(active||rows(w['exercises']).isNotEmpty&&rows(w['exercises']).every((e)=>rows(e['sets']).isNotEmpty&&rows(e['sets']).every((s)=>s['done']==true)));
Json validateSnapshot(dynamic raw) {
 if(raw is! Json||raw['version']!=1||
 !_list(raw['exercises'],(e)=>e is Json&&_id(e['id'])&&_str(e['name'])&&(e['name'] as String).trim().isNotEmpty&&exerciseTypes.contains(e['type'])&&_muscles(e['primary'])&&_muscles(e['secondary'])&&_str(e['notes'])&&_str(e['settings'])&&_metadata(e)&&_image(e['photo'])&&_image(e['customIllustration'])&&(e['archived']==null||e['archived'] is bool)&&(e['illustration']==null||(e['illustration'] is String&&RegExp(r'^/exercises/[a-z0-9-]+\.webp$').hasMatch(e['illustration']))),3000)||
 !_list(raw['plans'],(p)=>p is Json&&_id(p['id'])&&_str(p['name'])&&(p['name'] as String).trim().isNotEmpty&&_str(p['description'])&&_list(p['items'],(i)=>i is Json&&_id(i['exerciseId'])&&_num(i['sets'],1,30,integer:true)&&_num(i['reps'],1,1000,integer:true)&&_num(i['weight'],0,5000)&&_num(i['restSeconds'],0,3600,integer:true)&&_targets(i),100),1000)||
 !_list(raw['workouts'],(w)=>_workout(w,false),20000)||(raw['active']!=null&&!_workout(raw['active'],true))) {
 throw const FormatException('Ungültige oder nicht unterstützte Sicherung.');
 }
 final es=rows(raw['exercises']), ps=rows(raw['plans']), ws=rows(raw['workouts']);
 if(!_unique(es)||!_unique(ps)||!_unique(ws)||ws.any((w)=>w['id']==raw['active']?['id'])) throw const FormatException('Doppelte Datensatz-ID.');
 final ids=es.map((e)=>e['id']).toSet();
 if(ps.any((p)=>rows(p['items']).any((i)=>!ids.contains(i['exerciseId'])))) throw const FormatException('Trainingsplan verweist auf unbekannte Übung.');
 return raw;
}
String toCsv(Json snapshot) {
 String q(dynamic value){var x=(value??'').toString();if(RegExp(r'^[=+\-@\t\r]').hasMatch(x)) x="'$x";return '"${x.replaceAll('"','""')}"';}
 final lines=<List<dynamic>>[['Datum','Training','Dauer (s)','Übung','Satz','Gewicht (kg)','Wiederholungen','RPE','Notiz']];
 for(final w in rows(snapshot['workouts'])){for(final e in rows(w['exercises'])){
 final sets=doneSets(e);for(var i=0;i<sets.length;i++){final s=sets[i];lines.add([w['date'],w['name'],w['durationSeconds'],e['name'],i+1,s['weight'],s['reps'],s['rpe'],e['notes']]);}
 }}
 return '\uFEFF${lines.map((l)=>l.map(q).join(';')).join('\r\n')}';
}
