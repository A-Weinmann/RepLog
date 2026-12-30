import fs from 'node:fs';
import zlib from 'node:zlib';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const dir=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../assets/equipment');
// Run from any working directory with a generated 3×2 RGB PNG contact sheet.
if(!process.argv[2])throw Error('Usage: node app/tool/build_clay_assets.mjs path/to/contact-sheet.png');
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
const names=['lat','bench','legpress','row','curl','press'];let report=[];
for(let i=0;i<6;i++){const tile=width/3,size=tile-8,ox=(i%3)*tile+4,oy=Math.floor(i/3)*height/2+4;const base=Buffer.alloc(size*size*3),mask=Buffer.alloc(size*size*4);let n=0;
for(let y=0;y<size;y++)for(let x=0;x<size;x++){const old=((oy+y)*width+ox+x)*3,k=(y*size+x)*3,m=(y*size+x)*4;let r=rgb[old],g=rgb[old+1],b=rgb[old+2];const key=Math.min(r-g,b-g),a=Math.max(0,Math.min(1,(key-5)/25));const lum=Math.round(Math.max(0,Math.min(255,Math.max(r,b)*1.02+12)));const neutral=Math.round(lum*.76);base[k]=Math.round(r*(1-a)+neutral*a);base[k+1]=Math.round(g*(1-a)+neutral*a);base[k+2]=Math.round(b*(1-a)+neutral*a);mask[m]=mask[m+1]=mask[m+2]=lum;mask[m+3]=Math.round(a*255);if(a>.7)n++;}
const b=png(size,size,base,3),m=png(size,size,mask,4);fs.writeFileSync(path.join(dir,names[i]+'.png'),b);fs.writeFileSync(path.join(dir,names[i]+'-padding.png'),m);report.push({id:names[i],pixels:n,size:[b.length,m.length]});
}
console.log(JSON.stringify({width,height,report}));
