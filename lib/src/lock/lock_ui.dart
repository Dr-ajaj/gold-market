import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets.dart';
import 'app_lock.dart';
import 'lock_store.dart';
import 'web_lock.dart';
import '../l10n.dart';

/// One lock controller for the whole app (device-local; nothing goes to a server).
final appLock = AppLockController(
  store: kIsWeb ? WebLockStore() : FileLockStore(),
  biometric: kIsWeb ? WebPasskeyBiometric() : LocalAuthBiometric(),
);

/// Shows the lock screen over [child] while the app is locked.
class LockGate extends StatefulWidget {
  const LockGate({super.key, required this.child, AppLockController? controller}) : _c = controller;
  final Widget child;
  final AppLockController? _c;
  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> with WidgetsBindingObserver {
  AppLockController get _c => widget._c ?? appLock;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!_c.ready) _c.init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _c.onLifecycle(state);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _c,
        builder: (context, _) => Stack(children: [
          widget.child,
          if (_c.ready && _c.locked) Positioned.fill(child: LockScreen(controller: _c)),
        ]),
      );
}

class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.controller});
  final AppLockController controller;
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  int _err = 0;
  AppLockController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    // On the web the browser only shows Face ID after a tap, so wait for one there.
    if (_c.config.biometric && !kIsWeb) WidgetsBinding.instance.addPostFrameCallback((_) => _bio());
  }

  Future<void> _bio() => _c.unlockWithBiometric();

  Future<void> _pin(String p) async {
    if (!await _c.unlockWithPin(p) && mounted) setState(() => _err++);
  }

  @override
  Widget build(BuildContext context) {
    final cfg = _c.config;
    final bioLabel = cfg.face ? 'Face ID' : tr('البصمة');
    return Material(
      color: C.bg,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.lock_outline, color: C.gold, size: 40),
              const SizedBox(height: 10),
              Text(tr('التطبيق مقفل'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 20),
              if (cfg.pin)
                PinPad(onComplete: _pin, errorTick: _err, onBiometric: cfg.biometric ? _bio : null, biometricLabel: bioLabel)
              else
                SizedBox(
                  width: 260,
                  child: GoldButton(tr('الفتح باستخدام {0}', [bioLabel]),
                      icon: cfg.face ? Icons.face_outlined : Icons.fingerprint, onPressed: _bio),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// 4 dots + number pad. Bump [errorTick] to clear after a wrong PIN.
class PinPad extends StatefulWidget {
  const PinPad({super.key, required this.onComplete, this.errorTick = 0, this.onBiometric, this.biometricLabel});
  final ValueChanged<String> onComplete;
  final int errorTick;
  final VoidCallback? onBiometric;
  final String? biometricLabel;
  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _buf = '';

  @override
  void didUpdateWidget(PinPad old) {
    super.didUpdateWidget(old);
    if (old.errorTick != widget.errorTick) setState(() => _buf = '');
  }

  void _tap(String d) {
    if (_buf.length >= 4) return;
    setState(() => _buf += d);
    if (_buf.length == 4) {
      final pin = _buf;
      Future.delayed(const Duration(milliseconds: 120), () {
        if (mounted) widget.onComplete(pin);
      });
    }
  }

  Widget _key(String label, VoidCallback? onTap, {bool text = false}) => SizedBox(
        width: 68,
        height: 68,
        child: onTap == null
            ? null
            : GestureDetector(
                key: ValueKey('pin_$label'),
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Container(
                  alignment: Alignment.center,
                  decoration: text
                      ? null
                      : BoxDecoration(shape: BoxShape.circle, color: C.card, border: Border.all(color: C.edge)),
                  child: Text(label,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: text ? 13 : 26, color: text ? C.gold : C.text)),
                ),
              ),
      );

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < 4; i++)
            Container(
              width: 14,
              height: 14,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < _buf.length ? C.gold : null,
                border: Border.all(color: widget.errorTick > 0 && _buf.isEmpty ? C.danger : C.gold),
              ),
            ),
        ]),
        const SizedBox(height: 22),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(children: [
            for (final r in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  for (final d in r) Padding(padding: const EdgeInsets.symmetric(horizontal: 11), child: _key(d, () => _tap(d))),
                ]),
              ),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  child: _key(widget.biometricLabel ?? '', widget.onBiometric, text: true)),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 11), child: _key('0', () => _tap('0'))),
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  child: _key('⌫', _buf.isEmpty ? null : () => setState(() => _buf = _buf.substring(0, _buf.length - 1)),
                      text: true)),
            ]),
          ]),
        ),
      ]);
}

