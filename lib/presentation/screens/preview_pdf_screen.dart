import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:printing/printing.dart';

import 'package:logbook/data/models/logbook_entry.dart';
import 'package:logbook/data/models/user_profile.dart';
import 'package:logbook/services/pdf_service.dart';

/// A screen that renders a live preview of the generated logbook PDF.
///
/// Uses the `printing` package's [PdfPreview] widget to display the PDF and
/// provides a share/download action in the AppBar.
class PreviewPdfScreen extends StatefulWidget {
  /// The user profile data used for the PDF header.
  final UserProfile profile;

  /// The list of logbook entries to render in the PDF.
  final List<LogbookEntry> entries;

  const PreviewPdfScreen({
    super.key,
    required this.profile,
    required this.entries,
  });

  @override
  State<PreviewPdfScreen> createState() => _PreviewPdfScreenState();
}

class _PreviewPdfScreenState extends State<PreviewPdfScreen>
    with SingleTickerProviderStateMixin {
  final PdfService _pdfService = PdfService();

  /// Cached PDF bytes so we don't regenerate on every rebuild.
  Future<Uint8List>? _pdfFuture;

  // Animation
  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _pdfFuture = _generatePdf();

    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Future<Uint8List> _generatePdf() {
    return _pdfService.generateLogbookPdf(
      profile: widget.profile,
      entries: widget.entries,
    );
  }

  /// Shares or prints the PDF using the system dialog.
  Future<void> _sharePdf() async {
    try {
      final bytes = await _pdfFuture;
      if (bytes == null) return;
      await Printing.sharePdf(bytes: bytes, filename: 'logbook_kkn.pdf');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membagikan PDF: $e',
              style: GoogleFonts.inter(color: Colors.white)),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: AppBar(
              backgroundColor: Colors.white.withOpacity(0.05),
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white70, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                'Preview Logbook',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              centerTitle: true,
              actions: [
                IconButton(
                  tooltip: 'Bagikan / Unduh',
                  icon: const Icon(Icons.share_rounded,
                      color: Color(0xFF00E5FF), size: 22),
                  onPressed: _sharePdf,
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: FutureBuilder<Uint8List>(
            future: _pdfFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildLoadingState();
              }
              if (snapshot.hasError) {
                return _buildErrorState(snapshot.error.toString());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return _buildErrorState('PDF kosong atau gagal dibuat.');
              }

              return PdfPreview(
                build: (_) async => snapshot.data!,
                canChangeOrientation: false,
                canChangePageFormat: false,
                canDebug: false,
                pdfFileName: 'logbook_kkn.pdf',
                loadingWidget: _buildLoadingIndicator(),
                scrollViewDecoration: const BoxDecoration(
                  color: Color(0xFF0A0E21),
                ),
                actions: const [],
              );
            },
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Loading / Error states
  // ---------------------------------------------------------------------------
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildLoadingIndicator(),
          const SizedBox(height: 20),
          Text(
            'Generating PDF…',
            style: GoogleFonts.inter(color: Colors.white54, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return SizedBox(
      width: 40,
      height: 40,
      child: CircularProgressIndicator(
        strokeWidth: 3,
        valueColor: AlwaysStoppedAnimation<Color>(
          const Color(0xFF00BFA6).withOpacity(0.8),
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: Colors.redAccent, size: 48),
            const SizedBox(height: 16),
            Text(
              'Terjadi Kesalahan',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: GoogleFonts.inter(color: Colors.white54, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () {
                setState(() {
                  _pdfFuture = _generatePdf();
                });
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF00BFA6)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Coba Lagi',
                style:
                    GoogleFonts.inter(color: const Color(0xFF00BFA6)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
