import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Perceptual interpolation in OKLab, with chroma compression in sRGB.
/// Palette endpoints remain unchanged. Theme colors only (not image pixels).
Color perceptualMix(Color first, Color second, double t) {
 if (t <= 0) return first;
 if (t >= 1) return second;
 double linear(double x) => x <= .04045 ? x / 12.92 : math.pow((x + .055) / 1.055, 2.4).toDouble();
 double gamma(double x) => x <= .0031308 ? 12.92*x : 1.055*math.pow(x, 1/2.4).toDouble()-.055;
 double root(double x) => math.pow(x,1/3).toDouble();
 (double,double,double) lab(Color c){
  final r=linear(c.r),g=linear(c.g),b=linear(c.b);
  final l=root(.4122214708*r+.5363325363*g+.0514459929*b);
  final m=root(.2119034982*r+.6806995451*g+.1073969566*b);
  final s=root(.0883024619*r+.2817188376*g+.6299787005*b);
  return (.2104542553*l+.793617785*m-.0040720468*s,1.9779984951*l-2.428592205*m+.4505937099*s,.0259040371*l+.7827717662*m-.808675766*s);
 }
 final a=lab(first),b=lab(second);
 double mix(double x,double y)=>x+(y-x)*t;
 final l=mix(a.$1,b.$1),u=mix(a.$2,b.$2),v=mix(a.$3,b.$3);
 List<double> rgb(double chroma){
  double cube(double x)=>x*x*x;
  final x=cube(l+.3963377774*u*chroma+.2158037573*v*chroma),
  y=cube(l-.1055613458*u*chroma-.0638541728*v*chroma),
  z=cube(l-.0894841775*u*chroma-1.291485548*v*chroma);
  return [4.0767416621*x-3.3077115913*y+.2309699292*z,-1.2684380046*x+2.6097574011*y-.3413193965*z,-.0041960863*x-.7034186147*y+1.707614701*z];
 }
 bool fits(List<double> c)=>c.every((x)=>x>=-1e-7&&x<=1+1e-7);
 var result=rgb(1);
 if(!fits(result)){
  var lo=0.0,hi=1.0;
  for(var i=0;i<18;i++){final mid=(lo+hi)/2;if(fits(rgb(mid))){lo=mid;}else{hi=mid;}}
  result=rgb(lo);
 }
 double channel(double x)=>gamma(x.clamp(0.0,1.0).toDouble()).clamp(0.0,1.0).toDouble();
 return Color.from(alpha:mix(first.a,second.a),red:channel(result[0]),green:channel(result[1]),blue:channel(result[2]));
}
