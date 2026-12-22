import '../models/garage.dart';

Car sampleCar() {
  final car=Car(brand:'Volkswagen',model:'Golf',year:2018,plate:'51 ABC 051',km:125400,
    demo:true,gear:'Otomatik',motor:'1.4 TSI');
  final first=DateTime(today.year,today.month,1);
  for(final e in [
    Entry(id:'1',kind:Kind.fault,name:'Klima soğutmuyor',category:'Klima',status:states.first,
      date:offset(-2),km:125300,estimate:300000,notes:'Soğuk ayarda bile hava ılık geliyor.'),
    Entry(id:'2',kind:Kind.service,name:'Motor yağı',date:offset(-85),km:120000,nextKm:130000,
      nextDate:offset(95),shop:'Merkez Oto',cost:240000),
    Entry(id:'3',kind:Kind.reminder,name:'Araç muayenesi',date:offset(12)),
    Entry(id:'4',kind:Kind.service,name:'Hava filtresi',date:offset(-120),km:115800,nextKm:125800,
      nextDate:offset(40),cost:70000),
    Entry(id:'5',kind:Kind.fault,name:'Sağ far yanmıyor',category:'Elektrik',status:states.last,
      date:first,km:125010,paid:first,cost:95000),
    Entry(id:'6',kind:Kind.expense,name:'Benzin',date:today,km:125400,category:'Yakıt',
      cost:225000,litres100:4000),
    Entry(id:'7',kind:Kind.expense,name:'Dış yıkama',category:'Yıkama',date:first,cost:25000),
    Entry(id:'8',kind:Kind.reminder,name:'Trafik sigortası',date:offset(61)),
    Entry(id:'9',kind:Kind.service,name:'Fren balatası',date:offset(-32),km:124100,nextKm:154100,cost:180000),
  ]) { car.put(e); }
  return car;
}

