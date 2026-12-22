import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/garage.dart';
import '../widgets/common.dart';

/// Hem yeni kayıt hem de düzenleme için aynı doğrulama kurallarını kullanır.
class Editor extends StatefulWidget {
  final Kind? kind;
  final Entry? entry;
  final Car? vehicle;
  final bool distanceOnly;
  const Editor.vehicle({super.key,this.vehicle,this.distanceOnly=false}):kind=null,entry=null;
  const Editor.record(Kind type,{super.key,this.entry}):kind=type,vehicle=null,distanceOnly=false;
  @override State<Editor> createState()=>_EditorState();
}
class _EditorState extends State<Editor>{
  final form=GlobalKey<FormState>();
  final values=<String,String>{};
  late DateTime date,paid;
  DateTime? due;
  late String status,category,fuel,gear;
  String? photo;
  Kind? get kind=>widget.kind;
  Entry? get e=>widget.entry;
  Car? get v=>widget.vehicle;
  String amount(int? c)=>c==null?'':(c/100).toStringAsFixed(2).replaceAll('.',',');
  @override void initState(){
    super.initState();
    date=e?.date??today;paid=e?.paid??today;due=e?.nextDate;
    status=e?.status??states.first;
    category=e?.category??(kind==Kind.fault?categories.first:types.first);
    fuel=v?.fuel??'Benzin';gear=v?.gear??'Manuel';photo=v?.photo;
  }
  void error(String text){
    ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(content:Text(text)));
  }

  Widget input(String key,String label,String? initial,{bool optional=false,
    bool integer=false,bool decimal=false,int lines=1})=>Padding(
    padding:const EdgeInsets.only(bottom:15),
    child:TextFormField(key:ValueKey(key),initialValue:initial??'',
      maxLines:lines,maxLength:lines>1?300:60,
      keyboardType:integer?TextInputType.number:decimal?const TextInputType.numberWithOptions(decimal:true):TextInputType.text,
      decoration:InputDecoration(labelText:optional?'$label (isteğe bağlı)':label,counterText:'',
        hintText:decimal?'0,00':null),
      validator:(value){
        final raw=(value??'').trim();
        if(raw.isEmpty)return optional?null:'Bu alanı doldur.';
        if(integer&&!RegExp(r'^\d{1,7}$').hasMatch(raw))return 'Geçerli bir tam sayı gir.';
        if(decimal&&parseAmount(raw)==null)return 'Örnek tutar 1250,50';
        return null;
      },
      onSaved:(s)=>values[key]=(s??'').trim()));

  Widget pick(String label,List<String> options,String value,ValueChanged<String> fn)=>Padding(
    padding:const EdgeInsets.only(bottom:15),child:DropdownButtonFormField<String>(
      key:ValueKey(label),value:value,isExpanded:true,decoration:InputDecoration(labelText:label),
      items:[for(final item in options)DropdownMenuItem(value:item,child:Text(item))],
      onChanged:(s){if(s!=null)setState(()=>fn(s));}));
  Widget calendar(String label,DateTime? value,ValueChanged<DateTime> fn,{bool future=false,bool clear=false}){
    return Panel(padding:EdgeInsets.zero,child:ListTile(
      leading:const Icon(Icons.calendar_month_outlined,color:blue),title:Text(label),subtitle:Text(value==null?'Tarih seç':dateText(value)),
      trailing:clear&&value!=null?IconButton(onPressed:()=>setState(()=>due=null),icon:const Icon(Icons.close)):const Icon(Icons.expand_more),
      onTap:()async{
        final chosen=await showDatePicker(context:context,initialDate:value??today,
            firstDate:DateTime(1900),lastDate:future?DateTime(2200):today);
        if(chosen!=null&&mounted)setState(()=>fn(chosen));
      }));
  }
  Future<void> chooseImage() async{
    try{
      final file=await ImagePicker().pickImage(source:ImageSource.gallery,maxWidth:900,maxHeight:600,imageQuality:78);
      if(file==null)return;
      final bytes=await file.readAsBytes();
      if(!mounted)return;
      if(bytes.length>1500000){error('En fazla 1,5 MB büyüklüğünde bir fotoğraf seç.');return;}
      setState(()=>photo=base64Encode(bytes));
    }catch(_){if(mounted)error('Fotoğraf seçilemedi.');}
  }
  void submit(){
    if(!form.currentState!.validate())return;
    values.clear();form.currentState!.save();
    final g=Scope.of(context);
    final km=int.tryParse(values['km']??'')??0;
    if(kind==null){
      if(v!=null&&km<v!.minimumKm){error('Kilometre son işlemden küçük olamaz.');return;}
      if(widget.distanceOnly){g.car.km=km;}else{
        final year=int.parse(values['year']!);
        if(year<1886||year>today.year+1){error('Model yılını kontrol et.');return;}
        final car=Car(brand:values['brand']!,model:values['model']!,plate:values['plate']!.toUpperCase(),
          km:km,year:year,fuel:fuel,gear:gear,motor:values['motor']!,photo:photo,records:v?.entries);
        if(v==null){g.cars.add(car);g.selected=g.cars.length-1;}else{g.cars[g.selected]=car;}
      }
    }else{
      final next=int.tryParse(values['next']??'');
      if(next!=null&&next<=km){error('Sonraki bakım kilometresi işlem kilometresini geçmeli.');return;}
      if(due!=null&&!due!.isAfter(date)){error('Sonraki bakım tarihi daha ileri olmalı.');return;}
      final repaired=kind==Kind.fault&&status==states.last;
      if(repaired&&paid.isBefore(date)){error('Onarım tarihi arıza tarihinden önce olamaz.');return;}
      final litres=parseAmount(values['litres']??'');
      if(litres==0){error('Litre miktarı sıfırdan büyük olmalı.');return;}
      final record=Entry(id:e?.id??DateTime.now().microsecondsSinceEpoch.toString(),
        kind:kind!,name:values['name']!,km:km,date:date,nextKm:next,nextDate:due,
        paid:repaired?paid:null,notes:values['notes']??'',shop:values['shop']??'',
        category:kind==Kind.expense||kind==Kind.fault?category:'',
        status:kind==Kind.fault?status:'',cost:parseAmount(values['cost']??'')??0,
        estimate:parseAmount(values['estimate']??'')??0,litres100:litres);
      g.car.put(record);
    }
    g.changed();
    Navigator.pop(context,true);
  }
  @override Widget build(BuildContext context){
    final car=Scope.of(context).car;
    final edit=e!=null||v!=null;
    final title=widget.distanceOnly?'Kilometre güncelle':'${kindTitle[kind]??"Araç"} ${edit?"düzenle":"ekle"}';
    return Scaffold(appBar:AppBar(title:Text(title)),body:SafeArea(child:Form(key:form,child:Body([
      if(kind==null&&!widget.distanceOnly)...[
        input('brand','Marka',v?.brand),input('model','Model',v?.model),
        input('year','Model yılı',v?.year.toString(),integer:true),
        input('plate','Plaka',v?.plate,optional:true),
        pick('Yakıt',['Benzin','Dizel','LPG','Hibrit','Elektrik'],fuel,(s)=>fuel=s),
        pick('Vites',['Manuel','Otomatik','Yarı otomatik'],gear,(s)=>gear=s),
        input('motor','Motor',v?.motor,optional:true),
        OutlinedButton.icon(onPressed:chooseImage,icon:const Icon(Icons.add_a_photo_outlined),
          label:Text(photo==null?'Fotoğraf ekle':'Fotoğrafı değiştir')),
        if(photo!=null)TextButton(onPressed:()=>setState(()=>photo=null),child:const Text('Fotoğrafı kaldır')),
        gap,
      ],
      if(kind!=null)...[
        input('name','${kindTitle[kind]} adı',e?.name),
        if(kind==Kind.fault)...[
          pick('Kategori',categories,category,(s)=>category=s),
          pick('Durum',states,status,(s)=>status=s),
          input('estimate','Tahmini tutar (TL)',amount(e?.estimate??0),decimal:true),
          if(status==states.last)calendar('Onarım tarihi',paid,(d)=>paid=d),
        ],
        if(kind==Kind.expense)...[
          pick('Kategori',types,category,(s)=>category=s),
          if(category=='Yakıt')input('litres','Alınan litre',amount(e?.litres100),decimal:true,optional:true),
        ],
        calendar(kind==Kind.reminder?'Son tarih':'İşlem tarihi',date,(d)=>date=d,future:kind==Kind.reminder),
      ],
      if(kind!=Kind.reminder)input('km','Kilometre',
        (e?.km??v?.km??(kind==null?0:car.km)).toString(),integer:true),
      if(kind==Kind.service)...[
        input('next','Sonraki bakım km',e?.nextKm?.toString(),integer:true,optional:true),
        calendar('Sonraki bakım tarihi',due,(d)=>due=d,future:true,clear:true),
        input('shop','Servis adı',e?.shop,optional:true),
      ],
      if(kind==Kind.service||kind==Kind.expense||(kind==Kind.fault&&status==states.last))
        input('cost','Ödenen tutar (TL)',amount(e?.cost),decimal:true),
      if(kind!=null)input('notes','Not',e?.notes,lines:3,optional:true),
      ActionBtn('Kaydet',submit,icon:Icons.check),
    ],form:true))));
  }
}

