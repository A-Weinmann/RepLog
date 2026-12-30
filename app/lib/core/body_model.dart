/// A visual preference only. No inference about sex, health or training needs.
const bodyModels = ['female','male','neutral'];
String bodyModelLabel(String model)=>switch(model){
 'female'=>'Weiblich',
 'male'=>'Männlich',
 _=>'Neutral',
};
String? validBodyModel(dynamic value)=>bodyModels.contains(value)?value as String:null;
