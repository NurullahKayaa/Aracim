import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'models/garage.dart';
import 'screens/home.dart';
import 'screens/maintenance.dart';
import 'screens/faults.dart';
import 'screens/expenses.dart';
import 'screens/garage_screen.dart';
import 'services/storage.dart';
import 'services/sample.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Garage garage;
  try {
    garage = await loadGarage();
  } catch (_) {
    // Mevcut verinin üzerine örnek veri yazma.
    garage = Garage([sampleCar()])..warning = 'Depolama açılamadı. Örnek veriler yalnızca bu oturumda değişir.';
  }
  runApp(Aracim(garage));
}

class Aracim extends StatelessWidget {
  final Garage garage;
  const Aracim(this.garage,{super.key});
  @override Widget build(BuildContext c)=>Scope(garage:garage,child:MaterialApp(
    title:'Aracım',debugShowCheckedModeBanner:false,
    locale:const Locale('tr','TR'),supportedLocales:const [Locale('tr','TR')],
    localizationsDelegates:GlobalMaterialLocalizations.delegates,
    theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:blue).copyWith(
      primary:blue,onSurface:ink,surface:Colors.white),scaffoldBackgroundColor:canvas,
      appBarTheme:const AppBarTheme(backgroundColor:canvas,foregroundColor:ink,centerTitle:false,
        titleTextStyle:TextStyle(fontSize:25,color:ink,fontWeight:FontWeight.bold)),
      inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:Colors.white,
        border:OutlineInputBorder(borderRadius:BorderRadius.circular(13)))),
    home:const Shell(),
  ));
}
class Shell extends StatefulWidget{
  const Shell({super.key});
  @override State<Shell> createState()=>_ShellState();
}
class _ShellState extends State<Shell> with WidgetsBindingObserver{
  int index=0;
  void select(int next)=>setState(()=>index=next);
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);super.dispose();}
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.resumed&&mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    final g=Scope.of(context),car=g.car;
    final alert=car.dates.any((e)=>remaining(e.date)<=30)||car.plans.any((e)=>e.priority(car.km)<=1);
    final pages=<Widget>[Home(select),const MaintenanceScreen(),const FaultScreen(),
      const ExpensesScreen(),GarageScreen(()=>select(0))];
    return Scaffold(
      appBar:AppBar(title:Text(['Aracım','Bakım','Arızalar','Giderler','Garaj'][index]),
        leading:index==0?const Padding(padding:EdgeInsets.fromLTRB(16,8,0,8),
            child:DecoratedBox(decoration:BoxDecoration(color:blue,borderRadius:BorderRadius.all(Radius.circular(12))),
              child:Icon(Icons.change_history_rounded,color:Colors.white))):null,
        actions:[IconButton(tooltip:'Hatırlatıcılar',onPressed:()=>push(context,const RemindersScreen()),
          icon:Badge(isLabelVisible:alert,child:const Icon(Icons.notifications_none_rounded))),const SizedBox(width:10)]),
      body:SafeArea(child:Column(children:[
        if(g.warning!=null)Padding(padding:const EdgeInsets.all(10),child:Text(g.warning!,style:const TextStyle(color:red))),
        Expanded(child:pages[index]),
      ])),
      bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:select,
        backgroundColor:Colors.white,indicatorColor:const Color(0xffdeebff),height:73,
        destinations:const [
          NavigationDestination(icon:Icon(Icons.home_outlined),label:'Ana sayfa'),
          NavigationDestination(icon:Icon(Icons.build_outlined),label:'Bakım'),
          NavigationDestination(icon:Icon(Icons.warning_amber_rounded),label:'Arızalar'),
          NavigationDestination(icon:Icon(Icons.account_balance_wallet_outlined),label:'Giderler'),
          NavigationDestination(icon:Icon(Icons.directions_car_outlined),label:'Garaj'),
        ]),
    );
  }
}

