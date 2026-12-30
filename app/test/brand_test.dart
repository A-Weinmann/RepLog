import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../tool/brand_icons.dart';
import 'package:replog/design/brand_geometry.dart';

void main(){
 test('Eight launcher variants and exactly one default launcher are generated',(){
  final dir=Directory.systemTemp.createTempSync('replog-icons-');
  try{
   final ids=generateBrandIcons(File('lib/design/theme.dart').readAsStringSync(),dir);
   expect(ids,['sage','concrete','olive','terracotta','lavender','indigo','iceblue','graphite']);
   for(final id in ids){
    final foreground=File('${dir.path}/drawable/replog_foreground_$id.xml').readAsStringSync();
    expect(foreground,contains(repLogPathData()));
    expect(RegExp(r'<path\b').allMatches(foreground).length,1);
    expect(File('${dir.path}/drawable/replog_launcher_$id.xml').existsSync(),true);
    expect(File('${dir.path}/drawable-v26/replog_launcher_$id.xml').readAsStringSync(),contains('<adaptive-icon'));
   }
   const input='<manifest><application><activity android:name=".MainActivity"><intent-filter><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent-filter></activity></application></manifest>';
   final output=installLauncherAliases(input,ids);
   expect(RegExp(r'<activity-alias\b').allMatches(output).length,8);
   expect(RegExp(r'android:enabled="true"').allMatches(output).length,1);
   expect(installLauncherAliases(output,ids),output);
   final old=installLauncherAliases(input,ids.take(6).toList());
   final migrated=installLauncherAliases(old,ids);
   expect(RegExp(r'<activity-alias\b').allMatches(migrated).length,8);
   expect(RegExp(r'android:enabled="true"').allMatches(migrated).length,1);
   expect(migrated,contains('Launcher_iceblue'));
   expect(migrated,contains('Launcher_graphite'));
  }finally{dir.deleteSync(recursive:true);}
 });
}
