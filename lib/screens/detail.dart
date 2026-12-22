import 'package:flutter/material.dart';
import '../models/garage.dart';
import '../widgets/common.dart';
import 'editor.dart';

class EntryTile extends StatelessWidget{
  final Entry entry;
  final String? info, trailing;
  final Color color;
  const EntryTile(this.entry,{this.info,this.trailing,this.color=blue,super.key});
  @override Widget build(BuildContext c){
    final e=entry;
    return Panel(onTap:()=>push(c,DetailScreen(e.id)),child:Row(children:[
      BadgeIcon(iconMap[e.kind]!,color:color),space,
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(e.name,style:const TextStyle(fontSize:16,fontWeight:FontWeight.bold)),
        const SizedBox(height:3),Text(info??dateText(e.date),style:labelStyle),
      ])),
      const SizedBox(width:8),
      Flexible(child:Text(trailing??(e.kind==Kind.fault?e.status:price(e.charged)),
        textAlign:TextAlign.end,style:TextStyle(color:color,fontWeight:FontWeight.w600))),
      const Icon(Icons.chevron_right,size:19,color:muted),
    ]));
  }
}
class DetailScreen extends StatelessWidget{
  final String id;
  const DetailScreen(this.id,{super.key});
  @override Widget build(BuildContext c){
    final g=Scope.of(c);
    final index=g.car.entries.indexWhere((e)=>e.id==id);
    if(index<0)return const Scaffold(body:SizedBox());
    final e=g.car.entries[index];
    return Scaffold(appBar:AppBar(title:const Text('Kayıt detayı')),body:Body([
      Panel(child:Row(children:[BadgeIcon(iconMap[e.kind]!),space,Expanded(child:Text(e.name,style:headline))])),
      Panel(child:Column(children:[
        DataRowText('Tarih',dateText(e.date)),
        if(e.category.isNotEmpty)DataRowText('Kategori',e.category),
        if(e.kind!=Kind.reminder)DataRowText('Kilometre','${number(e.km)} km'),
        if(e.status.isNotEmpty)DataRowText('Durum',e.status),
        if(e.shop.isNotEmpty)DataRowText('Servis',e.shop),
        if(e.nextKm!=null)DataRowText('Sonraki km',number(e.nextKm!)),
        if(e.nextDate!=null)DataRowText('Sonraki tarih',dateText(e.nextDate!)),
        if(e.kind==Kind.fault)DataRowText('Tahmini tutar',price(e.estimate)),
        if(e.paid!=null)DataRowText('Onarım tarihi',dateText(e.paid!)),
        if(e.kind!=Kind.reminder)DataRowText('Ödenen',price(e.charged)),
        if(e.litres100!=null&&e.litres100!>0)...[
          DataRowText('Yakıt','${(e.litres100!/100).toStringAsFixed(2).replaceAll('.',',')} L'),
          DataRowText('Litre fiyatı',price((100*e.cost/e.litres100!).round())),
        ],
      ])),
      if(e.notes.isNotEmpty)Panel(child:Text(e.notes)),
      ActionBtn('Kaydı düzenle',()=>push(c,Editor.record(e.kind,entry:e)),icon:Icons.edit_outlined),
      TextButton(onPressed:()async{
        if(await confirm(c,'Kayıt silinsin mi?')&&c.mounted){
          g.car.entries.removeWhere((item)=>item.id==id);
          Navigator.pop(c);g.changed();
        }
      },child:const Text('Kaydı sil',style:TextStyle(color:red))),
    ]));
  }
}
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});
  @override Widget build(BuildContext c){
    final list=Scope.of(c).car.history;
    return Scaffold(appBar:AppBar(title:const Text('Araç geçmişi')),body:Body([
      if(list.isEmpty)const Empty('Kayıt eklediğinde burada görünecek.'),
      for(final e in list)EntryTile(e,info:'${dateText(e.date)} / ${number(e.km)} km',color:e.open?red:blue),
    ]));
  }
}

