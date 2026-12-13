import 'package:flutter/material.dart';
void main(){runApp(MadkharApp());}
class Med{String name;int price,qty;String exp;Med(this.name,this.price,this.qty,this.exp);}
class MadkharApp extends StatelessWidget{
  @override Widget build(BuildContext context){
    return MaterialApp(title:'مذخر برو',debugShowCheckedModeBanner:false,theme:ThemeData(primarySwatch:Colors.teal),home:Home(),builder:(c,ch){return Directionality(textDirection:TextDirection.rtl,child:ch!);});
  }
}
class Home extends StatefulWidget{ @override _HomeState createState()=>_HomeState(); }
class _HomeState extends State<Home>{
  List<Med> meds=[Med('باراسيتامول',2500,120,'2027-06-01'),Med('اوموكسيسيلين',4500,8,'2026-09-01'),Med('اوميبرازول',6000,45,'2027-01-01')];
  List<String> sales=[]; int idx=0;
  @override Widget build(BuildContext context){
    int totQty=meds.fold(0,(a,m)=>a+m.qty);
    return Scaffold(appBar:AppBar(title:Text('مذخر برو - حسابات المذخر'),backgroundColor:Colors.teal),
    body: idx==0 ? homeBody(totQty) : idx==1 ? invBody() : salesBody(),
    bottomNavigationBar: BottomNavigationBar(currentIndex:idx,onTap:(i)=>setState(()=>idx=i),items:[BottomNavigationBarItem(icon:Icon(Icons.home),label:'الرئيسية'),BottomNavigationBarItem(icon:Icon(Icons.inventory),label:'المخزون'),BottomNavigationBarItem(icon:Icon(Icons.receipt),label:'المبيعات')]),
    );
  }
  Widget homeBody(int totQty){
    return ListView(padding:EdgeInsets.all(12),children:[
      Row(children:[Expanded(child:card('إجمالي الأدوية',meds.length.toString(),'إجمالي القطع: $totQty')),SizedBox(width:12),Expanded(child:card('ديون الصيدليات','847,500 د.ع','عدد الصيدليات: 4'))]),
      SizedBox(height:12),
      ElevatedButton(onPressed:()=>setState(()=>idx=2),child:Text('فاتورة بيع جديدة',style:TextStyle(fontSize:18)),style:ElevatedButton.styleFrom(padding:EdgeInsets.all(16))),
      SizedBox(height:12),
      Text('المخزون',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
      ...meds.map((m)=>ListTile(title:Text(m.name),subtitle:Text('الكمية: ${m.qty} - الانتهاء: ${m.exp}'),trailing:Text('${m.price} د.ع'))).toList(),
    ]);
  }
  Widget card(String t,String v,String s){return Card(child:Padding(padding:EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t),SizedBox(height:8),Text(v,style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),Text(s)])));}
  Widget invBody(){
    return ListView(padding:EdgeInsets.all(12),children:[
      Text('إضافة دواء جديد',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
      SizedBox(height:8),
      ElevatedButton(onPressed:(){setState(()=>meds.add(Med('دواء جديد',3000,50,'2027-01-01')));},child:Text('إضافة دواء تجريبي')),
      SizedBox(height:12),
      ...meds.map((m)=>Card(child:ListTile(title:Text(m.name),subtitle:Text('الكمية: ${m.qty}'),tra
