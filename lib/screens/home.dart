import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/garage.dart';
import '../widgets/common.dart';
import 'maintenance.dart';
import 'editor.dart';
import 'detail.dart';

class Home extends StatelessWidget{
  final ValueChanged<int> select;
  const Home(this.select,{super.key});
  Future<void> add(BuildContext c)async{
    final kind=await showModalBottomSheet<Kind>(context:c,showDragHandle:true,builder:(ctx)=>
      SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:[
        const Text('Yeni kayıt',style:headline),gap,
        for(final k in Kind.values)ListTile(leading:Icon(iconMap[k],color:blue),
          title:Text('${kindTitle[k]} ekle'),trailing:const Icon(Icons.chevron_right),
          onTap:()=>Navigator.pop(ctx,k)),
      ])));
    if(kind==null||!c.mounted)return;
    final ok=await push<bool>(c,Editor.record(kind));
    if(ok!=true||!c.mounted)return;
    if(kind==Kind.reminder){await push(c,const RemindersScreen());}
    else{select(kind.index+1);}
  }
  @override Widget build(BuildContext c){
    final car=Scope.of(c).car;
    final plans=car.plans.where((e)=>e.planned),dates=car.dates;
    return Body([
      GestureDetector(onTap:()=>select(4),child:Container(
        padding:const EdgeInsets.all(18),margin:const EdgeInsets.only(bottom:12),
        decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:panelGradient),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[
            Expanded(child:Text(car.title,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:Colors.white))),
            const Icon(Icons.chevron_right,color:Colors.white),
          ]),
          Text('${car.year}  /  ${car.fuel}  /  ${car.gear}',style:const TextStyle(color:Color(0xffc7dafe))),
          gap,Center(child:car.photo==null?Image.asset('assets/car.png',height:101,fit:BoxFit.contain):
            ClipRRect(borderRadius:BorderRadius.circular(12),
              child:Image.memory(base64Decode(car.photo!),height:135,fit:BoxFit.contain,
                errorBuilder:(_,error,stack)=>Image.asset('assets/car.png',height:100)))),
          gap,Row(children:[
            Flexible(child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),
              decoration:BoxDecoration(borderRadius:BorderRadius.circular(7),color:Colors.white),
              child:Text(car.plate.isEmpty?'Plakasız':car.plate,style:const TextStyle(color:ink,fontWeight:FontWeight.w700)))),
            space,const Icon(Icons.speed,color:Colors.white70),const SizedBox(width:6),
            Expanded(child:Text('${number(car.km)} km',style:const TextStyle(color:Colors.white,
              fontWeight:FontWeight.bold,fontSize:17),textAlign:TextAlign.end)),
          ]),
        ]))),
      Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Expanded(child:_Metric(Icons.warning_amber_rounded,red,'Açık arıza','${car.faults} kayıt',()=>select(2))),space,
        Expanded(child:_Metric(Icons.account_balance_wallet_outlined,blue,'Bu ayki gider',price(car.total(today)),()=>select(3))),
      ]),
      Heading('Yaklaşan işlemler',action:'Tümünü gör',onTap:()=>push(c,const RemindersScreen())),
      if(plans.isNotEmpty)EntryTile(plans.first,info:plans.first.planText(car.km),
          trailing:signalText(plans.first,car.km),color:signals[plans.first.priority(car.km)]),
      if(dates.isNotEmpty)EntryTile(dates.first,trailing:dateLeft(dates.first.date),
          color:remaining(dates.first.date)<0?red:remaining(dates.first.date)<=30?orange:green),
      if(dates.isEmpty&&plans.isEmpty)const Empty('Yaklaşan işlem yok. Bir hatırlatıcı ekleyebilirsin.'),
      ActionBtn('Yeni kayıt',()=>add(c)),
      Heading('Son işlemler',action:'Geçmiş',onTap:()=>push(c,const HistoryScreen())),
      for(final e in car.history.take(3))EntryTile(e,color:e.open?red:blue),
      if(car.history.isEmpty)const Empty('İlk kayıtlarını burada göreceksin.'),
      if(car.demo)
        const Text('Örnek araç. Garaj bölümünden kendi aracını ekle.',style:labelStyle,textAlign:TextAlign.center),
    ]);
  }
}
class _Metric extends StatelessWidget{
  final IconData icon;
  final Color color;
  final String label,value;
  final VoidCallback onTap;
  const _Metric(this.icon,this.color,this.label,this.value,this.onTap);
  @override Widget build(BuildContext c)=>Panel(onTap:onTap,child:Column(
    crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
        BadgeIcon(icon,color:color),const Icon(Icons.chevron_right,color:muted,size:18),
      ]),const SizedBox(height:8),Text(label,style:labelStyle),
      FittedBox(fit:BoxFit.scaleDown,child:Text(value,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold))),
    ]));
}

