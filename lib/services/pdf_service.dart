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

  pw.Widget _buildProfileSection(UserProfile profile) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(width: 80, child: pw.Text('1. Nama', style: const pw.TextStyle(fontSize: 11))),
            pw.Text(': ${profile.nama}', style: const pw.TextStyle(fontSize: 11)),
          ],
        ),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(width: 80, child: pw.Text('2. Kelompok', style: const pw.TextStyle(fontSize: 11))),
            pw.Text(': ${profile.kelompok}', style: const pw.TextStyle(fontSize: 11)),
          ],
        ),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(width: 80, child: pw.Text('3. Lokasi', style: const pw.TextStyle(fontSize: 11))),
            pw.Text(':', style: const pw.TextStyle(fontSize: 11)),
          ],
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.only(left: 12),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(width: 90, child: pw.Text('Dusun RT/RW', style: const pw.TextStyle(fontSize: 11))),
                  pw.Text(': ${profile.dusunRtRw.isEmpty ? '..........................................................................' : profile.dusunRtRw}', style: const pw.TextStyle(fontSize: 11)),
                ],
              ),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(width: 90, child: pw.Text('Desa', style: const pw.TextStyle(fontSize: 11))),
                  pw.Text(': ${profile.desa.isEmpty ? '..........................................................................' : profile.desa}', style: const pw.TextStyle(fontSize: 11)),
                ],
              ),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(width: 90, child: pw.Text('Kecamatan', style: const pw.TextStyle(fontSize: 11))),
                  pw.Text(': ${profile.kecamatan.isEmpty ? '..........................................................................' : profile.kecamatan}', style: const pw.TextStyle(fontSize: 11)),
                ],
              ),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(width: 90, child: pw.Text('Kabupaten', style: const pw.TextStyle(fontSize: 11))),
                  pw.Text(': ${profile.lokasiKkn}', style: const pw.TextStyle(fontSize: 11)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Activity table
  // ---------------------------------------------------------------------------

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

    final columnWidths = <int, pw.TableColumnWidth>{
      0: const pw.FixedColumnWidth(30), // No
      1: const pw.FlexColumnWidth(3), // Kegiatan
      2: const pw.FlexColumnWidth(2), // Output
      3: const pw.FixedColumnWidth(50), // Volume
      4: const pw.FixedColumnWidth(50), // Satuan
      5: const pw.FixedColumnWidth(70), // Bukti/Foto
    };

    // --- Header row ---
    final headerRow = pw.TableRow(
      decoration: const pw.BoxDecoration(color: PdfColors.yellow),
      children: ['No', 'Kegiatan', 'Output', 'Volume', 'Satuan', 'Bukti/Foto']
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
      pw.Widget lampiranCell;
      if (imageCache.containsKey(entry.id)) {
        lampiranCell = pw.Image(
          imageCache[entry.id]!,
          width: 60,
          height: 60,
          fit: pw.BoxFit.contain,
        );
      } else {
        lampiranCell = pw.Text('-', style: cellStyle, textAlign: pw.TextAlign.center);
      }

      // Menambahkan tanggal di dalam kolom Kegiatan agar sesuai format tabel template
      final tanggalStr = dateFormatter.format(entry.tanggal);

      return pw.TableRow(
        children: [
          pw.Padding(
            padding: cellPadding,
            child: pw.Text(
              entry.nomor.toString(),
              style: cellStyle,
              textAlign: pw.TextAlign.center,
            ),
          ),
          pw.Padding(
            padding: cellPadding,
            child: pw.RichText(
              text: pw.TextSpan(
                children: [
                  pw.TextSpan(
                    text: '[$tanggalStr]\n',
                    style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.TextSpan(text: entry.kegiatan, style: cellStyle),
                ],
              ),
            ),
          ),
          pw.Padding(
            padding: cellPadding,
            child: pw.Text(entry.output, style: cellStyle),
          ),
          pw.Padding(
            padding: cellPadding,
            child: pw.Text(entry.volume.isNotEmpty ? entry.volume : '-', style: cellStyle, textAlign: pw.TextAlign.center),
          ),
          pw.Padding(
            padding: cellPadding,
            child: pw.Text(entry.satuan.isNotEmpty ? entry.satuan : '-', style: cellStyle, textAlign: pw.TextAlign.center),
          ),
          pw.Padding(
            padding: cellPadding,
            child: pw.Center(child: lampiranCell),
          ),
        ],
      );
    }).toList();

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.black),
      columnWidths: columnWidths,
      children: [headerRow, ...dataRows],
    );
  }

  // ---------------------------------------------------------------------------
  // Footer / signature block
  // ---------------------------------------------------------------------------

  pw.Widget _buildFooter(UserProfile profile) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10, bottom: 20),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Left — Ketua Kelompok
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('...................................................................., ...............................2026', style: const pw.TextStyle(fontSize: 10, color: PdfColors.white)),
                  pw.Text('Ketua Kelompok,', style: const pw.TextStyle(fontSize: 10)),
                  pw.SizedBox(height: 50),
                  pw.Text(profile.namaKetua.isNotEmpty ? profile.namaKetua : '...............................................', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  pw.Text('NIM. ${profile.nimKetua.isNotEmpty ? profile.nimKetua : '...............................................'}', style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
              // Right — Peserta
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('......................................................, ...............................2026', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text('Peserta,', style: const pw.TextStyle(fontSize: 10)),
                  pw.SizedBox(height: 50),
                  pw.Text(profile.nama.isNotEmpty ? profile.nama : '...............................................', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  pw.Text('NIM. ${profile.nim.isNotEmpty ? profile.nim : '...............................................'}', style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 30),
          // Bottom Left - DPL
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Mengetahui,', style: const pw.TextStyle(fontSize: 10)),
              pw.Text('Dosen Pembimbing Lapangan', style: const pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 50),
              pw.Text(profile.dosenPembimbing.isNotEmpty ? profile.dosenPembimbing : '...............................................', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
              pw.Text('NIP. ${profile.nipDpl.isNotEmpty ? profile.nipDpl : '...............................................'}', style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}

// End of file
