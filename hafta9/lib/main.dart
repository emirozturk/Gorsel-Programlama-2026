import 'package:flutter/material.dart';

import 'db.dart';
import 'kisi.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kişiler',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const ListeSayfasi(),
    );
  }
}

// ---------------- LİSTELE ----------------
class ListeSayfasi extends StatefulWidget {
  const ListeSayfasi({super.key});

  @override
  State<ListeSayfasi> createState() => _ListeSayfasiState();
}

class _ListeSayfasiState extends State<ListeSayfasi> {
  List<Kisi> kisiler = [];

  @override
  void initState() {
    super.initState();
    listele();
  }

  Future<void> listele() async {
    var liste = await Db.getAll();
    setState(() {
      kisiler = liste;
    });
  }

  // Ekleme ve güncelleme aynı formu kullanır.
  // kisi null ise ekleme, değilse güncelleme yapılır.
  Future<void> formAc([Kisi? kisi]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FormSayfasi(kisi: kisi)),
    );
    listele();
  }

  Future<void> sil(Kisi kisi) async {
    await Db.sil(kisi.id!);
    listele();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${kisi.ad} silindi")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kişiler")),
      body: kisiler.isEmpty
          ? const Center(child: Text("Kayıt yok. + ile ekleyin."))
          : ListView.builder(
              itemCount: kisiler.length,
              itemBuilder: (context, index) {
                var kisi = kisiler[index];
                return Dismissible(
                  key: ValueKey(kisi.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => sil(kisi),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: (kisi.resim ?? "").isNotEmpty
                          ? NetworkImage(kisi.resim!)
                          : null,
                      child: (kisi.resim ?? "").isEmpty
                          ? Text(kisi.ad!.isNotEmpty ? kisi.ad![0] : "?")
                          : null,
                    ),
                    title: Text(kisi.ad ?? ""),
                    subtitle: Text(kisi.soz ?? ""),
                    trailing: Text(
                      "${kisi.yas ?? '-'} yaş",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    onTap: () => formAc(kisi),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => formAc(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ---------------- EKLE / GÜNCELLE ----------------
class FormSayfasi extends StatefulWidget {
  final Kisi? kisi;
  const FormSayfasi({super.key, this.kisi});

  @override
  State<FormSayfasi> createState() => _FormSayfasiState();
}

class _FormSayfasiState extends State<FormSayfasi> {
  var adController = TextEditingController();
  var sozController = TextEditingController();
  var resimController = TextEditingController();
  var yasController = TextEditingController();

  bool get guncelleme => widget.kisi != null;

  @override
  void initState() {
    super.initState();
    if (guncelleme) {
      adController.text = widget.kisi!.ad ?? "";
      sozController.text = widget.kisi!.soz ?? "";
      resimController.text = widget.kisi!.resim ?? "";
      yasController.text = widget.kisi!.yas?.toString() ?? "";
    }
  }

  Future<void> kaydet() async {
    if (adController.text.trim().isEmpty) return;

    var resim = resimController.text.trim();
    // Resim girilmezse isme göre örnek bir avatar verilir
    if (resim.isEmpty) {
      resim = "https://i.pravatar.cc/150?u=${Uri.encodeComponent(adController.text)}";
    }

    var kisi = Kisi(
      widget.kisi?.id,
      adController.text.trim(),
      sozController.text.trim(),
      resim,
      int.tryParse(yasController.text),
    );

    if (guncelleme) {
      await Db.update(kisi);
    } else {
      await Db.ekle(kisi);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> sil() async {
    await Db.sil(widget.kisi!.id!);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(guncelleme ? "Kişi Güncelle" : "Kişi Ekle"),
        actions: [
          if (guncelleme)
            IconButton(onPressed: sil, icon: const Icon(Icons.delete)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: adController,
              decoration: const InputDecoration(labelText: "Ad"),
            ),
            TextField(
              controller: sozController,
              decoration: const InputDecoration(labelText: "Söz"),
            ),
            TextField(
              controller: yasController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Yaş"),
            ),
            TextField(
              controller: resimController,
              decoration: const InputDecoration(
                labelText: "Resim URL (boş bırakılabilir)",
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: kaydet,
                child: Text(guncelleme ? "Güncelle" : "Ekle"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
