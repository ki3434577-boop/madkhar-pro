import 'package:flutter/material.dart';
void main(){runApp(Directionality(textDirection:TextDirection.rtl,child:MadkharApp()));}
class Med{String name;int price,qty;String exp;Med(this.name,this.price,this.qty,this.exp);}
class MadkharApp extends StatelessWidget{
  @override Widget build(BuildContext context){
    return MaterialApp(title:'مذخر برو',debugShowCheckedModeBanner:false,home:Home());
  }
}
class Home extends StatefulWidget{ @override _HomeState createState()=>_HomeState(); }
class _HomeState extends State<Home>{
  List<Med> meds=[Med('باراسيتامول',2500,120,'2027-06-01'),Med('اوموكسيسيلين',4500,8,'2026-09-01'),Med('اوميبرازول',6000,45,'2027-01-01')];
  List<String> sales=[]; int idx=0;
  @override Widget build(BuildContext context){
    return Scaffold(
      appBar:AppBar(title:Text('مذخر برو - حسابات المذخر'),backgroundColor:Colors.teal),
      body: idx==0 ? homeBody() : idx==1 ? invBody() : salesBody(),
      bottomNavigationBar: BottomNavigationBar(currentIndex:idx,onTap:(i)=>setState(()=>idx=i),items:[
        BottomNavigationBarItem(icon:Icon(Icons.home),label:'الرئيسية'),
        BottomNavigationBarItem(icon:Icon(Icons.inventory),label:'المخزون'),
        BottomNavigationBarItem(icon:Icon(Icons.receipt),label:'المبيعات'),
      ]),
    );
  }
  Widget homeBody(){
    int totQty=0; for(var m in meds){totQty+=m.qty;}
    return ListView(padding:EdgeInsets.all(12),children:[
      Card(child:ListTile(title:Text('إجمالي الأدوية'),subtitle:Text('إجمالي القطع: $totQty'),trailing:Text(meds.length.toString(),style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)))),
      Card(child:ListTile(title:Text('ديون الصيدليات'),trailing:Text('847,500 د.ع',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)))),
      SizedBox(height:12),
      ElevatedButton(onPressed:()=>setState(()=>idx=2),child:Text('فاتورة بيع جديدة')),
      SizedBox(height:12),
      Text('المخزون',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
      for(var m in meds) ListTile(title:Text(m.name),subtitle:Text('الكمية: ${m.qty} - الانتهاء: ${m.exp}'),trailing:Text('${m.price} د.ع')),
    ]);
  }
  Widget invBody(){
    return ListView(padding:EdgeInsets.all(12),children:[
      Text('المخزون',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
      ElevatedButton(onPressed:(){setState(()=>meds.add(Med('دواء جديد',3000,50,'2027-01-01')));},child:Text('إضافة دواء تجريبي')),
      for(var m in meds) Card(child:ListTile(title:Text(m.name),subtitle:Text('الكمية: ${m.qty}'),trailing:Text('${m.price} د.ع'))),
    ]);
  }
  Widget salesBody(){
    return ListView(padding:EdgeInsets.all(12),children:[
      Text('فاتورة بيع',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
      for(var m in meds) Card(child:ListTile(title:Text(m.name),subtitle:Text('متوفر: ${m.qty}'),trailing:ElevatedButton(child:Text('بيع'),onPressed:(){if(m.qty>0){setState((){m.qty--; sales.add(m.name);});}}))),
      Text('المبيعات: ${sales.length} فاتورة'),
    ]);
  }
}
