
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' hide Context, context;
void main() { runApp(const MadkharApp()); }

class MadkharApp extends StatelessWidget {
  const MadkharApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مذخر برو',
      theme: ThemeData(primarySwatch: Colors.teal, fontFamily: 'Cairo'),
      home: const HomePage(),
      locale: const Locale('ar'),
    );
  }
}

class Medicine {
  int? id; String name; String company; int qty; double buy; double sell; String expiry; String barcode;
  Medicine({this.id, required this.name, required this.company, required this.qty, required this.buy, required this.sell, required this.expiry, required this.barcode});
  Map<String,dynamic> toMap()=>{'id':id,'name':name,'company':company,'qty':qty,'buy':buy,'sell':sell,'expiry':expiry,'barcode':barcode};
}

class DB {
  static Database? _db;
  static Future<Database> get db async {
    if(_db!=null) return _db!;
    String path = join(await getDatabasesPath(), 'madkhar.db');
    _db = await openDatabase(path, version: 1, onCreate: (db,v) async {
      await db.execute('CREATE TABLE medicines(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, company TEXT, qty INTEGER, buy REAL, sell REAL, expiry TEXT, barcode TEXT)');
      await db.execute('CREATE TABLE sales(id INTEGER PRIMARY KEY AUTOINCREMENT, pharmacy TEXT, total REAL, paid REAL, debt REAL, date TEXT)');
      await db.execute('CREATE TABLE customers(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, phone TEXT, debt REAL)');
      await db.insert('medicines', Medicine(name:'Paracetamol 500', company:'SDI', qty:120, buy:1500, sell:2500, expiry:'2027-06-01', barcode:'1001').toMap());
      await db.insert('medicines', Medicine(name:'Augmentin 1g', company:'GSK', qty:45, buy:8500, sell:12000, expiry:'2026-12-01', barcode:'1002').toMap());
      await db.insert('medicines', Medicine(name:'Omeprazole 20', company:'Astra', qty:200, buy:2000, sell:3500, expiry:'2027-01-15', barcode:'1003').toMap());
      await db.insert('customers', {'name':'صيدلية النور - كركوك','phone':'07700000000','debt':0});
      await db.insert('customers', {'name':'صيدلية الشفاء','phone':'07701111111','debt':0});
    });
    return _db!;
  }
}

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState()=>_HomePageState(); }
class _HomePageState extends State<HomePage> {
  int _index=0;
  List<Map<String,dynamic>> meds=[];
  List<Map<String,dynamic>> customers=[];
  double cash=0;
  @override void initState(){ super.initState(); load(); }
  Future<void> load() async {
    final db=await DB.db;
    meds=await db.query('medicines');
    customers=await db.query('customers');
    final s=await db.rawQuery('SELECT SUM(total-paid) as d FROM sales');
    setState((){});
  }
  @override Widget build(BuildContext context){
    return Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      appBar: AppBar(title: const Text('مذخر برو - حسابات المذخر'), backgroundColor: Colors.teal),
      body: _index==0 ? buildDashboard() : _index==1 ? buildMeds() : buildSales(),
      bottomNavigationBar: BottomNavigationBar(currentIndex:_index, onTap:(i)=>setState(()=>_index=i), items: const [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard), label:'الرئيسية'),
        BottomNavigationBarItem(icon: Icon(Icons.medication), label:'المخزون'),
        BottomNavigationBarItem(icon: Icon(Icons.receipt), label:'مبيعات'),
      ]),
      floatingActionButton: _index==1 ? FloatingActionButton(onPressed: addMedicine, child: const Icon(Icons.add)) : null,
    ));
  }
  Widget buildDashboard(){
    int low = meds.where((m)=> (m['qty'] as int) < 20).length;
    int exp = meds.where((m)=> DateTime.tryParse(m['expiry']??'')!=null && DateTime.parse(m['expiry']).difference(DateTime.now()).inDays < 90).length;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(child: ListTile(title: const Text('عدد الأدوية'), subtitle: Text('${meds.length} دواء'), leading: const Icon(Icons.medication, color: Colors.teal))),
      Card(child: ListTile(title: const Text('نواصق'), subtitle: Text('$low دواء'), leading: const Icon(Icons.warning, color: Colors.orange))),
      Card(child: ListTile(title: const Text('قريب ينتهي'), subtitle: Text('$exp دواء'), leading: const Icon(Icons.timer_off, color: Colors.red))),
      const SizedBox(height:12),
      const Text('تعليمات: هذا تطبيق حقيقي يشتغل بدون نت، البيانات تنحفظ بتلفونك بـ SQLite', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height:8),
      const Text('لعمل APK: افتح المشروع بـ VS Code واكتب: flutter build apk --release'),
    ]);
  }
  Widget buildMeds(){
    return ListView.builder(itemCount: meds.length, itemBuilder: (c,i){
      final m=meds[i];
      bool near = DateTime.tryParse(m['expiry'])!=null && DateTime.parse(m['expiry']).difference(DateTime.now()).inDays < 90;
      return Card(child: ListTile(title: Text(m['name']), subtitle: Text('${m['company']} - الكمية: ${m['qty']} - بيع: ${m['sell']} د.ع - انتهاء: ${m['expiry']}'), trailing: near ? const Icon(Icons.warning, color: Colors.red) : const Icon(Icons.check_circle, color: Colors.green), onTap: ()=>sellMedicine(m)));
    });
  }
  Widget buildSales(){
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('اضغط على أي دواء من المخزون لبيعه', style: TextStyle(fontSize:16, fontWeight: FontWeight.bold)),
      const SizedBox(height:10),
      ...customers.map((c)=> Card(child: ListTile(title: Text(c['name']), subtitle: Text('دين: ${c['debt']} د.ع')))),
    ]);
  }
  Future<void> addMedicine() async {
    final nameC=TextEditingController(); final qtyC=TextEditingController(text:'10'); final buyC=TextEditingController(text:'1000'); final sellC=TextEditingController(text:'2000');
    await showDialog(context: context, builder: (_)=> AlertDialog(title: const Text('إضافة دواء'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: nameC, decoration: const InputDecoration(labelText:'اسم الدواء')), TextField(controller: qtyC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText:'الكمية')), TextField(controller: buyC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText:'سعر الشراء')), TextField(controller: sellC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText:'سعر البيع'))]), actions: [TextButton(onPressed: ()=> Navigator.pop(context), child: const Text('إلغاء')), ElevatedButton(onPressed: () async { final db=await DB.db; await db.insert('medicines', {'name':nameC.text,'company':'عام','qty':int.tryParse(qtyC.text)??0,'buy':double.tryParse(buyC.text)??0,'sell':double.tryParse(sellC.text)??0,'expiry':'2027-12-01','barcode':DateTime.now().millisecondsSinceEpoch.toString()}); Navigator.pop(context); load(); }, child: const Text('حفظ'))]));
  }
  Future<void> sellMedicine(Map m) async {
    final qtyC=TextEditingController(text:'1');
    await showDialog(context: context, builder: (_)=> AlertDialog(title: Text('بيع ${m['name']}'), content: TextField(controller: qtyC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText:'الكمية')), actions: [TextButton(onPressed: ()=> Navigator.pop(context), child: const Text('إلغاء')), ElevatedButton(onPressed: () async { final db=await DB.db; int q=int.tryParse(qtyC.text)??1; int newQty=(m['qty'] as int)-q; await db.update('medicines', {'qty':newQty}, where:'id=?', whereArgs:[m['id']]); double total=(m['sell'] as num).toDouble()*q; await db.insert('sales', {'pharmacy':customers.isNotEmpty?customers[0]['name']:'صيدلية','total':total,'paid':total,'debt':0,'date':DateTime.now().toString()}); Navigator.pop(context); load(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم البيع: $total د.ع'))); }, child: const Text('بيع'))]));
  }
}
