import 'package:material_ui/material_ui.dart';

import 'store.dart';
import 'theme.dart';
import 'l10n.dart';

const _ranges = <double?>[1, 2, 5, 10, null];

String rangeLabel(double? r) => r == null ? tr('كل المدينة') : tr('ضمن {0} كم', [r.toInt()]);

/// اختيار الدولة والمدينة ومدى المتاجر القريبة.
void pickLocation(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => ListenableBuilder(
        listenable: Store.i,
        builder: (context, _) {
          final st = Store.i;
          Widget chip(String t, bool on, VoidCallback tap) => ChoiceChip(
                label: Text(t),
                selected: on,
                showCheckmark: false,
                shape: const StadiumBorder(),
                selectedColor: C.brand,
                labelStyle: TextStyle(fontFamily: kFont, fontSize: 17, color: on ? C.onBrand : C.text),
                onSelected: (_) => tap(),
              );
          Widget head(String t) => Padding(
                padding: const EdgeInsets.only(bottom: 10, top: 6),
                child: Text(t, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              );
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              head(tr('الدولة')),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final c in countries) chip(c.name, c == st.country, () => st.setCountry(c)),
              ]),
              const SizedBox(height: 10),
              head(tr('المدينة')),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final c in st.cities) chip(tr(c), c == st.city, () => st.setCity(c)),
              ]),
              const SizedBox(height: 10),
              head(tr('المدى')),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final r in _ranges) chip(rangeLabel(r), r == st.range, () => st.setRange(r)),
              ]),
            ]),
          );
        },
      ),
    );
