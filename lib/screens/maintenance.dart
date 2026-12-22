import 'package:flutter/material.dart';
import '../models/garage.dart';
import '../widgets/common.dart';
import 'detail.dart';
import 'editor.dart';

const signals=[red,orange,green,muted];
String signalText(Entry e,int km){
  final priority=e.priority(km);
  if(priority!=0)return ['','Yaklaştı','Zamanı var','Plan yok'][priority];
  if((e.nextKm!=null&&e.nextKm!<km)||(e.nextDate!=null&&remaining(e.nextDate!)<0))return 'Gecikti';
  return 'Zamanı geldi';
}
class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});
  @override Widget build(BuildContext c){
    final car=Scope.of(c).car,plans=car.plans;
    return Body([
      const Text('Son işlemler ve yaklaşan bakımlar',style:labelStyle),gap,
      ActionBtn('Bakım ekle',()=>push(c,const Editor.record(Kind.service))),
      Heading('Bakım planı',action:'Geçmiş',onTap:()=>push(c,const HistoryScreen())),
      if(plans.isEmpty)const Empty('Henüz bakım yok. İlk bakımını ekle.'),
      for(final e in plans)Builder(builder:(ctx){
        final color=signals[e.priority(car.km)];
        return Panel(onTap:()=>push(c,DetailScreen(e.id)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[const BadgeIcon(Icons.build_outlined),space,Expanded(child:Text(e.name,
            style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16))),
            Pill(signalText(e,car.km),color)]),gap,
          Text('Son bakım   ${dateText(e.date)}  /  ${number(e.km)} km',style:labelStyle),gap,
          if(e.nextKm!=null&&e.nextKm!>e.km)...[
            LinearProgressIndicator(value:((car.km-e.km)/(e.nextKm!-e.km)).clamp(0.0,1.0).toDouble(),
              minHeight:6,backgroundColor:canvas,color:color),gap,
          ],
          Row(children:[Expanded(child:Text(e.planText(car.km),style:TextStyle(
            color:color,fontWeight:FontWeight.w600))),const Icon(Icons.chevron_right,color:muted,size:19)]),
        ]));
      }),
    ]);
  }
}
class RemindersScreen extends StatelessWidget{
  const RemindersScreen({super.key});
  @override Widget build(BuildContext c){
    final car=Scope.of(c).car,dates=car.dates,plans=car.plans.where((x)=>x.planned);
    return Scaffold(appBar:AppBar(title:const Text('Hatırlatıcılar')),body:Body([
      const Text('Muayene, sigorta ve diğer tarihler',style:labelStyle),gap,
      ActionBtn('Hatırlatıcı ekle',()=>push(c,const Editor.record(Kind.reminder))),
      const Heading('Belge tarihleri'),gap,
      if(dates.isEmpty)const Empty('Henüz muayene veya sigorta tarihi yok.'),
      for(final e in dates)EntryTile(e,trailing:dateLeft(e.date),
        color:remaining(e.date)<=0?red:remaining(e.date)<=30?orange:green),
      const Heading('Bakım tarihleri'),gap,
      if(plans.isEmpty)const Empty('Sonraki tarih veya kilometre girilmedi.'),
      for(final e in plans)EntryTile(e,info:e.planText(car.km),trailing:signalText(e,car.km),
          color:signals[e.priority(car.km)]),
    ]));
  }
}

