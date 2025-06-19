import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:user_repository/user_repository.dart';

/// ------------------------------------------------------------
/// Écran « Messages » : liste de toutes les conversations.
/// ------------------------------------------------------------
class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final chatRepo = ChatRepository();
    return Scaffold(
      appBar: _buildAppBar(context),
      body: StreamBuilder<List<ConversationSummary>>(
        stream: chatRepo.myConversations(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final conversations = snapshot.data ?? const [];
          if (conversations.isEmpty) {
            return _buildEmptyState(context);
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: conversations.length,
            separatorBuilder: (_, __) => const Divider(indent: 72, height: 0),
            itemBuilder: (context, index) {
              final summary = conversations[index];
              return _ConversationTile(
                key: ValueKey(summary.chatId),
                summary: summary,
              );
            },
          );
        },
      ),
    );
  }

  /// ------------------- Widgets utilitaires -------------------
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      automaticallyImplyLeading: false,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.of(context).pop(),
      ),
      centerTitle: true,
      title: Text(
        'Messages',
        style: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Text(
        'Aucune conversation pour le moment',
        style: GoogleFonts.poppins(fontSize: 16),
      ),
    );
  }
}

/// ----------------------------------------------------------------
/// Tile affichant un résumé de conversation (avatar + nom + aperçu)
/// ----------------------------------------------------------------
class _ConversationTile extends StatelessWidget {
  final ConversationSummary summary;
  const _ConversationTile({Key? key, required this.summary}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ⚡️ On écoute en direct le document utilisateur pour réagir aux changements
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream:
          FirebaseFirestore.instance
              .collection('users')
              .doc(summary.otherUid)
              .snapshots(),
      builder: (context, snap) {
        // Valeurs par défaut (fallback) si le doc n'existe pas/plus
        String displayName = summary.otherUid;
        Widget avatar = _initialsAvatar(displayName);

        if (snap.hasData && snap.data!.data() != null) {
          final data = snap.data!.data()!;
          displayName = data['name'] as String? ?? displayName;
          final pics = data['pictures'] as List?;
          if (pics != null && pics.isNotEmpty) {
            avatar = CircleAvatar(
              backgroundImage: NetworkImage(pics.first as String),
              radius: 28,
            );
          }
        }

        return ListTile(
          leading: avatar,
          title: Text(
            displayName,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            summary.lastMessage,
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(
            _formatTime(summary.updatedAt),
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          onTap:
              () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ChatScreen(chatId: summary.chatId),
                ),
              ),
        );
      },
    );
  }

  /// Avatar avec les initiales (fallback)
  Widget _initialsAvatar(String name) {
    return CircleAvatar(
      radius: 28,
      child: Text(
        name.substring(0, 2).toUpperCase(),
        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
      ),
    );
  }

  /// Formate la date comme dans iOS/WhatsApp : HH:mm, Hier, ou dd/MM/yyyy
  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) {
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1) {
      return 'Hier';
    }
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }
}

/// --------------------------------------
/// Écran « Chat » (détails d’une conversation)
/// --------------------------------------
class ChatScreen extends StatefulWidget {
  final String chatId;
  const ChatScreen({super.key, required this.chatId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  late final ChatRepository _chatRepo;

  @override
  void initState() {
    super.initState();
    _chatRepo = ChatRepository();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      appBar: _chatAppBar(context),
      body: Column(
        children: [
          // ----------------------- Liste de messages -----------------------
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _chatRepo.messagesStream(widget.chatId),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final msgs = snap.data!;
                if (msgs.isEmpty) {
                  return Center(
                    child: Text(
                      'Aucun message pour le moment',
                      style: GoogleFonts.poppins(fontSize: 14),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  reverse: true, // Les plus récents en bas
                  itemCount: msgs.length,
                  itemBuilder: (context, index) {
                    final msg = msgs[msgs.length - 1 - index];
                    final isMe = msg['sender'] == currentUid;
                    return _MessageBubble(
                      text: msg['text'] as String,
                      isMe: isMe,
                    );
                  },
                );
              },
            ),
          ),

          // ----------------------- Zone de saisie -----------------------
          SafeArea(
            minimum: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Message…',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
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
                  backgroundColor: Theme.of(context).primaryColor,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _chatAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      iconTheme: IconThemeData(color: Theme.of(context).primaryColor),
      title: Text(
        'Discussion',
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _chatRepo.sendMessage(widget.chatId, text);
    _controller.clear();
    _scrollController.animateTo(
      0, // se replace en bas
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }
}

/// ---------------------------------------------
/// Bulle de message (bleu clair pour tous, alignée)
/// ---------------------------------------------
class _MessageBubble extends StatelessWidget {
  final String text;
  final bool isMe;
  const _MessageBubble({required this.text, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final align = isMe ? Alignment.centerRight : Alignment.centerLeft;
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(20),
      topRight: const Radius.circular(20),
      bottomLeft: isMe ? const Radius.circular(20) : Radius.zero,
      bottomRight: isMe ? Radius.zero : const Radius.circular(20),
    );

    return Align(
      alignment: align,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFC9E7F9),
          borderRadius: radius,
        ),
        child: Text(text, style: GoogleFonts.poppins(fontSize: 15)),
      ),
    );
  }
}
