import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/model.dart';
import '../core/scope.dart';
import '../design/theme.dart';
import '../design/widgets.dart';
import 'training.dart';

class CalendarScreen extends StatefulWidget {
 const CalendarScreen({super.key});
 @override State<CalendarScreen> createState()=>_CalendarScreenState();
}
class _CalendarScreenState extends State<CalendarScreen>{
 DateTime month=DateTime(DateTime.now().year,DateTime.now().month);
 String selected=dayKey(DateTime.now());
 @override Widget build(BuildContext context){
 final s=AppScope.of(context).snapshot;final w=rows(s['workouts']);
 final days=monthGrid(month),selectedWorkouts=w.where((x)=>x['date']==selected).toList();
 final monthWorkouts=w.where((x){final d=DateTime.parse(x['date']);return d.year==month.year&&d.month==month.month;}).toList();
 void shift(int n)=>setState((){month=DateTime(month.year,month.month+n);selected=dayKey(month);});
 return Scaffold(appBar:AppBar(title:const Text('Trainingskalender')),body:ScreenBody(children:[
 Row(children:[IconButton(tooltip:'Vorheriger Monat',onPressed:()=>shift(-1),icon:const Icon(Icons.chevron_left)),Expanded(child:Text(DateFormat('MMMM yyyy','de_DE').format(month),textAlign:TextAlign.center,style:context.typography.headlineMedium)),IconButton(tooltip:'Nächster Monat',onPressed:()=>shift(1),icon:const Icon(Icons.chevron_right))]),
 const Gap(8),Text('${monthWorkouts.length} Einheiten · ${monthWorkouts.fold<int>(0,(n,x)=>n+(x['durationSeconds'] as int))~/60} min',style:context.typography.bodySmall,textAlign:TextAlign.center),
 const Gap(),Row(children:['Mo','Di','Mi','Do','Fr','Sa','So'].map((x)=>Expanded(child:Text(x,textAlign:TextAlign.center,style:context.typography.labelSmall))).toList()),
 const Gap(4),LayoutBuilder(builder:(c,b){final cell=b.maxWidth/7;return Wrap(children:days.map((d){final key=dayKey(d),count=w.where((x)=>x['date']==key).length,active=selected==key;return SizedBox(width:cell,height:54,child:Semantics(button:true,selected:active,label:'${dateLabel(key)}, $count Trainings',child:InkWell(onTap:()=>setState(()=>selected=key),borderRadius:BorderRadius.circular(8),child:Container(margin:const EdgeInsets.all(2),decoration:BoxDecoration(color:active?context.design.tint:Colors.transparent,border:active?Border.all(color:context.design.controlBorder):null,borderRadius:BorderRadius.circular(8)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(d.day.toString(),style:context.typography.labelMedium?.copyWith(color:d.month==month.month?context.design.ink:context.design.secondary)),if(count>0)Text('$count',style:context.typography.labelSmall?.copyWith(color:context.design.accentText,fontWeight:FontWeight.w800))])))));}).toList());}),
 const Gap(8),Text('Zahl unter dem Datum = gespeicherte Einheiten',style:context.typography.labelSmall),
 Section(dateLabel(selected)),if(selectedWorkouts.isEmpty)const EmptyNotice('An diesem Tag ist kein Training gespeichert.')else
 for(final x in selectedWorkouts)ListTile(contentPadding:EdgeInsets.zero,title:Text(x['name']),subtitle:Text('${duration(x['durationSeconds'])} · ${completedSets(x).length} Sätze'),trailing:const Icon(Icons.chevron_right),onTap:()=>push(context,WorkoutDetail(workout:x)))
 ]));
 }
}
class AnalysisScreen extends StatefulWidget {
 const AnalysisScreen({super.key});
 @override State<AnalysisScreen> createState()=>_AnalysisScreenState();
}
class _AnalysisScreenState extends State<AnalysisScreen>{
 String period='30',exerciseId='';
 @override Widget build(BuildContext context){
 final s=AppScope.of(context).snapshot;final all=rows(s['workouts']);
 final now=DateTime.now(),from=DateTime(now.year,now.month,now.day-int.parse(period)+1);
 final workouts=period=='36500'?all:all.where((w)=>!DateTime.parse(w['date']).isBefore(from)).toList();
 final stats=muscleStats(workouts).entries.toList()..sort((a,b)=>b.value.compareTo(a.value));
 final exercises=rows(s['exercises']);
 final valid=exercises.any((e)=>e['id']==exerciseId)?exerciseId:exercises.isEmpty?'':exercises.first['id'] as String;
 final h=history(s,valid).where((x)=>period=='36500'||!DateTime.parse(x['date']).isBefore(from)).toList();
 final max=h.isEmpty?0.0:h.map((x)=>(x['max'] as num).toDouble()).reduce((a,b)=>a>b?a:b);
 final total=workouts.fold<double>(0,(n,w)=>n+volume(w));
 return ScreenBody(children:[
 SegmentedButton<String>(showSelectedIcon:false,segments:const [ButtonSegment(value:'30',label:Text('30 Tage')),ButtonSegment(value:'90',label:Text('90 Tage')),ButtonSegment(value:'36500',label:Text('Alle'))],selected:{period},onSelectionChanged:(v)=>setState(()=>period=v.first)),
 const Gap(),Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Metric('Trainingsvolumen',kg(total),unit:'kg'),Text('${workouts.length} Einheiten · ${workouts.fold<int>(0,(n,x)=>n+completedSets(x).length)} Sätze'),Text('Summe aus Gewicht × Wiederholungen abgeschlossener Sätze.',style:context.typography.bodySmall)])),
 const Section('Fortschritt pro Übung'),
 if(exercises.isEmpty)const EmptyNotice('Lege eine Übung an, um den Fortschritt auszuwerten.')else...[
 DropdownButtonFormField<String>(key:ValueKey(valid),initialValue:valid,isExpanded:true,decoration:const InputDecoration(labelText:'Übung'),items:exercises.map((e)=>DropdownMenuItem(value:e['id'] as String,child:Text(e['name'],overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>setState(()=>exerciseId=v??valid)),const Gap(),
 if(h.isEmpty)const EmptyNotice('Für diesen Zeitraum sind noch keine Sätze gespeichert.')else Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Metric('Bestwert',kg(max),unit:'kg'),const Gap(),if(h.length>=2)WeightChart(points:h)else const Text('Eine weitere Einheit ist nötig, um einen Verlauf darzustellen.'),const Gap(),for(final x in h.reversed.take(8))ListTile(contentPadding:EdgeInsets.zero,title:Text(dateLabel(x['date'])),trailing:Text('${kg(x['max'])} kg'))]))
 ],
 const Section('Muskelgruppen'),
 if(stats.isEmpty)const EmptyNotice('Die Verteilung erscheint nach deinem ersten Training.')else Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Text('Abgeschlossene Sätze nach primärer Zuordnung, keine gemessene Muskelaktivität.',style:context.typography.bodySmall),
 const Gap(),MuscleBody(bodyModel:AppScope.of(context).bodyModel??'neutral',primaryLabel:'Höchste Satzanzahl',secondaryLabel:'Weitere Zielmuskeln',primary:stats.where((x)=>x.value==stats.first.value).map((x)=>x.key).toList(),secondary:stats.where((x)=>x.value<stats.first.value).map((x)=>x.key).toList()),
 for(final x in stats)...[Row(children:[Expanded(child:Text(x.key)),Text('${x.value} Sätze')]),const Gap(4),LinearProgressIndicator(value:stats.first.value==0?0:x.value/stats.first.value,minHeight:8,borderRadius:BorderRadius.circular(4),color:context.design.accentText,backgroundColor:context.design.tint),const Gap(12)]
 ])),
 const Section('Kalender'),OutlinedButton.icon(onPressed:()=>push(context,const CalendarScreen()),icon:const Icon(Icons.calendar_month_outlined),label:const Text('Einheiten ansehen'))
 ]);
 }
}
class WeightChart extends StatelessWidget{
 final List<Json> points;const WeightChart({super.key,required this.points});
 @override Widget build(BuildContext context){final max=points.map((x)=>(x['max'] as num).toDouble()).reduce((a,b)=>a>b?a:b);
 return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Text('Maximalgewicht je Training (kg)',style:context.typography.bodySmall),
 const Gap(8),Row(children:[Column(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text(kg(max),style:context.typography.labelSmall),const SizedBox(height:104),const Text('0')]),const SizedBox(width:8),Expanded(child:Semantics(label:'Gewichtsverlauf: ${points.map((p)=>"${p['date']}: ${p['max']} kg").join(", ")}',image:true,child:SizedBox(height:146,child:CustomPaint(painter:_ChartPainter(context.design,points,max)))))]),const Gap(4),
 Row(children:[Expanded(child:Text(DateFormat('d.M.','de_DE').format(DateTime.parse(points.first['date'])),style:context.typography.labelSmall)),Text(DateFormat('d.M.','de_DE').format(DateTime.parse(points.last['date'])),style:context.typography.labelSmall)])
 ]);
 }
}
class _ChartPainter extends CustomPainter{
 final Design d;final List<Json> points;final double limit;_ChartPainter(this.d,this.points,this.limit);
 @override void paint(Canvas canvas,Size size){
 final grid=Paint()..color=d.controlBorder.withValues(alpha:.5)..strokeWidth=1;
 for(var i=0;i<5;i++){final y=4+(size.height-8)*i/4;canvas.drawLine(Offset(0,y),Offset(size.width,y),grid);}
 final path=Path(); final positions=<Offset>[];
 for(var i=0;i<points.length;i++){final x=4+(size.width-8)*i/(points.length-1),y=4+(size.height-8)*(1-(limit==0?0:(points[i]['max'] as num)/limit));final pos=Offset(x,y);positions.add(pos);if(i==0){path.moveTo(x,y);}else{path.lineTo(x,y);}}
 canvas.drawPath(path,Paint()..color=d.accentText..strokeWidth=2.5..style=PaintingStyle.stroke..strokeJoin=StrokeJoin.round);
 for(final p in positions){canvas.drawCircle(p,3.8,Paint()..color=d.accentText);}
 }
 @override bool shouldRepaint(covariant _ChartPainter old)=>true;
}
