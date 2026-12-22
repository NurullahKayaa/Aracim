import 'package:flutter/material.dart';
import '../models/garage.dart';

const blue = Color(0xff1855dc), ink = Color(0xff14233b), muted = Color(0xff54657e);
const canvas = Color(0xfff3f6fb), red = Color(0xffbf3443);
const orange = Color(0xffad5805), green = Color(0xff087754);
const panelGradient = LinearGradient(
  begin: Alignment.topLeft, end:Alignment.bottomRight,
  colors: [Color(0xff101d38),Color(0xff1b3976),blue],
);
const kindTitle = {Kind.fault:'Arıza', Kind.service:'Bakım', Kind.expense:'Gider', Kind.reminder:'Hatırlatıcı'};
const iconMap = {Kind.fault:Icons.warning_amber_rounded, Kind.service:Icons.build_outlined,
    Kind.expense:Icons.account_balance_wallet_outlined,Kind.reminder:Icons.calendar_month_outlined};
const gap = SizedBox(height:12);
const space = SizedBox(width:12);
const headline = TextStyle(fontSize:19,fontWeight:FontWeight.bold,color:ink);
const labelStyle = TextStyle(fontSize:14,color:muted);
class Scope extends InheritedNotifier<Garage>{
  const Scope({required Garage garage,required super.child,super.key}):super(notifier:garage);
  static Garage of(BuildContext c)=>c.dependOnInheritedWidgetOfExactType<Scope>()!.notifier!;
}
Future<T?> push<T>(BuildContext context,Widget screen)=>Navigator.of(context)
    .push<T>(MaterialPageRoute<T>(builder:(_)=>screen));
Future<bool> confirm(BuildContext c,String title) async => await showDialog<bool>(
    context:c,builder:(ctx)=>AlertDialog(title:Text(title),content:const Text('Bu işlem geri alınamaz.'),
    actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Vazgeç')),
      TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Sil',style:TextStyle(color:red)))])
  )??false;
class Panel extends StatelessWidget{
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  const Panel({super.key,required this.child,this.onTap,this.padding=const EdgeInsets.all(15)});
  @override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.only(bottom:12),
    child:Material(borderRadius:BorderRadius.circular(17),color:Colors.white,clipBehavior:Clip.antiAlias,
      child:InkWell(onTap:onTap,child:Padding(padding:padding,child:child))));
}
class ActionBtn extends StatelessWidget{
  final IconData icon;
  final String text;
  final VoidCallback action;
  const ActionBtn(this.text,this.action,{this.icon=Icons.add,super.key});
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.only(bottom:14),
    child:SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:action,
      icon:Icon(icon),label:Text(text),style:FilledButton.styleFrom(
        minimumSize:const Size(0,50),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))))));
}
class BadgeIcon extends StatelessWidget{
  final IconData icon;
  final Color color;
  const BadgeIcon(this.icon,{this.color=blue,super.key});
  @override Widget build(BuildContext ctx)=>Container(padding:const EdgeInsets.all(10),
    decoration:BoxDecoration(color:color.withAlpha(22),borderRadius:BorderRadius.circular(12)),
    child:Icon(icon,color:color,size:21));
}
class Pill extends StatelessWidget{
  final String text;
  final Color color;
  const Pill(this.text,this.color,{super.key});
  @override Widget build(BuildContext c)=>Container(padding:const EdgeInsets.symmetric(vertical:6,horizontal:10),
    decoration:BoxDecoration(color:color.withAlpha(21),borderRadius:BorderRadius.circular(11)),
    child:Text(text,style:TextStyle(color:color,fontSize:13,fontWeight:FontWeight.w600)));
}
class Heading extends StatelessWidget{
  final String title;
  final String? action;
  final VoidCallback? onTap;
  const Heading(this.title,{this.action,this.onTap,super.key});
  @override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Row(children:[
    Expanded(child:Text(title,style:headline)),
    if(action!=null)TextButton(onPressed:onTap,child:Text(action!)),
  ]));
}
class DataRowText extends StatelessWidget{
  final String title,value;
  const DataRowText(this.title,this.value,{super.key});
  @override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.symmetric(vertical:9),
    child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Expanded(child:Text(title,style:labelStyle)),space,
      Expanded(flex:2,child:Text(value,textAlign:TextAlign.right,style:const TextStyle(fontWeight:FontWeight.w600))),
    ]));
}
class Body extends StatelessWidget{
  final List<Widget> children;
  final bool form;
  const Body(this.children,{this.form=false,super.key});
  @override Widget build(BuildContext c)=>Align(alignment:Alignment.topCenter,
    child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:560),
      child:form
          ? SingleChildScrollView(padding:const EdgeInsets.fromLTRB(18,10,18,32),
              child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:children))
          : ListView(padding:const EdgeInsets.fromLTRB(18,10,18,32),children:children)));
}
class Empty extends StatelessWidget{
  final String message;
  const Empty(this.message,{super.key});
  @override Widget build(BuildContext c)=>Panel(child:Column(children:[
    const Icon(Icons.inbox_outlined,color:muted,size:32),gap,Text(message,textAlign:TextAlign.center,style:labelStyle)]));
}

