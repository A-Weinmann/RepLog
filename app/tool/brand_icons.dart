import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:replog/design/brand_geometry.dart';

/// Generates matching native vectors directly from the Flutter palette definitions.
/// Shared font-outline geometry is in lib/design/brand_geometry.dart.
const _tile='M23,0 H77 Q100,0 100,23 V77 Q100,100 77,100 H23 Q0,100 0,77 V23 Q0,0 23,0 Z';
const _ns='http://schemas.android.com/apk/res/android';
String _vector(String field,String ink,{bool foreground=false}){
 final mark='<path android:pathData="${repLogPathData()}" android:fillColor="$ink" />';
 final group='<group android:pivotX="50" android:pivotY="50" android:scaleX="0.88" android:scaleY="0.88">$mark</group>';
 return '''<vector xmlns:android="$_ns" android:width="108dp" android:height="108dp" android:viewportWidth="100" android:viewportHeight="100">
 ${foreground?group:'<path android:pathData="$_tile" android:fillColor="$field" />$mark'}
</vector>''';
}
List<String> generateBrandIcons(String themeSource,Directory res){
 final matches=RegExp(r"Palette\('([a-z]+)','[^']+',\[([^\]]+)\],\[").allMatches(themeSource).toList();
 if(matches.length!=8)throw StateError('Expected eight theme palettes in theme.dart');
 final drawable=Directory(p.join(res.path,'drawable'))..createSync(recursive:true);
 final adaptive=Directory(p.join(res.path,'drawable-v26'))..createSync(recursive:true);
 final values=Directory(p.join(res.path,'values'))..createSync(recursive:true);
 final colors=StringBuffer('<resources>\n');
 final ids=<String>[];
 for(final match in matches){
  final id=match.group(1)!;
  final rgb=RegExp(r'Color\(0xFF([0-9A-Fa-f]{6})\)').allMatches(match.group(2)!).map((m)=>m.group(1)!).toList();
  if(rgb.length!=5)throw StateError('Invalid palette $id');
  ids.add(id);
  final field='#${rgb[2]}',ink='#${rgb[4]}';
  colors.writeln('<color name="replog_icon_bg_$id">$field</color>');
  File(p.join(drawable.path,'replog_launcher_$id.xml')).writeAsStringSync(_vector(field,ink));
  File(p.join(drawable.path,'replog_foreground_$id.xml')).writeAsStringSync(_vector(field,ink,foreground:true));
  File(p.join(adaptive.path,'replog_launcher_$id.xml')).writeAsStringSync('''<adaptive-icon xmlns:android="$_ns">
    <background android:drawable="@color/replog_icon_bg_$id" />
    <foreground android:drawable="@drawable/replog_foreground_$id" />
</adaptive-icon>''');
 }
 colors.writeln('</resources>');
 File(p.join(values.path,'replog_icon_colors.xml')).writeAsStringSync(colors.toString());
 return ids;
}
String installLauncherAliases(String xml,List<String> ids){
 // Update a previously generated runner as well as a fresh Flutter template.
 final aliasPattern=RegExp(r'<activity-alias\b[^>]*android:name="de\.adrian\.replog\.Launcher_([a-z]+)"[^>]*>[\s\S]*?</activity-alias>');
 final existing=aliasPattern.allMatches(xml).toList();
 if(existing.length==ids.length&&existing.map((m)=>m.group(1)).toSet().containsAll(ids))return xml;
 if(existing.isNotEmpty){
  xml=xml.replaceAll(aliasPattern,'');
 }
 final launcher=RegExp(r'<intent-filter\b[^>]*>[\s\S]*?</intent-filter>');
 var count=0;
 xml=xml.replaceAllMapped(launcher,(m){
  final filter=m.group(0)!;
  if(filter.contains('android.intent.action.MAIN')&&filter.contains('android.intent.category.LAUNCHER')){count++;return '';}
  return filter;
 });
 if((existing.isEmpty&&count!=1)||(existing.isNotEmpty&&count!=0))throw StateError('Unexpected generated launcher filters');
 final aliases=ids.map((id)=>'''<activity-alias
     android:name="de.adrian.replog.Launcher_$id"
     android:targetActivity="de.adrian.replog.MainActivity"
     android:enabled="${id=='sage'}" android:exported="true"
     android:label="RepLog" android:icon="@drawable/replog_launcher_$id">
     <intent-filter>
       <action android:name="android.intent.action.MAIN" />
       <category android:name="android.intent.category.LAUNCHER" />
     </intent-filter>
   </activity-alias>''').join('\n');
 return xml.replaceFirst('</application>','$aliases\n</application>');
}
