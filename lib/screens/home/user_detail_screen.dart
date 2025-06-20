import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:user_repository/user_repository.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});
  final MyUser user;

  static const _chipBg      = Color(0xFFCFE6F7);
  static const _primaryBlue = Color(0xFF1D4596);

  @override
  Widget build(BuildContext context) {
    final images   = user.pictures.cast<String>();
    final prompts  = user.prompts ?? <ProfilePrompt>[];
    final secondaryImages =
        images.length <= 1 ? <String>[] : images.sublist(1);

    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context),
      body: CustomScrollView(
        slivers: [
          _buildHero(images),
          SliverToBoxAdapter(child: _buildBody(context, secondaryImages, prompts)),
        ],
      ),
    );
  }

  /* ---------------- helpers UI ---------------- */

  PreferredSizeWidget _buildAppBar(BuildContext ctx) => AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 56,
        leading: IconButton(
          splashRadius: 24,
          icon: const Icon(Icons.arrow_back, size: 24, color: _primaryBlue),
          onPressed: () => Navigator.pop(ctx),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          decoration: BoxDecoration(
            color: _chipBg,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text('Profil',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 20,
                color: _primaryBlue,
              )),
        ),
      );

  SliverToBoxAdapter _buildHero(List<String> images) => SliverToBoxAdapter(
        child: SizedBox(
          height: 0.55 * WidgetsBinding.instance.window.physicalSize.height /
              WidgetsBinding.instance.window.devicePixelRatio,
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
      );

  Widget _buildBody(
      BuildContext ctx, List<String> secondaryImages, List<ProfilePrompt> prompts) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        /* ----------- Infos générales ----------- */
        Text('${user.name}, ${user.age}',
            style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w600)),
        const SizedBox(height: 24),
        _InfoRow(label: 'Genre',       value: user.gender),
        _InfoRow(label: 'Orientation', value: user.sexualOrientation),
        _InfoRow(label: 'Recherche',   value: user.relationGoal),
        _InfoRow(label: 'Université',  value: user.university),
        _InfoRow(label: 'Région',      value: user.region),

        /* ----------- Autres photos ----------- */
        if (secondaryImages.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            'Découvre ${user.name} sous tous ses angles',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (ctx, constraints) {
              final double spacing = 8;
              final itemWidth =
                  (constraints.maxWidth - 2 * spacing) / 3; // 3 colonnes
              final itemHeight = itemWidth * 16 / 9;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: secondaryImages
                    .map(
                      (url) => ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: itemWidth,
                          height: itemHeight,
                          color: Colors.grey.shade200,
                          child: Image.network(url, fit: BoxFit.cover),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],

        /* ----------- Prompts ----------- */
        if (prompts.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text('À propos de moi',
              style: GoogleFonts.poppins(
                  fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          for (final p in prompts)
            _Prompt(question: p.question, answer: p.answer),
        ],
      ]),
    );
  }
}

/* ---------------- mini-widgets ---------------- */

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
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
        Expanded(child: Text(value!, style: GoogleFonts.poppins(fontSize: 18))),
      ]),
    );
  }
}

class _Prompt extends StatelessWidget {
  const _Prompt({required this.question, required this.answer});
  final String question;
  final String answer;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(question,
              style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600)),
          if (answer.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(answer,
                style: GoogleFonts.poppins(fontSize: 18, color: Colors.black87)),
          ],
        ]),
      );
}
