import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../core/model.dart';
import 'theme.dart';
import 'tutorial_poses.dart';

/// Ordinal target-muscle role, never a measured activation or a percentage.
/// A specific detail takes precedence over its broad parent group.
int muscleRole(List<String> primary,List<String> secondary,List<String> primaryDetails,List<String> secondaryDetails,String group,[String? detail]){
 bool matches(List<String> groups,List<String> details){
  if(detail!=null&&details.contains(detail))return true;
  if(group=='Adduktoren')return details.contains('Adduktoren');
  if(!groups.contains(group))return false;
  final specific=details.where((name)=>muscleDetailParents[name]==group);
  return specific.isEmpty;
 }
 if(matches(primary,primaryDetails))return 2;
 if(matches(secondary,secondaryDetails))return 1;
 return 0;
}

/// All diagrams use the same material, lighting, palette, and joint geometry.
/// Body selection adjusts silhouette proportions only, never the pose or muscle role.
class TutorialFigure extends StatelessWidget{
 final PoseFrame pose;
 final PoseFrame? equipmentFrame;
 final String bodyModel,equipment,label;
 final List<String> primary,secondary,primaryDetails,secondaryDetails;
 final bool back,portrait;
 const TutorialFigure({super.key,required this.pose,this.equipmentFrame,this.bodyModel='neutral',this.equipment='none',this.label='',this.primary=const [],this.secondary=const [],this.primaryDetails=const [],this.secondaryDetails=const [],this.back=false,this.portrait=false});
 @override Widget build(BuildContext context)=>Semantics(image:true,label:label,child:RepaintBoundary(child:CustomPaint(
  painter:TutorialFigurePainter(context.design,pose,equipmentFrame??pose,bodyModel,equipment,primary,secondary,primaryDetails,secondaryDetails,back,portrait),
  child:const SizedBox.expand(),
 )));
}

