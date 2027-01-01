import 'package:flutter/foundation.dart';
import '../models/report_models.dart';

class ReportController extends ChangeNotifier {
  ReportRole _role = ReportRole.guruMapel;
  ReportPeriodPreset _periodPreset = ReportPeriodPreset.bulanIni;
  DateTime? _startDate = DateTime(2026, 11, 1);
  DateTime? _endDate = DateTime(2026, 11, 30);

  ReportScreenState _screenState = ReportScreenState.normal;
  ReportInlineBanner _inlineBanner = ReportInlineBanner.none;
  bool _isExportSubmitting = false;

  // Card expansion & empty-card states
  bool _primaryCardExpanded = false; // A2 (Absensi) / B2 (Pelajaran)
  bool _secondaryCardExpanded = false; // A3 (Jurnal) / B3 (Kegiatan)
  bool _primaryCardEmpty = false; // A7 / B5
  bool _secondaryCardEmpty = false; // A7 / B4

  // Export history list override (for A17 empty & A18 web-only preview)
  bool _exportHistoryEmpty = false;
  bool _includeWebOnlyExport = false;
  bool _simulateForbidden403 = false;

  late List<ExportHistoryItem> _teacherExportHistory;
  late List<ExportHistoryItem> _homeroomExportHistory;

  ReportController() {
    _seedExportHistories();
  }

  // Getters
  ReportRole get role => _role;
  ReportPeriodPreset get periodPreset => _periodPreset;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  ReportScreenState get screenState => _screenState;
  ReportInlineBanner get inlineBanner => _inlineBanner;
  bool get isExportSubmitting => _isExportSubmitting;
  bool get primaryCardExpanded => _primaryCardExpanded;
  bool get secondaryCardExpanded => _secondaryCardExpanded;
  bool get primaryCardEmpty => _primaryCardEmpty;
  bool get secondaryCardEmpty => _secondaryCardEmpty;
  bool get exportHistoryEmpty => _exportHistoryEmpty;
  bool get includeWebOnlyExport => _includeWebOnlyExport;
  bool get simulateForbidden403 => _simulateForbidden403;

  bool get isPeriodMissing =>
      _screenState == ReportScreenState.periodEmpty ||
      _startDate == null ||
      _endDate == null;

  bool get isPeriodExceedsAcademicYear {
    if (_startDate == null || _endDate == null) return false;
    return _endDate!.difference(_startDate!).inDays > 365 ||
        _endDate!.isBefore(_startDate!);
  }

  String? get periodErrorMessage {
    if (isPeriodMissing) return 'Periode wajib diisi';
    if (_endDate!.isBefore(_startDate!)) {
      return 'Tanggal selesai harus setelah tanggal mulai';
    }
    if (_endDate!.difference(_startDate!).inDays > 365) {
      return 'Rentang periode maksimal 1 tahun ajaran';
    }
    return null;
  }

  bool get hasPeriodError => periodErrorMessage != null;

  String get formattedDateRange {
    if (isPeriodMissing) return 'Pilih rentang tanggal';
    return ReportDateFormatter.rangeLabel(_startDate!, _endDate!);
  }

  bool get hasAnyRecapData => !(_primaryCardEmpty && _secondaryCardEmpty);

  bool get canExport {
    if (_screenState != ReportScreenState.normal) return false;
    if (hasPeriodError) return false;
    if (!hasAnyRecapData) return false;
    if (_isExportSubmitting) return false;
    return true;
  }

  String get headerSubtitle {
    if (_role == ReportRole.guruMapel) {
      return 'Absensi siswa yang Anda ajar & jurnal Anda';
    }
    if (_screenState == ReportScreenState.unassignedHomeroom) {
      return 'Tahun Ajaran 2026/2027';
    }
    return 'XI RPL 1 · kelas perwalian Anda';
  }

  String get exportCaption {
    if (_role == ReportRole.guruMapel) {
      return '1 file Excel · 2 sheet: Absensi Siswa yang Diajar & Jurnal Saya';
    }
    return '1 file Excel · 2 sheet: Absensi Pelajaran & Absensi Kegiatan';
  }

