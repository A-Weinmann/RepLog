import type {Exercise,Snapshot,PlanItem} from '../../domain/snapshot.ts';
export const STARTER:Exercise[]=[
{id:'lat',name:'Latzug',type:'Kabelzug',primary:['Rücken'],secondary:['Bizeps'],notes:'',settings:'',illustration:'/exercises/lat.webp'},
{id:'bench',name:'Bankdrücken',type:'Langhantel',primary:['Brust'],secondary:['Trizeps','Schultern'],notes:'',settings:'',illustration:'/exercises/bench.webp'},
{id:'legpress',name:'Beinpresse',type:'Maschine',primary:['Quadrizeps','Gesäß'],secondary:['Beinbeuger'],notes:'',settings:'',illustration:'/exercises/legpress.webp'},
{id:'row',name:'Rudern am Kabel',type:'Kabelzug',primary:['Rücken'],secondary:['Bizeps'],notes:'',settings:'',illustration:'/exercises/row.webp'},
{id:'curl',name:'Bizepscurls',type:'Kurzhantel',primary:['Bizeps'],secondary:['Unterarme'],notes:'',settings:'',illustration:'/exercises/curl.webp'},
{id:'press',name:'Schulterdrücken',type:'Maschine',primary:['Schultern'],secondary:['Trizeps'],notes:'',settings:'',illustration:'/exercises/press.webp'},
{id:'extension',name:'Beinstrecker',type:'Maschine',primary:['Quadrizeps'],secondary:[],notes:'',settings:''},
{id:'legcurl',name:'Beinbeuger',type:'Maschine',primary:['Beinbeuger'],secondary:[],notes:'',settings:''},
{id:'triceps',name:'Trizepsdrücken',type:'Kabelzug',primary:['Trizeps'],secondary:[],notes:'',settings:''},
{id:'calf',name:'Wadenheben',type:'Maschine',primary:['Waden'],secondary:[],notes:'',settings:''},
{id:'crunch',name:'Crunch',type:'Körpergewicht',primary:['Bauch'],secondary:[],notes:'',settings:''}];
const items=(...ids:string[]):PlanItem[]=>ids.map(exerciseId=>({exerciseId,sets:3,reps:10,weight:0,restSeconds:90}));
export const initialSnapshot=():Snapshot=>({version:1,exercises:structuredClone(STARTER),plans:[
{id:'push',name:'Push',description:'Brust, Schulter und Trizeps',items:items('bench','press','triceps')},
{id:'pull',name:'Pull',description:'Rücken und Bizeps',items:items('lat','row','curl')},
{id:'legs',name:'Legs',description:'Beine und Waden',items:items('legpress','extension','legcurl','calf')}],workouts:[],active:null});
