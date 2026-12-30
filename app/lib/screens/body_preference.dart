import 'package:flutter/material.dart';
import '../core/body_model.dart';
import '../core/scope.dart';
import '../design/brand.dart';
import '../design/theme.dart';
import '../design/tutorial_figure.dart';
import '../design/tutorial_poses.dart';
import '../design/widgets.dart';

class BodyPreferenceScreen extends StatefulWidget{
 final bool firstRun;
 const BodyPreferenceScreen({super.key,this.firstRun=false});
 @override State<BodyPreferenceScreen> createState()=>_BodyPreferenceScreenState();
}
class _BodyPreferenceScreenState extends State<BodyPreferenceScreen>{
 String? selection;
 @override Widget build(BuildContext context){
  final a=AppScope.of(context),chosen=selection??a.bodyModel??'neutral';
  Future<void> save(String model) async{
   try{await a.setBodyModel(model);if(context.mounted&&!widget.firstRun)Navigator.pop(context);}
   catch(e){if(context.mounted)message(context,e);}
  }
  return Scaffold(
   appBar:AppBar(title:const Text('Körperdarstellung'),automaticallyImplyLeading:!widget.firstRun),
   body:ScreenBody(children:[
    if(widget.firstRun)...[const RepLogBrand(),const Gap()],
    Text('Welche Figur möchtest du sehen?',style:context.typography.headlineLarge),
    const Gap(8),const Text('Wähle die Darstellung für Übungs-Tutorials und Muskelkarten. Du kannst sie jederzeit ändern. Die Auswahl sagt nichts über deine Person aus und beeinflusst keine Trainingsdaten.'),
    const Gap(),
    LayoutBuilder(builder:(c,b){
     final columns=MediaQuery.textScalerOf(context).scale(14)>22?1:3;
     final width=(b.maxWidth-(columns-1)*8)/columns;
     return Wrap(spacing:8,runSpacing:8,alignment:WrapAlignment.center,children:bodyModels.map((model){
      final selected=model==chosen;
      return SizedBox(width:width,child:Semantics(button:true,selected:selected,label:bodyModelLabel(model),child:Material(
       color:context.design.elevated,borderRadius:BorderRadius.circular(Space.panelRadius),
       child:InkWell(
        borderRadius:BorderRadius.circular(Space.panelRadius),onTap:a.savingBodyModel?null:()=>setState(()=>selection=model),
        child:Container(padding:const EdgeInsets.symmetric(horizontal:4,vertical:8),decoration:BoxDecoration(border:Border.all(color:selected?context.design.focus:context.design.border,width:selected?2:1),borderRadius:BorderRadius.circular(Space.panelRadius)),
         child:Column(children:[
          SizedBox(height:146,child:TutorialFigure(pose:standingPose,portrait:true,bodyModel:model,label:'${bodyModelLabel(model)}e Körperdarstellung')),
          Text(bodyModelLabel(model),textAlign:TextAlign.center,style:context.typography.labelMedium),
          const Gap(4),Icon(selected?Icons.check_circle_outline:Icons.circle_outlined,color:selected?context.design.accentText:context.design.secondary,size:20),
         ]),
        ),
       ),
      )));
     }).toList());
    }),
    const Gap(8),Text('Die Muskelbereiche werden je nach Übung in deinem Farbschema unterschiedlich kräftig dargestellt.',style:context.typography.bodySmall),
   ],bottom:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    FilledButton(onPressed:a.savingBodyModel?null:()=>save(chosen),child:Text(widget.firstRun?'Weiter':'Übernehmen')),
    if(widget.firstRun)TextButton(onPressed:a.savingBodyModel?null:()=>save('neutral'),child:const Text('Später auswählen')),
   ])),
  );
 }
}
