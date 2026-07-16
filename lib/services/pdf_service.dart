/// PDF generation service for the KKN Logbook application.
///
/// [PdfService] builds a professional-looking PDF document that mirrors the
/// standard KKN logbook format. The output includes:
///
/// 1. A centred header with the university name and logbook title.
/// 2. A profile information block (two-column key-value layout).
/// 3. A bordered activity table with optional embedded image attachments.
/// 4. A dual-signature footer for the supervising lecturer and student.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:logbook/data/models/logbook_entry.dart';
import 'package:logbook/data/models/user_profile.dart';

/// Generates a KKN logbook PDF from a [UserProfile] and a list of
/// [LogbookEntry] objects.
class PdfService {
  /// Builds the complete logbook PDF and returns it as raw bytes.
  ///
  /// The returned [Uint8List] can be saved to a file, shared, or previewed
  /// using the `printing` package.
  Future<Uint8List> generateLogbookPdf({
    required UserProfile profile,
    required List<LogbookEntry> entries,
  }) async {
    final pdf = pw.Document(
      title: 'Logbook KKN - ${profile.nama}',
      author: profile.nama,
      theme: pw.ThemeData.withFont(
        base: pw.Font.times(),
        bold: pw.Font.timesBold(),
        italic: pw.Font.timesItalic(),
        boldItalic: pw.Font.timesBoldItalic(),
      ),
    );

    // Indonesian date formatter — e.g. "15 Juli 2026"
    final dateFormatter = DateFormat('dd MMMM yyyy', 'id_ID');

    // Load university logo from assets
    pw.MemoryImage? logoImage;
    try {
      final ByteData data = await rootBundle.load('assets/images/logo_uin.png');
      logoImage = pw.MemoryImage(data.buffer.asUint8List());
    } catch (e) {
      // Fallback if logo is missing
      logoImage = null;
    }

    // Pre-load all attachment images so we don't do async work inside the
    // page builder.
    final Map<String, pw.MemoryImage> imageCache = {};
    for (final entry in entries) {
      if (entry.lampiranPath != null && entry.lampiranPath!.isNotEmpty) {
        final file = File(entry.lampiranPath!);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          imageCache[entry.id] = pw.MemoryImage(bytes);
        }
      }
    }

