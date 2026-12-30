import 'dart:io';
import 'dart:convert';
import 'package:replog/design/brand_geometry.dart';
import 'package:path/path.dart' as p;
import 'brand_icons.dart';

/// Run after flutter create. Generated platform directories contain no user data.
void main(){
 final folder=Directory('android/app');
 if(folder.existsSync()){
  final manifest=File('android/app/src/main/AndroidManifest.xml');
  var xml=manifest.readAsStringSync();
  if(!xml.contains('android.permission.INTERNET')) xml=xml.replaceFirst('<application','<uses-permission android:name="android.permission.INTERNET" />\n    <application');
  xml=xml.replaceAll(RegExp(r'android:label="[^"]*"'),'android:label="RepLog"');
  if(!xml.contains('android:allowBackup='))xml=xml.replaceFirst('<application','<application android:allowBackup="false" android:fullBackupContent="false"');
  final iconIds=generateBrandIcons(File('lib/design/theme.dart').readAsStringSync(),Directory('android/app/src/main/res'));
  xml=xml.replaceFirstMapped(RegExp(r'<application\b[^>]*>'),(m){
   final tag=m.group(0)!;
   final clean=tag.replaceAll(RegExp(r'\s+android:(?:roundIcon|icon)="[^"]*"'),'');
   return clean.replaceFirst('<application','<application android:icon="@drawable/replog_launcher_sage"');
  });
  xml=installLauncherAliases(xml,iconIds);
  for(final permission in ['POST_NOTIFICATIONS','SCHEDULE_EXACT_ALARM','RECEIVE_BOOT_COMPLETED']){
   if(!xml.contains('android.permission.$permission'))xml=xml.replaceFirst('<application','<uses-permission android:name="android.permission.$permission" />\n    <application');
  }
  if(!xml.contains('de.adrian.replog.ReminderReceiver')){
   xml=xml.replaceFirst('</application>', '''<receiver android:name="de.adrian.replog.ReminderReceiver" android:exported="false">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED" />
                <action android:name="android.intent.action.TIME_SET" />
                <action android:name="android.intent.action.TIMEZONE_CHANGED" />
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
                <action android:name="android.app.action.SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED" />
            </intent-filter>
        </receiver>
    </application>''');
  }
  manifest.writeAsStringSync(xml);
  final kotlinDir=Directory('android/app/src/main/kotlin/de/adrian/replog');
  if(!File(p.join(kotlinDir.path,'MainActivity.kt')).existsSync())throw StateError('Expected generated Kotlin runner. Run flutter create as documented.');
  for(final source in ['MainActivity.kt','ReminderScheduler.kt']){
   File(p.join('tool','android',source)).copySync(p.join(kotlinDir.path,source));
  }
  final kotlin=File('android/app/build.gradle.kts'),groovy=File('android/app/build.gradle');
  final gradle=kotlin.existsSync()?kotlin:groovy;
  var content=gradle.readAsStringSync();
  final pattern=RegExp(r'applicationId\s*=?\s*["\x27][^"\x27]+["\x27]');
  if(!pattern.hasMatch(content))throw StateError('applicationId not found in Android template');
  content=content.replaceFirst(pattern,kotlin.existsSync()?'applicationId = "de.adrian.fitness"':'applicationId "de.adrian.fitness"');
  gradle.writeAsStringSync(content);
 }
 if(Directory('ios/Runner').existsSync()){
  if(!Platform.isMacOS)throw StateError('Prepare iOS on macOS only.');
  final source=File('lib/design/theme.dart').readAsStringSync();
  final matches=RegExp(r"Palette\('([a-z]+)','[^']+',\[([^\]]+)\],\[").allMatches(source);
  final palettes=matches.map((m){
   final colors=RegExp(r'Color\(0xFF([0-9A-Fa-f]{6})\)').allMatches(m.group(2)!).map((c)=>c.group(1)!).toList();
   return [m.group(1)!,colors[2],colors[4]];
  }).toList();
  if(palettes.length!=8)throw StateError('Expected eight iOS palettes');
  final file=File(p.join(Directory.systemTemp.createTempSync('replog-ios-').path,'icons.json'));
  try{
   file.writeAsStringSync(jsonEncode({'outline':repLogOutline.map((x)=>[x.$1,x.$2]).toList(),'palettes':palettes}));
   final output=Process.runSync('python3',['tool/ios/prepare.py',file.path]);
   stdout.write(output.stdout);stderr.write(output.stderr);
   if(output.exitCode!=0)throw StateError('iOS preparation failed');
  }finally{file.parent.deleteSync(recursive:true);}
 }
 final windows=File(p.join('windows','runner','main.cpp'));
 if(windows.existsSync()){windows.writeAsStringSync(windows.readAsStringSync().replaceAll('L"replog"','L"RepLog"'));}
}
