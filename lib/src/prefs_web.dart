import 'dart:js_interop';

// نفس أداة التخزين المحلي المعرّفة في web/passkey.js.
@JS('shopPasskey.get')
external String _get(String k);
@JS('shopPasskey.set')
external void _set(String k, String v);

Future<String?> readPrefs() async {
  try {
    final v = _get('first_run');
    return v.isEmpty ? null : v;
  } catch (_) {
    return null;
  }
}

Future<void> writePrefs(String json) async {
  try {
    _set('first_run', json);
  } catch (_) {}
}
