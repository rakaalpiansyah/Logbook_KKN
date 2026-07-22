import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:logbook/data/models/user_profile.dart';
import 'package:logbook/data/repositories/logbook_repository.dart';
import 'package:logbook/presentation/widgets/glassmorphic_card.dart';
import 'package:logbook/services/logbook_service.dart';

/// A form screen for creating or editing the user's [UserProfile].
///
/// Pass an [existingProfile] to enter edit mode — all fields will be
/// pre-populated. When no profile is passed the form starts blank (create
/// mode).
class ProfileFormScreen extends StatefulWidget {
  /// If non-null the form pre-fills with this profile's data.
  final UserProfile? existingProfile;

  const ProfileFormScreen({super.key, this.existingProfile});

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen>
    with SingleTickerProviderStateMixin {
  // ---------------------------------------------------------------------------
  // Service
  // ---------------------------------------------------------------------------
  final LogbookService _logbookService = LogbookService(LogbookRepository());

  // ---------------------------------------------------------------------------
  // Form
  // ---------------------------------------------------------------------------
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _namaCtrl;
  late final TextEditingController _nimCtrl;
  late final TextEditingController _kelompokCtrl;
  late final TextEditingController _fakultasCtrl;
  late final TextEditingController _prodiCtrl;
  late final TextEditingController _lokasiCtrl;
  late final TextEditingController _dosenCtrl;
  late final TextEditingController _nipDplCtrl;
  late final TextEditingController _dusunCtrl;
  late final TextEditingController _desaCtrl;
  late final TextEditingController _kecamatanCtrl;
  late final TextEditingController _namaKetuaCtrl;
  late final TextEditingController _nimKetuaCtrl;

  bool _isSaving = false;

  // Animation
  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------
  @override
  void initState() {
    super.initState();

    final p = widget.existingProfile;
    _namaCtrl = TextEditingController(text: p?.nama ?? '');
    _nimCtrl = TextEditingController(text: p?.nim ?? '');
    _kelompokCtrl = TextEditingController(text: p?.kelompok ?? '');
    _fakultasCtrl = TextEditingController(text: p?.fakultas ?? '');
    _prodiCtrl = TextEditingController(text: p?.programStudi ?? '');
    _lokasiCtrl = TextEditingController(text: p?.lokasiKkn ?? '');
    _dosenCtrl = TextEditingController(text: p?.dosenPembimbing ?? '');
    _nipDplCtrl = TextEditingController(text: p?.nipDpl ?? '');
    _dusunCtrl = TextEditingController(text: p?.dusunRtRw ?? '');
    _desaCtrl = TextEditingController(text: p?.desa ?? '');
    _kecamatanCtrl = TextEditingController(text: p?.kecamatan ?? '');
    _namaKetuaCtrl = TextEditingController(text: p?.namaKetua ?? '');
    _nimKetuaCtrl = TextEditingController(text: p?.nimKetua ?? '');

    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));

