import 'package:flutter/material.dart';
import 'package:hafta8/dosya_islem.dart';
import 'package:hafta8/kayit.dart';
import 'package:hafta8/kayit_listesi.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  var liste = KayitListesi.liste;
  var adSoyadC = TextEditingController();
  var yasC = TextEditingController();
  Future<void> ekle() async {
    setState(() {
      liste.add(Kayit(adSoyadC.text, int.parse(yasC.text)));
      adSoyadC.clear();
      yasC.clear();
    });
    await DosyaIslem.yaz(liste);
  }

  @override
  initState() {
    super.initState();
    DosyaIslem.oku().then((l) {
      setState(() {
        liste = l;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          children: [
            TextField(controller: adSoyadC),
            TextField(controller: yasC),
            ElevatedButton(onPressed: ekle, child: Text("Ekle")),
            Expanded(
              child: liste.isNotEmpty
                  ? ListView.builder(
                      itemCount: liste.length,
                      itemBuilder: (context, index) => ListTile(
                        title: Text(liste[index].adSoyad),
                        subtitle: Text("${liste[index].yas}"),
                      ),
                    )
                  : const Center(child: Text("Listede Eleman Yok")),
            ),
          ],
        ),
      ),
    );
  }
}
