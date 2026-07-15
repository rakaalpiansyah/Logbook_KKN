import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:logbook/data/models/logbook_entry.dart';
import 'package:logbook/data/models/user_profile.dart';
import 'package:logbook/data/repositories/logbook_repository.dart';
import 'package:logbook/presentation/screens/entry_form_screen.dart';
import 'package:logbook/presentation/screens/preview_pdf_screen.dart';
import 'package:logbook/presentation/screens/profile_form_screen.dart';
import 'package:logbook/presentation/widgets/empty_state.dart';
import 'package:logbook/presentation/widgets/glassmorphic_card.dart';
import 'package:logbook/presentation/widgets/logbook_tile.dart';
import 'package:logbook/services/logbook_service.dart';

/// The main dashboard of the Logbook KKN app.
///
/// Displays the user's profile summary, a list of logbook entries, and
/// provides access to PDF preview, entry creation, and profile editing.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  // ---------------------------------------------------------------------------
  // Services (instantiated directly — no DI framework)
  // ---------------------------------------------------------------------------
  final LogbookService _logbookService = LogbookService(LogbookRepository());
  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------
  UserProfile? _profile;
  List<LogbookEntry> _entries = [];
  bool _isLoading = true;

  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------
  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _loadData();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Data loading
  // ---------------------------------------------------------------------------
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final profile = _logbookService.getProfile();
      final entries = _logbookService.getAllEntries();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _entries = entries;
        _isLoading = false;
      });
      _fadeController.forward(from: 0);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnackBar('Gagal memuat data: $e');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: const Color(0xFF1A1F36),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Navigation helpers
  // ---------------------------------------------------------------------------
  Future<void> _navigateToProfileForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileFormScreen(existingProfile: _profile),
      ),
    );
    _loadData();
  }

  Future<void> _navigateToEntryForm([LogbookEntry? entry]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EntryFormScreen(existingEntry: entry),
      ),
    );
    _loadData();
  }

  Future<void> _navigateToPreview() async {
    if (_profile == null || _entries.isEmpty) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PreviewPdfScreen(
          profile: _profile!,
          entries: _entries,
        ),
      ),
    );
  }

  Future<void> _deleteEntry(LogbookEntry entry) async {
    try {
      await _logbookService.deleteEntry(entry.id);
      _loadData();
      _showSnackBar('Kegiatan berhasil dihapus');
    } catch (e) {
      _showSnackBar('Gagal menghapus: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00BFA6)))
          : FadeTransition(
              opacity: _fadeAnimation,
              child: RefreshIndicator(
                color: const Color(0xFF00BFA6),
                backgroundColor: const Color(0xFF1A1F36),
                onRefresh: _loadData,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    // Spacing below AppBar
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: MediaQuery.of(context).padding.top + kToolbarHeight + 12,
                      ),
                    ),

                    // Profile card
                    SliverToBoxAdapter(child: _buildProfileSection()),

                    // PDF preview button
                    SliverToBoxAdapter(child: _buildPreviewButton()),

                    // Entry list or empty state
                    if (_entries.isEmpty)
                      const SliverFill(child: EmptyState())
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final entry = _entries[index];
                            return LogbookTile(
                              entry: entry,
                              entryNumber: index + 1,
                              animationIndex: index,
                              onTap: () => _navigateToEntryForm(entry),
                              onDismissed: () => _deleteEntry(entry),
                            );
                          },
                          childCount: _entries.length,
                        ),
                      ),

                    // Bottom padding
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ),
              ),
            ),
      floatingActionButton: _buildFAB(),
    );
  }

  // ---------------------------------------------------------------------------
  // AppBar
  // ---------------------------------------------------------------------------
  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: AppBar(
            backgroundColor: Colors.white.withOpacity(0.05),
            elevation: 0,
            centerTitle: false,
            title: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00BFA6), Color(0xFF00E5FF)],
                    ),
                  ),
                  child: const Icon(Icons.menu_book_rounded,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                Text(
                  'Logbook KKN',
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Profil',
                icon: const Icon(Icons.person_outline_rounded,
                    color: Colors.white70),
                onPressed: _navigateToProfileForm,
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Profile section
  // ---------------------------------------------------------------------------
  Widget _buildProfileSection() {
    if (_profile != null) {
      return _buildProfileCard();
    }
    return _buildProfilePrompt();
  }

  Widget _buildProfileCard() {
    return GlassmorphicCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(18),
      child: InkWell(
        onTap: _navigateToProfileForm,
        borderRadius: BorderRadius.circular(20),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF00BFA6), Color(0xFF00E5FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00BFA6).withOpacity(0.35),
                    blurRadius: 16,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                (_profile!.nama.isNotEmpty)
                    ? _profile!.nama[0].toUpperCase()
                    : '?',
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _profile!.nama,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _profile!.nim,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.white54,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 14, color: Color(0xFF00E5FF)),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          _profile!.lokasiKkn,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.white38,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.edit_outlined, color: Colors.white24, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilePrompt() {
    return GlassmorphicCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Icon(Icons.person_add_alt_1_rounded,
              size: 40, color: const Color(0xFF00E5FF).withOpacity(0.7)),
          const SizedBox(height: 12),
          Text(
            'Lengkapi Profil Anda',
            style: GoogleFonts.outfit(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Profil diperlukan untuk membuat laporan logbook.',
            style: GoogleFonts.inter(fontSize: 13, color: Colors.white54),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _navigateToProfileForm,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
              ).copyWith(
                backgroundColor:
                    WidgetStateProperty.all(Colors.transparent),
              ),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00BFA6), Color(0xFF00E5FF)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'Isi Profil',
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Preview button
  // ---------------------------------------------------------------------------
  Widget _buildPreviewButton() {
    final enabled = _profile != null && _entries.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: enabled ? _navigateToPreview : null,
          icon: const Icon(Icons.picture_as_pdf_rounded, size: 20),
          label: Text(
            'Preview PDF',
            style: GoogleFonts.outfit(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: enabled
                ? Colors.white.withOpacity(0.08)
                : Colors.white.withOpacity(0.03),
            disabledForegroundColor: Colors.white24,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: enabled
                    ? const Color(0xFF00BFA6).withOpacity(0.4)
                    : Colors.white.withOpacity(0.06),
              ),
            ),
            elevation: 0,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // FAB
  // ---------------------------------------------------------------------------
  Widget _buildFAB() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFF00BFA6), Color(0xFF00E5FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00BFA6).withOpacity(0.45),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: FloatingActionButton(
        heroTag: 'add_entry',
        backgroundColor: Colors.transparent,
        elevation: 0,
        onPressed: () => _navigateToEntryForm(),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
      ),
    );
  }
}

/// A sliver that takes all remaining space to centre its child.
class SliverFill extends StatelessWidget {
  final Widget child;
  const SliverFill({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: child,
    );
  }
}
