import 'package:flutter/material.dart';

void main() {
  runApp(const NabungKuApp());
}

class NabungKuApp extends StatelessWidget {
  const NabungKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NabungKu',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        scaffoldBackgroundColor: const Color(0xFFF4F7FC),
      ),
      home: const HomePage(),
    );
  }
}

class Transaksi {
  double nominal;
  String keterangan;
  String jenis;
  DateTime tanggal;

  Transaksi({
    required this.nominal,
    required this.keterangan,
    required this.jenis,
    required this.tanggal,
  });
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Transaksi> transaksi = [];

  double get totalMasuk => transaksi
      .where((t) => t.jenis == 'masuk')
      .fold(0.0, (sum, t) => sum + t.nominal);

  double get totalKeluar => transaksi
      .where((t) => t.jenis == 'keluar')
      .fold(0.0, (sum, t) => sum + t.nominal);

  double get totalSaldo => totalMasuk - totalKeluar;

  String rupiah(double angka) {
    final nilai = angka.toStringAsFixed(0);
    final hasil = nilai.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
    return 'Rp $hasil';
  }

  // FORM TAMBAH DAN EDIT
  Future<Map<String, dynamic>?> formTransaksi({
    String judul = 'Tambah Transaksi',
    String nominalAwal = '',
    String keteranganAwal = '',
  }) async {
    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => FormTransaksiDialog(
        judul: judul,
        nominalAwal: nominalAwal,
        keteranganAwal: keteranganAwal,
      ),
    );
  }

  // TAMBAH TABUNGAN
  Future<void> tambahTabungan() async {
    final hasil = await formTransaksi(judul: 'Tambah Tabungan');

    if (!mounted || hasil == null) return;

    setState(() {
      transaksi.insert(
        0,
        Transaksi(
          nominal: hasil['nominal'],
          keterangan: hasil['keterangan'],
          jenis: 'masuk',
          tanggal: DateTime.now(),
        ),
      );
    });

    pesan('Tabungan berhasil ditambahkan!');
  }

  // AMBIL UANG
  Future<void> ambilUang() async {
    if (totalSaldo <= 0) {
      pesan('Saldo kamu masih kosong!');
      return;
    }

    final hasil = await formTransaksi(judul: 'Ambil Uang');

    if (!mounted || hasil == null) return;

    final nominal = hasil['nominal'] as double;

    if (nominal > totalSaldo) {
      pesan('Saldo tidak mencukupi!');
      return;
    }

    setState(() {
      transaksi.insert(
        0,
        Transaksi(
          nominal: nominal,
          keterangan: hasil['keterangan'],
          jenis: 'keluar',
          tanggal: DateTime.now(),
        ),
      );
    });

    pesan('Pengambilan uang berhasil!');
  }

  // EDIT TRANSAKSI
  Future<void> editTransaksi(int index) async {
    final item = transaksi[index];

    final hasil = await formTransaksi(
      judul: 'Edit Transaksi',
      nominalAwal: item.nominal.toStringAsFixed(0),
      keteranganAwal: item.keterangan,
    );

    if (!mounted || hasil == null) return;

    final nominalBaru = hasil['nominal'] as double;

    final saldoTanpaTransaksi =
        totalSaldo + (item.jenis == 'masuk' ? -item.nominal : item.nominal);

    final saldoAkhir =
        saldoTanpaTransaksi +
        (item.jenis == 'masuk' ? nominalBaru : -nominalBaru);

    if (saldoAkhir < 0) {
      pesan('Saldo tidak mencukupi untuk perubahan ini!');
      return;
    }

    setState(() {
      item.nominal = nominalBaru;
      item.keterangan = hasil['keterangan'];
    });

    pesan('Transaksi berhasil diperbarui!');
  }

  // HAPUS TRANSAKSI
  Future<void> hapusTransaksi(int index) async {
    final item = transaksi[index];

    final setuju = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Transaksi?'),
        content: const Text('Apakah kamu yakin ingin menghapus transaksi ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted || setuju != true) return;

    if (item.jenis == 'masuk' && totalSaldo - item.nominal < 0) {
      pesan('Transaksi tidak bisa dihapus karena saldo tidak cukup!');
      return;
    }

    setState(() {
      transaksi.remove(item);
    });

    pesan('Transaksi berhasil dihapus!');
  }

  void pesan(String teks) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'NabungKu',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.account_circle, size: 30),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 160),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TOTAL SALDO
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Saldo Tabungan',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    rupiah(totalSaldo),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Yuk mulai menabung hari ini!',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // RINGKASAN
            const Text(
              'Ringkasan Keuangan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: summaryCard(
                    'Uang Masuk',
                    rupiah(totalMasuk),
                    Icons.arrow_downward,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: summaryCard(
                    'Uang Keluar',
                    rupiah(totalKeluar),
                    Icons.arrow_upward,
                    Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // TARGET TABUNGAN
            const Text(
              'Target Tabungan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Target membeli barang impian'),
                  const SizedBox(height: 10),
                  Text(
                    '${rupiah(totalSaldo)} / Rp 5.000.000',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: (totalSaldo / 5000000).clamp(0.0, 1.0).toDouble(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // RIWAYAT TRANSAKSI
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'Riwayat Transaksi',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Text('${transaksi.length} Transaksi'),
              ],
            ),

            const SizedBox(height: 12),

            if (transaksi.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'Belum ada transaksi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),

            ...List.generate(transaksi.length, (index) {
              final item = transaksi[index];
              final masuk = item.jenis == 'masuk';

              return Card(
                color: Colors.white,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: masuk
                        ? const Color(0xFFE0F2E9)
                        : const Color(0xFFFCE4E4),
                    child: Icon(
                      masuk ? Icons.arrow_downward : Icons.arrow_upward,
                      color: masuk ? Colors.green : Colors.red,
                    ),
                  ),
                  title: Text(item.keterangan),
                  subtitle: Text(
                    '${item.tanggal.day}/'
                    '${item.tanggal.month}/'
                    '${item.tanggal.year}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${masuk ? '+' : '-'} '
                        '${rupiah(item.nominal)}',
                        style: TextStyle(
                          color: masuk ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            editTransaksi(index);
                          } else if (value == 'hapus') {
                            hapusTransaksi(index);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),

      // TOMBOL TAMBAH DAN AMBIL UANG
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'ambil',
            onPressed: ambilUang,
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.remove),
            label: const Text('Ambil Uang'),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'tambah',
            onPressed: tambahTabungan,
            backgroundColor: const Color(0xFF2563EB),
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('Tambah Tabungan'),
          ),
        ],
      ),
    );
  }

  Widget summaryCard(String title, String amount, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 5),
          Text(
            amount,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

// DIALOG FORM TRANSAKSI
class FormTransaksiDialog extends StatefulWidget {
  final String judul;
  final String nominalAwal;
  final String keteranganAwal;

  const FormTransaksiDialog({
    super.key,
    required this.judul,
    required this.nominalAwal,
    required this.keteranganAwal,
  });

  @override
  State<FormTransaksiDialog> createState() => _FormTransaksiDialogState();
}

class _FormTransaksiDialogState extends State<FormTransaksiDialog> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nominalController;
  late final TextEditingController keteranganController;

  @override
  void initState() {
    super.initState();

    nominalController = TextEditingController(text: widget.nominalAwal);

    keteranganController = TextEditingController(text: widget.keteranganAwal);
  }

  @override
  void dispose() {
    nominalController.dispose();
    keteranganController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.judul),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nominalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nominal',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final angka = double.tryParse(value?.trim() ?? '');

                  if (angka == null || !angka.isFinite || angka <= 0) {
                    return 'Masukkan nominal yang benar';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: keteranganController,
                decoration: const InputDecoration(
                  labelText: 'Keterangan',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Keterangan harus diisi';
                  }

                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.pop(context, {
                'nominal': double.parse(nominalController.text.trim()),
                'keterangan': keteranganController.text.trim(),
              });
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
