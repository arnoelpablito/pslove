import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart';
import 'package:pslove/blocs/likes/like_bloc.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});
  final MyUser user;

  static const _chipBg = Color(0xFFCFE6F7);
  static const _primaryBlue = Color(0xFF1D4596);
  static const _heartBg = _chipBg;
  static const _heartFill = Color(0xFFCB2626);

  @override
  Widget build(BuildContext context) {
    final images = user.pictures.cast<String>();
    final qaLines = user.description
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 56,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 24, color: _primaryBlue),
          splashRadius: 24,
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        centerTitle: false,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          decoration: BoxDecoration(
              color: _chipBg, borderRadius: BorderRadius.circular(24)),
          child: Text('Profil',
              style: GoogleFonts.poppins(
                  color: _primaryBlue,
                  fontSize: 20,
                  fontWeight: FontWeight.w600)),
        ),
      ),
      floatingActionButton: CircleAvatar(
        radius: 28,
        backgroundColor: _heartBg,
        child: IconButton(
          icon: const Icon(Icons.favorite, color: _heartFill, size: 32),
          onPressed: () {
            context.read<LikeBloc>().add(SendLikePressed(user.userId));
            Navigator.pop(context);
          },
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.55,
              child: PageView.builder(
                itemCount: images.isEmpty ? 1 : images.length,
                itemBuilder: (_, i) => Image.network(
                  images.isEmpty
                      ? 'https://placehold.co/600x800?text=No+Image'
                      : images[i],
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${user.name}, ${user.age}',
                        style: GoogleFonts.poppins(
                            fontSize: 28, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 24),
                    _InfoRow(label: 'Genre', value: user.gender),
                    _InfoRow(label: 'Orientation', value: user.sexualOrientation),
                    _InfoRow(label: 'Recherche', value: user.relationGoal),
                    _InfoRow(label: 'Université', value: user.university),
                    _InfoRow(label: 'Région', value: user.region),
                    const SizedBox(height: 24),
                    // Titre section « À propos de moi »
                    Text('À propos de moi',
                        style: GoogleFonts.poppins(
                            fontSize: 22, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 16),
                    ...qaLines.map((l) => _Prompt(line: l)),
                  ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$label : ',
            style: GoogleFonts.poppins(
                fontSize: 18, fontWeight: FontWeight.w600)),
        Expanded(child: Text(value!, style: GoogleFonts.poppins(fontSize: 18))),
      ]),
    );
  }
}

class _Prompt extends StatelessWidget {
  const _Prompt({required this.line});
  final String line;

  @override
  Widget build(BuildContext context) {
    final parts = line.split(':');
    final question = parts.first.trim();
    final answer =
        parts.length > 1 ? parts.sublist(1).join(':').trim() : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child:
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(question,
            style: GoogleFonts.poppins(
                fontSize: 20, fontWeight: FontWeight.w600)),
        if (answer.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(answer,
              style: GoogleFonts.poppins(
                  fontSize: 18, color: Colors.black87)),
        ],
      ]),
    );
  }
}