  // === Guru Mata Pelajaran Data (A1–A3) ===
  AttendanceSummary get teacherAttendanceSummary => const AttendanceSummary(
        attendancePercent: 95,
        subtitle: 'Hadir · 3 kelas',
        hadir: 186,
        izin: 6,
        sakit: 4,
        alpha: 3,
        dispensasi: 2,
      );

  List<TaughtClassRow> get taughtClasses => const [
        TaughtClassRow(
          className: 'XI RPL 1',
          attendancePercent: 96,
          alphaCount: 1,
          meetingsCount: 12,
        ),
        TaughtClassRow(
          className: 'XI RPL 2',
          attendancePercent: 92,
          alphaCount: 3,
          meetingsCount: 12,
        ),
        TaughtClassRow(
          className: 'XI TKJ 1',
          attendancePercent: 95,
          alphaCount: 2,
          meetingsCount: 10,
        ),
      ];

  JournalRecapSummary get teacherJournalSummary => const JournalRecapSummary(
        filledDays: 18,
        totalDays: 20,
        terisiCount: 18,
        belumDiisiCount: 1,
        tidakMengisiCount: 1,
        rows: [
          JournalRecapRow(
            title: '30 Nov · Matematika · XI RPL 1',
            status: JournalRowStatus.terisi,
          ),
          JournalRecapRow(
            title: '27 Nov · Matematika · XI RPL 1',
            status: JournalRowStatus.terisi,
          ),
          JournalRecapRow(
            title: '26 Nov · Matematika · XI RPL 1',
            status: JournalRowStatus.tidakMengisi,
          ),
          JournalRecapRow(
            title: '25 Nov · Matematika · XI RPL 1',
            status: JournalRowStatus.belumDiisi,
          ),
          JournalRecapRow(
            title: '28 Nov · Fisika · XI TKJ 2',
            status: JournalRowStatus.guruPenggantiTerisi,
          ),
          JournalRecapRow(
            title: '24 Nov · Kimia · XI RPL 2',
            status: JournalRowStatus.guruPenggantiReadOnly,
            footnote: 'Diisi oleh Guru Pengganti: Pak Budi (hanya lihat)',
          ),
        ],
      );

  // === Wali Kelas Data (B1–B3) ===
  AttendanceSummary get homeroomLessonSummary => const AttendanceSummary(
        attendancePercent: 94,
        subtitle: 'Hadir · 30 siswa',
        hadir: 812,
        izin: 24,
        sakit: 15,
        alpha: 9,
        dispensasi: 4,
      );

  List<StudentAttendanceRow> get homeroomStudents => const [
        StudentAttendanceRow(
          name: 'Ahmad',
          hadir: 1,
          izin: 0,
          sakit: 0,
          alpha: 0,
        ),
        StudentAttendanceRow(
          name: 'Bunga',
          alphaWarningDays: 3,
          hadir: 0,
          izin: 1,
          sakit: 3,
          alpha: 0,
        ),
        StudentAttendanceRow(
          name: 'Cahyo',
          hadir: 1,
          izin: 0,
          sakit: 1,
          alpha: 0,
        ),
        StudentAttendanceRow(
          name: 'Dina',
          hadir: 1,
          izin: 0,
          sakit: 0,
          alpha: 0,
        ),
        StudentAttendanceRow(
          name: 'Eka',
          alphaWarningDays: 5,
          hadir: 0,
          izin: 0,
          sakit: 0,
          alpha: 5,
        ),
      ];

  ActivityRecapSummary get homeroomActivitySummary => const ActivityRecapSummary(
        attendancePercent: 97,
        activityCount: 3,
        rows: [
          ActivityRecapRow(
            title: 'Upacara Bendera · 2 Nov',
            hadir: 28,
            alpha: 1,
          ),
          ActivityRecapRow(
            title: 'Class Meeting · 18 Nov',
            hadir: 27,
            alpha: 2,
          ),
          ActivityRecapRow(
            title: 'Hari Pahlawan · 10 Nov',
            hadir: 30,
            alpha: 0,
          ),
        ],
      );