/// الأمان: Face ID / البصمة (حسب الجهاز) و PIN.
class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key, AppLockController? controller}) : _c = controller;
  final AppLockController? _c;

  @override
  Widget build(BuildContext context) {
    final lock = _c ?? appLock;
    return Scaffold(
      appBar: AppBar(title: Text(tr('الأمان'))),
      body: ListenableBuilder(
        listenable: lock,
        builder: (context, _) {
          final cfg = lock.config;
          final hasFace = lock.available.contains(BiometricKind.face);
          final hasFinger = lock.available.contains(BiometricKind.fingerprint);
          Future<void> bio(BiometricKind k, bool on) async {
            final ok = await lock.setBiometric(k, on);
            if (context.mounted) toast(context, !ok ? tr('لم يتم التحقق ولم يُفعّل القفل') : (on ? tr('تم التشغيل ✓') : tr('تم الإيقاف')));
          }

          Future<void> pin(bool on) async {
            if (on) {
              final p = await showModalBottomSheet<String>(context: context, builder: (_) => const _NewPinSheet());
              if (p == null) return;
              await lock.setPin(p);
            } else {
              await lock.disablePin();
            }
            if (context.mounted) toast(context, on ? tr('تم التشغيل ✓') : tr('تم الإيقاف'));
          }

          Widget sw(Key k, IconData ic, String t, String sub, bool v, ValueChanged<bool> f) => Container(
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: C.edge))),
                child: Row(children: [
                  Icon(ic, color: C.gold, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t, style: const TextStyle(fontSize: 14)),
                      Text(sub, style: TextStyle(color: C.label, fontSize: 12)),
                    ]),
                  ),
                  Switch(key: k, value: v, onChanged: f),
                ]),
              );

          return ListView(padding: const EdgeInsets.all(16), children: [
            CardBox(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(children: [
                if (hasFace || cfg.face)
                  sw(const ValueKey('lockFace'), Icons.face_outlined, 'Face ID', tr('فتح التطبيق بالوجه'), cfg.face,
                      (v) => bio(BiometricKind.face, v)),
                if (hasFinger || cfg.finger)
                  sw(const ValueKey('lockFinger'), Icons.fingerprint, tr('بصمة الإصبع'), tr('فتح التطبيق بالبصمة'), cfg.finger,
                      (v) => bio(BiometricKind.fingerprint, v)),
                sw(const ValueKey('lockPin'), Icons.dialpad, tr('رمز PIN'), tr('4 أرقام'), cfg.pin, pin),
              ]),
            ),
            const SizedBox(height: 14),
            GoldButton(tr('تجربة شاشة القفل الآن'), onPressed: cfg.any ? lock.lockNow : null),
            const SizedBox(height: 10),
            Text(tr('يُقفل التطبيق تلقائيًا بعد بقائه {0} ثانية في الخلفية.', [lock.relockAfter.inSeconds]),
                textAlign: TextAlign.center, style: TextStyle(color: C.label, fontSize: 12)),
          ]);
        },
      ),
    );
  }
}

class _NewPinSheet extends StatefulWidget {
  const _NewPinSheet();
  @override
  State<_NewPinSheet> createState() => _NewPinSheetState();
}

class _NewPinSheetState extends State<_NewPinSheet> {
  String? _first;
  int _err = 0;

  void _done(String p) {
    if (_first == null) {
      setState(() => _first = p);
    } else if (_first == p) {
      Navigator.pop(context, p);
    } else {
      setState(() {
        _first = null;
        _err++;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_first == null ? (_err > 0 ? tr('الرمزان غير متطابقين، أعد المحاولة') : tr('اختر رمزًا من 4 أرقام')) : tr('أعد إدخال الرمز للتأكيد'),
              style: TextStyle(fontWeight: FontWeight.w700, color: _err > 0 && _first == null ? C.danger : C.text)),
          const SizedBox(height: 16),
          PinPad(key: ValueKey(_first == null), onComplete: _done, errorTick: _err),
        ]),
      );
}
