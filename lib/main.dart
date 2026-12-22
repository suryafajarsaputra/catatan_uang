import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';
import 'cats.dart';
import 'data.dart';
import 'pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('id_ID');
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: ink, primary: ink, surface: cream),
      scaffoldBackgroundColor: cream,
      textTheme: GoogleFonts.fredokaTextTheme().apply(bodyColor: ink, displayColor: ink),
    ),
    home: StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (_, s) => s.data == null ? const Login() : const Shell(),
    ),
  ));
}

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final email = TextEditingController(), pass = TextEditingController();
  bool loading = false, lihat = false;
  String pesan = '';

  Future<void> go(bool daftar) async {
    FocusScope.of(context).unfocus();
    final e = email.text.trim(), p = pass.text;
    final salah = !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)
        ? 'Email harus lengkap, contoh: nama@gmail.com'
        : (p.length < 6 ? 'Password minimal 6 karakter' : '');
    setState(() => pesan = salah);
    if (salah.isNotEmpty) return;
    setState(() => loading = true);
    try {
      final a = FirebaseAuth.instance;
      await (daftar
              ? a.createUserWithEmailAndPassword(email: e, password: p)
              : a.signInWithEmailAndPassword(email: e, password: p))
          .timeout(const Duration(seconds: 30));
    } catch (err) {
      if (mounted) setState(() => pesan = '$err');
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const SizedBox(height: 40),
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Cat(blue, style: 1), Cat(orange, size: 120, style: 3), Cat(pink, style: 2)]),
            Center(child: Text('Catatan Uang Meong', style: GoogleFonts.chewy(fontSize: 32, color: ink))),
            TextField(controller: email, keyboardType: TextInputType.emailAddress, autocorrect: false, decoration: const InputDecoration(labelText: 'Email')),
            TextField(
              controller: pass,
              obscureText: !lihat,
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(onPressed: () => setState(() => lihat = !lihat), icon: const Icon(Icons.visibility)),
              ),
            ),
            const SizedBox(height: 12),
            Text(pesan, style: const TextStyle(color: Colors.red)),
            if (loading) const LinearProgressIndicator(),
            const SizedBox(height: 12),
            FilledButton(onPressed: loading ? null : () => go(false), child: const Text('Masuk')),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: loading ? null : () => go(true), child: const Text('Daftar akun baru')),
          ]),
        ),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int i = 0;
  final stream = col().orderBy('date', descending: true).snapshots();

  Widget nav(int n, IconData icon, String label) => InkWell(
        onTap: () => setState(() => i = n),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Cat([yellow, blue, green, purple][n], size: i == n ? 36 : 28, style: n, mood: n == 3 ? 3 : 0),
          Text(label, style: TextStyle(fontSize: 11, color: i == n ? pink : Colors.white)),
        ]),
      );

  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, s) {
          final all = s.data?.docs.map(Tx.from).toList() ?? [];
          return Scaffold(
            body: SafeArea(
              child: !s.hasData
                  ? Center(child: s.hasError ? Text('${s.error}') : const CircularProgressIndicator())
                  : [Home(all), History(all), Report(all), Debts(all)][i],
            ),
            bottomNavigationBar: SafeArea(
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(40)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  nav(0, Icons.home_outlined, 'Beranda'),
                  nav(1, Icons.receipt_long_outlined, 'Riwayat'),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: pink, foregroundColor: ink, minimumSize: const Size(120, 60)),
                    onPressed: () => showForm(context, 'out'),
                    icon: const Cat(Colors.white, size: 36, style: 3),
                    label: const Text('Keluar'),
                  ),
                  nav(2, Icons.donut_large_outlined, 'Laporan'),
                  nav(3, Icons.handshake_outlined, 'Utang'),
                ]),
              ),
            ),
          );
        },
      );
}