class TutorialFigurePainter extends CustomPainter{
 final Design d;
 final PoseFrame pose,reference;
 final String bodyModel,equipment;
 final List<String> primary,secondary,primaryDetails,secondaryDetails;
 final bool back,portrait;
 const TutorialFigurePainter(this.d,this.pose,this.reference,this.bodyModel,this.equipment,this.primary,this.secondary,this.primaryDetails,this.secondaryDetails,this.back,this.portrait);
 Offset _point(PoseFrame p,int i)=>Offset(p.points[i*2],p.points[i*2+1]);
 Offset _unit(Offset v)=>v.distance<.01?const Offset(0,1):v/v.distance;
 Color _tone(String group,[String? detail])=>switch(muscleRole(primary,secondary,primaryDetails,secondaryDetails,group,detail)){
  2=>d.musclePrimary,
  1=>d.muscleSecondary,
  _=>d.muscleNeutral,
 };
 Color get _glass=>Color.lerp(d.muscleNeutral,Colors.white,d.dark ? .28 : .70)!;
 Color get _edge=>Color.lerp(d.controlBorder,d.muscleNeutral,.46)!;
 void _rounded(Canvas c,Rect r,Color color,[double radius=4]){
  c.drawRRect(RRect.fromRectAndRadius(r,Radius.circular(radius)),Paint()..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color.lerp(color,d.elevated,.38)!,color,Color.lerp(color,d.ink,.16)!]).createShader(r));
 }
 void _line(Canvas c,Offset a,Offset b,Color color,double width){
  c.drawLine(a,b,Paint()..color=color..strokeWidth=width..strokeCap=StrokeCap.round);
 }
 void _cylinder(Canvas c,Offset a,Offset b,double width,Color color){
  _line(c,a,b,Color.lerp(color,d.ink,.16)!,width);
  _line(c,a+const Offset(-.7,-.7),b+const Offset(-.7,-.7),color,width*.73);
 }
 // Short, softly shaded interior muscle volumes, inside rather than on top of the shell.
 void _volume(Canvas c,Rect bounds,Color color,{double alpha=.92}){
  final p=Paint()..shader=ui.Gradient.radial(bounds.center+Offset(-bounds.width*.13,-bounds.height*.16),math.max(bounds.width,bounds.height)*.68,
    [Color.lerp(color,_glass,.20)!.withValues(alpha:alpha),color.withValues(alpha:alpha),Color.lerp(color,d.ink,.17)!.withValues(alpha:alpha)],[0,.58,1]);
  c.drawOval(bounds,p);
 }
 void _limb(Canvas c,Offset a,Offset b,double r0,double r1,String group,String other,{bool far=false,String? detail,String? otherDetail,String? innerDetail}){
  final v=b-a,len=v.distance;if(len<1)return;
  c.save();c.translate(a.dx,a.dy);c.rotate(math.atan2(v.dy,v.dx)-math.pi/2);
  // Tapered, round-ended shell. Continuous silhouettes instead of stick joints.
  final path=Path()..moveTo(-r0,0)..quadraticBezierTo(-r0,-r0,r0*-.12,-r0)..quadraticBezierTo(r0,-r0,r0,0)
   ..cubicTo(r0*1.03,len*.30,r1*1.1,len*.71,r1,len)
   ..quadraticBezierTo(r1,len+r1,0,len+r1)..quadraticBezierTo(-r1,len+r1,-r1,len)
   ..cubicTo(-r1*1.14,len*.71,-r0*1.03,len*.30,-r0,0)..close();
  final rect=Rect.fromLTRB(-r0,-r0,r0,len+r1);
  c.drawPath(path,Paint()..shader=LinearGradient(begin:Alignment.centerLeft,end:Alignment.centerRight,colors:[_glass.withValues(alpha:.76),Color.lerp(_glass,d.muscleNeutral,.38)!.withValues(alpha:.86),Color.lerp(_glass,d.ink,.25)!.withValues(alpha:.78)]).createShader(rect));
  c.save();c.clipPath(path);
  final radius=math.min(r0,r1+1);
  _volume(c,Rect.fromCenter(center:Offset(-radius*.27,len*.44),width:radius*1.18,height:len*.83),_tone(group,detail),alpha:far? .72:.90);
  _volume(c,Rect.fromCenter(center:Offset(radius*.43,len*.48),width:radius*.89,height:len*.74),_tone(other,otherDetail),alpha:far? .66:.83);
  if(innerDetail!=null)_volume(c,Rect.fromCenter(center:Offset(-radius*.68,len*.49),width:radius*.47,height:len*.66),_tone(innerDetail,innerDetail),alpha:.86);
  c.drawPath(path,Paint()..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Colors.white.withValues(alpha:.34),_glass.withValues(alpha:.08),_glass.withValues(alpha:.27)],stops:const [0,.45,1]).createShader(rect));
  c.restore();
  c.drawPath(path,Paint()..color=_edge.withValues(alpha:.66)..style=PaintingStyle.stroke..strokeWidth=.65);
  c.restore();
 }
 void _joint(Canvas c,Offset center,double radius){
  c.drawCircle(center,radius,Paint()..shader=ui.Gradient.radial(center+const Offset(-2,-2),radius*1.8,[_glass,Color.lerp(_glass,d.muscleNeutral,.45)!,Color.lerp(_glass,d.ink,.22)!],const [0,.55,1]));
 }
 void _foot(Canvas c,Offset ankle,bool far){
  final w=pose.front?11.0:19.0;
  final dir=pose.front?0.0:(_point(pose,0).dx>=_point(pose,1).dx?4.0:0.0);
  final r=Rect.fromCenter(center:ankle+Offset(dir,2),width:w,height:10);
  _rounded(c,r,Color.lerp(_glass,d.muscleNeutral,far? .35:.16)!,5);
 }
 void _torso(Canvas c,Offset s,Offset h,double shoulders,double hips,bool front){
  final v=h-s,len=v.distance,angle=math.atan2(v.dy,v.dx)-math.pi/2;
  c.save();c.translate(s.dx,s.dy);c.rotate(angle);
  final shoulder=front?shoulders:shoulders*.73,hip=front?hips:hips*.85;
  final waist=hip*.72;
  final outline=Path()..moveTo(-shoulder,-4)..quadraticBezierTo(-shoulder,-12,0,-13)..quadraticBezierTo(shoulder,-12,shoulder,-4)
   ..cubicTo(shoulder+1,len*.23,waist,len*.53,waist,len*.64)
   ..quadraticBezierTo(hip+1,len*.82,hip,len)..quadraticBezierTo(hip,len+9,0,len+11)..quadraticBezierTo(-hip,len+9,-hip,len)
   ..quadraticBezierTo(-hip-1,len*.82,-waist,len*.64)..cubicTo(-waist,len*.53,-shoulder-1,len*.23,-shoulder,-4)..close();
  final rect=Rect.fromLTRB(-shoulder-3,-14,shoulder+3,len+12);
  c.drawPath(outline,Paint()..shader=LinearGradient(begin:Alignment.centerLeft,end:Alignment.centerRight,colors:[_glass.withValues(alpha:.78),Color.lerp(_glass,d.muscleNeutral,.20)!.withValues(alpha:.87),Color.lerp(_glass,d.ink,.25)!.withValues(alpha:.80)]).createShader(rect));
  c.save();c.clipPath(outline);
  for(final sign in [-1.0,1.0]){
   final x=sign*shoulder*.43;
   if(!back){
    _volume(c,Rect.fromCenter(center:Offset(x,len*.10),width:shoulder*.91,height:len*.22),_tone('Brust','Obere Brust'));
    _volume(c,Rect.fromCenter(center:Offset(x,len*.24),width:shoulder*.91,height:len*.25),_tone('Brust','Mittlere Brust'));
    _volume(c,Rect.fromCenter(center:Offset(x,len*.38),width:shoulder*.80,height:len*.14),_tone('Brust','Untere Brust'));
    for(final y in [.49,.62,.75]){_volume(c,Rect.fromCenter(center:Offset(sign*waist*.37,len*y),width:waist*.67,height:len*.13),_tone('Bauch','Bauchmuskeln'));}
    _volume(c,Rect.fromCenter(center:Offset(sign*waist*.91,len*.59),width:waist*.55,height:len*.44),_tone('Bauch','Schrägbauchmuskeln'),alpha:.82);
   }
   if(back){
    _volume(c,Rect.fromCenter(center:Offset(x,len*.13),width:shoulder*.87,height:len*.32),_tone('Rücken','Trapezmuskeln'));
    _volume(c,Rect.fromCenter(center:Offset(x,len*.32),width:shoulder*.79,height:len*.30),_tone('Rücken','Oberer Rücken'));
    _volume(c,Rect.fromCenter(center:Offset(sign*waist*.45,len*.68),width:waist*.55,height:len*.44),_tone('Rücken','Unterer Rücken'));
   }
   // Lateral latissimus and outer/inner glute zones are distinct detail regions.
   _volume(c,Rect.fromCenter(center:Offset(sign*shoulder*.83,len*.42),width:shoulder*.52,height:len*.45),_tone('Rücken','Latissimus'),alpha:.84);
   _volume(c,Rect.fromCenter(center:Offset(sign*hip*.61,len*.92),width:hip*.67,height:len*.24),_tone('Gesäß','Abduktoren'));
   if(back||!front)_volume(c,Rect.fromCenter(center:Offset(sign*hip*.36,len*.97),width:hip*.82,height:len*.29),_tone('Gesäß'));
  }
  if(!front&&!back){
   // The posterior edge is also visible in profile: do not make a row look
   // uncoloured just because its main target is on the other side of the torso.
   _volume(c,Rect.fromCenter(center:Offset(-shoulder*.63,len*.10),width:shoulder*.44,height:len*.23),_tone('Rücken','Trapezmuskeln'));
   _volume(c,Rect.fromCenter(center:Offset(-shoulder*.60,len*.31),width:shoulder*.52,height:len*.31),_tone('Rücken','Oberer Rücken'));
   _volume(c,Rect.fromCenter(center:Offset(-waist*.67,len*.68),width:waist*.48,height:len*.35),_tone('Rücken','Unterer Rücken'));
  }
  c.drawPath(outline,Paint()..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Colors.white.withValues(alpha:.38),_glass.withValues(alpha:.06),_glass.withValues(alpha:.28)],stops:const [0,.48,1]).createShader(rect));
  c.restore();
  c.drawPath(outline,Paint()..color=_edge.withValues(alpha:.78)..style=PaintingStyle.stroke..strokeWidth=.8);
  c.restore();
 }
 void _equipment(Canvas c){
  if(equipment=='none')return;
  final h=_point(reference,1),s=_point(reference,0),hand=_point(pose,3),hand2=_point(pose,5);
  final bar=d.machineGrip,clay=d.machineFrame,pad=d.machinePadding;
  void pipe(double x,double y,double x2,double y2,[double w=5])=>_cylinder(c,Offset(x,y),Offset(x2,y2),w,clay);
  void base(double x,double width)=>_rounded(c,Rect.fromLTWH(x,214,width,5),clay,2);
  void support(Offset a,Offset b){
   _cylinder(c,a,b,12,pad);
   final foot=Offset((a.dx+b.dx)/2,217);
   _cylinder(c,(a+b)/2,foot,6,clay);base(foot.dx-19,38);
  }
  void seat(){
   _rounded(c,Rect.fromCenter(center:Offset(h.dx,h.dy+11),width:49,height:9),pad,4);
   pipe(h.dx,h.dy+15,h.dx,215,7);base(h.dx-25,50);
  }
  if(equipment=='mat'){_rounded(c,const Rect.fromLTWH(25,216,230,4),d.tint,2);return;}
  if(equipment=='wall'){final x=reference.points[2]>130?157.0:76.0;pipe(x,34,x,217,5);base(x-22,47);return;}
  if(equipment=='dip-bench'){_rounded(c,const Rect.fromLTWH(56,126,69,9),pad);pipe(70,135,70,215);pipe(112,135,112,215);base(48,85);}
  if(equipment.contains('bench')&&equipment!='back-bench'&&equipment!='dip-bench'){
   if(equipment.startsWith('rear-')||equipment.startsWith('support-')){
    final x=equipment.startsWith('rear-')?48.0:193.0;
    final y=equipment.startsWith('rear-')?163.0:163.0;
    _rounded(c,Rect.fromLTWH(x-23,y,46,9),pad);pipe(x,y+9,x,216,5);base(x-25,50);
   }else if(equipment=='bench'&&reference.front){support(h+const Offset(-30,12),h+const Offset(30,12));}
   else{
    final below=equipment=='high-bench-bar'?const Offset(0,14):const Offset(0,13);
    support(s+below,h+below);
   }
   if(equipment.contains('rack')||equipment.contains('smith')){pipe(56,24,56,216);pipe(217,24,217,216);pipe(56,24,217,24);base(43,27);base(204,27);}
  }
  if(['chair-db','press-station','smith-chair','hip-chair','leg-chair','crunch-station','curl-station','lateral-station','fly-station','row-station','lat-tower','seated-calf-station','preacher-db'].contains(equipment)){
   seat();
   if(!reference.front){_cylinder(c,s+const Offset(-15,1),h+const Offset(-14,-4),11,pad);}
  }
  if(equipment=='leg-sled'||equipment=='hack'){
   support(s+const Offset(-13,9),h+const Offset(-13,9));pipe(155,215,254,64,7);
   final foot=_point(pose,7);
   _cylinder(c,foot+const Offset(9,-20),foot+const Offset(14,18),9,clay);
   base(143,124);
  }
  if(equipment=='lying-leg-station'){support(s+const Offset(0,12),h+const Offset(30,12));final foot=_point(pose,7);_cylinder(c,foot+const Offset(-7,-8),foot+const Offset(7,-8),9,pad);}
  if(['leg-chair','seated-calf-station'].contains(equipment)){final foot=_point(pose,7);pipe(h.dx+20,h.dy+13,foot.dx,foot.dy-8,4);_cylinder(c,foot+const Offset(-8,-8),foot+const Offset(8,-8),9,pad);}
  if(equipment=='back-bench'){support(h+const Offset(-6,13),h+const Offset(-34,28));pipe(42,193,78,193);}
  if(equipment=='tbar-station'){support(s+const Offset(-9,12),h+const Offset(-10,14));}
  if(equipment=='box-bar'||equipment=='rear-box'||equipment=='push-blocks'||equipment=='calf-block'||equipment=='bar-block'){
   final x=equipment=='rear-box'?210.0:equipment=='push-blocks'?86.0:equipment=='box-bar'?78.0:111.0;
   final y=equipment=='rear-box'?151.0:equipment=='box-bar'?159.0:equipment=='push-blocks'?196.0:217.0;
   _rounded(c,Rect.fromLTWH(x,y,equipment=='rear-box'?48:43,219-y),clay,3);
  }
  if(equipment.startsWith('cable')||equipment=='lat-tower'||equipment=='row-station'){
   final x=equipment=='cable-side'?249.0:equipment=='row-station'?245.0:reference.front?250.0:245.0;
   final y=equipment=='cable-low'||equipment=='row-station'?197.0:equipment=='cable-side'?87.0:12.0;
   pipe(x,10,x,215,6);base(x-22,39);
   for(var i=0;i<5;i++){_rounded(c,Rect.fromLTWH(x-12,159+i*9,24,7),clay,2);}
   final anchor=Offset(x,y);
   if(equipment=='lat-tower'){pipe(x,10,140,10);_line(c,const Offset(140,10),(hand+hand2)/2,bar,.9);}
   else{_line(c,anchor,hand,bar.withValues(alpha:.65),1.2);}
  }
  if(['pullup-bar','pullup-band','assist-station','captain','dip-bars'].contains(equipment)){
   pipe(69,13,69,216);pipe(212,13,212,216);base(54,30);base(197,30);
   if(equipment!='captain'&&equipment!='dip-bars')pipe(69,13,212,13,5);
   if(equipment=='captain'||equipment=='dip-bars'||equipment=='assist-station'){
    _cylinder(c,const Offset(93,105),const Offset(153,105),7,pad);_cylinder(c,const Offset(130,105),const Offset(190,105),7,pad);
   }
   if(equipment=='pullup-band'){_line(c,const Offset(137,15),_point(pose,7),d.accent,2);}
   if(equipment=='assist-station'){_rounded(c,Rect.fromLTWH(102,_point(pose,6).dy+9,66,8),pad);}
  }
  if(equipment=='support'){pipe(197,109,197,216,7);pipe(170,105,230,105,8);base(178,47);}
  if(equipment=='coaster'){pipe(85,109,85,214,6);pipe(85,109,150,84);support(_point(pose,6)+const Offset(-10,9),_point(pose,8)+const Offset(6,9));}
  if(equipment=='bike'){
   final wheels=[const Offset(76,189),const Offset(209,189)];
   for(final w in wheels){c.drawCircle(w,28,Paint()..style=PaintingStyle.stroke..strokeWidth=4..color=bar);}
   pipe(76,189,136,182,5);pipe(136,182,114,140,5);pipe(114,140,76,189,5);pipe(136,182,209,189,5);pipe(209,189,183,123,5);pipe(183,123,114,140,5);
   _rounded(c,const Rect.fromLTWH(94,138,39,7),pad);
  }
  if(equipment=='wheel'){c.drawCircle((hand+hand2)/2+const Offset(0,7),12,Paint()..color=bar);c.drawCircle((hand+hand2)/2+const Offset(0,7),7,Paint()..color=clay);}
 }
 void _handProps(Canvas c){
  final a=_point(pose,3),b=_point(pose,5),bar=d.machineGrip,clay=d.machineFrame;
  final kettlebell=equipment.contains('kb')||equipment=='kettlebells';
  final dumbbell=equipment.contains('db')||equipment.contains('dumbbell');
  if(kettlebell||dumbbell){
   for(final hand in [a,if(!equipment.startsWith('one-')&&!equipment.startsWith('support-bench')&&!equipment.startsWith('preacher'))b]){
    if(kettlebell){
     final handle=Rect.fromCenter(center:hand+const Offset(0,2),width:13,height:12);
     c.drawRRect(RRect.fromRectAndRadius(handle,const Radius.circular(4)),Paint()..style=PaintingStyle.stroke..strokeWidth=2.8..color=bar);
     _rounded(c,Rect.fromCenter(center:hand+const Offset(0,11),width:17,height:15),clay,7);
    }else{
     _cylinder(c,hand-const Offset(10,0),hand+const Offset(10,0),5,bar);
     _rounded(c,Rect.fromCenter(center:hand-const Offset(10,0),width:7,height:16),clay,2);
     _rounded(c,Rect.fromCenter(center:hand+const Offset(10,0),width:7,height:16),clay,2);
    }
   }
  }else if(equipment.contains('bar')&&!equipment.contains('pullup')&&!equipment.contains('dip')||equipment.contains('smith')){
   final mid=(a+b)/2;
   final left=pose.front?Offset(math.min(a.dx,b.dx)-19,mid.dy):mid-const Offset(28,0);
   final right=pose.front?Offset(math.max(a.dx,b.dx)+19,mid.dy):mid+const Offset(28,0);
   _cylinder(c,left,right,3.8,bar);
   for(final e in [left,right]){_rounded(c,Rect.fromCenter(center:e,width:6,height:28),clay,2);}
  }else if(equipment=='landmine'){_cylinder(c,const Offset(246,216),a,4,bar);_rounded(c,Rect.fromCenter(center:a+const Offset(4,4),width:15,height:20),clay);}
  else if(equipment=='band'){_line(c,a,b,d.accent,3);}
  else if(equipment=='racket'){final tip=a+const Offset(-19,-24);_line(c,a,tip,bar,3);c.drawOval(Rect.fromCenter(center:tip,width:15,height:24),Paint()..style=PaintingStyle.stroke..strokeWidth=2..color=bar);}
  else if(equipment=='sport-ball'){_rounded(c,Rect.fromCenter(center:a,width:18,height:11),clay,5);}
 }
 @override void paint(Canvas canvas,Size size){
  if(size.isEmpty)return;
  final scale=math.min(size.width/(portrait?130:280),size.height/240);
  canvas.save();canvas.clipRect(Offset.zero&size);canvas.translate((size.width-280*scale)/2,(size.height-240*scale)/2);canvas.scale(scale);
  final ground=Rect.fromCenter(center:const Offset(140,218),width:200,height:13);
  canvas.drawOval(ground,Paint()..shader=ui.Gradient.radial(ground.center,106,[d.ink.withValues(alpha:d.dark? .14:.10),Colors.transparent]));
  _equipment(canvas);
  final s=_point(pose,0),h=_point(pose,1),axis=_unit(s-h);
  final perp=Offset(axis.dy,-axis.dx);
  final shoulder=bodyModel=='female'?18.0:bodyModel=='male'?23.0:20.5;
  final hip=bodyModel=='female'?17.2:bodyModel=='male'?13.6:15.4;
  final limbScale=bodyModel=='female'? .91:bodyModel=='male'?1.06:1.0;
  final sh=pose.front?perp*shoulder:const Offset(-5,-1);
  final hp=pose.front?perp*hip*.69:const Offset(-4,-1);
  // Paint far limbs first, then body, then near limbs and the held equipment.
  void arm(int i,Offset joint,bool far){
   final e=_point(pose,i),w=_point(pose,i+1);
   _limb(canvas,joint,e,7.8*limbScale,5.4*limbScale,back?'Trizeps':'Bizeps',back?'Bizeps':'Trizeps',far:far);
   _limb(canvas,e,w,5.5*limbScale,3.7*limbScale,'Unterarme','Unterarme',far:far);
   _joint(canvas,w,4.6*limbScale);
   final center=joint+(e-joint)*.16;
   final box=Rect.fromCenter(center:center,width:13*limbScale,height:14*limbScale);
   _volume(canvas,box,_tone('Schultern',back?'Hintere Schulter':pose.front?'Mittlerer Deltamuskel':'Vorderer Deltamuskel'));
   // Distinct anterior and posterior deltoid volumes remain under a light shell.
   _volume(canvas,box.shift(const Offset(-3,-2)).deflate(3),_tone('Schultern','Hintere Schulter'),alpha:.84);
   _volume(canvas,box.shift(const Offset(3,1)).deflate(3),_tone('Schultern','Vorderer Deltamuskel'),alpha:.84);
   canvas.drawOval(box,Paint()..color=_glass.withValues(alpha:.19));
  }
  void leg(int i,Offset joint,bool far){
   final k=_point(pose,i),a=_point(pose,i+1);
   _limb(canvas,joint,k,(bodyModel=='female'?11:10.4)*limbScale,6.6*limbScale,back?'Beinbeuger':'Quadrizeps',back?'Quadrizeps':'Beinbeuger',far:far,innerDetail:'Adduktoren');
   _limb(canvas,k,a,7.2*limbScale,4.4*limbScale,'Waden','Waden',far:far);
   _foot(canvas,a,far);
  }
  leg(8,h-hp,true);arm(4,s-sh,true);
  leg(6,h+hp,false);
  _torso(canvas,s,h,shoulder,hip,pose.front);
  final neck=s+axis*12,head=s+axis*27;
  _cylinder(canvas,s,neck,10,_glass);
  canvas.save();canvas.translate(head.dx,head.dy);canvas.rotate(math.atan2(axis.dy,axis.dx)+math.pi/2);
  final hr=Rect.fromCenter(center:Offset.zero,width:21,height:29);
  canvas.drawOval(hr,Paint()..shader=ui.Gradient.radial(const Offset(-4,-5),20,[_glass,Color.lerp(_glass,d.muscleNeutral,.30)!,Color.lerp(_glass,d.ink,.25)!],const [0,.58,1]));
  canvas.drawOval(hr,Paint()..color=_edge.withValues(alpha:.55)..style=PaintingStyle.stroke..strokeWidth=.65);
  canvas.restore();
  arm(2,s+sh,false);
  _handProps(canvas);
  canvas.restore();
 }
 @override bool shouldRepaint(covariant TutorialFigurePainter old)=>old.d!=d||old.pose!=pose||old.reference!=reference||old.bodyModel!=bodyModel||old.equipment!=equipment||old.primary!=primary||old.secondary!=secondary||old.primaryDetails!=primaryDetails||old.secondaryDetails!=secondaryDetails||old.back!=back||old.portrait!=portrait;
}
