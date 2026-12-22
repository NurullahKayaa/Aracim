import 'package:flutter/material.dart';
import '../models/garage.dart';
import '../widgets/common.dart';
import 'detail.dart';
import 'editor.dart';

class FaultScreen extends StatefulWidget{
  const FaultScreen({super.key});
  @override State<FaultScreen> createState()=>_FaultScreenState();
}
class _FaultScreenState extends State<FaultScreen>{
  String filter='Tümü';
  @override Widget build(BuildContext c){
    final list=Scope.of(c).car.of(Kind.fault).where((e)=>filter=='Tümü'||(filter=='Açık'?e.open:!e.open));
    return Body([
      const Text('Arıza ve onarım kayıtları',style:labelStyle),gap,
      ActionBtn('Arıza ekle',()async{
        if(await push<bool>(c,const Editor.record(Kind.fault))==true&&mounted)setState(()=>filter='Tümü');
      }),
      Wrap(spacing:9,children:[for(final name in ['Tümü','Açık','Onarıldı'])
        ChoiceChip(showCheckmark:false,label:Text(name),selected:filter==name,
          onSelected:(_)=>setState(()=>filter=name),selectedColor:ink,backgroundColor:Colors.white,
          labelStyle:TextStyle(color:filter==name?Colors.white:ink))]),gap,
      if(list.isEmpty)const Empty('Bu filtreye uygun arıza bulunamadı.'),
      for(final e in list)Builder(builder:(ctx){
        final color=e.status==states.first?red:e.open?orange:green;
        return Panel(onTap:()=>push(c,DetailScreen(e.id)),child:Column(children:[
          Row(children:[BadgeIcon(e.open?Icons.warning_amber_rounded:Icons.check_circle_outline,color:color),space,
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(e.name,style:const TextStyle(fontSize:16,fontWeight:FontWeight.bold)),
              Text('${e.category}  /  ${dateText(e.date)}',style:labelStyle),
            ])),const Icon(Icons.chevron_right,color:muted)]),
          const Divider(height:28,color:canvas),
          Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(e.open?'Tahmini tutar':'Ödenen tutar',style:labelStyle),
            Text(price(e.open?e.estimate:e.cost),style:headline),
          ])),Pill(e.status,color)]),
        ]));
      }),
    ]);
  }
}

