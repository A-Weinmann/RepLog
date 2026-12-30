export const MUSCLES = ['Brust','Rücken','Schultern','Bizeps','Trizeps','Quadrizeps','Beinbeuger','Gesäß','Waden','Bauch','Unterarme','Ganzkörper'] as const;
export type Muscle = typeof MUSCLES[number];
export const TYPES = ['Maschine','Kabelzug','Langhantel','Kurzhantel','Körpergewicht','Sonstiges'] as const;
export type ExerciseType = typeof TYPES[number];
export const MUSCLE_DETAILS=['Obere Brust','Mittlere Brust','Untere Brust','Vorderer Deltamuskel','Mittlerer Deltamuskel','Hintere Schulter','Trapezmuskeln','Oberer Rücken','Latissimus','Unterer Rücken','Bauchmuskeln','Schrägbauchmuskeln','Abduktoren','Adduktoren'] as const;
export interface Exercise {primaryDetails?:string[];secondaryDetails?:string[];aliases?:string[];equipmentDetail?:string;activity?:string;id:string;name:string;type:ExerciseType;primary:Muscle[];secondary:Muscle[];notes:string;settings:string;photo?:string;customIllustration?:string;illustration?:string;archived?:boolean;}
export interface PlanItem {exerciseId:string;sets:number;reps:number;weight:number;restSeconds:number;setTargets?:{weight:number;reps:number}[];}
export interface Plan {id:string;name:string;description:string;items:PlanItem[];}
export interface SetEntry {id:string;weight:number;reps:number;done:boolean;rpe?:number;}
export interface WorkoutExercise {id:string;exerciseId:string;name:string;type:ExerciseType;primary:Muscle[];secondary:Muscle[];sets:SetEntry[];notes:string;restSeconds:number;}
export interface Workout {id:string;name:string;planId?:string;date:string;startedAt:string;endedAt?:string;durationSeconds:number;notes:string;exercises:WorkoutExercise[];}
export interface Snapshot {version:1;exercises:Exercise[];plans:Plan[];workouts:Workout[];active:Workout|null;}
export const uid = () => globalThis.crypto.randomUUID();
export function localDate(d=new Date()):string {return [d.getFullYear(),String(d.getMonth()+1).padStart(2,'0'),String(d.getDate()).padStart(2,'0')].join('-')}
export const formatDate=(d:string)=>new Date(d+'T12:00:00').toLocaleDateString('de-DE',{day:'numeric',month:'short',year:'numeric'});
export const duration=(seconds:number)=>{const s=Math.max(0,Math.floor(seconds));return s>=3600? Math.floor(s/3600)+' h '+Math.floor(s%3600/60)+' min':Math.floor(s/60)+' min '+String(s%60).padStart(2,'0')+' s'};
export const clock=(seconds:number)=>{const s=Math.max(0,Math.floor(seconds));return [Math.floor(s/3600),Math.floor(s%3600/60),s%60].map(n=>String(n).padStart(2,'0')).join(':')};
export const newSet=(weight=0,reps=10):SetEntry=>({id:uid(),weight,reps,done:false});
export function makeEntry(e:Exercise,item?:PlanItem,last?:WorkoutExercise):WorkoutExercise {
 const n=item?.sets??3;return {id:uid(),exerciseId:e.id,name:e.name,type:e.type,primary:[...e.primary],secondary:[...e.secondary],notes:'',restSeconds:item?.restSeconds??90,sets:Array.from({length:n},(_,i)=>newSet(item?.setTargets?.[i]?.weight??last?.sets.filter(s=>s.done)[i]?.weight??item?.weight??0,item?.setTargets?.[i]?.reps??last?.sets.filter(s=>s.done)[i]?.reps??item?.reps??10))};
}
export function lastEntry(s:Snapshot,id:string){return [...s.workouts].sort((a,b)=>b.startedAt.localeCompare(a.startedAt)).flatMap(w=>w.exercises).find(e=>e.exerciseId===id && e.sets.some(x=>x.done))}
export function beginWorkout(s:Snapshot,plan?:Plan,now=new Date()):Workout {return {id:uid(),name:plan?.name??'Freies Training',planId:plan?.id,date:localDate(now),startedAt:now.toISOString(),durationSeconds:0,notes:'',exercises:(plan?.items??[]).flatMap(i=>{const e=s.exercises.find(x=>x.id===i.exerciseId);return e&&!e.archived?[makeEntry(e,i,lastEntry(s,e.id))]:[]})}}
export function finishWorkout(w:Workout,now=new Date()):Workout {const exercises=w.exercises.map(e=>({...e,sets:e.sets.filter(s=>s.done)})).filter(e=>e.sets.length);if(!exercises.length)throw Error('Mindestens einen Satz abschließen.');return {...w,exercises,endedAt:now.toISOString(),durationSeconds:Math.max(0,Math.floor((now.getTime()-Date.parse(w.startedAt))/1000))}}
export const completedSets=(w:Workout)=>w.exercises.flatMap(e=>e.sets.filter(s=>s.done));
export const volume=(w:Workout)=>completedSets(w).reduce((a,s)=>a+s.weight*s.reps,0);
export const setCount=(w:Workout)=>completedSets(w).length;
export function exerciseHistory(s:Snapshot,id:string){return s.workouts.flatMap(w=>w.exercises.filter(e=>e.exerciseId===id).map(e=>({date:w.date,startedAt:w.startedAt,sets:e.sets.filter(x=>x.done)}))).filter(x=>x.sets.length).sort((a,b)=>a.startedAt.localeCompare(b.startedAt)).map(x=>({...x,max:Math.max(...x.sets.map(y=>y.weight)),volume:x.sets.reduce((a,b)=>a+b.weight*b.reps,0)}))}
export function muscleStats(workouts:Workout[]){const result:Record<string,number>={};for(const w of workouts)for(const e of w.exercises){for(const m of new Set(e.primary))result[m]=(result[m]??0)+e.sets.filter(s=>s.done).length}return Object.entries(result).sort((a,b)=>b[1]-a[1])}
export function monthGrid(year:number,month:number){const first=new Date(year,month,1),lead=(first.getDay()+6)%7;return Array.from({length:Math.ceil((lead+new Date(year,month+1,0).getDate())/7)*7},(_,i)=>{const d=new Date(year,month,i-lead+1);return {date:localDate(d),day:d.getDate(),inMonth:d.getMonth()===month}})}
export function toCSV(s:Snapshot){const q=(v:unknown)=>{let x=String(v??'');if(/^[=+\-@\t\r]/.test(x))x="'"+x;return '"'+x.replaceAll('"','""')+'"'};return '\uFEFF'+[['Datum','Training','Dauer (s)','Übung','Satz','Gewicht (kg)','Wiederholungen','RPE','Notiz'],...s.workouts.flatMap(w=>w.exercises.flatMap(e=>e.sets.filter(x=>x.done).map((x,i)=>[w.date,w.name,w.durationSeconds,e.name,i+1,x.weight,x.reps,x.rpe??'',e.notes])))].map(row=>row.map(q).join(';')).join('\r\n')}
const str=(v:unknown):v is string=>typeof v==='string'&&v.length<=20000;
const id=(v:unknown)=>typeof v==='string'&&v.length>0&&v.length<=128;
const num=(v:unknown,min:number,max:number,integer=false)=>typeof v==='number'&&Number.isFinite(v)&&v>=min&&v<=max&&(!integer||Number.isInteger(v));
const arr=(v:unknown,fn:(x:any)=>boolean,max=10000):boolean=>Array.isArray(v)&&v.length<=max&&v.every(fn);
const muscles=(v:unknown)=>arr(v,x=>MUSCLES.includes(x),MUSCLES.length);
const image=(x:any)=>x===undefined||(typeof x==='string'&&x.length<3_000_000&&/^data:image\/(jpeg|png|webp);base64,[A-Za-z0-9+/=]+$/.test(x));
const illustration=(x:any)=>x===undefined||(typeof x==='string'&&/^\/exercises\/[a-z0-9-]+\.webp$/.test(x));
const validSet=(x:any)=>!!x&&id(x.id)&&num(x.weight,0,5000)&&num(x.reps,1,1000,true)&&typeof x.done==='boolean'&&(x.rpe===undefined||num(x.rpe,1,10));
const metadata=(e:any)=>[e.primaryDetails,e.secondaryDetails].every(x=>x==null||arr(x,m=>MUSCLE_DETAILS.includes(m),MUSCLE_DETAILS.length))&&(e.aliases==null||arr(e.aliases,x=>typeof x==='string'&&x.length<=200,20))&&(e.equipmentDetail==null||typeof e.equipmentDetail==='string'&&e.equipmentDetail.length<=128)&&(e.activity==null||['Kraft','Cardio','Mobilität','Sport','Andere'].includes(e.activity));
const validExercise=(e:any)=>!!e&&id(e.id)&&str(e.name)&&e.name.trim().length>0&&TYPES.includes(e.type)&&muscles(e.primary)&&muscles(e.secondary)&&str(e.notes)&&str(e.settings)&&metadata(e)&&image(e.photo)&&image(e.customIllustration)&&illustration(e.illustration)&&(e.archived===undefined||typeof e.archived==='boolean');
const validItem=(i:any)=>!!i&&id(i.exerciseId)&&num(i.sets,1,30,true)&&num(i.reps,1,1000,true)&&num(i.weight,0,5000)&&num(i.restSeconds,0,3600,true)&&(i.setTargets==null||(arr(i.setTargets,t=>!!t&&num(t.weight,0,5000)&&num(t.reps,1,1000,true),30)&&i.setTargets.length===i.sets));
const validPlan=(p:any)=>!!p&&id(p.id)&&str(p.name)&&p.name.trim().length>0&&str(p.description)&&arr(p.items,validItem,100);
const validEntry=(e:any)=>!!e&&id(e.id)&&id(e.exerciseId)&&str(e.name)&&TYPES.includes(e.type)&&muscles(e.primary)&&muscles(e.secondary)&&str(e.notes)&&num(e.restSeconds,0,3600,true)&&arr(e.sets,validSet,100);
const realDate=(x:any)=>typeof x==='string'&&/^\d{4}-\d{2}-\d{2}$/.test(x)&&Number.isFinite(Date.parse(x+'T00:00:00Z'))&&new Date(x+'T00:00:00Z').toISOString().slice(0,10)===x;
const time=(x:any)=>typeof x==='string'&&Number.isFinite(Date.parse(x));
const validWorkout=(w:any,active:boolean)=>!!w&&id(w.id)&&str(w.name)&&realDate(w.date)&&time(w.startedAt)&&(active?w.endedAt===undefined:time(w.endedAt)&&Date.parse(w.endedAt)>=Date.parse(w.startedAt))&&num(w.durationSeconds,0,1e9,true)&&str(w.notes)&&arr(w.exercises,validEntry,100)&&(w.planId===undefined||id(w.planId))&&(active||w.exercises.length>0&&w.exercises.every((e:any)=>e.sets.length>0&&e.sets.every((s:any)=>s.done)));
const unique=(xs:{id:string}[])=>new Set(xs.map(x=>x.id)).size===xs.length;
export function validateSnapshot(input:unknown):Snapshot{const x=input as Snapshot;if(!x||x.version!==1||!arr(x.exercises,validExercise,3000)||!arr(x.plans,validPlan,1000)||!arr(x.workouts,w=>validWorkout(w,false),20000)||!(x.active===null||validWorkout(x.active,true)))throw Error('Ungültige oder nicht unterstützte Sicherung.');if(!unique(x.exercises)||!unique(x.plans)||!unique(x.workouts)||x.workouts.some(w=>w.id===x.active?.id)||[...x.workouts,...(x.active?[x.active]:[])].some(w=>!unique(w.exercises)||w.exercises.some(e=>!unique(e.sets))))throw Error('Doppelte Datensatz-ID.');const ids=new Set(x.exercises.map(e=>e.id));if(x.plans.some(p=>p.items.some(i=>!ids.has(i.exerciseId))))throw Error('Trainingsplan verweist auf unbekannte Übung.');return x}
