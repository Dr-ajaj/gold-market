import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'store.dart';
import 'theme.dart';
import 'widgets.dart';
import 'l10n.dart';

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
      appBar: AppBar(title: Text(tr('حاسبة الزكاة'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(tr('أدخل وزن الذهب الذي تملكه من كل عيار (بالغرام):'), style: TextStyle(color: C.label, fontSize: 13)),
        const SizedBox(height: 12),
        for (final e in w.entries) _num(e.value, tr('عيار {0}', [e.key]), () => setState(() {})),
        CardBox(
          child: Column(children: [
            KV(tr('الذهب الصافي (عيار 24)'), tr('{0} غ', [pure.toStringAsFixed(2)])),
            KV(tr('الحد الأدنى لوجوب الزكاة'), tr('85 غ')),
            KV(tr('متوسط سعر غرام عيار 24'), '${money(cur(p24))} $kCurrency'),
            KV(due ? tr('الزكاة الواجبة (2.5٪)') : tr('لا زكاة: الوزن أقل من 85 غ'), due ? '${money(cur(zakat))} $kCurrency' : '—',
                bold: true, last: true),
          ]),
        ),
        const SizedBox(height: 10),
        Text(tr('تجب الزكاة إذا بلغ ذهبك 85 غرامًا من الذهب الصافي (عيار 24) ومرّت عليه سنة هجرية كاملة، ومقدارها 2.5٪ من قيمته. هذا حساب تقريبي وفق الرأي الشائع، ويُرجى مراجعة مختص للتأكد من حالتك.'),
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
  late final gram = TextEditingController(text: moneyRaw(cur(Store.i.avgGram(21))));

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
      appBar: AppBar(title: Text(tr('حاسبة القطعة'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _karats(karat, (k) {
          final avg = Store.i.avgGram(k);
          setState(() {
            karat = k;
            gram.text = moneyRaw(cur(avg > 0 ? avg : Store.i.avgGram(24) * k / 24));
          });
        }),
        const SizedBox(height: 12),
        _num(weight, tr('الوزن (غ)'), () => setState(() {})),
        _num(gram, tr('سعر الغرام'), () => setState(() {})),
        _num(making, tr('المصنعية للغرام'), () => setState(() {})),
        CardBox(
          child: Column(children: [
            KV(tr('الذهب'), money(_n(weight) * _n(gram))),
            KV(tr('المصنعية'), money(_n(weight) * _n(making))),
            KV(tr('السعر التقريبي'), '${money(total)} $kCurrency', bold: true, last: true),
          ]),
        ),
        const SizedBox(height: 10),
        Text(tr('حساب تقريبي. السعر النهائي يحدده المتجر.'), style: TextStyle(color: C.label, fontSize: 12)),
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
      appBar: AppBar(title: Text(tr('تحويل العيارات'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _num(w, tr('الوزن (غ)'), () => setState(() {})),
        Text(tr('من عيار'), style: TextStyle(fontSize: 12)),
        const SizedBox(height: 6),
        _karats(from, (k) => setState(() => from = k)),
        const SizedBox(height: 12),
        Text(tr('إلى عيار'), style: TextStyle(fontSize: 12)),
        const SizedBox(height: 6),
        _karats(to, (k) => setState(() => to = k)),
        const SizedBox(height: 14),
        CardBox(
          child: KV(tr('{0}غ عيار {1} =', [grams(_n(w)), from]), tr('{0} غ عيار {1}', [out.toStringAsFixed(2), to]), bold: true, last: true),
        ),
      ]),
    );
  }
}
