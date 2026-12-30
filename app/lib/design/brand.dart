import 'package:flutter/material.dart';
import 'theme.dart';
import 'brand_geometry.dart';

/// The RepLog monogram: the actual Manrope ExtraBold R, monochrome.
/// The same 100-unit geometry is used by the native Android launcher generator.
class RepLogMark extends StatelessWidget {
 final double size;
 final Design? design;
 const RepLogMark({super.key,this.size=36,this.design});
 @override Widget build(BuildContext context){
  final d=design??context.design;
  return Semantics(image:true,label:'RepLog Logo',child:CustomPaint(
   size:Size.square(size),painter:RepLogMarkPainter(d)
  ));
 }
}
class RepLogMarkPainter extends CustomPainter {
 final Design design;
 const RepLogMarkPainter(this.design);
 Color get field=>design.tint;
 Color get main=>design.ink;
 @override void paint(Canvas canvas,Size size){
  canvas.save();canvas.scale(size.width/100,size.height/100);
  canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0,0,100,100),const Radius.circular(23)),Paint()..color=field);
  final glyph=Path();
  for(final (cmd,v) in repLogOutline){
   switch(cmd){
    case 'M':glyph.moveTo(v[0],v[1]);break;
    case 'L':glyph.lineTo(v[0],v[1]);break;
    case 'Q':glyph.quadraticBezierTo(v[0],v[1],v[2],v[3]);break;
    case 'Z':glyph.close();break;
   }
  }
  canvas.drawPath(glyph,Paint()..color=main);
  canvas.restore();
 }
 @override bool shouldRepaint(RepLogMarkPainter oldDelegate)=>oldDelegate.field!=field||oldDelegate.main!=main;
}
class RepLogBrand extends StatelessWidget {
 final double size;
 const RepLogBrand({super.key,this.size=52});
 @override Widget build(BuildContext context)=>Row(children:[
  RepLogMark(size:size),const SizedBox(width:12),
  Flexible(child:Text('RepLog',style:style(32,800,1.18,context.design.ink)))
 ]);
}
