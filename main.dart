import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const TakaApp());

const green = Color(0xFF17804F);
const mint = Color(0xFFE6F5EC);

String bn(String s) =>
    s.replaceAllMapped(RegExp(r'\d'), (m) => '০১২৩৪৫৬৭৮৯'[int.parse(m[0]!)]);

/// Indian grouping: 12,34,567
String money(int v) {
  var s = '$v';
  if (s.length > 3) {
    var head = s.substring(0, s.length - 3);
    final tail = s.substring(s.length - 3);
    head = head.replaceAllMapped(
        RegExp(r'\B(?=(\d{2})+$)'), (m) => ',');
    s = '$head,$tail';
  }
  return '৳${bn(s)}';
}

class TakaApp extends StatelessWidget {
  const TakaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'টাকা গণনা',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: green),
          scaffoldBackgroundColor: Colors.white,
        ),
        home: const Home(),
      );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  static const all = [1000, 500, 200, 100, 50, 20, 10, 5, 2, 1];
  final fields = {for (final n in all) n: TextEditingController()};
  bool bigOnly = false;

  List<int> get notes => bigOnly ? all.sublist(0, 5) : all;
  int count(int n) => int.tryParse(fields[n]!.text) ?? 0;
  int get total => notes.fold(0, (a, n) => a + n * count(n));
  int get pieces => notes.fold(0, (a, n) => a + count(n));

  void clear() => setState(() {
        for (final c in fields.values) {
          c.clear();
        }
      });

  @override
  void dispose() {
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Widget row(int n) => Padding(
        key: ValueKey(n),
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Container(
            width: 84,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: mint, borderRadius: BorderRadius.circular(12)),
            child: Text(money(n),
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: green)),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 90,
            child: TextField(
              controller: fields[n],
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              textAlign: TextAlign.center,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              decoration: InputDecoration(
                hintText: 'কয়টা',
                isDense: true,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(money(n * count(n)),
                  style: const TextStyle(fontSize: 17)),
            ),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Row(children: [
            Image.asset('branding/logo.png', width: 36, height: 36),
            const SizedBox(width: 10),
            const Text('টাকা গণনা',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ]),
          actions: [
            TextButton(onPressed: clear, child: const Text('মুছুন')),
          ],
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('সব নোট')),
                ButtonSegment(value: true, label: Text('বড় নোট')),
              ],
              selected: {bigOnly},
              onSelectionChanged: (s) => setState(() => bigOnly = s.first),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: [for (final n in notes) row(n)]),
            ),
          ),
          Container(
            width: double.infinity,
            color: green,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(children: [
                  Text('মোট নোট: ${bn('$pieces')}টি',
                      style: const TextStyle(color: Colors.white70)),
                  FittedBox(
                    child: Text(money(total),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800)),
                  ),
                ]),
              ),
            ),
          ),
        ]),
      );
}