  List<ExportHistoryItem> get activeExportHistory {
    if (_exportHistoryEmpty) return const [];
    final base = _role == ReportRole.guruMapel
        ? _teacherExportHistory
        : _homeroomExportHistory;

    final list = <ExportHistoryItem>[];
    if (_includeWebOnlyExport) {
      list.add(
        const ExportHistoryItem(
          id: 'exp_web_only',
          title: 'Rekap Lintas Sekolah (2 Sheet)',
          periodAndTimestamp: '1 Nov – 30 Nov 2026 · 30 Nov 2026, 09.15',
          footerNote: 'Berlaku 23 jam lagi',
          status: ExportJobStatus.siapDiunduh,
          isWebOnly: true,
        ),
      );
    }
    for (final item in base) {
      list.add(
        _simulateForbidden403 && item.status == ExportJobStatus.siapDiunduh
            ? ExportHistoryItem(
                id: item.id,
                title: item.title,
                periodAndTimestamp: item.periodAndTimestamp,
                footerNote: item.footerNote,
                status: item.status,
                isForbidden403: true,
              )
            : item,
      );
    }
    return list;
  }

  void _seedExportHistories() {
    // A16 · Riwayat Export · 5 status (Guru Mapel)
    _teacherExportHistory = const [
      ExportHistoryItem(
        id: 't_exp_1',
        title: 'Rekap Saya (2 Sheet)',
        periodAndTimestamp: '1 Nov – 30 Nov 2026 · 30 Nov 2026, 09.15',
        footerNote: 'Berlaku 23 jam lagi',
        status: ExportJobStatus.siapDiunduh,
      ),
      ExportHistoryItem(
        id: 't_exp_2',
        title: 'Rekap Saya (2 Sheet)',
        periodAndTimestamp: '1 Sep – 30 Nov 2026 · 30 Nov 2026, 09.20',
        footerNote: 'Sedang disusun...',
        status: ExportJobStatus.sedangDiproses,
      ),
      ExportHistoryItem(
        id: 't_exp_3',
        title: 'Rekap Saya (2 Sheet)',
        periodAndTimestamp: '1 Okt – 31 Okt 2026 · 30 Nov 2026, 09.22',
        footerNote: 'Dalam antrean',
        status: ExportJobStatus.menungguAntrean,
      ),
      ExportHistoryItem(
        id: 't_exp_4',
        title: 'Rekap Saya (2 Sheet)',
        periodAndTimestamp: '1 Jul – 31 Okt 2026 · 28 Nov 2026, 14.05',
        footerNote: 'Berlaku 24 jam sudah lewat',
        status: ExportJobStatus.kedaluwarsa,
      ),
      ExportHistoryItem(
        id: 't_exp_5',
        title: 'Rekap Saya (2 Sheet)',
        periodAndTimestamp: '1 Agu – 30 Nov 2026 · 28 Nov 2026, 13.40',
        footerNote: 'Export gagal diproses',
        status: ExportJobStatus.gagal,
      ),
    ];

    // B10 · Riwayat Export Wali Kelas (Rekap Kelas Saya)
    _homeroomExportHistory = const [
      ExportHistoryItem(
        id: 'w_exp_1',
        title: 'Rekap Kelas Saya (2 Sheet)',
        periodAndTimestamp: '1 Jul – 30 Nov 2026 · 30 Nov 2026, 09.15',
        footerNote: 'Berlaku 23 jam lagi',
        status: ExportJobStatus.siapDiunduh,
      ),
      ExportHistoryItem(
        id: 'w_exp_2',
        title: 'Rekap Kelas Saya (2 Sheet)',
        periodAndTimestamp: '1 Nov – 30 Nov 2026 · 30 Nov 2026, 09.20',
        footerNote: 'Sedang disusun...',
        status: ExportJobStatus.sedangDiproses,
      ),
      ExportHistoryItem(
        id: 'w_exp_3',
        title: 'Rekap Kelas Saya (2 Sheet)',
        periodAndTimestamp: '1 Okt – 31 Okt 2026 · 29 Nov 2026, 10.02',
        footerNote: 'Dalam antrean',
        status: ExportJobStatus.menungguAntrean,
      ),
      ExportHistoryItem(
        id: 'w_exp_4',
        title: 'Rekap Kelas Saya (2 Sheet)',
        periodAndTimestamp: '1 Jul – 31 Okt 2026 · 28 Nov 2026, 14.05',
        footerNote: 'Berlaku 24 jam sudah lewat',
        status: ExportJobStatus.kedaluwarsa,
      ),
      ExportHistoryItem(
        id: 'w_exp_5',
        title: 'Rekap Kelas Saya (2 Sheet)',
        periodAndTimestamp: '1 Agu – 30 Nov 2026 · 28 Nov 2026, 13.40',
        footerNote: 'Export gagal diproses',
        status: ExportJobStatus.gagal,
      ),
    ];
  }

