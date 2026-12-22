import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data.dart';

/// Kucing gambar sendiri: tanpa file aset, tajam di semua layar.
class Cat extends StatelessWidget {
  final Color color;
  final double size;
  final bool sad;
  final int style, mood; // mood: 0 biasa, 1 nangis, 2 kaget, 3 sinis
  const Cat(this.color, {super.key, this.size = 80, this.sad = false, this.style = 0, this.mood = 0});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _CatPainter(color, sad, style, mood));
}

class _CatPainter extends CustomPainter {
  final Color color;
  final bool sad;
  final int style, mood;
  _CatPainter(this.color, this.sad, this.style, this.mood);

  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 100);
    final fill = Paint()..color = color;
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final head = Path.combine(
      PathOperation.union,
      Path()..addOval(const Rect.fromLTWH(8, 22, 84, 72)),
      Path()
        ..addPolygon(const [Offset(12, 50), Offset(18, 6), Offset(46, 27)], true)
        ..addPolygon(const [Offset(88, 50), Offset(82, 6), Offset(54, 27)], true),
    );
    c.drawPath(head, fill);
    c.save();
    c.clipPath(head);
    final corak = Paint()..color = const Color(0x55784A32);
    if (style % 3 == 1) {
      for (final x in [36.0, 47.0, 58.0]) {
        c.drawRRect(RRect.fromLTRBR(x, 20, x + 6, 42, const Radius.circular(3)), corak);
      }
    } else if (style % 3 == 2) {
      c.drawCircle(const Offset(76, 36), 24, corak);
    }
    c.drawOval(const Rect.fromLTWH(28, 60, 44, 34), Paint()..color = const Color(0x88FFFFFF));
    c.restore();
    c.drawPath(head, line);
    for (final x in [33.0, 67.0]) {
      final mata = style % 4;
      if (!sad && (mata == 1 || (mata == 2 && x > 50))) {
        c.drawArc(Rect.fromCircle(center: Offset(x, 58), radius: 8), 3.34, 2.74, false, line);
      } else {
        final r = mata == 3 ? 10.0 : 7.5;
        c.drawCircle(Offset(x, 55), r, Paint()..color = ink);
        c.drawCircle(Offset(x + 3, 52), 3, Paint()..color = Colors.white);
        if (mata == 3) c.drawCircle(Offset(x - 3, 59), 2, Paint()..color = Colors.white);
      }
      c.drawOval(Rect.fromCenter(center: Offset(x < 50 ? 22 : 78, 69), width: 13, height: 7), Paint()..color = const Color(0x66FF5C8A));
    }
    c.drawCircle(const Offset(50, 65), 3, Paint()..color = const Color(0xFFFF5C8A));
    final mouth = Path();
    if (sad) {
      mouth
        ..moveTo(42, 79)
        ..quadraticBezierTo(50, 70, 58, 79);
    } else {
      mouth
        ..moveTo(41, 72)
        ..quadraticBezierTo(46, 79, 50, 70)
        ..quadraticBezierTo(54, 79, 59, 72);
    }
    if (mood == 2) {
      c.drawOval(const Rect.fromLTWH(42, 70, 16, 19), Paint()..color = ink);
      c.drawOval(const Rect.fromLTWH(45, 80, 10, 7), Paint()..color = const Color(0xFFFF7FA5));
    } else {
      c.drawPath(mouth, line);
    }
    if (mood == 1) {
      for (final x in [27.0, 66.0]) {
        c.drawRRect(RRect.fromLTRBR(x, 62, x + 8, 91, const Radius.circular(4)), Paint()..color = const Color(0xCC6EC6FF));
      }
    }
    if (mood == 3) {
      for (final x in [33.0, 67.0]) {
        c.drawRect(Rect.fromLTWH(x - 11, 43, 22, 11), fill);
        c.drawLine(Offset(x - 11, 54), Offset(x + 11, 54), line);
      }
    }
    for (final y in [62.0, 72.0]) {
      c.drawLine(Offset(2, y - 2), Offset(17, y), line);
      c.drawLine(Offset(98, y - 2), Offset(83, y), line);
    }
  }

  @override
  bool shouldRepaint(_CatPainter old) => old.color != color || old.sad != sad || old.style != style || old.mood != mood;
}

const _foto = {
  'Makan': 'pizza', 'Transport': 'joget', 'Jajan': 'kentang', 'Kopi': 'nguap', 'Beli barang': 'jempol',
  'Fashion': 'kacamata', 'Lain-lain': 'kaget', 'Masuk': 'hamster', 'Utang': 'nangis',
};

class Foto extends StatelessWidget {
  final String nama;
  final double size;
  const Foto(this.nama, this.size, {super.key});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * .3),
        child: Image.asset('assets/meme/$nama.png', width: size, height: size, fit: BoxFit.contain),
      );
}

/// Kucing khusus tiap kategori, dengan lencana ikon.
class CatIcon extends StatelessWidget {
  final String name;
  final double size;
  const CatIcon(this.name, {super.key, this.size = 48});
  @override
  Widget build(BuildContext context) {
    final (icon, color) = info(name);
    return SizedBox.square(
      dimension: size,
      child: Stack(children: [
        Foto(_foto[name] ?? 'bulat', size),
        Positioned(right: 0, bottom: 0, child: CircleAvatar(radius: size * .19, backgroundColor: ink, child: Icon(icon, size: size * .25, color: Colors.white))),
      ]),
    );
  }
}

(IconData, Color) info(String name) =>
    cats[name] ?? (name == 'Masuk' ? (Icons.savings, green) : (Icons.handshake, purple));

const _ekspresi = [('Senang', 0), ('Nangis', 1), ('Kaget', 2), ('Sinis', 3)];

/// Menampilkan gambar di assets/meme; kalau kosong, pakai kucing gambar sendiri.
class Meme extends StatelessWidget {
  const Meme({super.key});
  @override
  Widget build(BuildContext context) => FutureBuilder<List<String>>(
        future: AssetManifest.loadFromAssetBundle(rootBundle).then((m) => m
            .listAssets()
            .where((a) => a.startsWith('assets/meme/') && RegExp(r'\.(png|jpe?g|webp|gif)$', caseSensitive: false).hasMatch(a))
            .toList()),
        builder: (_, s) {
          final files = s.data ?? [];
          final warna = [orange, blue, pink, green, purple, yellow];
          return SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: files.isEmpty ? 12 : files.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) => files.isEmpty
                  ? Column(children: [
                      Cat(warna[i % 6], size: 96, style: i, mood: _ekspresi[i % 4].$2),
                      Text(_ekspresi[i % 4].$1),
                    ])
                  : ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset(files[i], width: 120, fit: BoxFit.contain)),
            ),
          );
        },
      );
}

Widget kosong(String teks) => Padding(
      padding: const EdgeInsets.all(32),
      child: Column(children: [const Foto('imut', 110), const SizedBox(height: 8), Text(teks, textAlign: TextAlign.center)]),
    );
