import 'package:flutter/material.dart';
import '../models/garage.dart';
import '../widgets/common.dart';
import 'detail.dart';
import 'editor.dart';

class ExpensesScreen extends StatefulWidget{
  const ExpensesScreen({super.key});
  @override State<ExpensesScreen> createState()=>_ExpensesScreenState();
}
class _ExpensesScreenState extends State<ExpensesScreen>{
  DateTime month=DateTime(today.year,today.month);
  static const colors={'Yakıt':blue,'Bakım':green,'Onarım':Color(0xffef942f),
    'Yıkama':Color(0xff8054cd),'Otopark':Color(0xff439ec0),'Diğer':muted};
  void move(int n)=>setState(()=>month=DateTime(month.year,month.month+n));
  @override Widget build(BuildContext c){
    final car=Scope.of(c).car;
    final bills=car.bills(month),total=car.total(month);
    final groups=<String,int>{};
    for(final e in bills){groups[e.tag]=(groups[e.tag]??0)+e.charged;}
    final keys=groups.keys.toList()..sort((a,b)=>groups[b]!.compareTo(groups[a]!));
    return Body([
      const Text('Ödenen tutarlar ve gider dağılımı',style:labelStyle),gap,
      Container(padding:const EdgeInsets.fromLTRB(12,8,12,17),
        decoration:BoxDecoration(gradient:panelGradient,borderRadius:BorderRadius.circular(20)),
        child:Column(children:[
          Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
            IconButton(tooltip:'Önceki ay',onPressed:()=>move(-1),icon:const Icon(Icons.chevron_left,color:Colors.white)),
            Expanded(child:Text('${months[month.month-1]} ${month.year}',textAlign:TextAlign.center,
              style:const TextStyle(fontSize:17,fontWeight:FontWeight.w600,color:Colors.white))),
            IconButton(tooltip:'Sonraki ay',onPressed:()=>move(1),icon:const Icon(Icons.chevron_right,color:Colors.white)),
          ]),
          const Text('Toplam ödeme',style:TextStyle(color:Colors.white70)),
          Text(price(total),style:const TextStyle(fontSize:30,fontWeight:FontWeight.bold,color:Colors.white)),
        ])),gap,
      ActionBtn('Gider ekle',()async {
        final ids=car.entries.map((e)=>e.id).toSet();
        if(await push<bool>(c,const Editor.record(Kind.expense))==true&&mounted){
          final added=car.entries.firstWhere((e)=>!ids.contains(e.id));
          setState(()=>month=DateTime(added.date.year,added.date.month));
        }
      }),
      if(bills.isEmpty)const Empty('Bu ay ödeme yok. Ayı değiştir veya gider ekle.')
      else...[
        Panel(child:Column(children:[
          ClipRRect(borderRadius:BorderRadius.circular(4),child:Row(children:[
            for(final key in keys)Expanded(flex:groups[key]!,child:Container(height:12,color:colors[key]??muted)),
          ])),gap,
          for(final key in keys)Row(children:[
            Icon(Icons.square_rounded,size:15,color:colors[key]??muted),space,Expanded(child:DataRowText(key,price(groups[key]!))),
          ]),
        ])),
        const Heading('Ödemeler'),gap,
        for(final e in bills)EntryTile(e,info:'${e.tag}  /  ${dateText(e.billingDate)}',trailing:price(e.charged),color:ink),
      ]
    ]);
  }
}