  // === User Actions ===

  void setRole(ReportRole newRole) {
    _role = newRole;
    _periodPreset = newRole == ReportRole.guruMapel
        ? ReportPeriodPreset.bulanIni
        : ReportPeriodPreset.semesterIni;
    _startDate = DateTime(2026, 11, 1);
    _endDate = DateTime(2026, 11, 30);
    _screenState = ReportScreenState.normal;
    _inlineBanner = ReportInlineBanner.none;
    _isExportSubmitting = false;
    _primaryCardExpanded = false;
    _secondaryCardExpanded = false;
    _primaryCardEmpty = false;
    _secondaryCardEmpty = false;
    _exportHistoryEmpty = false;
    _includeWebOnlyExport = false;
    _simulateForbidden403 = false;
    notifyListeners();
  }

  void selectPeriodPreset(ReportPeriodPreset preset) {
    _periodPreset = preset;
    _screenState = ReportScreenState.normal;
    _inlineBanner = ReportInlineBanner.none;
    _primaryCardEmpty = false;
    _secondaryCardEmpty = false;

    switch (preset) {
      case ReportPeriodPreset.mingguIni:
        _startDate = DateTime(2026, 11, 24);
        _endDate = DateTime(2026, 11, 30);
        break;
      case ReportPeriodPreset.bulanIni:
        _startDate = DateTime(2026, 11, 1);
        _endDate = DateTime(2026, 11, 30);
        break;
      case ReportPeriodPreset.semesterIni:
        _startDate = DateTime(2026, 11, 1);
        _endDate = DateTime(2026, 11, 30);
        break;
      case ReportPeriodPreset.kustom:
        // Custom dates are confirmed via sheet A4
        break;
    }
    notifyListeners();
  }

  void applyCustomRange(DateTime start, DateTime end) {
    _periodPreset = ReportPeriodPreset.kustom;
    _startDate = start;
    _endDate = end;
    _screenState = ReportScreenState.normal;
    _inlineBanner = ReportInlineBanner.none;
    notifyListeners();
  }

  void togglePrimaryCard() {
    if (_primaryCardEmpty) return;
    _primaryCardExpanded = !_primaryCardExpanded;
    if (_primaryCardExpanded) {
      _secondaryCardExpanded = false;
    }
    notifyListeners();
  }

  void toggleSecondaryCard() {
    if (_secondaryCardEmpty) return;
    _secondaryCardExpanded = !_secondaryCardExpanded;
    if (_secondaryCardExpanded) {
      _primaryCardExpanded = false;
    }
    notifyListeners();
  }

  void setExportSubmitting(bool value) {
    _isExportSubmitting = value;
    notifyListeners();
  }

  void setInlineBanner(ReportInlineBanner banner) {
    _inlineBanner = banner;
    notifyListeners();
  }

  void retryLoad() {
    _screenState = ReportScreenState.normal;
    _inlineBanner = ReportInlineBanner.none;
    notifyListeners();
  }

  void addExportJobToHistory({required ExportJobStatus status}) {
    final title = _role == ReportRole.guruMapel
        ? 'Rekap Saya (2 Sheet)'
        : 'Rekap Kelas Saya (2 Sheet)';
    final item = ExportHistoryItem(
      id: 'exp_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      periodAndTimestamp: '$formattedDateRange · Baru saja',
      footerNote: status == ExportJobStatus.siapDiunduh
          ? 'Berlaku 24 jam lagi'
          : 'Sedang disusun...',
      status: status,
    );
    if (_role == ReportRole.guruMapel) {
      _teacherExportHistory = [item, ..._teacherExportHistory];
    } else {
      _homeroomExportHistory = [item, ..._homeroomExportHistory];
    }
    _exportHistoryEmpty = false;
    notifyListeners();
  }