    _animCtrl.forward();
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nimCtrl.dispose();
    _kelompokCtrl.dispose();
    _fakultasCtrl.dispose();
    _prodiCtrl.dispose();
    _lokasiCtrl.dispose();
    _dosenCtrl.dispose();
    _nipDplCtrl.dispose();
    _dusunCtrl.dispose();
    _desaCtrl.dispose();
    _kecamatanCtrl.dispose();
    _namaKetuaCtrl.dispose();
    _nimKetuaCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Save
  // ---------------------------------------------------------------------------
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      await _logbookService.saveProfile(
        nama: _namaCtrl.text.trim(),
        nim: _nimCtrl.text.trim(),
        kelompok: _kelompokCtrl.text.trim(),
        fakultas: _fakultasCtrl.text.trim(),
        programStudi: _prodiCtrl.text.trim(),
        lokasiKkn: _lokasiCtrl.text.trim(),
        dosenPembimbing: _dosenCtrl.text.trim(),
        dusunRtRw: _dusunCtrl.text.trim(),
        desa: _desaCtrl.text.trim(),
        kecamatan: _kecamatanCtrl.text.trim(),
        namaKetua: _namaKetuaCtrl.text.trim(),
        nimKetua: _nimKetuaCtrl.text.trim(),
        nipDpl: _nipDplCtrl.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Profil berhasil disimpan',
              style: GoogleFonts.inter(color: Colors.white)),
          backgroundColor: const Color(0xFF00BFA6),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan: $e',
              style: GoogleFonts.inter(color: Colors.white)),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingProfile != null;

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
                isEdit ? 'Edit Profil' : 'Buat Profil',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              centerTitle: true,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildField(
                      controller: _namaCtrl,
                      label: 'Nama Lengkap',
                      icon: Icons.person_outline_rounded,
                      textCapitalization: TextCapitalization.words,
                    ),
                    _buildField(
                      controller: _nimCtrl,
                      label: 'NIM',
                      icon: Icons.badge_outlined,
                      keyboardType: TextInputType.number,
                    ),
                    _buildField(
                      controller: _kelompokCtrl,
                      label: 'Kelompok',
                      icon: Icons.group_outlined,
                    ),
                    _buildField(
                      controller: _fakultasCtrl,
                      label: 'Fakultas',
                      icon: Icons.account_balance_outlined,
                      textCapitalization: TextCapitalization.words,
                    ),
                    _buildField(
                      controller: _prodiCtrl,
                      label: 'Program Studi',
                      icon: Icons.school_outlined,
                      textCapitalization: TextCapitalization.words,
                    ),
                    _buildField(
                      controller: _lokasiCtrl,
                      label: 'Lokasi KKN (Kabupaten/Kota)',
                      icon: Icons.location_city_outlined,
                      textCapitalization: TextCapitalization.words,
                    ),
                    _buildField(
                      controller: _kecamatanCtrl,
                      label: 'Kecamatan',
                      icon: Icons.map_outlined,
                      textCapitalization: TextCapitalization.words,
                    ),
                    _buildField(
                      controller: _desaCtrl,
                      label: 'Desa/Kelurahan',
                      icon: Icons.holiday_village_outlined,
                      textCapitalization: TextCapitalization.words,
                    ),
                    _buildField(
                      controller: _dusunCtrl,
                      label: 'Dusun / RT / RW',
                      icon: Icons.home_work_outlined,
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Struktur Kelompok & DPL',
                      style: GoogleFonts.outfit(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      controller: _namaKetuaCtrl,
                      label: 'Nama Ketua Kelompok',
                      icon: Icons.person_add_alt_1_outlined,
                      textCapitalization: TextCapitalization.words,
                    ),
                    _buildField(
                      controller: _nimKetuaCtrl,
                      label: 'NIM Ketua Kelompok',
                      icon: Icons.badge_outlined,
                      keyboardType: TextInputType.number,
                    ),
                    _buildField(
                      controller: _dosenCtrl,
                      label: 'Nama Dosen Pembimbing (DPL)',
                      icon: Icons.supervisor_account_outlined,
                      textCapitalization: TextCapitalization.words,
                    ),
                    _buildField(
                      controller: _nipDplCtrl,
                      label: 'NIP / NIDN DPL',
                      icon: Icons.pin_outlined,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 28),
                    _buildSaveButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Reusable form field
  // ---------------------------------------------------------------------------
  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassmorphicCard(
        useBlur: false, // MATIKAN BLUR UNTUK PERFORMA
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        borderRadius: 16,
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          style: GoogleFonts.inter(color: Colors.white, fontSize: 15),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFF00E5FF), size: 22),
            labelText: label,
            labelStyle: GoogleFonts.inter(color: Colors.white38, fontSize: 14),
            floatingLabelStyle:
                GoogleFonts.inter(color: const Color(0xFF00E5FF), fontSize: 14),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Save button
  // ---------------------------------------------------------------------------
  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [Color(0xFF00BFA6), Color(0xFF00E5FF)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00BFA6).withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: _isSaving ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Text(
                  'Simpan Profil',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}
