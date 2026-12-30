import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:intl/intl.dart';
import '../core/model.dart';
import 'theme.dart';
import 'tutorial_figure.dart';
import 'tutorial_poses.dart';

String kg(num value)=>NumberFormat('0.##','de_DE').format(value);
String dateLabel(String date)=>DateFormat('d. MMMM yyyy','de_DE').format(DateTime.parse(date));
void message(BuildContext context,Object error){if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(error is FormatException?error.message.toString():error.toString())));}
Future<void> perform(BuildContext context,Future<void> Function() task) async {try{await task();}catch(e){if(context.mounted)message(context,e);}}
Future<bool> confirm(BuildContext context,String title,String description,{String action='Bestätigen'}) async=>await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(title),content:Text(description),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:Text(action))]))??false;
void push(BuildContext context,Widget screen){
 final ios=Theme.of(context).platform==TargetPlatform.iOS&&!MediaQuery.disableAnimationsOf(context);
 Navigator.push(context,ios?CupertinoPageRoute<void>(builder:(_)=>screen):MaterialPageRoute<void>(builder:(_)=>screen));
}
class ScreenBody extends StatelessWidget {
 final List<Widget> children;
 final Widget? top,bottom;
 const ScreenBody({super.key,required this.children,this.top,this.bottom});
 @override Widget build(BuildContext context){
  // When Scaffold.extendBody is enabled, its MediaQuery includes the dock
  // height. Reserve it at the *end* of the list, not outside the viewport.
  final underDock=bottom==null&&(Scaffold.maybeOf(context)?.widget.extendBody??false);
  final scrollInset=underDock?MediaQuery.paddingOf(context).bottom:0.0;
  return SafeArea(top:false,bottom:!underDock,child:Column(children:[
   if(top!=null)Padding(padding:const EdgeInsets.fromLTRB(16,8,16,0),child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:920),child:top!))),
   Expanded(child:LayoutBuilder(builder:(c,box){
    final side=box.maxWidth<350?16.0:Space.page;
    return ListView(padding:EdgeInsets.fromLTRB(side,Space.l,side,Space.l+scrollInset),children:[
     Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:920),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:children)))
    ]);
   })),
   if(bottom!=null)Padding(padding:const EdgeInsets.fromLTRB(20,8,20,16),child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:920),child:bottom!)))
  ]));
 }
}
class Gap extends StatelessWidget {final double size;const Gap([this.size=Space.l,Key? key]):super(key:key);@override Widget build(BuildContext context)=>SizedBox(height:size,width:size);}
class Section extends StatelessWidget {final String text;const Section(this.text,{super.key});@override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.only(top:Space.xl,bottom:Space.m),child:Text(text,style:context.typography.headlineMedium));}
class Panel extends StatelessWidget {
 final Widget child;final bool hero;final EdgeInsetsGeometry padding;
 const Panel({super.key,required this.child,this.hero=false,this.padding=const EdgeInsets.all(Space.l)});
 @override Widget build(BuildContext context)=>Container(padding:padding,decoration:BoxDecoration(color:context.design.elevated,borderRadius:BorderRadius.circular(hero?Space.heroRadius:Space.panelRadius),border:Border.all(color:context.design.border)),child:child);
}
/// Native Reduce Transparency is kept separate from contrast and motion.
class OpaqueMaterials extends InheritedWidget {
 final bool enabled;
 const OpaqueMaterials({super.key,required this.enabled,required super.child});
 static bool of(BuildContext context)=>context.dependOnInheritedWidgetOfExactType<OpaqueMaterials>()?.enabled??false;
 @override bool updateShouldNotify(OpaqueMaterials oldWidget)=>oldWidget.enabled!=enabled;
}
/// A clipped, true backdrop filter. Place AFTER the content it should frost.
class GlassSurface extends StatelessWidget {
 final Widget child;
 final EdgeInsetsGeometry padding;
 const GlassSurface({super.key,required this.child,this.padding=const EdgeInsets.all(Space.m)});
 @override Widget build(BuildContext context){
  final d=context.design;
  final enabled=d.blur>0&&!MediaQuery.highContrastOf(context)&&!OpaqueMaterials.of(context);
  final radius=BorderRadius.circular(Space.heroRadius);
  final surface=DecoratedBox(
   decoration:BoxDecoration(
    color:enabled?null:d.surface,
    gradient:enabled?LinearGradient(
     begin:Alignment.topLeft,end:Alignment.bottomRight,
     colors:[d.glassSheen,d.glassFill,d.glassFill],
     stops:const [0,.55,1],
    ):null,
    border:Border.all(color:enabled?d.glassEdge:d.border),
    borderRadius:radius,
   ),
   child:Material(type:MaterialType.transparency,child:Padding(padding:padding,child:child)),
  );
  return DecoratedBox(
   decoration:BoxDecoration(borderRadius:radius,boxShadow:[if(enabled)BoxShadow(color:d.shadow,blurRadius:24,offset:const Offset(0,6))]),
   child:ClipRRect(borderRadius:radius,child:enabled?BackdropFilter(
    filter:ui.ImageFilter.blur(sigmaX:d.blur,sigmaY:d.blur),child:surface,
   ):surface),
  );
 }
}
/// A compact material sample with real, contrasting theme layers behind it.
class GlassPreview extends StatelessWidget {
 const GlassPreview({super.key});
 @override Widget build(BuildContext context){
  final d=context.design;
  return ClipRRect(borderRadius:BorderRadius.circular(Space.panelRadius),child:SizedBox(height:112,child:Stack(fit:StackFit.expand,children:[
   Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Expanded(child:ColoredBox(color:d.tint)),
    Expanded(child:ColoredBox(color:d.accent)),
    Expanded(child:ColoredBox(color:d.ink)),
   ]),
   Center(child:Padding(padding:const EdgeInsets.symmetric(horizontal:32),child:GlassSurface(
    padding:const EdgeInsets.symmetric(horizontal:16,vertical:12),
    child:Text('Milchglas',style:context.typography.titleLarge,textAlign:TextAlign.center),
   ))),
  ])));
 }
}
class EmptyNotice extends StatelessWidget {final String text;final Widget? action;const EmptyNotice(this.text,{this.action,super.key});@override Widget build(BuildContext context)=>Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(text),if(action!=null)...[const Gap(),action!]]));}
class Metric extends StatelessWidget {final String label,value;final String? unit;const Metric(this.label,this.value,{this.unit,super.key});@override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:context.typography.bodySmall),Wrap(crossAxisAlignment:WrapCrossAlignment.end,spacing:4,children:[Text(value,style:context.typography.displayLarge),if(unit!=null)Padding(padding:const EdgeInsets.only(bottom:8),child:Text(unit!,style:context.typography.labelMedium))])]);}
class EquipmentImage extends StatelessWidget {
 final Json exercise; final double height;final bool original;
 const EquipmentImage(this.exercise,{super.key,this.height=72,this.original=false});
 @override Widget build(BuildContext context){
 final image=original?exercise['photo']:exercise['customIllustration']??exercise['photo'];
 final d=context.design;
 Widget fallback=Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(_icon(exercise['type'] as String),size:height>100?56:30,color:d.accentText),if(height>100)Text('Kein Geräterender',style:context.typography.bodySmall)]);
 Widget content=fallback;
 final id=exercise['id'];
 const starterTypes={'lat':'Kabelzug','bench':'Langhantel','legpress':'Maschine','row':'Kabelzug','curl':'Kurzhantel','press':'Maschine'};
 if(!original&&image==null&&starterTypes[id]==exercise['type']&&starterTypes.containsKey(id)){
  final base='assets/equipment/$id.png',mask='assets/equipment/$id-padding.png';
  content=Stack(fit:StackFit.expand,children:[Image.asset(base,fit:BoxFit.contain,errorBuilder:(_,_,_)=>fallback),ColorFiltered(colorFilter:ColorFilter.mode(d.machinePadding,BlendMode.modulate),child:Image.asset(mask,fit:BoxFit.contain,errorBuilder:(_,_,_)=>const SizedBox.shrink()))]);
 }
 if(image is String&&image.startsWith('data:image/')){try{content=Image.memory(base64Decode(image.split(',').last),fit:BoxFit.contain,errorBuilder:(_,_,_)=>fallback);}catch(_){}}
 return Semantics(label:'Gerät: ${exercise['name']}',image:true,child:Container(height:height,width:height>100?double.infinity:height,decoration:BoxDecoration(color:d.surface,borderRadius:BorderRadius.circular(height>100?Space.heroRadius:Space.inputRadius)),clipBehavior:Clip.antiAlias,child:content));
 }
 IconData _icon(String type)=>switch(type){'Kurzhantel'||'Langhantel'=>Icons.fitness_center_outlined,'Körpergewicht'=>Icons.accessibility_new_outlined,_=>Icons.sports_gymnastics_outlined};
}
class MuscleBody extends StatefulWidget {
 final List<String> primary,secondary,primaryDetails,secondaryDetails;final String primaryLabel,secondaryLabel,bodyModel;
 const MuscleBody({super.key,required this.primary,this.secondary=const [],this.primaryDetails=const [],this.secondaryDetails=const [],this.bodyModel='neutral',this.primaryLabel='Primär',this.secondaryLabel='Sekundär'});
 @override State<MuscleBody> createState()=>_MuscleBodyState();
}
class _MuscleBodyState extends State<MuscleBody> {
 bool back=false;
 @override Widget build(BuildContext context)=>Column(children:[
 SegmentedButton<bool>(showSelectedIcon:false,segments:const [ButtonSegment(value:false,label:Text('Vorne')),ButtonSegment(value:true,label:Text('Hinten'))],selected:{back},onSelectionChanged:(v)=>setState(()=>back=v.first)),
 const Gap(Space.s),Semantics(image:true,label:'Schematische Muskelkarte: ${widget.primaryLabel} ${widget.primary.join(", ")}. ${widget.secondaryLabel} ${widget.secondary.join(", ")}.',child:SizedBox(height:220,width:154,child:widget.bodyModel!='neutral'||widget.primaryDetails.isNotEmpty||widget.secondaryDetails.isNotEmpty?TutorialFigure(pose:standingPose,portrait:true,bodyModel:widget.bodyModel,primary:widget.primary,secondary:widget.secondary,primaryDetails:widget.primaryDetails,secondaryDetails:widget.secondaryDetails,back:back,label:back?'Rückansicht':'Vorderansicht'):_AnatomyRender(primary:widget.primary,secondary:widget.secondary,back:back))),
 Wrap(spacing:16,runSpacing:8,children:[_Legend(widget.primaryLabel,context.design.musclePrimary),_Legend(widget.secondaryLabel,context.design.muscleSecondary)]),
 if(widget.primary.isNotEmpty||widget.secondary.isNotEmpty) Padding(padding:const EdgeInsets.only(top:8),child:Text([if(widget.primary.isNotEmpty)'${widget.primaryLabel}: ${widget.primary.join(", ")}',if(widget.secondary.isNotEmpty)'${widget.secondaryLabel}: ${widget.secondary.join(", ")}'].join('\n'),style:context.typography.bodySmall,textAlign:TextAlign.center)),
 ]);
}
class _Legend extends StatelessWidget{final String text;final Color color;const _Legend(this.text,this.color);@override Widget build(BuildContext context)=>Row(mainAxisSize:MainAxisSize.min,children:[Container(width:14,height:14,decoration:BoxDecoration(color:color,border:Border.all(color:context.design.controlBorder),borderRadius:BorderRadius.circular(4))),const SizedBox(width:8),Text(text,style:context.typography.bodySmall)]);}
class _AnatomyRender extends StatelessWidget {
 final List<String> primary,secondary;final bool back;
 const _AnatomyRender({required this.primary,required this.secondary,required this.back});
 @override Widget build(BuildContext context){
 final d=context.design;
 final view=back?'back':'front';
 final regions=back?const {'Rücken':'back','Schultern':'shoulders','Trizeps':'triceps','Unterarme':'forearms','Gesäß':'glutes','Beinbeuger':'hamstrings','Waden':'calves'}:
 const {'Brust':'chest','Schultern':'shoulders','Bizeps':'biceps','Unterarme':'forearms','Bauch':'abs','Quadrizeps':'quads','Waden':'calves'};
 return Stack(fit:StackFit.expand,children:[
 Image.asset('assets/anatomy/$view.png',fit:BoxFit.contain,errorBuilder:(_,_,_)=>CustomPaint(painter:_BodyPainter(d,primary,secondary,back))),
 for(final e in regions.entries)
 if(primary.contains(e.key)||secondary.contains(e.key)||primary.contains('Ganzkörper')||secondary.contains('Ganzkörper'))
 ColorFiltered(colorFilter:ColorFilter.mode(primary.contains(e.key)||primary.contains('Ganzkörper')?d.musclePrimary:d.muscleSecondary,BlendMode.modulate),
 child:Image.asset('assets/anatomy/$view-${e.value}.png',fit:BoxFit.contain,errorBuilder:(_,_,_)=>const SizedBox.shrink()))
 ]);
 }
}
/// Schematic, layered glass fallback. No claim of anatomical or activation validation.
class _BodyPainter extends CustomPainter {
 final Design d;final List<String> primary,secondary;final bool back;
 _BodyPainter(this.d,this.primary,this.secondary,this.back);
 @override void paint(Canvas canvas,Size size){
 canvas.save();canvas.scale(size.width/140,size.height/220);
 final body=Path()..addOval(const Rect.fromLTWH(54,4,32,37))
 ..moveTo(59,42)..cubicTo(48,46,34,48,29,60)..lineTo(17,107)..lineTo(13,141)..quadraticBezierTo(16,148,23,142)..lineTo(35,107)..lineTo(44,79)..lineTo(49,109)..lineTo(43,142)..lineTo(48,191)..lineTo(44,210)..quadraticBezierTo(50,216,62,212)..lineTo(68,151)..lineTo(72,151)..lineTo(78,212)..quadraticBezierTo(90,216,96,210)..lineTo(92,191)..lineTo(97,142)..lineTo(91,109)..lineTo(96,79)..lineTo(105,107)..lineTo(117,142)..quadraticBezierTo(124,148,127,141)..lineTo(123,107)..lineTo(111,60)..cubicTo(106,48,92,46,81,42)..close();
 canvas.drawPath(body,Paint()..color=d.surface);
 canvas.save();canvas.clipPath(body);
 void muscle(String name,Rect r,double rotation){
 final color=primary.contains(name)||primary.contains('Ganzkörper')?d.musclePrimary:secondary.contains(name)||secondary.contains('Ganzkörper')?d.muscleSecondary:d.muscleNeutral;
 canvas.save();canvas.translate(r.center.dx,r.center.dy);canvas.rotate(rotation);
 final rect=Rect.fromCenter(center:Offset.zero,width:r.width,height:r.height);
 canvas.drawOval(rect,Paint()..shader=ui.Gradient.radial(rect.center,rect.longestSide*.65,[Color.lerp(color,d.elevated,.14)!,Color.lerp(color,d.ink,.20)!]));
 canvas.restore();
 }
 void pair(String name,double x,double y,double w,double h,[double rotate=0]){muscle(name,Rect.fromLTWH(x,y,w,h),rotate);muscle(name,Rect.fromLTWH(140-x-w,y,w,h),-rotate);}
 pair('Schultern',29,50,21,30,.28);
 pair(back?'Rücken':'Brust',47,50,22,32,-.16);
 pair(back?'Trizeps':'Bizeps',25,78,15,34,.24);
 pair('Unterarme',17,110,12,30,.2);
 if(back){pair('Rücken',49,77,20,33,.12);pair('Gesäß',47,108,22,27,-.1);}else{pair('Bauch',59,81,11,11);pair('Bauch',59,94,11,11);pair('Bauch',60,107,10,12);}
 pair(back?'Beinbeuger':'Quadrizeps',47,134,21,47,.06);pair('Waden',49,178,15,30,.05);
 canvas.drawPath(body,Paint()..shader=ui.Gradient.linear(const Offset(15,30),const Offset(120,210),[d.elevated.withValues(alpha:.28),d.surface.withValues(alpha:.09),d.elevated.withValues(alpha:.24)],[0,.54,1]));
 canvas.restore();
 canvas.drawPath(body,Paint()..style=PaintingStyle.stroke..strokeWidth=1.2..color=d.controlBorder.withValues(alpha:.63));
 canvas.restore();
 }
 @override bool shouldRepaint(covariant _BodyPainter old)=>old.d!=d||old.primary!=primary||old.secondary!=secondary||old.back!=back;
}
