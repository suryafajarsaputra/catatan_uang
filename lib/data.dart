import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'cats.dart';

const cream = Color(0xFFFFF7EF), sand = Color(0xFFFFFFFF), ink = Color(0xFF4A3440);
const pink = Color(0xFFFFB3CB), blue = Color(0xFFA9DCFF), yellow = Color(0xFFFFE066);
const green = Color(0xFFB5E878), purple = Color(0xFFD3BCFF), orange = Color(0xFFFFB870);

const cats = <String, (IconData, Color)>{
  'Makan': (Icons.restaurant, Color(0xFFFF9F45)),
  'Transport': (Icons.two_wheeler, Color(0xFF8C93FF)),
  'Jajan': (Icons.icecream, Color(0xFFFF7FB0)),
  'Kopi': (Icons.coffee, Color(0xFFC99A6B)),
  'Beli barang': (Icons.shopping_bag, Color(0xFF3FD0B6)),
  'Fashion': (Icons.checkroom, Color(0xFFC58BFF)),
  'Lain-lain': (Icons.more_horiz, Color(0xFF5BC0FF)),
};

/// 1500000 -> 1.500.000 (maksimal 12 digit)
String ribuan(String s) {
  var d = s.replaceAll(RegExp(r'\D'), '');
  if (d.isEmpty) return '';
  if (d.length > 12) d = d.substring(0, 12);
  return NumberFormat.decimalPattern('id_ID').format(int.parse(d));
}

String rp(num v) => NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(v);
String tgl(DateTime d, [String f = 'd MMM y, HH:mm']) => DateFormat(f, 'id_ID').format(d);
CollectionReference<Map<String, dynamic>> col() =>
    FirebaseFirestore.instance.collection('users/${FirebaseAuth.instance.currentUser!.uid}/tx');

class Tx {
  final String id, type, cat, note; // type: out, in, debt
  final int amount;
  final DateTime date;
  final bool paid;
  Tx(this.id, Map<String, dynamic> m)
      : type = m['type'],
        cat = m['cat'] ?? '',
        note = m['note'] ?? '',
        amount = m['amount'],
        date = (m['date'] as Timestamp).toDate(),
        paid = m['paid'] ?? false;
  static Tx from(QueryDocumentSnapshot<Map<String, dynamic>> d) => Tx(d.id, d.data());
  String get group => cats.containsKey(cat) ? cat : 'Lain-lain';
}

int total(Iterable<Tx> l, String type) => l.where((t) => t.type == type).fold(0, (a, t) => a + t.amount);

void showForm(BuildContext context, String type, [Tx? t]) => showModalBottomSheet(
    context: context, isScrollControlled: true, backgroundColor: cream, builder: (_) => TxForm(type, t));

class TxForm extends StatefulWidget {
  final String type;
  final Tx? tx;
  const TxForm(this.type, this.tx, {super.key});
  @override
  State<TxForm> createState() => _TxFormState();
}

class _TxFormState extends State<TxForm> {
  late final amount = TextEditingController(text: ribuan('${widget.tx?.amount ?? ''}'));
  late final note = TextEditingController(text: widget.tx?.note);
  late String cat = widget.tx?.group ?? 'Makan';
  late final other = TextEditingController(text: cat == 'Lain-lain' ? widget.tx?.cat : '');

  void save() {
    final n = int.tryParse(amount.text.replaceAll('.', '')) ?? 0;
    if (n <= 0) return;
    final custom = other.text.trim();
    // tanpa await: saat offline data tetap tersimpan lalu disinkronkan
    col().doc(widget.tx?.id).set({
      'type': widget.type,
      'amount': n,
      'cat': widget.type != 'out' ? '' : (cat == 'Lain-lain' && custom.isNotEmpty ? custom : cat),
      'note': note.text.trim(),
      'date': Timestamp.fromDate(widget.tx?.date ?? DateTime.now()),
      'paid': widget.tx?.paid ?? false,
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final label = {'out': 'Pengeluaran', 'in': 'Pemasukan', 'debt': 'Utang'}[widget.type];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('$label, ${tgl(widget.tx?.date ?? DateTime.now())}'),
        TextField(
          controller: amount,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            TextInputFormatter.withFunction((_, baru) {
              final t = ribuan(baru.text);
              return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
            }),
          ],
          style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w600),
          decoration: const InputDecoration(prefixText: 'Rp ', hintText: '0'),
        ),
        const SizedBox(height: 8),
        FilledButton.tonal(
          onPressed: () {
            final t = ribuan('${amount.text}000');
            amount.value = TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
          },
          child: const Text('+ 000', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        ),
        if (widget.type == 'out') ...[
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: [
            for (final c in cats.entries)
              ChoiceChip(
                avatar: CatIcon(c.key, size: 30),
                label: Text(c.key),
                selected: cat == c.key,
                selectedColor: c.value.$2,
                backgroundColor: c.value.$2.withValues(alpha: .15),
                side: BorderSide(color: c.value.$2, width: 1.5),
                shape: const StadiumBorder(),
                showCheckmark: false,
                onSelected: (_) => setState(() => cat = c.key),
              ),
          ]),
          if (cat == 'Lain-lain') TextField(controller: other, decoration: const InputDecoration(labelText: 'Kebutuhan lain')),
        ],
        TextField(
          controller: note,
          decoration: InputDecoration(labelText: {'out': 'Alasan', 'in': 'Sumber', 'debt': 'Utang ke siapa / untuk apa'}[widget.type]),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: save, child: Text('Simpan ${label!.toLowerCase()}')),
      ]),
    );
  }
}
