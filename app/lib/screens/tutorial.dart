import 'package:flutter/material.dart';
import '../core/body_model.dart';
import '../core/exercise_catalog.dart';
import '../core/model.dart';
import '../core/scope.dart';
import '../core/tutorial_catalog.dart';
import '../design/theme.dart';
import '../design/tutorial_figure.dart';
import '../design/tutorial_poses.dart';
import '../design/widgets.dart';

class TutorialScreen extends StatelessWidget{
 final MatchedTutorial match;
 const TutorialScreen({super.key,required this.match});
 @override Widget build(BuildContext context){
  final t=match.tutorial,e=match.exercise;
  final model=AppScope.of(context).bodyModel??'neutral';
  final frames=tutorialPoses[t.pose]!;
  final primary=primaryLabels(e),secondary=secondaryLabels(e);
  final activity=e['activity']??'Kraft';
  final isActivity=activity=='Sport'||activity=='Cardio';
  final isHold=t.pose=='mountain'||t.pose=='dead-hang';
  final positionLabels=['Startposition',isHold?'Halteposition':isActivity?'Bewegungsbeispiel':'Endposition'];
  Widget figure(int i)=>TutorialFigure(
   pose:frames[i],equipmentFrame:frames.first,bodyModel:model,equipment:t.equipment,
   primary:strings(e['primary']),secondary:strings(e['secondary']),
   primaryDetails:strings(e['primaryDetails']??[]),secondaryDetails:strings(e['secondaryDetails']??[]),
   label:'${e['name']}: ${positionLabels[i]}, ${bodyModelLabel(model)}. Schematische Darstellung.',
  );
  Widget position(int i)=>Expanded(child:Material(
   color:context.design.elevated,borderRadius:BorderRadius.circular(Space.panelRadius),
   child:InkWell(
    borderRadius:BorderRadius.circular(Space.panelRadius),
    onTap:()=>showDialog<void>(context:context,builder:(c)=>Dialog(
     child:Padding(padding:const EdgeInsets.all(16),child:Column(mainAxisSize:MainAxisSize.min,children:[
      Row(children:[Expanded(child:Text(positionLabels[i],style:context.typography.titleLarge)),IconButton(tooltip:'Schließen',onPressed:()=>Navigator.pop(c),icon:const Icon(Icons.close))]),
      ConstrainedBox(constraints:const BoxConstraints(maxWidth:520,maxHeight:440),child:AspectRatio(aspectRatio:280/240,child:figure(i))),
     ])),
    )),
    child:Padding(padding:const EdgeInsets.fromLTRB(6,9,6,6),child:Column(children:[
     Text(positionLabels[i],style:context.typography.labelMedium,textAlign:TextAlign.center),
     AspectRatio(aspectRatio:280/240,child:figure(i)),
     Icon(Icons.zoom_in_outlined,size:20,color:context.design.secondary),
    ])),
   ),
  ));
  Widget instruction(String label,String text)=>Padding(padding:const EdgeInsets.only(bottom:Space.m),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Text(label,style:context.typography.labelLarge),const Gap(4),Text(text),
  ]));
  Widget role(String text,Color color,String description)=>Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Container(margin:const EdgeInsets.only(top:4),width:15,height:15,decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(4),border:Border.all(color:context.design.controlBorder))),
   const SizedBox(width:8),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(text,style:context.typography.labelMedium),Text(description,style:context.typography.bodySmall)])),
  ]);
  return Scaffold(appBar:AppBar(title:const Text('Mini-Tutorial')),body:ScreenBody(children:[
   Text(e['name'],style:context.typography.headlineLarge),
   Text('${equipmentOf(e)} · $activity',style:context.typography.bodySmall),
   const Gap(),
   Row(crossAxisAlignment:CrossAxisAlignment.start,children:[position(0),const SizedBox(width:8),position(1)]),
   const Gap(8),
   Text('Tippe auf eine Figur zum Vergrößern. Die Bilder zeigen vereinfachte Schlüsselpositionen.',style:context.typography.bodySmall),
   const Section('Muskelbeteiligung'),
   if(primary.contains('Ganzkörper'))const Text('Ganzkörperaktivität: Die beteiligten Muskeln variieren mit der gewählten Bewegung.')else...[
    role('Hauptmuskeln',context.design.musclePrimary,primary.isEmpty?'Keine feinere Zuordnung hinterlegt':primary.join(' · ')),
    if(secondary.isNotEmpty)...[const Gap(8),role('Unterstützende Muskeln',context.design.muscleSecondary,secondary.join(' · '))],
    const Gap(8),role('Neutral',context.design.muscleNeutral,'Keine gesonderte Zuordnung in diesem Tutorial.'),
   ],
   const Gap(8),Text('Qualitative Zielmuskel-Zuordnung, keine gemessenen Aktivierungswerte. Die Darstellung variiert nicht mit der Körperauswahl.',style:context.typography.bodySmall),
   if(!primary.contains('Ganzkörper'))ExpansionTile(
    tilePadding:EdgeInsets.zero,title:const Text('Muskelkarte · vorne / hinten'),
    children:[MuscleBody(bodyModel:model,primary:strings(e['primary']),secondary:strings(e['secondary']),primaryDetails:strings(e['primaryDetails']??[]),secondaryDetails:strings(e['secondaryDetails']??[]))],
   ),
   const Section('Ausführung'),
   instruction('Vorbereitung',t.setup),
   instruction('1 · Startposition',t.start),
   instruction('2 · Bewegung',t.movement),
   instruction('3 · Rückführung / Abschluss',t.finish),
   instruction('Atmung',activity=='Mobilität'||isHold?'Ruhig weiteratmen; keine erzwungene Dehnung.':isActivity?'Gleichmäßig weiteratmen. Intensität der Situation anpassen.':'Bei kontrollierten Kraftübungen beim Anstrengen ausatmen und beim Nachlassen einatmen. Bei komplexen oder schweren Hebetechniken individuelle Atem- und Rumpfspannungstechnik mit einem Trainer üben.'),
   const Section('Darauf achten'),
   Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(t.mistake),const Gap(8),
    const Text('Nutze eine beherrschbare Belastung und beende die Bewegung bei Schmerzen oder fehlender Kontrolle. Komplexe Bewegungen mit qualifizierter Anleitung erlernen; Geräteanweisungen vor Ort haben Vorrang.'),
    const Gap(8),Text('Schematische Lernhilfe; keine individuelle oder medizinisch validierte Bewegungsanalyse.',style:context.typography.bodySmall),
   ])),
  ]));
 }
}

/// No misleading button for an unknown or renamed custom exercise.
class TutorialButton extends StatelessWidget{
 final Json exercise;
 const TutorialButton(this.exercise,{super.key});
 @override Widget build(BuildContext context){
  final match=matchTutorial(exercise);
  if(match==null)return const SizedBox.shrink();
  return OutlinedButton.icon(
   onPressed:()=>push(context,TutorialScreen(match:match)),
   icon:const Icon(Icons.play_circle_outline),label:const Text('Mini-Tutorial'),
  );
 }
}
