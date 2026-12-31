import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/model.dart';
import '../core/scope.dart';
import '../design/theme.dart';
import '../design/brand.dart';
import '../design/widgets.dart';
import 'catalog.dart';
import 'training.dart';
import 'analysis.dart';
import 'settings.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int selected = 0;
  final Set<int> visited = {0};
  AnalysisSection analysisSection = AnalysisSection.overview;

  static const destinations = [
    ('Heute', Icons.today_outlined),
    ('Training', Icons.fitness_center_outlined),
    ('Analyse', Icons.insights_outlined),
  ];

  void select(int index) {
    if (selected == index) return;
    setState(() {
      selected = index;
      visited.add(index);
    });
  }

  void openCalendar() {
    setState(() {
      selected = 2;
      visited.add(2);
      analysisSection = AnalysisSection.calendar;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      Today(onTraining: () => select(1), onCalendar: openCalendar),
      TrainingOverview(onCalendar: openCalendar),
      AnalysisScreen(
        section: analysisSection,
        onSectionChanged: (section) => setState(() => analysisSection = section),
      ),
    ];
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 760;
    return Scaffold(
      extendBody: !wide,
      appBar: AppBar(
        title: Row(
          children: [
            const RepLogMark(size: 34),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                destinations[selected].$1,
                style: context.typography.headlineLarge,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Einstellungen',
            onPressed: () => push(context, const SettingsScreen()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Row(
          children: [
            if (wide)
              Padding(
                padding: const EdgeInsets.all(16),
                child: GlassSurface(
                  child: NavigationRail(
                    backgroundColor: Colors.transparent,
                    selectedIndex: selected,
                    onDestinationSelected: select,
                    extended: width >= 1100,
                    destinations: destinations
                        .map((x) => NavigationRailDestination(
                              icon: Icon(x.$2),
                              label: Text(x.$1),
                            ))
                        .toList(),
                  ),
                ),
              ),
            Expanded(
              key: const ValueKey('main-destinations'),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    if (visited.contains(i))
                      Offstage(
                        key: ValueKey(i),
                        offstage: i != selected,
                        child: TickerMode(
                          enabled: i == selected,
                          child: ExcludeFocus(
                            excluding: i != selected,
                            child: pages[i],
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: GlassSurface(
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: List.generate(destinations.length, (i) {
                    final isSelected = i == selected;
                    final radius = Space.concentric(Space.heroRadius, Space.xs);
                    final reduced = MediaQuery.disableAnimationsOf(context);
                    return Expanded(
                      child: Semantics(
                        selected: isSelected,
                        button: true,
                        label: destinations[i].$1,
                        onTap: () => select(i),
                        child: ExcludeSemantics(
                          child: InkWell(
                            borderRadius: radius,
                            onTap: () => select(i),
                            child: AnimatedContainer(
                              duration: reduced ? Duration.zero : Space.feedback,
                              curve: Curves.easeOut,
                              constraints: const BoxConstraints(minHeight: 60),
                              padding: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? context.design.selectedSurface
                                    : Colors.transparent,
                                borderRadius: radius,
                              ),
                              child: ClipRRect(
                                borderRadius: radius,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedSwitcher(
                                      duration: reduced
                                          ? Duration.zero
                                          : Space.feedback,
                                      child: Icon(
                                        destinations[i].$2,
                                        key: ValueKey(isSelected),
                                        color: context.design.ink,
                                        size: isSelected ? 24 : 22,
                                      ),
                                    ),
                                    Text(
                                      destinations[i].$1,
                                      style: style(12, isSelected ? 700 : 500,
                                          1.4, context.design.ink),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
    );
  }
}

class Today extends StatelessWidget {
 final VoidCallback onTraining, onCalendar;
 const Today({super.key,required this.onTraining,required this.onCalendar});
 @override Widget build(BuildContext context){
 final a=AppScope.of(context),s=a.snapshot;
 final plans=rows(s['plans']),workouts=rows(s['workouts']).toList()..sort((x,y)=>(y['startedAt'] as String).compareTo(x['startedAt'] as String));
 final now=DateTime.now(), start=DateTime(now.year,now.month,now.day-now.weekday+1);
 final week=workouts.where((w)=>!(DateTime.parse(w['date']).isBefore(start))&&DateTime.parse(w['date']).isBefore(DateTime(start.year,start.month,start.day+7))).toList();
 final active=s['active'] as Json?;
 final primary=<String>{},secondary=<String>{};
 if(plans.isNotEmpty){for(final i in rows(plans.first['items'])){final e=findById(rows(s['exercises']),i['exerciseId']);if(e!=null&&e['archived']!=true){primary.addAll(strings(e['primary']));secondary.addAll(strings(e['secondary']));}}}
 return ScreenBody(children:[
 Text(DateFormat('EEEE, d. MMMM','de_DE').format(now),style:context.typography.bodySmall),
 const Gap(),
 Panel(hero:true,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Text(active?['name']??(plans.isEmpty?'Freies Training':plans.first['name']),style:context.typography.headlineMedium),
 Text(active!=null?'Training läuft':plans.isEmpty?'Noch kein Trainingsplan': '${rows(plans.first['items']).length} Übungen · Planvorlage',style:context.typography.bodySmall),
 const Gap(),MuscleBody(primary:primary.toList(),secondary:secondary.where((m)=>!primary.contains(m)).toList(),bodyModel:a.bodyModel??'neutral'),const Gap(),
 FilledButton.icon(onPressed:a.saving?null:() async {
  if(active!=null){push(context,const WorkoutScreen());return;}
  if(plans.isEmpty){onTraining();return;}
  await perform(context,() async {await a.edit((x)=>x['active']=beginWorkout(x,plan:plans.first));if(context.mounted)push(context,const WorkoutScreen());});
 },icon:Icon(active!=null?Icons.play_arrow:Icons.add),label:Text(active!=null?'Training fortsetzen':plans.isEmpty?'Training auswählen':'Training starten')),
 TextButton(onPressed:onTraining,child:const Text('Anderen Plan wählen'))
 ])),
 const Section('Diese Woche'),
 Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Metric('Einheiten',week.length.toString()),Text('${week.fold<int>(0,(n,w)=>n+(w["durationSeconds"] as int))~/60} min Trainingszeit'),const Gap(),Row(children:List.generate(7,(i){final day=DateTime(start.year,start.month,start.day+i),count=week.where((w)=>w['date']==dayKey(day)).length;return Expanded(child:Column(children:[Container(height:12,margin:const EdgeInsets.symmetric(horizontal:3),decoration:BoxDecoration(color:count>0?context.design.accentText:context.design.tint,borderRadius:BorderRadius.circular(4))),const Gap(4),Text(['Mo','Di','Mi','Do','Fr','Sa','So'][i],style:context.typography.labelSmall),Text(count.toString(),style:context.typography.labelSmall)]));}))])),
 const Section('Letzte Einheit'),
 if(workouts.isEmpty)const EmptyNotice('Noch kein Training gespeichert. Deine abgeschlossenen Einheiten erscheinen hier.')else
 ListTile(contentPadding:EdgeInsets.zero,title:Text(workouts.first['name']),subtitle:Text('${dateLabel(workouts.first["date"])} · ${duration(workouts.first["durationSeconds"])}'),trailing:const Icon(Icons.chevron_right),onTap:()=>push(context,WorkoutDetail(workout:workouts.first))),
 const Section('Kalender'),OutlinedButton.icon(onPressed:onCalendar,icon:const Icon(Icons.calendar_month_outlined),label:const Text('Trainingskalender öffnen'))
 ]);
 }
}
class TrainingOverview extends StatelessWidget {
 final VoidCallback onCalendar;
 const TrainingOverview({super.key,required this.onCalendar});
 @override Widget build(BuildContext context){final a=AppScope.of(context);final s=a.snapshot;final plans=rows(s['plans']);
 return ScreenBody(children:[
 if(s['active']!=null)FilledButton.icon(onPressed:()=>push(context,const WorkoutScreen()),icon:const Icon(Icons.play_arrow),label:const Text('Aktives Training fortsetzen'))else FilledButton.icon(onPressed:a.saving?null:()=>start(context,null),icon:const Icon(Icons.add),label:const Text('Freies Training starten')),
 const Section('Trainingspläne'),
 if(plans.isEmpty)const EmptyNotice('Erstelle einen Plan oder starte ein freies Training.'),
 for(final plan in plans) ...[
 Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Row(children:[Expanded(child:Text(plan['name'],style:context.typography.titleLarge)),IconButton(tooltip:'Plan bearbeiten',onPressed:()=>push(context,PlanEditor(plan:plan)),icon:const Icon(Icons.edit_outlined))]),
 Text(plan['description'],style:context.typography.bodySmall),Text('${rows(plan['items']).length} Übungen',style:context.typography.labelMedium),const Gap(8),
 OutlinedButton(onPressed:s['active']!=null?null:()=>start(context,plan),child:const Text('Plan starten'))
 ])),const Gap(12)],
 OutlinedButton.icon(onPressed:()=>push(context,const PlanEditor()),icon:const Icon(Icons.add),label:const Text('Trainingsplan hinzufügen')),
 const Section('Übungen'),OutlinedButton.icon(onPressed:()=>push(context,const CatalogScreen()),icon:const Icon(Icons.list_alt_outlined),label:const Text('Übungskatalog öffnen')),
 const Section('Historie'),OutlinedButton.icon(onPressed:onCalendar,icon:const Icon(Icons.calendar_month_outlined),label:const Text('Trainingskalender'))
 ]);
 }
}
Future<void> start(BuildContext context,Json? plan) async {final a=AppScope.of(context);await perform(context,() async {await a.edit((x){if(x['active']!=null)throw const FormatException('Ein Training läuft bereits.');x['active']=beginWorkout(x,plan:plan);});if(context.mounted)push(context,const WorkoutScreen());});}
