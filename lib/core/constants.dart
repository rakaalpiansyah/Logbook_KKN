/// Application-wide constants for the Logbook KKN app.
///
/// Centralizes all magic strings, configuration values, and shared constants
/// used across the application to ensure consistency and easy maintenance.
library;

class AppConstants {
  // Prevent instantiation
  AppConstants._();

  // ─── App Info ────────────────────────────────────────────────────────
  static const String appName = 'Logbook KKN';
  static const String appVersion = '1.0.0';
  static const String appDescription =
      'Aplikasi pencatatan kegiatan Kuliah Kerja Nyata (KKN)';

  // ─── Hive Box Names ──────────────────────────────────────────────────
  static const String profileBox = 'user_profiles';
  static const String logbookBox = 'logbook_entries';

  // ─── Strings for PDF Export ──────────────────────────────────────────
  static const String pdfTitle = 'LOGBOOK KEGIATAN';
  static const String pdfSubtitle = 'KULIAH KERJA NYATA (KKN)';
  static const String universityName = 'UNIVERSITAS ...';

  // ─── Table Headers for PDF ───────────────────────────────────────────
  static const List<String> tableHeaders = [
    'No',
    'Tanggal',
    'Kegiatan',
    'Output',
    'Lampiran',
  ];

  // ─── Date & Time Formats ─────────────────────────────────────────────
  static const String dateFormatDisplay = 'dd MMMM yyyy';
  static const String dateFormatShort = 'dd/MM/yyyy';
  static const String dateFormatPdf = 'dd MMMM yyyy';

  // ─── Validation Rules ────────────────────────────────────────────────
  static const int maxKegiatanLength = 500;
  static const int maxOutputLength = 500;
  static const int maxNamaLength = 100;
  static const int maxNimLength = 20;

  // ─── Image Constraints ───────────────────────────────────────────────
  static const double maxImageWidth = 1280;
  static const double maxImageHeight = 720;
  static const int imageQuality = 85;
}
