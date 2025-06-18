import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ---------------------------------------------------------------------------
/// 1) Modèle Conversation + données factices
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
/// 2) Couleurs et styles communs
/// ---------------------------------------------------------------------------
const kPrimaryBlue = Color(0xFF1D4596);
const kLightBlue   = Color(0xFFCFE6F7);

TextStyle _poppins(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = Colors.black,
}) =>
    GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);

/// ---------------------------------------------------------------------------
/// 3) Écran « Messages » (liste de conversations)
/// ---------------------------------------------------------------------------
class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ═══════════════════  APP BAR  ═══════════════════
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,          // on définit le leading nous-mêmes
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: kPrimaryBlue,
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: kLightBlue,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            'Messages',
            style: _poppins(20, weight: FontWeight.w600, color: kPrimaryBlue),
          ),
        ),
      ),

      // ═══════════════════  LISTE  ═══════════════════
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
              style: _poppins(16, weight: FontWeight.w600),
            ),
            subtitle: Text(
              conv.lastMessage,
              style: _poppins(14, color: Colors.grey[700]!),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  conv.time,
                  style: _poppins(
                    12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                if (conv.unread > 0) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: kPrimaryBlue,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      conv.unread.toString(),
                      style: _poppins(12, color: Colors.white),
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
/// 4) Écran « Chat » (détails d’une conversation)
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

  /// Couleur unique pour les bulles
  static const Color bubbleColor = Color(0xFFC9E7F9);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ────────── APP BAR ──────────
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: kPrimaryBlue),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(widget.contact.avatarUrl),
            ),
            const SizedBox(width: 12),
            Text(
              widget.contact.name,
              style: _poppins(18, weight: FontWeight.w600, color: kPrimaryBlue),
            ),
          ],
        ),
      ),

      // ────────── BODY ──────────
      body: Column(
        children: [
          // ----- liste de messages -----
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              reverse: true,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[_messages.length - 1 - index];
                final align =
                    msg.senderMe ? Alignment.centerRight : Alignment.centerLeft;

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
                      color: bubbleColor,
                      borderRadius: radius,
                    ),
                    child: Text(
                      msg.text,
                      style: _poppins(15),
                    ),
                  ),
                );
              },
            ),
          ),

          // ----- barre de saisie -----
          SafeArea(
            minimum:
                const EdgeInsets.only(left: 12, right: 12, bottom: 12, top: 4),
            child: Row(
              children: [
                Flexible(
                  child: TextField(
                    controller: _controller,
                    style: _poppins(15),
                    decoration: InputDecoration(
                      hintText: 'Message…',
                      hintStyle: _poppins(15, color: Colors.grey),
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
                  backgroundColor: kPrimaryBlue,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_upward_rounded,
                        color: Colors.white),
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
/// 5) Modèle interne pour chaque message
/// ---------------------------------------------------------------------------
class _Message {
  final bool senderMe;
  final String text;
  _Message({required this.senderMe, required this.text});
}
