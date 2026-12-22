import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'cats.dart';
import 'data.dart';

Widget title(String s) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(children: [
        Cat(pink, size: 36, style: s.length),
        const SizedBox(width: 8),
        Flexible(child: Text(s, style: GoogleFonts.chewy(fontSize: 30, color: ink))),
        const SizedBox(width: 8),
        const Cat(orange, size: 30, style: 3, mood: 2),
      ]),
    );

Widget card(Color c, IconData icon, String label, int v, [VoidCallback? tap]) => Card(
      color: c,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        onTap: tap,
        leading: Cat(Colors.white, size: 48, style: label.length),
        title: Text(label),
        subtitle: Text(rp(v), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
        trailing: tap == null ? null : Stack(alignment: Alignment.bottomRight, children: const [Cat(orange, size: 36, style: 1), Icon(Icons.add_circle, size: 16, color: ink)]),
      ),
    );

Widget tile(BuildContext context, Tx t) {
  final name = t.type == 'out' ? t.group : (t.type == 'in' ? 'Masuk' : 'Utang');
  final color = info(name).$2;
  final gelap = Color.lerp(color, ink, .45)!;
  return Card(
    color: Color.lerp(color, Colors.white, .84),
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: color, width: 1.5)),
    child: ListTile(
      contentPadding: const EdgeInsets.only(left: 10, right: 4),
      onTap: () => showForm(context, t.type, t),
      leading: CatIcon(name),
      title: Text(t.note.isEmpty ? (t.type == 'out' ? t.cat : name) : t.note, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${t.type == 'out' ? t.cat : name}, ${tgl(t.date)}', style: TextStyle(fontSize: 12, color: gelap)),
        Text('${t.type == 'in' ? '+' : '-'}${rp(t.amount)}${t.type == 'debt' && t.paid ? ' (lunas)' : ''}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: gelap)),
      ]),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (t.type == 'debt') Checkbox(value: t.paid, onChanged: (v) => col().doc(t.id).update({'paid': v})),
        IconButton(
          tooltip: 'Hapus',
          icon: Cat(color, size: 30, sad: true, mood: 1),
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(icon: const Cat(blue, sad: true), title: Text('Hapus ${rp(t.amount)}?'), actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
                FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus')),
              ]),
            );
            if (ok == true) col().doc(t.id).delete();
          },
        ),
      ]),
    ),
  );
}

Widget ringkasan(List<Tx> all) {
  final inc = total(all, 'in'), out = total(all, 'out');
  Widget kolom(String label, int v, Color c) => Expanded(
        child: Column(children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          FittedBox(child: Text(rp(v), style: TextStyle(color: c, fontSize: 16, fontWeight: FontWeight.w700))),
        ]),
      );
  return Container(
    margin: const EdgeInsets.all(12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(24)),
    child: Row(children: [kolom('Pemasukan', inc, green), kolom('Pengeluaran', out, pink), kolom('Bersih', inc - out, yellow)]),
  );
}

class Home extends StatelessWidget {
  final List<Tx> all;
  const Home(this.all, {super.key});
  @override
  Widget build(BuildContext context) {
    final inc = total(all, 'in'), out = total(all, 'out'), debt = total(all.where((t) => !t.paid), 'debt');
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        Expanded(child: title('Saldo kamu')),
        IconButton(tooltip: 'Keluar akun', onPressed: () => FirebaseAuth.instance.signOut(), icon: const Cat(blue, size: 32, mood: 3)),
      ]),
      Card(
        color: purple,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                FittedBox(child: Text(rp(inc - out - debt), style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700))),
                Text(inc - out - debt < 0 ? 'Saldo minus, rem jajan dulu' : 'Saldo aman, meong!'),
              ]),
            ),
            Foto(inc - out - debt < 0 ? 'sedih' : 'kacamata', 100),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      card(pink, Icons.account_balance_wallet_outlined, 'Pemasukan', inc, () => showForm(context, 'in')),
      card(blue, Icons.shopping_cart_outlined, 'Pengeluaran', out, () => showForm(context, 'out')),
      card(yellow, Icons.hourglass_empty, 'Utang belum lunas', debt, () => showForm(context, 'debt')),
      title('Meme meong'),
      const Meme(),
      title('Terbaru'),
      if (all.isEmpty) kosong('Belum ada catatan. Tekan Keluar atau Pemasukan.'),
      for (final t in all.take(5)) tile(context, t),
    ]);
  }
}

class History extends StatelessWidget {
  final List<Tx> all;
  const History(this.all, {super.key});
  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Column(children: [
          ringkasan(all),
          const TabBar(tabs: [Tab(text: 'Pengeluaran'), Tab(text: 'Pemasukan')]),
          Expanded(
            child: TabBarView(children: [
              for (final type in ['out', 'in'])
                ListView(padding: const EdgeInsets.all(16), children: [
                  if (!all.any((t) => t.type == type)) kosong('Belum ada data di sini'),
                  for (final t in all.where((t) => t.type == type)) tile(context, t),
                ]),
            ]),
          ),
        ]),
      );
}