    // --- Cover Page ---
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.SizedBox(height: 40),
                pw.Text(
                  'LOGBOOK INDIVIDU',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  'KULIAH KERJA NYATA (KKN)',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  'SISTEM PEMBERDAYAAN MASYARAKAT (SISDAMAS)',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  'KELOMPOK ${profile.kelompok} ${profile.lokasiKkn.toUpperCase()}',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 60),
                // University Logo
                if (logoImage != null)
                  pw.Container(
                    width: 180,
                    height: 180,
                    child: pw.Image(logoImage),
                  )
                else
                  pw.Container(
                    width: 180,
                    height: 180,
                    decoration: const pw.BoxDecoration(
                      shape: pw.BoxShape.circle,
                      color: PdfColors.grey300,
                    ),
                    child: pw.Center(
                      child: pw.Text(
                        'LOGO\nUIN',
                        style: pw.TextStyle(
                          color: PdfColors.grey700,
                          fontWeight: pw.FontWeight.bold,
                        ),
                        textAlign: pw.TextAlign.center,
                      ),
                    ),
                  ),
                pw.SizedBox(height: 60),
                pw.Text(
                  'Disusun Oleh:',
                  style: const pw.TextStyle(fontSize: 12),
                ),
                pw.SizedBox(height: 12),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.SizedBox(
                                width: 80,
                                child: pw.Text('Nama', style: const pw.TextStyle(fontSize: 12))),
                            pw.Text(': ', style: const pw.TextStyle(fontSize: 12)),
                            pw.Text(profile.nama, style: const pw.TextStyle(fontSize: 12)),
                          ],
                        ),
                        pw.SizedBox(height: 6),
                        pw.Row(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.SizedBox(
                                width: 80,
                                child: pw.Text('NIM', style: const pw.TextStyle(fontSize: 12))),
                            pw.Text(': ', style: const pw.TextStyle(fontSize: 12)),
                            pw.Text(profile.nim, style: const pw.TextStyle(fontSize: 12)),
                          ],
                        ),
                        pw.SizedBox(height: 6),
                        pw.Row(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.SizedBox(
                                width: 80,
                                child: pw.Text('Kelompok', style: const pw.TextStyle(fontSize: 12))),
                            pw.Text(': ', style: const pw.TextStyle(fontSize: 12)),
                            pw.Text(profile.kelompok, style: const pw.TextStyle(fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                pw.Spacer(),
                pw.Text(
                  'PROGRAM STUDI ${profile.programStudi.toUpperCase()}',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  'FAKULTAS ${profile.fakultas.toUpperCase()}',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  'UNIVERSITAS ISLAM NEGERI SUNAN GUNUNG DJATI',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  'BANDUNG',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  '${DateTime.now().year}',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );

    // --- Content Pages (Table) ---
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        header: (_) => _buildHeader(),
        build: (pw.Context context) => [
          // Profile info block
          _buildProfileSection(profile),
          pw.SizedBox(height: 20),
          // Activity table
          _buildTable(
            entries: entries,
            dateFormatter: dateFormatter,
            imageCache: imageCache,
          ),
          pw.SizedBox(height: 40),
          // Signature block
          _buildFooter(profile),
        ],
      ),
    );

    return pdf.save();
  }

  // ---------------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------------

  /// Centred header block with university name and logbook title.
  pw.Widget _buildHeader() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(
          'LOGBOOK KEGIATAN',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.Text(
          'KULIAH KERJA NYATA (KKN)',
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Divider(thickness: 2),
        pw.SizedBox(height: 12),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Profile section
  // ---------------------------------------------------------------------------

  /// Two-column info block displaying the student's profile data.
  pw.Widget _buildProfileSection(UserProfile profile) {
    final rows = <_ProfileRow>[
      _ProfileRow('Nama Mahasiswa', profile.nama),
      _ProfileRow('NIM', profile.nim),
      _ProfileRow('Kelompok', profile.kelompok),
      _ProfileRow(
          'Fakultas/Prodi', '${profile.fakultas} / ${profile.programStudi}'),
      _ProfileRow('Lokasi KKN', profile.lokasiKkn),
      _ProfileRow('Dosen Pembimbing', profile.dosenPembimbing),
    ];

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey600),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: rows.map((row) {
          return pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 2),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(
                  width: 140,
                  child: pw.Text(
                    row.label,
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
                pw.Text(
                  ':  ',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
                pw.Expanded(
                  child: pw.Text(
                    row.value,
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Activity table
  // ---------------------------------------------------------------------------

  /// Bordered table with columns: No, Tanggal, Kegiatan, Output, Lampiran.
  ///
  /// Built manually (rather than via `fromTextArray`) so that the Lampiran
  /// column can embed actual images when an attachment exists.
  pw.Widget _buildTable({
    required List<LogbookEntry> entries,
    required DateFormat dateFormatter,
    required Map<String, pw.MemoryImage> imageCache,
  }) {
    const cellPadding = pw.EdgeInsets.all(6);
    final headerStyle = pw.TextStyle(
      fontSize: 10,
      fontWeight: pw.FontWeight.bold,
    );
    const cellStyle = pw.TextStyle(fontSize: 9);

    // Column width definitions matching the original layout.
    final columnWidths = <int, pw.TableColumnWidth>{
      0: const pw.FixedColumnWidth(30), // No
      1: const pw.FixedColumnWidth(80), // Tanggal
      2: const pw.FlexColumnWidth(3), // Kegiatan
      3: const pw.FlexColumnWidth(2), // Output
      4: const pw.FixedColumnWidth(80), // Lampiran
    };

    // --- Header row ---
    final headerRow = pw.TableRow(
      decoration: const pw.BoxDecoration(color: PdfColors.grey300),
      children: ['No', 'Tanggal', 'Kegiatan', 'Output', 'Lampiran']
          .map(
            (title) => pw.Padding(
              padding: cellPadding,
              child: pw.Text(title, style: headerStyle, textAlign: pw.TextAlign.center),
            ),
          )
          .toList(),
    );

    // --- Data rows ---
    final dataRows = entries.map((entry) {
      // Build the Lampiran cell: image if available, dash otherwise.
      pw.Widget lampiranCell;
      if (imageCache.containsKey(entry.id)) {
        lampiranCell = pw.Image(
          imageCache[entry.id]!,
          width: 65,
          height: 65,
          fit: pw.BoxFit.contain,
        );
      } else {
        lampiranCell = pw.Text('-', style: cellStyle, textAlign: pw.TextAlign.center);
      }

      return pw.TableRow(
        children: [
          // No
          pw.Padding(
            padding: cellPadding,
            child: pw.Text(
              entry.nomor.toString(),
              style: cellStyle,
              textAlign: pw.TextAlign.center,
            ),
          ),
          // Tanggal
          pw.Padding(
            padding: cellPadding,
            child: pw.Text(
              dateFormatter.format(entry.tanggal),
              style: cellStyle,
              textAlign: pw.TextAlign.center,
            ),
          ),
          // Kegiatan
          pw.Padding(
            padding: cellPadding,
            child: pw.Text(entry.kegiatan, style: cellStyle),
          ),
          // Output
          pw.Padding(
            padding: cellPadding,
            child: pw.Text(entry.output, style: cellStyle),
          ),
          // Lampiran
          pw.Padding(
            padding: cellPadding,
            child: pw.Center(child: lampiranCell),
          ),
        ],
      );
    }).toList();

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey800),
      columnWidths: columnWidths,
      children: [headerRow, ...dataRows],
    );
  }

  // ---------------------------------------------------------------------------
  // Footer / signature block
  // ---------------------------------------------------------------------------

  /// Dual-signature block: lecturer on the left, student on the right.
  pw.Widget _buildFooter(UserProfile profile) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10, bottom: 20),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Left — Dosen Pembimbing
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(
                'Mengetahui,',
                style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(
                'Dosen Pembimbing',
                style: const pw.TextStyle(fontSize: 10),
              ),
              pw.SizedBox(height: 60),
              pw.Container(
                width: 150,
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: PdfColors.black),
                  ),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                profile.dosenPembimbing,
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
          // Right — Mahasiswa
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(
                'Mahasiswa,',
                style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
              ),
              // Use an invisible text with identical styling as 'Dosen Pembimbing' 
              // to perfectly level the two columns vertically.
              pw.Text(
                'Dosen Pembimbing',
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.white),
              ),
              pw.SizedBox(height: 60),
              pw.Container(
                width: 150,
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: PdfColors.black),
                  ),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                profile.nama,
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Internal helper class
// ---------------------------------------------------------------------------

/// Simple label-value pair used in the profile info block.
class _ProfileRow {
  final String label;
  final String value;

  const _ProfileRow(this.label, this.value);
}
