import fs from 'node:fs';
import zlib from 'node:zlib';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const dir=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../assets/anatomy');
// Run from any working directory with a generated 3×2 RGB PNG contact sheet.
if(!process.argv[2])throw Error('Usage: node app/tool/build_anatomy_assets.mjs contact-sheet.png');
const bytes=fs.readFileSync(process.argv[2]);
const readU=(buf,i)=>buf.readUInt32BE(i);
const width=readU(bytes,16),height=readU(bytes,20),depth=bytes[24],type=bytes[25];
if(depth!==8||type!==2||bytes[28]!==0)throw Error('Expected RGB 8-bit noninterlaced PNG');
let idats=[];for(let i=8;i<bytes.length;){const n=readU(bytes,i),t=bytes.toString('ascii',i+4,i+8);if(t==='IDAT')idats.push(bytes.subarray(i+8,i+8+n));i+=12+n;}
const scan=zlib.inflateSync(Buffer.concat(idats)),rgb=Buffer.alloc(width*height*3),stride=width*3;
function paeth(a,b,c){const p=a+b-c,pa=Math.abs(p-a),pb=Math.abs(p-b),pc=Math.abs(p-c);return pa<=pb&&pa<=pc?a:pb<=pc?b:c;}
for(let y=0;y<height;y++){const f=scan[y*(stride+1)];for(let x=0;x<stride;x++){const k=y*stride+x,a=x>=3?rgb[k-3]:0,b=y?rgb[k-stride]:0,c=y&&x>=3?rgb[k-stride-3]:0;rgb[k]=(scan[y*(stride+1)+x+1]+(f===0?0:f===1?a:f===2?b:f===3?Math.floor((a+b)/2):paeth(a,b,c)))&255;}}
let crcTable=Array.from({length:256},(_,n)=>{for(let i=0;i<8;i++)n=n&1?0xedb88320^(n>>>1):n>>>1;return n>>>0;});
function chunk(type,data){const header=Buffer.alloc(8);header.writeUInt32BE(data.length);header.write(type,4);let crc=0xffffffff;for(let b of Buffer.concat([header.subarray(4),data]))crc=crcTable[(crc^b)&255]^(crc>>>8);const tail=Buffer.alloc(4);tail.writeUInt32BE((crc^0xffffffff)>>>0);return Buffer.concat([header,data,tail]);}
function png(w,h,data,channels){const ihdr=Buffer.alloc(13);ihdr.writeUInt32BE(w);ihdr.writeUInt32BE(h,4);ihdr[8]=8;ihdr[9]=channels===4?6:2;const row=w*channels,scan=Buffer.alloc((row+1)*h);for(let y=0;y<h;y++){scan[y*(row+1)]=1;for(let x=0;x<row;x++){const k=y*row+x;scan[y*(row+1)+1+x]=(data[k]-(x>=channels?data[k-channels]:0)+256)&255;}}return Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),chunk('IHDR',ihdr),chunk('IDAT',zlib.deflateSync(scan,{level:9})),chunk('IEND',Buffer.alloc(0))]);}

function clamp(x){return Math.max(0,Math.min(1,x));}
function hsv(r,g,b){const max=Math.max(r,g,b),min=Math.min(r,g,b),d=max-min;let hue=d===0?0:max===r?60*((g-b)/d%6):max===g?60*((b-r)/d+2):60*((r-g)/d+4);return [(hue+360)%360,max?d/max:0,max];}
const targetsFront=['chest','shoulders','biceps','forearms','abs','quads','calves'];
const targetsBack=['back','shoulders','triceps','forearms','glutes','hamstrings','calves'];
function region(back,h,y,x){
 if(y>675&&h>=50&&h<145)return 'calves';
 if(!back){
 if(y>420&&y<690&&h>=250&&h<330)return 'quads';
 if(y>250&&y<490&&h>=200&&h<267)return 'abs';
 if(y>310&&y<490&&h>=145&&h<210)return 'forearms';
 if(y>215&&y<370&&h>=43&&h<82)return 'biceps';
 if(y>160&&y<295&&(h<15||h>=345))return 'chest';
 if(y>150&&y<295&&h>=15&&h<53)return 'shoulders';
 }else{
 if(y>388&&y<686&&(h>290||h<8))return y<516?'glutes':'hamstrings';
 if(y>150&&y<280&&h>=10&&h<60)return 'shoulders';
 if(y>211&&y<366&&h>=65&&h<150)return 'triceps';
 if(y>320&&y<500&&h>=145&&h<215&&Math.abs(x-370)>115)return 'forearms';
 if(y>95&&y<423&&h>=145&&h<211&&Math.abs(x-370)<135)return 'back';
 }
 return null;
}
const bg=[rgb[0],rgb[1],rgb[2]];
const outW=290,outH=512;
for(const back of [false,true]){
 const name=back?'back':'front',targets=back?targetsBack:targetsFront;const masks=Object.fromEntries(targets.map(k=>[k,Buffer.alloc(outW*outH*4)]));const out=Buffer.alloc(outW*outH*4);const preview=Buffer.alloc(outW*outH*3);let counts=Object.fromEntries(targets.map(k=>[k,0]));let missing=0;
 for(let y=0;y<outH;y++)for(let x=0;x<outW;x++){
 const sx=(back?840:100)+x*2,sy=y*2;const localX=sx-(back?768:0);let vals=[0,0,0];for(let dy=0;dy<2;dy++)for(let dx=0;dx<2;dx++){const j=((sy+dy)*width+sx+dx)*3;for(let i=0;i<3;i++)vals[i]+=rgb[j+i]/4;}
 const [r,g,b]=vals,[h,s,v]=hsv(r,g,b);const key=region(back,h,sy,localX);const colored=clamp((s-.05)/.30);
 if(colored>.6&&!key)missing++;
 const mean=(r+g+b)/3,gray=Math.round(Math.min(255,.55*mean+.45*v+12));const neutral=mean*(1-colored)+gray*colored;const rgbn=[neutral,neutral,neutral];
 const delta=Math.max(...vals.map((n,i)=>Math.abs(n-bg[i])));const alpha=clamp((delta-3)/13);
 const i=(y*outW+x)*4,p=(y*outW+x)*3;
 for(let k=0;k<3;k++)out[i+k]=Math.round(rgbn[k]);out[i+3]=Math.round(alpha*255);
 const amt=key?clamp((s-.045)/.29)*.87*alpha:0;
 if(key){const mask=masks[key],lum=Math.round(Math.min(255,v*.88+30));mask[i]=mask[i+1]=mask[i+2]=lum;mask[i+3]=Math.round(amt*255);if(amt>.35)counts[key]++;}
 const ink=[132,151,121];
 for(let k=0;k<3;k++){const n=rgbn[k]*alpha+bg[k]*(1-alpha);preview[p+k]=Math.round(n*(1-amt)+(ink[k]*Math.min(1,(v*.88+30)/255))*amt);}
 }
 fs.writeFileSync(path.join(dir,name+'.png'),png(outW,outH,out,4));for(const key of targets)fs.writeFileSync(path.join(dir,name+'-'+key+'.png'),png(outW,outH,masks[key],4));
 if(process.argv.includes('--preview'))fs.writeFileSync(path.join(dir,name+'-preview.png'),png(outW,outH,preview,3));console.log(name,counts,'unassigned saturated',missing);
}
