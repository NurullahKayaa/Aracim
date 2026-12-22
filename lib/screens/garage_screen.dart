import 'package:flutter/material.dart';
import '../models/garage.dart';
import '../widgets/common.dart';
import 'editor.dart';
import 'detail.dart';

class GarageScreen extends StatelessWidget{
  final VoidCallback showHome;
  const GarageScreen(this.showHome,{super.key});
  @override Widget build(BuildContext c){
    final g=Scope.of(c),car=g.car;
    return Body([
      const Text('Araçlarını ve kilometreyi yönet',style:labelStyle),gap,
      for(final (i,v) in g.cars.indexed) Panel(onTap:(){
        g.selected=i;g.changed();showHome();
      },child:Row(children:[
        Icon(i==g.selected?Icons.check_circle_outline:Icons.directions_car_outlined,color:blue,size:27),
        space,Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(v.title,style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold)),
          Text([if(v.plate.isNotEmpty)v.plate,'${number(v.km)} km'].join('  /  '),style:labelStyle),
        ])),Text(i==g.selected?'Seçili':'Seç',style:const TextStyle(color:blue,fontWeight:FontWeight.w600)),
      ])),
      ActionBtn('Araç ekle',()async{
        if(await push<bool>(c,const Editor.vehicle())==true&&c.mounted)showHome();
      }),
      Heading('Seçili araç',action:'Düzenle',onTap:()=>push(c,Editor.vehicle(vehicle:car))),
      Panel(child:Column(children:[
        DataRowText('Model yılı','${car.year}'),DataRowText('Yakıt',car.fuel),
        DataRowText('Vites',car.gear),DataRowText('Motor',car.motor.isEmpty?'—':car.motor),
        DataRowText('Kilometre','${number(car.km)} km'),
      ])),
      ActionBtn('Kilometre güncelle',()=>push(c,Editor.vehicle(vehicle:car,distanceOnly:true)),icon:Icons.speed),
      ActionBtn('Araç geçmişi',()=>push(c,const HistoryScreen()),icon:Icons.history),
      if(g.cars.length>1) TextButton(onPressed:()async{
        if(await confirm(c,'Araç tüm kayıtlarıyla silinsin mi?')&&c.mounted){
          g.cars.removeAt(g.selected);g.selected=0;g.changed();
        }
      },child:const Text('Aracı sil',style:TextStyle(color:red))),
    ]);
  }
}

