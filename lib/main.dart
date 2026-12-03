import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'database/db_helper.dart';

void main() {
  runApp(const GaelYogurtApp());
}

class GaelYogurtApp extends StatelessWidget {
  const GaelYogurtApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gael Yogurt POS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE84A7F),
          primary: const Color(0xFF2D1E5F),
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _namaPemesanController = TextEditingController();
  final _jumlahController = TextEditingController(text: '1');

  List<Map<String, dynamic>> _listRasa = [];
  List<Map<String, dynamic>> _listUkuran = [];
  List<Map<String, dynamic>> _listPesanan = [];

  String? _selectedRasa;
  Map<String, dynamic>? _selectedUkuran;

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    final rasa = await DatabaseHelper.instance.getRasa();
    final ukuran = await DatabaseHelper.instance.getUkuran();
    final pesanan = await DatabaseHelper.instance.getPesanan();

    setState(() {
      _listRasa = rasa;
      _listUkuran = ukuran;
      _listPesanan = pesanan;

      if (_listRasa.isNotEmpty && _selectedRasa == null) {
        _selectedRasa = _listRasa.first['nama_rasa'];
      }
      if (_listUkuran.isNotEmpty && _selectedUkuran == null) {
        _selectedUkuran = _listUkuran.first;
      }
    });
  }

  Future<void> _simpanPesanan() async {
    if (_namaPemesanController.text.isEmpty ||
        _selectedRasa == null ||
        _selectedUkuran == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi nama pemesan, rasa, dan ukuran!')),
      );
      return;
    }

    int jumlah = int.tryParse(_jumlahController.text) ?? 1;
    int hargaSatuan = _selectedUkuran!['harga'];
    int totalHarga = hargaSatuan * jumlah;

    await DatabaseHelper.instance.insertPesanan({
      'nama_pemesan': _namaPemesanController.text,
      'rasa': _selectedRasa,
      'ukuran': _selectedUkuran!['nama_ukuran'],
      'harga_satuan': hargaSatuan,
      'jumlah': jumlah,
      'total_harga': totalHarga,
      'tanggal': DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now()),
    });

    _namaPemesanController.clear();
    _jumlahController.text = '1';
    _refreshData();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan berhasil disimpan!')),
      );
    }
  }

  void _showTambahRasaDialog() {
    final rasaCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Kategori Rasa'),
        content: TextField(
          controller: rasaCtrl,
          decoration: const InputDecoration(hintText: 'Contoh: Anggur / Coklat'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (rasaCtrl.text.isNotEmpty) {
                await DatabaseHelper.instance.insertRasa(rasaCtrl.text);
                _refreshData();
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showTambahUkuranDialog() {
    final ukuranCtrl = TextEditingController();
    final hargaCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Ukuran & Harga'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ukuranCtrl,
              decoration: const InputDecoration(hintText: 'Ukuran (misal: 100 ml)'),
            ),
            TextField(
              controller: hargaCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: 'Harga (misal: 6000)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (ukuranCtrl.text.isNotEmpty && hargaCtrl.text.isNotEmpty) {
                await DatabaseHelper.instance.insertUkuran(
                  ukuranCtrl.text,
                  int.parse(hargaCtrl.text),
                );
                _refreshData();
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalPendapatan = _listPesanan.fold(
      0,
      (sum, item) => sum + (item['total_harga'] as int),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      appBar: AppBar(
        title: const Text(
          'Gael Yogurt - Open PO',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFFE84A7F),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.add_circle_outline, color: Colors.white),
            onSelected: (value) {
              if (value == 'rasa') _showTambahRasaDialog();
              if (value == 'ukuran') _showTambahUkuranDialog();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'rasa', child: Text('+ Tambah Kategori Rasa')),
              const PopupMenuItem(value: 'ukuran', child: Text('+ Tambah Ukuran & Harga')),
            ],
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Input Pesanan Baru',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _namaPemesanController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Pemesan',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedRasa,
                      decoration: const InputDecoration(
                        labelText: 'Pilih Rasa',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.icecream),
                      ),
                      items: _listRasa.map((item) {
                        return DropdownMenuItem<String>(
                          value: item['nama_rasa'],
                          child: Text(item['nama_rasa']),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedRasa = val),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<Map<String, dynamic>>(
                      value: _selectedUkuran,
                      decoration: const InputDecoration(
                        labelText: 'Pilih Ukuran & Harga',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.local_drink),
                      ),
                      items: _listUkuran.map((item) {
                        return DropdownMenuItem<Map<String, dynamic>>(
                          value: item,
                          child: Text(
                            '${item['nama_ukuran']} - ${currencyFormatter.format(item['harga'])}',
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedUkuran = val),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _jumlahController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Botol',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.shopping_bag),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2D1E5F),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _simpanPesanan,
                        child: const Text(
                          'SIMPAN PESANAN',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2D1E5F),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Omzet PO:',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  Text(
                    currencyFormatter.format(totalPendapatan),
                    style: const TextStyle(
                      color: Colors.amberAccent,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Daftar Pesanan Masuk',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _listPesanan.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text('Belum ada pesanan masuk.'),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _listPesanan.length,
                    itemBuilder: (context, index) {
                      final p = _listPesanan[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFE84A7F),
                            child: Text(
                              '${p['jumlah']}x',
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                          title: Text(
                            '${p['nama_pemesan']} (${p['rasa']})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Ukuran: ${p['ukuran']} • ${p['tanggal']}\nTotal: ${currencyFormatter.format(p['total_harga'])}',
                          ),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await DatabaseHelper.instance.deletePesanan(p['id']);
                              _refreshData();
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
