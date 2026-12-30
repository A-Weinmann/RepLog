"""Prepare the generated iOS runner. Run via dart tool/prepare_platforms.dart."""
import json, math, pathlib, plistlib, re, struct, sys, zlib
root = pathlib.Path('ios/Runner')
data = json.loads(pathlib.Path(sys.argv[1]).read_text())
contours = []
for command, points in data['outline']:
    if command == 'M':
        contours.append([tuple(points)])
    elif command == 'L':
        contours[-1].append(tuple(points))
    elif command == 'Q':
        x,y = contours[-1][-1]; cx,cy,ex,ey = points
        for i in range(1, 25):
            t=i/24; u=1-t
            contours[-1].append((u*u*x+2*u*t*cx+t*t*ex,u*u*y+2*u*t*cy+t*t*ey))
    elif command == 'Z':
        contours[-1].append(contours[-1][0])
# Pixel coverage, nonzero winding (overlapping R components must remain filled).
N=1024
def coverage():
    mask=bytearray(N*N)
    for y in range(N):
        # vertical subpixel samples; analytically cover horizontal subpixels
        for sub in range(4):
            fy=(y+(sub+.5)/4)*100/N
            crossings=[]
            for polygon in contours:
                for (x1,y1),(x2,y2) in zip(polygon,polygon[1:]):
                    if min(y1,y2)<=fy<max(y1,y2):
                        crossings.append(((x1+(fy-y1)*(x2-x1)/(y2-y1))*N/100, 1 if y2>y1 else -1))
            previous=0; winding=0
            for x,change in sorted(crossings):
                if winding:
                    start=max(0,math.floor(previous)); end=min(N,math.ceil(x))
                    for px in range(start,end):
                        amount=max(0,min(px+1,x)-max(px,previous))
                        index=y*N+px
                        mask[index]=min(255,mask[index]+round(amount*255/4))
                previous=x; winding+=change
    return mask
mask=coverage()
def chunk(kind, value):
    return struct.pack('>I',len(value))+kind+value+struct.pack('>I',zlib.crc32(kind+value)&0xffffffff)
def icon(folder, field, ink):
    folder.mkdir(parents=True,exist_ok=True)
    for old in folder.glob('*.png'): old.unlink()
    bg=bytes.fromhex(field); fg=bytes.fromhex(ink)
    colors=[bytes(round((b*(255-i)+f*i)/255) for b,f in zip(bg,fg)) for i in range(256)]
    pixels=b''.join(b'\x00'+b''.join(colors[i] for i in mask[y*N:(y+1)*N]) for y in range(N))
    png=b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',N,N,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(pixels,9))+chunk(b'IEND',b'')
    (folder/'Icon.png').write_bytes(png)
    (folder/'Contents.json').write_text(json.dumps({'images':[{'filename':'Icon.png','idiom':'universal','platform':'ios','size':'1024x1024'}],'info':{'author':'replog','version':1}},indent=2))
names=[]
for theme,field,ink in data['palettes']:
    name='AppIcon' if theme=='sage' else 'RepLog_'+theme
    if theme!='sage': names.append(name)
    icon(root/'Assets.xcassets'/f'{name}.appiconset',field,ink)
plist=root/'Info.plist'
values=plistlib.loads(plist.read_bytes())
values.update(CFBundleDisplayName='RepLog',NSCameraUsageDescription='Ein Gerätefoto für deine Übung aufnehmen.',NSPhotoLibraryUsageDescription='Ein Gerätefoto oder eine Illustration für deine Übung auswählen.',NSLocalNetworkUsageDescription='Auf Wunsch Verbindung zu deinem eigenen lokalen RepLog-Server herstellen.')
# This is an iPhone-first build; don't claim iPad layout validation.
# No background modes, tracking permission, broad ATS exception or health entitlement.
plist.write_bytes(plistlib.dumps(values,sort_keys=False))
project=pathlib.Path('ios/Runner.xcodeproj/project.pbxproj')
source=project.read_text()
source=re.sub(r'^\s*ASSETCATALOG_COMPILER_(?:ALTERNATE_APPICON_NAMES|INCLUDE_ALL_APPICON_ASSETS)\s*=.*?;\s*$', '', source, flags=re.M)
source=source.replace('ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;', 'ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;\n\t\t\t\tASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES = "'+' '.join(names)+'";\n\t\t\t\tASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS = YES;')
source=re.sub(r'TARGETED_DEVICE_FAMILY\s*=\s*[^;]+;', 'TARGETED_DEVICE_FAMILY = 1;', source)
source=re.sub(r'IPHONEOS_DEPLOYMENT_TARGET = ([0-9.]+);', lambda m: 'IPHONEOS_DEPLOYMENT_TARGET = '+('15.0' if float(m[1])<15 else m[1])+';', source)
project.write_text(source)
# Generated Flutter UIScene runner; keep all other project source and settings.
(root/'AppDelegate.swift').write_text(pathlib.Path('tool/ios/AppDelegate.swift').read_text())
print('Prepared eight opaque 1024px icons, permissions and iPhone runner.')
