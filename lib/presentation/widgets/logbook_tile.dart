import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:logbook/data/models/logbook_entry.dart';
import 'package:logbook/presentation/widgets/glassmorphic_card.dart';

/// A premium list tile for displaying a single [LogbookEntry].
///
/// Features:
/// - Circular gradient badge showing the entry number.
/// - Truncated kegiatan (activity) title.
/// - Formatted date subtitle (dd MMM yyyy).
/// - Trailing thumbnail when an attachment image exists.
/// - Swipe-to-delete via [Dismissible].
/// - Staggered slide+fade appear animation driven by [animationIndex].
class LogbookTile extends StatefulWidget {
  /// The logbook entry to display.
  final LogbookEntry entry;

  /// 1-based display number shown in the gradient badge.
  final int entryNumber;

  /// Called when the tile is tapped (typically for editing).
  final VoidCallback? onTap;

  /// Called after the user swipes to dismiss (delete).
  final VoidCallback? onDismissed;

  /// Index used to stagger the appear animation. Higher indices slide in later.
  final int animationIndex;

  const LogbookTile({
    super.key,
    required this.entry,
    required this.entryNumber,
    this.onTap,
    this.onDismissed,
    this.animationIndex = 0,
  });

  @override
  State<LogbookTile> createState() => _LogbookTileState();
}

class _LogbookTileState extends State<LogbookTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    // Stagger the animation start based on the index.
    Future.delayed(Duration(milliseconds: 80 * widget.animationIndex), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Formats the entry date as `dd MMM yyyy`.
  String _formattedDate() {
    try {
      return DateFormat('dd MMM yyyy', 'id_ID').format(widget.entry.tanggal);
    } catch (_) {
      return widget.entry.tanggal.toIso8601String();
    }
  }

  /// Builds the circular gradient badge that displays the entry number.
  Widget _buildNumberBadge() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF00BFA6), Color(0xFF00E5FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00BFA6).withOpacity(0.4),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        '${widget.entryNumber}',
        style: GoogleFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  /// Builds a small rounded thumbnail from the lampiran path.
  Widget _buildTrailing() {
    final path = widget.entry.lampiranPath;
    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          File(path),
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          cacheWidth: 150, // CRITICAL FOR PERFORMANCE: prevent loading 10MB image into RAM just for a 48px thumbnail
          errorBuilder: (_, __, ___) => _buildTrailingIcon(),
        ),
      );
    }
    return _buildTrailingIcon();
  }

  Widget _buildTrailingIcon() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.chevron_right_rounded,
        color: Colors.white54,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Dismissible(
          key: ValueKey(widget.entry.id),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => widget.onDismissed?.call(),
          confirmDismiss: (_) async {
            return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: const Color(0xFF1A1F36),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: Text(
                  'Hapus Kegiatan?',
                  style: GoogleFonts.outfit(color: Colors.white),
                ),
                content: Text(
                  'Kegiatan ini akan dihapus secara permanen.',
                  style: GoogleFonts.inter(color: Colors.white70),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(
                      'Batal',
                      style: GoogleFonts.inter(color: Colors.white54),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(
                      'Hapus',
                      style: GoogleFonts.inter(color: Colors.redAccent),
                    ),
                  ),
                ],
              ),
            );
          },
          background: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Colors.transparent, Color(0xFFFF1744)],
              ),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const Icon(Icons.delete_outline_rounded,
                color: Colors.white, size: 28),
          ),
          child: GlassmorphicCard(
            useBlur: false, // CRITICAL FOR PERFORMANCE: BackdropFilter kills scrolling FPS
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(20),
              splashColor: Colors.white10,
              highlightColor: Colors.white.withOpacity(0.03),
              child: Row(
                children: [
                  _buildNumberBadge(),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.entry.kegiatan,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formattedDate(),
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  _buildTrailing(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