  // =========================================================================
  // 1-Tap Scenario Loaders covering ALL 29 Epic 11 Figma Screens (A1-A19, B1-B10)
  // =========================================================================

  void loadPresetA1Default() => setRole(ReportRole.guruMapel);

  void loadPresetA2AbsensiExpanded() {
    setRole(ReportRole.guruMapel);
    _primaryCardExpanded = true;
    notifyListeners();
  }

  void loadPresetA3JurnalExpanded() {
    setRole(ReportRole.guruMapel);
    _secondaryCardExpanded = true;
    notifyListeners();
  }

  void loadPresetA5OverOneYear() {
    setRole(ReportRole.guruMapel);
    _periodPreset = ReportPeriodPreset.kustom;
    _startDate = DateTime(2025, 7, 1);
    _endDate = DateTime(2026, 11, 30);
    notifyListeners();
  }

  void loadPresetA6PeriodEmpty() {
    setRole(ReportRole.guruMapel);
    _periodPreset = ReportPeriodPreset.kustom;
    _startDate = null;
    _endDate = null;
    _screenState = ReportScreenState.periodEmpty;
    notifyListeners();
  }

  void loadPresetA7EmptyCards() {
    setRole(ReportRole.guruMapel);
    _primaryCardEmpty = true;
    _secondaryCardEmpty = true;
    notifyListeners();
  }

  void loadPresetA8Loading() {
    setRole(ReportRole.guruMapel);
    _screenState = ReportScreenState.loading;
    notifyListeners();
  }

  void loadPresetA9Error() {
    setRole(ReportRole.guruMapel);
    _screenState = ReportScreenState.error;
    notifyListeners();
  }

  void loadPresetA13Expired410() {
    setRole(ReportRole.guruMapel);
    _screenState = ReportScreenState.expiredLink410;
    notifyListeners();
  }

  void loadPresetA14ExportFailed() {
    setRole(ReportRole.guruMapel);
    _inlineBanner = ReportInlineBanner.exportFailed;
    notifyListeners();
  }

  void loadPresetA15ProcessingBanner() {
    setRole(ReportRole.guruMapel);
    _inlineBanner = ReportInlineBanner.exportProcessing;
    _isExportSubmitting = true;
    notifyListeners();
  }

  void configureExportSheetState({
    bool empty = false,
    bool webOnly = false,
    bool forbidden403 = false,
  }) {
    _exportHistoryEmpty = empty;
    _includeWebOnlyExport = webOnly;
    _simulateForbidden403 = forbidden403;
    notifyListeners();
  }

  void loadPresetB1Default() => setRole(ReportRole.waliKelas);

  void loadPresetB2LessonExpanded() {
    setRole(ReportRole.waliKelas);
    _primaryCardExpanded = true;
    notifyListeners();
  }

  void loadPresetB3ActivityExpanded() {
    setRole(ReportRole.waliKelas);
    _secondaryCardExpanded = true;
    notifyListeners();
  }

  void loadPresetB4ActivityEmpty() {
    setRole(ReportRole.waliKelas);
    _secondaryCardEmpty = true;
    notifyListeners();
  }

  void loadPresetB5LessonEmpty() {
    setRole(ReportRole.waliKelas);
    _primaryCardEmpty = true;
    notifyListeners();
  }

  void loadPresetB6InvalidPeriod() {
    setRole(ReportRole.waliKelas);
    _periodPreset = ReportPeriodPreset.kustom;
    _startDate = DateTime(2025, 7, 1);
    _endDate = DateTime(2026, 11, 30);
    notifyListeners();
  }

  void loadPresetB7Loading() {
    setRole(ReportRole.waliKelas);
    _screenState = ReportScreenState.loading;
    notifyListeners();
  }

  void loadPresetB8Error() {
    setRole(ReportRole.waliKelas);
    _screenState = ReportScreenState.error;
    notifyListeners();
  }

  void loadPresetB9Unassigned() {
    setRole(ReportRole.waliKelas);
    _screenState = ReportScreenState.unassignedHomeroom;
    notifyListeners();
  }
}
