import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'demo_data.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

double _n(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '').trim()) ?? 0;

Widget _num(TextEditingController c, String label, VoidCallback onChanged) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        onChanged: (_) => onChanged(),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
        textDirection: TextDirection.ltr,
        decoration: InputDecoration(labelText: label),
      ),
    );

Widget _karats(int v, ValueChanged<int> f) => Wrap(spacing: 6, children: [
      for (final k in [24, 22, 21, 18, 14]) Pill('$k', on: v == k, onTap: () => f(k)),
    ]);

/// حاسبة زكاة الذهب: النصاب 85 غرام ذهب صافي (عيار 24) والنسبة 2.5٪.
class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});
  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  final w = {24: TextEditingController(), 21: TextEditingController(), 18: TextEditingController()};

  @override
  void dispose() {
    for (final c in w.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p24 = Store.i.avgGram(24);
    final pure = w.entries.fold<double>(0, (a, e) => a + _n(e.value) * e.key / 24);
    final due = pure >= 85;
    final zakat = due ? pure * p24 * 0.025 : 0.0;
    return Scaffold(
      appBar: AppBar(title: const Text('حاسبة الزكاة')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('اكتب وزن ذهبك لكل عيار (بالغرام):', style: TextStyle(color: C.label, fontSize: 13)),
        const SizedBox(height: 12),
        for (final e in w.entries) _num(e.value, 'عيار ${e.key}', () => setState(() {})),
        CardBox(
          child: Column(children: [
            KV('الذهب الصافي (عيار 24)', '${pure.toStringAsFixed(2)} غ'),
            KV('النصاب', '85 غ صافي'),
            KV('سعر غرام 24 (متوسط)', money(p24)),
            KV(due ? 'الزكاة الواجبة (2.5٪)' : 'ما وصلت النصاب', due ? '${money(zakat)} $kCurrency' : '—',
                bold: true, last: true),
          ]),
        ),
        const SizedBox(height: 10),
        const Text('حسب الرأي الشائع (نصاب 85 غرام صافي مع مرور سنة). للتأكد بحالتك راجع مختص.',
            style: TextStyle(color: C.label, fontSize: 12, height: 1.6)),
      ]),
    );
  }
}

/// حاسبة القطعة: الوزن × (سعر الغرام + المصنعية).
class PieceCalcScreen extends StatefulWidget {
  const PieceCalcScreen({super.key});
  @override
  State<PieceCalcScreen> createState() => _PieceCalcScreenState();
}

class _PieceCalcScreenState extends State<PieceCalcScreen> {
  int karat = 21;
  final weight = TextEditingController();
  final making = TextEditingController();
  late final gram = TextEditingController(text: Store.i.avgGram(21).round().toString());

  @override
  void dispose() {
    weight.dispose();
    making.dispose();
    gram.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = _n(weight) * (_n(gram) + _n(making));
    return Scaffold(
      appBar: AppBar(title: const Text('حاسبة القطعة')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _karats(karat, (k) {
          final avg = Store.i.avgGram(k);
          setState(() {
            karat = k;
            gram.text = (avg > 0 ? avg : Store.i.avgGram(24) * k / 24).round().toString();
          });
        }),
        const SizedBox(height: 12),
        _num(weight, 'الوزن (غ)', () => setState(() {})),
        _num(gram, 'سعر الغرام', () => setState(() {})),
        _num(making, 'المصنعية للغرام', () => setState(() {})),
        CardBox(
          child: Column(children: [
            KV('الدهب', money(_n(weight) * _n(gram))),
            KV('المصنعية', money(_n(weight) * _n(making))),
            KV('السعر التقريبي', '${money(total)} $kCurrency', bold: true, last: true),
          ]),
        ),
        const SizedBox(height: 10),
        const Text('تقريبي. السعر النهائي حسب المحل.', style: TextStyle(color: C.label, fontSize: 12)),
      ]),
    );
  }
}

/// تحويل الوزن بين العيارات: الوزن × العيار الأصلي ÷ العيار الجديد.
class KaratScreen extends StatefulWidget {
  const KaratScreen({super.key});
  @override
  State<KaratScreen> createState() => _KaratScreenState();
}

class _KaratScreenState extends State<KaratScreen> {
  int from = 18, to = 21;
  final w = TextEditingController();

  @override
  void dispose() {
    w.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final out = _n(w) * from / to;
    return Scaffold(
      appBar: AppBar(title: const Text('تحويل عيارات')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _num(w, 'الوزن (غ)', () => setState(() {})),
        const Text('من عيار', style: TextStyle(fontSize: 12)),
        const SizedBox(height: 6),
        _karats(from, (k) => setState(() => from = k)),
        const SizedBox(height: 12),
        const Text('لعيار', style: TextStyle(fontSize: 12)),
        const SizedBox(height: 6),
        _karats(to, (k) => setState(() => to = k)),
        const SizedBox(height: 14),
        CardBox(
          child: KV('${grams(_n(w))}غ عيار $from =', '${out.toStringAsFixed(2)} غ عيار $to', bold: true, last: true),
        ),
      ]),
    );
  }
}
