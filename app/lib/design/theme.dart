import 'dart:math' as math;
import 'color_space.dart';
import 'package:flutter/material.dart';
import '../core/storage.dart';

class Palette {
 final String id,name;
 final List<Color> light,dark;
 const Palette(this.id,this.name,this.light,this.dark);
}
const palettes = [
 Palette('sage','Sage & Limestone',[Color(0xFFF2F0EA),Color(0xFFE3E1D9),Color(0xFFC7CBBE),Color(0xFF849779),Color(0xFF30362F)],[Color(0xFF171C18),Color(0xFF242C25),Color(0xFF3B493D),Color(0xFFAEC4A4),Color(0xFFE8EEE5)]),
 Palette('concrete','Warm Concrete',[Color(0xFFF3F0EB),Color(0xFFDDD8CF),Color(0xFFB5AEA2),Color(0xFF8C8172),Color(0xFF302D29)],[Color(0xFF1C1A18),Color(0xFF2B2824),Color(0xFF484137),Color(0xFFC5B5A0),Color(0xFFF0EAE2)]),
 Palette('olive','Olive & Sand',[Color(0xFFF5F1E7),Color(0xFFE5DDCC),Color(0xFFC5C6A7),Color(0xFF777F50),Color(0xFF30342A)],[Color(0xFF1B1E16),Color(0xFF292D22),Color(0xFF424932),Color(0xFFC4CD8B),Color(0xFFEEF0DF)]),
 Palette('terracotta','Terracotta & Chalk',[Color(0xFFF6F1EB),Color(0xFFE8DDD3),Color(0xFFD5B6A6),Color(0xFFB47B65),Color(0xFF3D302B)],[Color(0xFF211917),Color(0xFF302421),Color(0xFF503830),Color(0xFFE2A38B),Color(0xFFF5E6DF)]),
 Palette('lavender','Titanium & Lavender',[Color(0xFFF3F2F6),Color(0xFFE1DFE8),Color(0xFFC4C1D2),Color(0xFF89839F),Color(0xFF34323D)],[Color(0xFF1C1B24),Color(0xFF292733),Color(0xFF423E50),Color(0xFFC1B6DC),Color(0xFFEEEAF5)]),
 Palette('indigo','Indigo & Porcelain',[Color(0xFFF2F0F8),Color(0xFFE3DFF0),Color(0xFFBCB4D8),Color(0xFF6553A6),Color(0xFF29243F)],[Color(0xFF191628),Color(0xFF272237),Color(0xFF40365C),Color(0xFFB0A0F2),Color(0xFFF0ECFF)]),
 Palette('iceblue','Ice Blue',[Color(0xFFEFF5F8),Color(0xFFDCE8EF),Color(0xFFB8D5E4),Color(0xFF5793B3),Color(0xFF233C4D)],[Color(0xFF14212A),Color(0xFF202F3A),Color(0xFF344E60),Color(0xFF9ACBE6),Color(0xFFE6F2F9)]),
 Palette('graphite','Graphite',[Color(0xFFF0F1F2),Color(0xFFDDE0E2),Color(0xFFB9BFC4),Color(0xFF717A82),Color(0xFF282D31)],[Color(0xFF17191B),Color(0xFF24282C),Color(0xFF3B4146),Color(0xFFAEB7BE),Color(0xFFE9ECEF)]),
];
abstract final class Space {
 static const xs=4.0, s=8.0, m=12.0, l=16.0, xl=24.0, xxl=32.0, huge=48.0;
 static const page=20.0;
 static const inputRadius=12.0, panelRadius=16.0, heroRadius=24.0, smallRadius=8.0;
 static const tap=48.0, feedback=Duration(milliseconds:160);
 static double innerRadius(double outer,double inset)=>math.max(0.0,outer-inset);
 static BorderRadius concentric(double outer,double inset)=>BorderRadius.circular(innerRadius(outer,inset));
}
double contrast(Color a,Color b){final l1=a.computeLuminance(),l2=b.computeLuminance();return (l1>l2?l1+.05:l2+.05)/(l1>l2?l2+.05:l1+.05);}
Color accessible(Color candidate,Color ink,List<Color> surfaces,double target){
 for(var i=0;i<=100;i+=5){final c=Color.lerp(candidate,ink,i/100)!;if(surfaces.every((s)=>contrast(c,s)>=target))return c;}return ink;
}
class Design extends ThemeExtension<Design> {
 final Palette palette;
 final bool dark;
 final String glass;
 const Design(this.palette,this.dark,this.glass);
 List<Color> get values=>dark?palette.dark:palette.light;
 Color get background=>values[0]; Color get surface=>values[1]; Color get tint=>values[2]; Color get accent=>values[3]; Color get ink=>values[4];
 // Dark material hierarchy: background < surface < elevated.
 Color get elevated=>dark?perceptualMix(surface,ink,.075):perceptualMix(surface,background,.55);
 Color get selectedSurface=>dark?perceptualMix(surface,tint,.83):tint;
 // Include the worst possible backdrop (photo, heading, or button) for glass text.
 List<Color> get readableSurfaces=>[background,surface,elevated,if(blur>0)...[Color.alphaBlend(glassFill,dark?Colors.white:Colors.black),Color.alphaBlend(glassSheen,dark?Colors.white:Colors.black)]];
 Color get secondary=>accessible(Color.lerp(ink,background,.33)!,ink,readableSurfaces,4.5);
 Color get accentText=>accessible(accent,ink,readableSurfaces,4.5);
 Color get borderSubtle=>ink.withValues(alpha:dark ? .17 : .12);
 Color get border=>borderSubtle;
 Color get borderStrong=>controlBorder;
 Color get focusRing=>focus;
 Color get controlBorder=>accessible(tint,ink,readableSurfaces,3);
 Color get focus=>accessible(accent,ink,readableSurfaces,3);
 Color get primary=>ink; Color get onPrimary=>background;
 double get glassOpacity=>glass=='enhanced' ? .70 : glass=='subtle' ? .82 : 1;
 Color get glassFill=>glass=='off'?surface:background.withValues(alpha:glassOpacity);
 Color get glassSheen=>glass=='off'?surface:Color.lerp(background,Colors.white,dark ? .025 : .55)!.withValues(alpha:glassOpacity);
 Color get glassBorder=>ink.withValues(alpha:dark ? .20 : .13);
 Color get glassEdge=>glassBorder;
 double get blur=>glass=='off'?0:glass=='enhanced'?24:14;
 Color get muscleNeutral=>Color.lerp(surface,tint,.50)!;
 Color get muscleSecondary=>perceptualMix(muscleNeutral,accent,.55);
 Color get musclePrimary=>accent;
 Color get machineFrame=>Color.lerp(elevated,ink,dark ? .20 : .12)!;
 Color get machineGrip=>ink;
 Color get machinePadding=>accent;
 Color get success=>dark?const Color(0xFFA8D6AB):const Color(0xFF356647);
 Color get warning=>dark?const Color(0xFFFFCD86):const Color(0xFF865514);
 Color get error=>dark?const Color(0xFFF6B3AC):const Color(0xFF9A342F);
 Color get shadow=>ink.withValues(alpha:dark?0:.08);
 @override Design copyWith({Palette? palette,bool? dark,String? glass})=>Design(palette??this.palette,dark??this.dark,glass??this.glass);
 @override Design lerp(ThemeExtension<Design>? other,double t)=>other is Design&&t>=.5?other:this;
}
extension ThemeContext on BuildContext {
 Design get design=>Theme.of(this).extension<Design>()!;
 TextTheme get typography=>Theme.of(this).textTheme;
}
TextStyle style(double size,int weight,double height,Color color)=>TextStyle(fontFamily:'Manrope',fontSize:size,fontWeight:FontWeight.values[weight~/100-1],fontVariations:[FontVariation('wght',weight.toDouble())],height:height,color:color,fontFeatures:const [FontFeature.tabularFigures()]);
ThemeData appTheme(AppearanceSettings settings,bool dark){
 final palette=palettes.firstWhere((p)=>p.id==settings.theme);
 final d=Design(palette,dark,settings.glass);
 final scheme=ColorScheme(brightness:dark?Brightness.dark:Brightness.light,primary:d.primary,onPrimary:d.onPrimary,secondary:d.accentText,onSecondary:d.background,error:d.error,onError:d.background,surface:d.background,onSurface:d.ink,outline:d.controlBorder, surfaceContainerHighest:d.surface);
 final text=TextTheme(displayLarge:style(52,800,1.10,d.ink),headlineLarge:style(32,700,1.18,d.ink),headlineMedium:style(23,700,1.25,d.ink),titleLarge:style(18,600,1.35,d.ink),titleMedium:style(16,600,1.35,d.ink),bodyLarge:style(16,400,1.50,d.ink),bodyMedium:style(16,400,1.50,d.ink),bodySmall:style(14,600,1.4,d.secondary),labelLarge:style(16,600,1.35,d.ink),labelMedium:style(14,600,1.4,d.ink),labelSmall:style(12,500,1.40,d.secondary));
 final shape=RoundedRectangleBorder(borderRadius:BorderRadius.circular(Space.inputRadius));
 return ThemeData(useMaterial3:true,colorScheme:scheme,extensions:[d],fontFamily:'Manrope',textTheme:text,scaffoldBackgroundColor:d.background,canvasColor:d.background,dividerColor:d.border,
 appBarTheme:AppBarTheme(backgroundColor:d.background,foregroundColor:d.ink,elevation:0,scrolledUnderElevation:0,titleTextStyle:text.headlineMedium),
 filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:d.primary,foregroundColor:d.onPrimary,minimumSize:const Size(48,52),shape:shape,textStyle:text.labelLarge)),
 outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(foregroundColor:d.ink,minimumSize:const Size(48,48),side:BorderSide(color:d.controlBorder),shape:shape,textStyle:text.labelLarge)),
 textButtonTheme:TextButtonThemeData(style:TextButton.styleFrom(foregroundColor:d.accentText,minimumSize:const Size(48,48),textStyle:text.labelLarge)),
 inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:d.elevated,labelStyle:text.bodySmall,hintStyle:text.bodySmall,contentPadding:const EdgeInsets.symmetric(horizontal:16,vertical:14),border:OutlineInputBorder(borderRadius:BorderRadius.circular(Space.inputRadius),borderSide:BorderSide(color:d.controlBorder)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(Space.inputRadius),borderSide:BorderSide(color:d.controlBorder)),focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(Space.inputRadius),borderSide:BorderSide(color:d.focus,width:2)),errorBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(Space.inputRadius),borderSide:BorderSide(color:d.error))),
 visualDensity:VisualDensity.standard,materialTapTargetSize:MaterialTapTargetSize.padded,
 iconButtonTheme:IconButtonThemeData(style:IconButton.styleFrom(minimumSize:const Size(Space.tap,Space.tap))),
 segmentedButtonTheme:SegmentedButtonThemeData(style:ButtonStyle(minimumSize:const WidgetStatePropertyAll(Size(0,Space.tap)))),
 chipTheme:ChipThemeData(side:BorderSide(color:d.controlBorder),selectedColor:d.selectedSurface,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(Space.inputRadius)),labelStyle:text.labelMedium),
 iconTheme:IconThemeData(color:d.ink,size:24),checkboxTheme:CheckboxThemeData(fillColor:WidgetStateProperty.resolveWith((states)=>states.contains(WidgetState.selected)?d.ink:null),checkColor:WidgetStatePropertyAll(d.background)),
 snackBarTheme:SnackBarThemeData(backgroundColor:d.ink,contentTextStyle:style(14,600,1.4,d.background)),
 dialogTheme:DialogThemeData(backgroundColor:d.elevated,surfaceTintColor:d.elevated,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(Space.heroRadius))),
 splashFactory:settings.reduceMotion?NoSplash.splashFactory:InkRipple.splashFactory,
 pageTransitionsTheme:PageTransitionsTheme(builders:{for(final p in TargetPlatform.values)p:const _FadeTransition()}));
}
class _FadeTransition extends PageTransitionsBuilder {
 const _FadeTransition();
 @override Widget buildTransitions<T>(PageRoute<T> route,BuildContext context,Animation<double> animation,Animation<double> secondaryAnimation,Widget child){
  if(MediaQuery.disableAnimationsOf(context)) return child;
  return FadeTransition(opacity:animation,child:child);
 }
}
