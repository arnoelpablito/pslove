import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:user_repository/user_repository.dart';

/// ------------------------------------------------------------
/// Écran « Messages » : liste de toutes les conversations.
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
    final primary = Theme.of(context).primaryColor;
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        toolbarHeight: 56,
        title: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                icon: Icon(Icons.arrow_back, color: primary, size: 22),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFD0E8FF),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Text(
                'Messages',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
            ),
          ],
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
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(summary.otherUid)
          .snapshots(),
      builder: (context, snap) {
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
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ChatScreen(
                chatId: summary.chatId,
                otherUid: summary.otherUid,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _initialsAvatar(String name) {
    return CircleAvatar(
      radius: 28,
      child: Text(
        name.substring(0, 2).toUpperCase(),
        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
      ),
    );
  }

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
/// Écran « Chat » (détails d’une conversation)
/// --------------------------------------
class ChatScreen extends StatefulWidget {
  final String chatId;
  final String otherUid;
  const ChatScreen({
    super.key,
    required this.chatId,
    required this.otherUid,
  });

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
                  reverse: true,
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
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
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
    final primary = Theme.of(context).primaryColor;
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(widget.otherUid)
            .snapshots(),
        builder: (context, snap) {
          String title = widget.otherUid;
          if (snap.hasData && snap.data!.data() != null) {
            final data = snap.data!.data()!;
            title = data['name'] as String? ?? title;
          }
          return AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            iconTheme: IconThemeData(color: primary),
            title: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: primary,
              ),
            ),
          );
        },
      ),
    );
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _chatRepo.sendMessage(widget.chatId, text);
    _controller.clear();
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }
}

/// ---------------------------------------------
/// Bulle de message :
/// - Bleu clair pour les messages envoyés (isMe = true)
/// - Blanc pour les messages reçus (isMe = false)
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
          color: isMe ? const Color(0xFFC9E7F9) : Colors.white,
          borderRadius: radius,
        ),
        child: Text(
          text,
          style: GoogleFonts.poppins(fontSize: 15),
        ),
      ),
    );
  }
}
