import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/model.dart';
import '../core/scope.dart';
import '../design/theme.dart';
import '../design/widgets.dart';
import 'training.dart';

enum AnalysisSection { overview, calendar, progress }

class AnalysisScreen extends StatefulWidget {
  final AnalysisSection section;
  final ValueChanged<AnalysisSection> onSectionChanged;

  const AnalysisScreen({
    super.key,
    required this.section,
    required this.onSectionChanged,
  });

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  String period = '30';
  String exerciseId = '';
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  String selectedDay = dayKey(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final snapshot = AppScope.of(context).snapshot;
    final all = rows(snapshot['workouts']);
    return ScreenBody(
      key: PageStorageKey(widget.section),
      top: LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
          return SegmentedButton<AnalysisSection>(
            direction: constraints.maxWidth < 270 * scale
                ? Axis.vertical
                : Axis.horizontal,
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: AnalysisSection.overview,
                label: Text('Übersicht'),
              ),
              ButtonSegment(
                value: AnalysisSection.calendar,
                label: Text('Kalender'),
              ),
              ButtonSegment(
                value: AnalysisSection.progress,
                label: Text('Fortschritt'),
              ),
            ],
            selected: {widget.section},
            onSelectionChanged: (values) =>
                widget.onSectionChanged(values.first),
          );
        },
      ),
      children: switch (widget.section) {
        AnalysisSection.overview => overview(context, filtered(all)),
        AnalysisSection.calendar => calendar(context, all),
        AnalysisSection.progress => progress(context, snapshot, filtered(all)),
      },
    );
  }

  DateTime get periodStart {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - int.parse(period) + 1);
  }

  List<Json> filtered(List<Json> all) => period == '36500'
      ? all
      : all.where((w) => !DateTime.parse(w['date']).isBefore(periodStart)).toList();

  Widget periodPicker() => SegmentedButton<String>(
    showSelectedIcon: false,
    segments: const [
      ButtonSegment(value: '30', label: Text('30 Tage')),
      ButtonSegment(value: '90', label: Text('90 Tage')),
      ButtonSegment(value: '36500', label: Text('Alle')),
    ],
    selected: {period},
    onSelectionChanged: (values) => setState(() => period = values.first),
  );

  List<Widget> overview(BuildContext context, List<Json> workouts) {
    final total = workouts.fold<double>(0, (n, w) => n + volume(w));
    final sets = workouts.fold<int>(0, (n, w) => n + completedSets(w).length);
    final seconds = workouts.fold<int>(0, (n, w) => n + (w['durationSeconds'] as int));
    return [
      periodPicker(),
      const Gap(),
      Panel(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Metric('Einheiten', workouts.length.toString()),
          Text('$sets abgeschlossene Sätze · ${duration(seconds)} Trainingszeit'),
        ],
      )),
      const Gap(),
      Panel(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Metric('Trainingsvolumen', kg(total), unit: 'kg'),
          Text('Summe aus Gewicht × Wiederholungen abgeschlossener Sätze.',
              style: context.typography.bodySmall),
        ],
      )),
      if (workouts.isEmpty) ...[
        const Gap(),
        const EmptyNotice('Für diesen Zeitraum ist kein Training gespeichert.'),
      ],
    ];
  }

  void shiftMonth(int offset) {
    setState(() {
      month = DateTime(month.year, month.month + offset);
      selectedDay = dayKey(month);
    });
  }

  List<Widget> calendar(BuildContext context, List<Json> workouts) {
    final days = monthGrid(month);
    final selectedWorkouts = workouts.where((w) => w['date'] == selectedDay);
    final monthWorkouts = workouts.where((w) {
      final day = DateTime.parse(w['date']);
      return day.year == month.year && day.month == month.month;
    }).toList();
    final monthMinutes = monthWorkouts.fold<int>(
        0, (n, w) => n + (w['durationSeconds'] as int)) ~/ 60;
    final counts = <String, int>{};
    for (final w in workouts) {
      counts.update(w['date'] as String, (n) => n + 1, ifAbsent: () => 1);
    }
    const weekdays = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final cellHeight = 54.0 * (scale > 1 ? scale : 1);
    return [
      Row(children: [
        IconButton(
          tooltip: 'Vorheriger Monat',
          onPressed: () => shiftMonth(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(child: Text(
          DateFormat('MMMM yyyy', 'de_DE').format(month),
          textAlign: TextAlign.center,
          style: context.typography.headlineMedium,
        )),
        IconButton(
          tooltip: 'Nächster Monat',
          onPressed: () => shiftMonth(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ]),
      const Gap(8),
      Text('${monthWorkouts.length} ${monthWorkouts.length == 1 ? 'Einheit' : 'Einheiten'} · $monthMinutes min',
          textAlign: TextAlign.center, style: context.typography.bodySmall),
      const Gap(),
      Row(children: [
        for (final weekday in weekdays)
          Expanded(child: Text(weekday,
              textAlign: TextAlign.center,
              style: context.typography.labelSmall)),
      ]),
      const Gap(4),
      for (var i = 0; i < days.length; i += 7)
        Row(children: [
          for (final day in days.skip(i).take(7))
            Expanded(child: calendarDay(context, day, counts[dayKey(day)] ?? 0, cellHeight)),
        ]),
      const Gap(8),
      Text('Zahl unter dem Datum = gespeicherte Einheiten',
          style: context.typography.labelSmall),
      Section(dateLabel(selectedDay)),
      if (selectedWorkouts.isEmpty)
        const EmptyNotice('An diesem Tag ist kein Training gespeichert.')
      else
        for (final workout in selectedWorkouts)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(workout['name']),
            subtitle: Text('${duration(workout['durationSeconds'])} · ${completedSets(workout).length} Sätze'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => push(context, WorkoutDetail(workout: workout)),
          ),
    ];
  }

  Widget calendarDay(BuildContext context, DateTime day, int count, double height) {
    final key = dayKey(day);
    final active = selectedDay == key;
    void choose() => setState(() => selectedDay = key);
    return SizedBox(
      height: height,
      child: Semantics(
        button: true,
        selected: active,
        label: '${dateLabel(key)}, $count Trainings',
        onTap: choose,
        child: ExcludeSemantics(child: InkWell(
          onTap: choose,
          borderRadius: BorderRadius.circular(Space.s),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: active ? context.design.tint : Colors.transparent,
              border: active ? Border.all(color: context.design.controlBorder) : null,
              borderRadius: BorderRadius.circular(Space.s),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(day.day.toString(), style: context.typography.labelMedium?.copyWith(
                  color: day.month == month.month ? context.design.ink : context.design.secondary,
                )),
                if (count > 0)
                  Text('$count', style: context.typography.labelSmall?.copyWith(
                      color: context.design.accentText, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        )),
      ),
    );
  }

  List<Widget> progress(BuildContext context, Json snapshot, List<Json> workouts) {
    final stats = muscleStats(workouts).entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final exercises = rows(snapshot['exercises']);
    final valid = exercises.any((e) => e['id'] == exerciseId)
        ? exerciseId
        : exercises.isEmpty ? '' : exercises.first['id'] as String;
    final h = history(snapshot, valid).where((x) =>
        period == '36500' || !DateTime.parse(x['date']).isBefore(periodStart)).toList();
    final max = h.isEmpty ? 0.0 : h.map((x) => (x['max'] as num).toDouble())
        .reduce((a, b) => a > b ? a : b);
    return [
      periodPicker(),
      const Section('Fortschritt pro Übung'),
      if (exercises.isEmpty)
        const EmptyNotice('Lege eine Übung an, um den Fortschritt auszuwerten.')
      else ...[
        DropdownButtonFormField<String>(
          key: ValueKey(valid),
          initialValue: valid,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Übung'),
          items: exercises.map((e) => DropdownMenuItem(
              value: e['id'] as String,
              child: Text(e['name'], overflow: TextOverflow.ellipsis))).toList(),
          onChanged: (value) => setState(() => exerciseId = value ?? valid),
        ),
        const Gap(),
        if (h.isEmpty)
          const EmptyNotice('Für diesen Zeitraum sind noch keine Sätze gespeichert.')
        else
          Panel(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Metric('Bestwert', kg(max), unit: 'kg'),
              const Gap(),
              if (h.length >= 2)
                WeightChart(points: h)
              else
                const Text('Eine weitere Einheit ist nötig, um einen Verlauf darzustellen.'),
              const Gap(),
              for (final x in h.reversed.take(8))
                ListTile(contentPadding: EdgeInsets.zero,
                    title: Text(dateLabel(x['date'])),
                    trailing: Text('${kg(x['max'])} kg')),
            ],
          )),
      ],
      const Section('Muskelgruppen'),
      if (stats.isEmpty)
        const EmptyNotice('Die Verteilung erscheint nach deinem ersten Training.')
      else
        Panel(child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Abgeschlossene Sätze nach primärer Zuordnung, keine gemessene Muskelaktivität.',
                style: context.typography.bodySmall),
            const Gap(),
            MuscleBody(
              bodyModel: AppScope.of(context).bodyModel ?? 'neutral',
              primaryLabel: 'Höchste Satzanzahl',
              secondaryLabel: 'Weitere Zielmuskeln',
              primary: stats.where((x) => x.value == stats.first.value).map((x) => x.key).toList(),
              secondary: stats.where((x) => x.value < stats.first.value).map((x) => x.key).toList(),
            ),
            for (final x in stats) ...[
              Row(children: [
                Expanded(child: Text(x.key)),
                Text('${x.value} Sätze'),
              ]),
              const Gap(4),
              LinearProgressIndicator(
                value: stats.first.value == 0 ? 0 : x.value / stats.first.value,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                color: context.design.accentText,
                backgroundColor: context.design.tint,
              ),
              const Gap(12),
            ],
          ],
        )),
    ];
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