class Debts extends StatelessWidget {
  final List<Tx> all;
  const Debts(this.all, {super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        title('Daftar utang'),
        card(yellow, Icons.hourglass_empty, 'Belum lunas', total(all.where((t) => !t.paid), 'debt'), () => showForm(context, 'debt')),
        if (!all.any((t) => t.type == 'debt')) kosong('Tidak ada utang. Hore!'),
        for (final t in all.where((t) => t.type == 'debt')) tile(context, t),
      ]);
}

class Report extends StatefulWidget {
  final List<Tx> all;
  const Report(this.all, {super.key});
  @override
  State<Report> createState() => _ReportState();
}

class _ReportState extends State<Report> {
  bool week = true;
  int offset = 0;

  @override
  Widget build(BuildContext context) {
    final n = DateTime.now();
    final start = week ? DateTime(n.year, n.month, n.day - n.weekday + 1 + 7 * offset) : DateTime(n.year, n.month + offset);
    final end = week ? DateTime(start.year, start.month, start.day + 7) : DateTime(start.year, start.month + 1);
    final list = widget.all.where((t) => !t.date.isBefore(start) && t.date.isBefore(end)).toList();
    final out = total(list, 'out'), inc = total(list, 'in');
    final sums = <String, int>{};
    for (final t in list.where((t) => t.type == 'out')) {
      sums[t.group] = (sums[t.group] ?? 0) + t.amount;
    }
    final label = week
        ? '${tgl(start, 'd MMM')} - ${tgl(DateTime(end.year, end.month, end.day - 1), 'd MMM y')}'
        : tgl(start, 'MMMM y');

    return ListView(padding: const EdgeInsets.all(16), children: [
      title('Laporan'),
      SegmentedButton<bool>(
        segments: const [ButtonSegment(value: true, label: Text('Mingguan')), ButtonSegment(value: false, label: Text('Bulanan'))],
        selected: {week},
        onSelectionChanged: (s) => setState(() {
          week = s.first;
          offset = 0;
        }),
      ),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconButton(onPressed: () => setState(() => offset--), icon: const Icon(Icons.chevron_left)),
        Text(label),
        IconButton(onPressed: offset < 0 ? () => setState(() => offset++) : null, icon: const Icon(Icons.chevron_right)),
      ]),
      SizedBox(
        height: 240,
        child: CustomPaint(
          painter: Donut([for (final e in sums.entries) (e.value, cats[e.key]!.$2)]),
          child: Center(child: Text(rp(out), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600))),
        ),
      ),
      if (sums.isEmpty) kosong('Tidak ada pengeluaran di periode ini'),
      for (final e in sums.entries)
        ListTile(
          leading: CatIcon(e.key),
          title: Text(e.key),
          trailing: Text('${rp(e.value)}  (${(e.value * 100 / out).round()}%)'),
        ),
      card(pink, Icons.account_balance_wallet_outlined, 'Pemasukan periode ini', inc),
      card(blue, Icons.calculate_outlined, 'Pemasukan dikurangi pengeluaran', inc - out),
      const SizedBox(height: 8),
      FilledButton.icon(
        onPressed: () => exportPdf(label, list),
        icon: const Cat(pink, size: 28, style: 1),
        label: const Text('Export PDF'),
      ),
    ]);
  }
}

Future<void> exportPdf(String label, List<Tx> list) async {
  final doc = pw.Document();
  doc.addPage(pw.MultiPage(
    maxPages: 200,
    build: (_) => [
      pw.Header(text: 'Laporan keuangan $label'),
      pw.Text('Pemasukan: ${rp(total(list, 'in'))}'),
      pw.Text('Pengeluaran: ${rp(total(list, 'out'))}'),
      pw.Text('Utang belum lunas: ${rp(total(list.where((t) => !t.paid), 'debt'))}'),
      pw.SizedBox(height: 12),
      pw.TableHelper.fromTextArray(headers: [
        'Waktu', 'Jenis', 'Kategori', 'Keterangan', 'Nominal'
      ], data: [
        for (final t in list)
          [tgl(t.date), {'in': 'Masuk', 'out': 'Keluar', 'debt': 'Utang'}[t.type], t.cat, t.note, rp(t.amount)]
      ]),
    ],
  ));
  await Printing.sharePdf(bytes: await doc.save(), filename: 'laporan.pdf');
}

class Donut extends CustomPainter {
  final List<(int, Color)> data;
  Donut(this.data);
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.shortestSide / 2 - 16);
    final sum = data.fold(0, (a, d) => a + d.$1);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round;
    if (sum == 0) canvas.drawArc(rect, 0, 2 * pi, false, p..color = sand);
    var a = -pi / 2;
    for (final (v, c) in data) {
      final sweep = 2 * pi * v / sum;
      canvas.drawArc(rect, a + .14, max(.01, sweep - .28), false, p..color = c);
      a += sweep;
    }
  }

  @override
  bool shouldRepaint(Donut old) => true;
}
