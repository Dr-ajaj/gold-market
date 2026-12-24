import 'package:material_ui/material_ui.dart';

import 'item_screen.dart';
import 'l10n.dart';
import 'models.dart';
import 'moderation.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

/// محادثة مع متجر (تجربة). إذا فُتحت من قطعة تكون القطعة جاهزة للإرسال.
class ChatScreen extends StatefulWidget {
  final Shop shop;
  final Item? item;
  const ChatScreen(this.shop, {super.key, this.item});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _text = TextEditingController();
  late Item? _item = widget.item;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_text.text.trim().isEmpty && _item == null) return;
    if (!await ensureTerms(context) || !mounted) return;
    final t = _text.text.trim();
    Store.i.sendMessage(widget.shop.id, text: t.isEmpty ? null : t, item: _item);
    _text.clear();
    setState(() => _item = null);
  }

  Widget _piece(Item x) => CardBox(
        padding: const EdgeInsets.all(8),
        onTap: () => go(context, ItemScreen(x)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(x.photo, width: 52, height: 52, fit: BoxFit.cover)),
          const SizedBox(width: 10),
          Flexible(child: Text(x.name, style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.shop.name), actions: [
          IconButton(
              tooltip: tr('المزيد'), onPressed: () => showModeration(context, widget.shop), icon: const Icon(Icons.more_horiz)),
        ]),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: Store.i,
            builder: (context, _) {
              final msgs = Store.i.chats[widget.shop.id] ?? const <ChatMsg>[];
              return Column(children: [
                Expanded(
                  child: ListView(padding: const EdgeInsets.all(16), children: [
                    for (final m in msgs)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            if (m.item != null) _piece(m.item!),
                            if (m.text != null)
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration:
                                    BoxDecoration(color: C.gold, borderRadius: BorderRadius.circular(18)),
                                child: Text(m.text!, style: TextStyle(color: C.onGold)),
                              ),
                          ]),
                        ),
                      ),
                  ]),
                ),
                if (Store.i.blockedShops.contains(widget.shop.id))
                  Padding(padding: const EdgeInsets.all(16), child: Text(tr('حظرت هذا المتجر'), style: TextStyle(color: C.label)))
                else ...[
                Text(tr('تجربة: لا تُرسل الرسائل فعليًا'), style: TextStyle(color: C.label, fontSize: 11)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (_item != null) ...[_piece(_item!), const SizedBox(height: 8)],
                    Row(children: [
                      Expanded(
                        child: TextField(
                          controller: _text,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(hintText: tr('اكتب سؤالك')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: tr('إرسال'),
                        onPressed: _send,
                        style: IconButton.styleFrom(backgroundColor: C.gold, foregroundColor: C.onGold),
                        icon: const Icon(Icons.send_rounded, size: 20),
                      ),
                    ]),
                  ]),
                ),
                ],
              ]);
            },
          ),
        ),
      );
}

/// قائمة المحادثات (من «حسابي»).
class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('رسائلي'))),
        body: ListenableBuilder(
          listenable: Store.i,
          builder: (context, _) {
            final ids = Store.i.chats.keys.toList();
            if (ids.isEmpty) {
              return Center(child: Text(tr('لا توجد رسائل بعد'), style: TextStyle(color: C.label)));
            }
            return ListView(padding: const EdgeInsets.all(16), children: [
              for (final id in ids)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CardBox(
                    onTap: () => go(context, ChatScreen(Store.i.shop(id))),
                    child: Row(children: [
                      ShopLogo(Store.i.shop(id)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(Store.i.shop(id).name, style: const TextStyle(fontWeight: FontWeight.w700))),
                    ]),
                  ),
                ),
            ]);
          },
        ),
      );
}
