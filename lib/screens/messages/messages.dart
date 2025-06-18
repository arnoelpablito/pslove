import 'package:flutter/material.dart';

/// ---------------------------------------------------------------------------
/// 1) Modèle de conversation et données factices
/// ---------------------------------------------------------------------------
class Conversation {
  final String name;
  final String lastMessage;
  final String time;
  final int unread;
  final String avatarUrl;

  const Conversation({
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.unread,
    required this.avatarUrl,
  });
}

const _conversations = <Conversation>[
  Conversation(
    name: 'Alice',
    lastMessage: 'On se voit demain ? 🤗',
    time: '15:42',
    unread: 2,
    avatarUrl: 'https://i.pravatar.cc/150?img=5',
  ),
  Conversation(
    name: 'Bob',
    lastMessage: 'Parfait, à tout à l’heure !',
    time: '14:10',
    unread: 0,
    avatarUrl: 'https://i.pravatar.cc/150?img=3',
  ),
  Conversation(
    name: 'Claire',
    lastMessage: 'Merci pour les photos 😍',
    time: 'Hier',
    unread: 1,
    avatarUrl: 'https://i.pravatar.cc/150?img=32',
  ),
];

/// ---------------------------------------------------------------------------
/// 2) Écran « Messages » (liste de conversations)
/// ---------------------------------------------------------------------------
class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _conversations.length,
        separatorBuilder: (_, __) => const Divider(indent: 72, height: 0),
        itemBuilder: (context, index) {
          final conv = _conversations[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundImage: NetworkImage(conv.avatarUrl),
              radius: 28,
            ),
            title: Text(
              conv.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              conv.lastMessage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  conv.time,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                if (conv.unread > 0) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      conv.unread.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ChatScreen(contact: conv),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// 3) Écran « Chat » (détails d’une conversation)
/// ---------------------------------------------------------------------------
class ChatScreen extends StatefulWidget {
  final Conversation contact;
  const ChatScreen({super.key, required this.contact});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();

  /// Messages fictifs
  final List<_Message> _messages = [
    _Message(senderMe: false, text: 'Salut ! 🎉'),
    _Message(senderMe: true, text: 'Hello, comment ça va ?'),
    _Message(senderMe: false, text: 'Très bien et toi ?'),
  ];

  /// ➜ Nouvelle couleur unique pour toutes les bulles
  static const Color bubbleColor = Color(0xFFC9E7F9);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(widget.contact.avatarUrl),
            ),
            const SizedBox(width: 12),
            Text(widget.contact.name),
          ],
        ),
      ),
      body: Column(
        children: [
          /// -----------------------------------------------------------------
          /// Liste de messages
          /// -----------------------------------------------------------------
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              reverse: true, // affiche depuis le bas
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[_messages.length - 1 - index];

                final align = msg.senderMe
                    ? Alignment.centerRight
                    : Alignment.centerLeft;

                /// On applique la même teinte aux deux côtés
                const color = bubbleColor;

                final radius = BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft:
                      msg.senderMe ? const Radius.circular(20) : Radius.zero,
                  bottomRight:
                      msg.senderMe ? Radius.zero : const Radius.circular(20),
                );

                return Align(
                  alignment: align,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.7,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: radius,
                    ),
                    child: Text(
                      msg.text,
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                );
              },
            ),
          ),

          /// -----------------------------------------------------------------
          /// Barre de saisie
          /// -----------------------------------------------------------------
          SafeArea(
            minimum:
                const EdgeInsets.only(left: 12, right: 12, bottom: 12, top: 4),
            child: Row(
              children: [
                Flexible(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Message…',
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surfaceVariant,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: IconButton(
                    // Remplace cette ligne…
                    // icon: const Icon(Icons.send, color: Colors.white),
                    // …par celle-ci ↓
                    icon: const Icon(Icons.arrow_upward_rounded, color: Colors.white),
                    onPressed: () {
                      final text = _controller.text.trim();
                      if (text.isEmpty) return;
                      setState(() {
                        _messages.add(_Message(senderMe: true, text: text));
                      });
                      _controller.clear();
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// 4) Modèle interne pour chaque message
/// ---------------------------------------------------------------------------
class _Message {
  final bool senderMe;
  final String text;
  _Message({required this.senderMe, required this.text});
}
