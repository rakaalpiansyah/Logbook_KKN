import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'package:logbook/data/models/logbook_entry.dart';
import 'package:logbook/data/repositories/logbook_repository.dart';
import 'package:logbook/presentation/widgets/glassmorphic_card.dart';
import 'package:logbook/services/logbook_service.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:logbook/services/groq_service.dart';

/// A form screen for adding or editing a [LogbookEntry].
///
/// When [existingEntry] is non-null the form enters edit mode and pre-fills
/// every field. Image attachments picked from the gallery are copied into the
/// app's document directory for persistence.
class EntryFormScreen extends StatefulWidget {
  /// The entry to edit, or `null` to create a new entry.
  final LogbookEntry? existingEntry;

  const EntryFormScreen({super.key, this.existingEntry});

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen>
    with SingleTickerProviderStateMixin {
  // ---------------------------------------------------------------------------
  // Service
  // ---------------------------------------------------------------------------
  final LogbookService _logbookService = LogbookService(LogbookRepository());

  // ---------------------------------------------------------------------------
  // Form state
  // ---------------------------------------------------------------------------
  final _formKey = GlobalKey<FormState>();

  late DateTime _selectedDate;
  late final TextEditingController _kegiatanCtrl;
  late final TextEditingController _outputCtrl;
  late final TextEditingController _volumeCtrl;
  late final TextEditingController _satuanCtrl;
  String? _imagePath;
  bool _isSaving = false;

  // STT & Groq
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  bool _isListening = false;
  final GroqService _groqService = GroqService();
  bool _isRefiningKegiatan = false;
  bool _isRefiningOutput = false;
  String _activeSttField = '';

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

    final entry = widget.existingEntry;
    _selectedDate = entry != null ? entry.tanggal : DateTime.now();
    _kegiatanCtrl = TextEditingController(text: entry?.kegiatan ?? '');
    _outputCtrl = TextEditingController(text: entry?.output ?? '');
    _volumeCtrl = TextEditingController(text: entry?.volume ?? '');
    _satuanCtrl = TextEditingController(text: entry?.satuan ?? '');
    _imagePath = entry?.lampiranPath;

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
    _kegiatanCtrl.dispose();
    _outputCtrl.dispose();
    _volumeCtrl.dispose();
    _satuanCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Date picker
  // ---------------------------------------------------------------------------
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (ctx, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF00BFA6),
              onPrimary: Colors.white,
              surface: Color(0xFF1A1F36),
              onSurface: Colors.white,
            ),
            dialogTheme: DialogThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  // ---------------------------------------------------------------------------
  // Image picker
  // ---------------------------------------------------------------------------
  Future<void> _pickImage() async {
    try {
      final pickedFile =
          await ImagePicker().pickImage(source: ImageSource.gallery);
      if (pickedFile == null) return;

      // Copy to app documents for persistence.
      final appDir = await getApplicationDocumentsDirectory();
      final fileName =
          'lampiran_${DateTime.now().millisecondsSinceEpoch}${p.extension(pickedFile.path)}';
      final savedFile =
          await File(pickedFile.path).copy(p.join(appDir.path, fileName));

      setState(() => _imagePath = savedFile.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih gambar: $e',
              style: GoogleFonts.inter(color: Colors.white)),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Save
  // ---------------------------------------------------------------------------
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      if (widget.existingEntry != null) {
        await _logbookService.updateEntry(
          id: widget.existingEntry!.id,
          tanggal: _selectedDate,
          kegiatan: _kegiatanCtrl.text.trim(),
          output: _outputCtrl.text.trim(),
          lampiranPath: _imagePath,
          volume: _volumeCtrl.text.trim(),
          satuan: _satuanCtrl.text.trim(),
        );
      } else {
        await _logbookService.addEntry(
          tanggal: _selectedDate,
          kegiatan: _kegiatanCtrl.text.trim(),
          output: _outputCtrl.text.trim(),
          lampiranPath: _imagePath,
          volume: _volumeCtrl.text.trim(),
          satuan: _satuanCtrl.text.trim(),
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.existingEntry != null
                ? 'Kegiatan berhasil diperbarui'
                : 'Kegiatan berhasil ditambahkan',
            style: GoogleFonts.inter(color: Colors.white),
          ),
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
  // STT & Groq Methods
  // ---------------------------------------------------------------------------
  Future<void> _listen(String field) async {
    if (!_isListening) {
      bool available = await _speechToText.initialize(
        onStatus: (status) {
          if (status == 'notListening' || status == 'done') {
            if (mounted) setState(() => _isListening = false);
          }
        },
        onError: (error) {
          if (mounted) setState(() => _isListening = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('STT Error: ${error.errorMsg}')),
          );
        },
      );

      if (available) {
        setState(() {
          _isListening = true;
          _activeSttField = field;
        });
        _speechToText.listen(
          onResult: (result) {
            setState(() {
              if (field == 'kegiatan') {
                _kegiatanCtrl.text = result.recognizedWords;
              } else {
                _outputCtrl.text = result.recognizedWords;
              }
            });
          },
          listenOptions: stt.SpeechListenOptions(localeId: 'id_ID'),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pengenalan suara tidak tersedia.')),
        );
      }
    } else {
      setState(() => _isListening = false);
      _speechToText.stop();
    }
  }

  Future<void> _refineText(String field) async {
    final controller = field == 'kegiatan' ? _kegiatanCtrl : _outputCtrl;
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      if (field == 'kegiatan') {
        _isRefiningKegiatan = true;
      } else {
        _isRefiningOutput = true;
      }
    });

    try {
      final refined = await _groqService.refineText(text);
      setState(() {
        controller.text = refined;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal merapikan teks: $e',
              style: GoogleFonts.inter(color: Colors.white)),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          if (field == 'kegiatan') {
            _isRefiningKegiatan = false;
          } else {
            _isRefiningOutput = false;
          }
        });
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingEntry != null;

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
                isEdit ? 'Edit Kegiatan' : 'Tambah Kegiatan',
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date picker
                    _buildDateSelector(),
                    const SizedBox(height: 16),

                    // Kegiatan
                    _buildMultilineField(
                      controller: _kegiatanCtrl,
                      label: 'Kegiatan',
                      hint: 'Jelaskan kegiatan yang dilakukan…',
                      icon: Icons.event_note_outlined,
                      minLines: 3,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Kegiatan wajib diisi'
                          : null,
                      fieldKey: 'kegiatan',
                      isRefining: _isRefiningKegiatan,
                    ),
                    const SizedBox(height: 16),

                    // Output
                    _buildMultilineField(
                      controller: _outputCtrl,
                      label: 'Output / Hasil',
                      hint: 'Tuliskan output atau hasil kegiatan…',
                      icon: Icons.check_circle_outline_rounded,
                      minLines: 3,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Output wajib diisi'
                          : null,
                      fieldKey: 'output',
                      isRefining: _isRefiningOutput,
                    ),
                    const SizedBox(height: 16),

                    // Volume & Satuan
                    Row(
                      children: [
                        Expanded(
                          child: GlassmorphicCard(
                            useBlur: false,
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            borderRadius: 16,
                            child: TextFormField(
                              controller: _volumeCtrl,
                              style: GoogleFonts.inter(color: Colors.white, fontSize: 15),
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.format_list_numbered_rounded, color: Color(0xFF00E5FF), size: 22),
                                labelText: 'Volume',
                                labelStyle: GoogleFonts.inter(color: Colors.white38, fontSize: 14),
                                floatingLabelStyle: GoogleFonts.inter(color: const Color(0xFF00E5FF), fontSize: 14),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GlassmorphicCard(
                            useBlur: false,
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            borderRadius: 16,
                            child: TextFormField(
                              controller: _satuanCtrl,
                              style: GoogleFonts.inter(color: Colors.white, fontSize: 15),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.straighten_rounded, color: Color(0xFF00E5FF), size: 22),
                                labelText: 'Satuan',
                                hintText: 'mis: Jam/Hari',
                                hintStyle: GoogleFonts.inter(color: Colors.white24, fontSize: 14),
                                labelStyle: GoogleFonts.inter(color: Colors.white38, fontSize: 14),
                                floatingLabelStyle: GoogleFonts.inter(color: const Color(0xFF00E5FF), fontSize: 14),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Image picker
                    _buildImageSection(),
                    const SizedBox(height: 32),

                    // Save button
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
  // Date selector
  // ---------------------------------------------------------------------------
  Widget _buildDateSelector() {
    return GlassmorphicCard(
      useBlur: false, // MATIKAN BLUR UNTUK PERFORMA
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      borderRadius: 16,
      child: InkWell(
        onTap: _pickDate,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Row(
            children: [
              const Icon(Icons.calendar_today_rounded,
                  color: Color(0xFF00E5FF), size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tanggal',
                      style: GoogleFonts.inter(
                          color: Colors.white38, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('EEEE, dd MMMM yyyy', 'id_ID')
                          .format(_selectedDate),
                      style: GoogleFonts.inter(
                          color: Colors.white, fontSize: 15),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_drop_down_rounded,
                  color: Colors.white38, size: 28),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Multiline field
  // ---------------------------------------------------------------------------
  Widget _buildMultilineField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int minLines = 1,
    String? Function(String?)? validator,
    required String fieldKey,
    required bool isRefining,
  }) {
    final isListeningThisField = _isListening && _activeSttField == fieldKey;

    return GlassmorphicCard(
      useBlur: false, // MATIKAN BLUR UNTUK PERFORMA
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      borderRadius: 16,
      child: Column(
        children: [
          TextFormField(
            controller: controller,
            minLines: minLines,
            maxLines: null,
            style: GoogleFonts.inter(color: Colors.white, fontSize: 15),
            validator: validator,
            decoration: InputDecoration(
              prefixIcon: Padding(
                padding: const EdgeInsets.only(bottom: 0),
                child: Icon(icon, color: const Color(0xFF00E5FF), size: 22),
              ),
              prefixIconConstraints:
                  const BoxConstraints(minWidth: 48, minHeight: 0),
              labelText: label,
              hintText: hint,
              hintStyle:
                  GoogleFonts.inter(color: Colors.white24, fontSize: 14),
              labelStyle:
                  GoogleFonts.inter(color: Colors.white38, fontSize: 14),
              floatingLabelStyle:
                  GoogleFonts.inter(color: const Color(0xFF00E5FF), fontSize: 14),
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12, bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isRefining)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF00E5FF),
                    ),
                  )
                else ...[
                  IconButton(
                    onPressed: () => _refineText(fieldKey),
                    tooltip: 'Rapikan dengan AI',
                    icon: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF00BFA6), size: 20),
                  ),
                  IconButton(
                    onPressed: () => _listen(fieldKey),
                    tooltip: 'Dikte Suara',
                    icon: Icon(
                      isListeningThisField ? Icons.mic : Icons.mic_none,
                      color: isListeningThisField ? Colors.redAccent : const Color(0xFF00BFA6),
                      size: 24,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Image section
  // ---------------------------------------------------------------------------
  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Lampiran (Opsional)',
          style: GoogleFonts.inter(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(height: 10),

        // Thumbnail preview
        if (_imagePath != null &&
            _imagePath!.isNotEmpty &&
            File(_imagePath!).existsSync())
          GlassmorphicCard(
            useBlur: false, // MATIKAN BLUR UNTUK PERFORMA
            padding: const EdgeInsets.all(8),
            borderRadius: 16,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(_imagePath!),
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    cacheHeight: 400, // Cegah RAM jebol saat load foto asli kamera
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: GestureDetector(
                    onTap: () => setState(() => _imagePath = null),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.close_rounded,
                          color: Colors.white70, size: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 10),

        // Pick button
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.add_photo_alternate_outlined,
                color: Color(0xFF00E5FF), size: 22),
            label: Text(
              _imagePath != null ? 'Ganti Gambar' : 'Pilih Gambar',
              style: GoogleFonts.inter(
                  color: const Color(0xFF00E5FF), fontSize: 14),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                  color: const Color(0xFF00E5FF).withOpacity(0.3)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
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
                  widget.existingEntry != null
                      ? 'Perbarui Kegiatan'
                      : 'Simpan Kegiatan',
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
