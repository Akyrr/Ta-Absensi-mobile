import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:xml/xml.dart';

import '../models/student_attendance_models.dart';
import 'attendance_date_utils.dart';

class XlsxExportResult {
  final String filePath;
  final String fileName;

  const XlsxExportResult({
    required this.filePath,
    required this.fileName,
  });
}

/// Menghasilkan file Excel (.xlsx) valid berstandar Office Open XML (OOXML)
/// menggunakan `archive` + `xml` lalu membagikannya lewat mekanisme platform.
class AttendanceXlsxExporter {
  static Future<XlsxExportResult> exportAndShare(
    ClassAttendanceReport report, {
    bool triggerShare = true,
  }) async {
    final bytes = buildXlsxBytes(report);
    final dir = await getTemporaryDirectory();
    final safeClass = report.className.replaceAll(' ', '_');
    final startStr = _fileDate(report.startDate);
    final endStr = _fileDate(report.endDate);
    final fileName = 'Rekap_Absensi_${safeClass}_${startStr}_sd_$endStr.xlsx';
    final filePath = '${dir.path}${Platform.pathSeparator}$fileName';

    final file = File(filePath);
    await file.writeAsBytes(bytes, flush: true);

    if (triggerShare) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(filePath)],
          subject: 'Rekap Absensi ${report.className}',
          text:
              'Rekap absensi kelas ${report.className} periode ${AttendanceDateUtils.formatShortDate(report.startDate)} - ${AttendanceDateUtils.formatShortDate(report.endDate)}.',
        ),
      );
    }

    return XlsxExportResult(filePath: filePath, fileName: fileName);
  }

  static Uint8List buildXlsxBytes(ClassAttendanceReport report) {
    final archive = Archive();

    void addXml(String path, String xmlContent) {
      final data = utf8.encode(xmlContent);
      archive.addFile(ArchiveFile(path, data.length, data));
    }

    addXml('[Content_Types].xml', _contentTypesXml());
    addXml('_rels/.rels', _rootRelsXml());
    addXml('xl/workbook.xml', _workbookXml());
    addXml('xl/_rels/workbook.xml.rels', _workbookRelsXml());
    addXml('xl/styles.xml', _stylesXml());
    addXml('xl/worksheets/sheet1.xml', _worksheetXml(report));

    final encoded = ZipEncoder().encode(archive);
    return Uint8List.fromList(encoded);
  }

  static String _fileDate(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}$m$day';
  }

  static String _contentTypesXml() {
    final b = XmlBuilder();
    b.processing('xml', 'version="1.0" encoding="UTF-8" standalone="yes"');
    b.element(
      'Types',
      nest: () {
        b.attribute(
          'xmlns',
          'http://schemas.openxmlformats.org/package/2006/content-types',
        );
        b.element('Default', nest: () {
          b.attribute('Extension', 'rels');
          b.attribute(
            'ContentType',
            'application/vnd.openxmlformats-package.relationships+xml',
          );
        });
        b.element('Default', nest: () {
          b.attribute('Extension', 'xml');
          b.attribute('ContentType', 'application/xml');
        });
        b.element('Override', nest: () {
          b.attribute('PartName', '/xl/workbook.xml');
          b.attribute(
            'ContentType',
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml',
          );
        });
        b.element('Override', nest: () {
          b.attribute('PartName', '/xl/worksheets/sheet1.xml');
          b.attribute(
            'ContentType',
            'application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml',
          );
        });
        b.element('Override', nest: () {
          b.attribute('PartName', '/xl/styles.xml');
          b.attribute(
            'ContentType',
            'application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml',
          );
        });
      },
    );
    return b.buildDocument().toXmlString();
  }

  static String _rootRelsXml() {
    final b = XmlBuilder();
    b.processing('xml', 'version="1.0" encoding="UTF-8" standalone="yes"');
    b.element(
      'Relationships',
      nest: () {
        b.attribute(
          'xmlns',
          'http://schemas.openxmlformats.org/package/2006/relationships',
        );
        b.element('Relationship', nest: () {
          b.attribute('Id', 'rId1');
          b.attribute(
            'Type',
            'http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument',
          );
          b.attribute('Target', 'xl/workbook.xml');
        });
      },
    );
    return b.buildDocument().toXmlString();
  }

  static String _workbookXml() {
    final b = XmlBuilder();
    b.processing('xml', 'version="1.0" encoding="UTF-8" standalone="yes"');
    b.element(
      'workbook',
      nest: () {
        b.attribute(
          'xmlns',
          'http://schemas.openxmlformats.org/spreadsheetml/2006/main',
        );
        b.attribute(
          'xmlns:r',
          'http://schemas.openxmlformats.org/officeDocument/2006/relationships',
        );
        b.element('sheets', nest: () {
          b.element('sheet', nest: () {
            b.attribute('name', 'Rekap Absensi');
            b.attribute('sheetId', '1');
            b.attribute('r:id', 'rId1');
          });
        });
      },
    );
    return b.buildDocument().toXmlString();
  }

  static String _workbookRelsXml() {
    final b = XmlBuilder();
    b.processing('xml', 'version="1.0" encoding="UTF-8" standalone="yes"');
    b.element(
      'Relationships',
      nest: () {
        b.attribute(
          'xmlns',
          'http://schemas.openxmlformats.org/package/2006/relationships',
        );
        b.element('Relationship', nest: () {
          b.attribute('Id', 'rId1');
          b.attribute(
            'Type',
            'http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet',
          );
          b.attribute('Target', 'worksheets/sheet1.xml');
        });
        b.element('Relationship', nest: () {
          b.attribute('Id', 'rId2');
          b.attribute(
            'Type',
            'http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles',
          );
          b.attribute('Target', 'styles.xml');
        });
      },
    );
    return b.buildDocument().toXmlString();
  }

  static String _stylesXml() {
    final b = XmlBuilder();
    b.processing('xml', 'version="1.0" encoding="UTF-8" standalone="yes"');
    b.element(
      'styleSheet',
      nest: () {
        b.attribute(
          'xmlns',
          'http://schemas.openxmlformats.org/spreadsheetml/2006/main',
        );
        b.element('fonts', nest: () {
          b.attribute('count', '2');
          b.element('font', nest: () {
            b.element('sz', nest: () => b.attribute('val', '11'));
            b.element('name', nest: () => b.attribute('val', 'Calibri'));
          });
          b.element('font', nest: () {
            b.element('b');
            b.element('sz', nest: () => b.attribute('val', '11'));
            b.element('color', nest: () => b.attribute('rgb', 'FFFFFFFF'));
            b.element('name', nest: () => b.attribute('val', 'Calibri'));
          });
        });
        b.element('fills', nest: () {
          b.attribute('count', '3');
          b.element('fill', nest: () {
            b.element('patternFill', nest: () => b.attribute('patternType', 'none'));
          });
          b.element('fill', nest: () {
            b.element('patternFill', nest: () => b.attribute('patternType', 'gray125'));
          });
          b.element('fill', nest: () {
            b.element('patternFill', nest: () {
              b.attribute('patternType', 'solid');
              b.element('fgColor', nest: () => b.attribute('rgb', 'FF282333'));
            });
          });
        });
        b.element('borders', nest: () {
          b.attribute('count', '1');
          b.element('border', nest: () {
            b.element('left');
            b.element('right');
            b.element('top');
            b.element('bottom');
            b.element('diagonal');
          });
        });
        b.element('cellStyleXfs', nest: () {
          b.attribute('count', '1');
          b.element('xf', nest: () {
            b.attribute('numFmtId', '0');
            b.attribute('fontId', '0');
            b.attribute('fillId', '0');
            b.attribute('borderId', '0');
          });
        });
        b.element('cellXfs', nest: () {
          b.attribute('count', '2');
          b.element('xf', nest: () {
            b.attribute('numFmtId', '0');
            b.attribute('fontId', '0');
            b.attribute('fillId', '0');
            b.attribute('borderId', '0');
            b.attribute('xfId', '0');
          });
          b.element('xf', nest: () {
            b.attribute('numFmtId', '0');
            b.attribute('fontId', '1');
            b.attribute('fillId', '2');
            b.attribute('borderId', '0');
            b.attribute('xfId', '0');
            b.attribute('applyFont', '1');
            b.attribute('applyFill', '1');
          });
        });
      },
    );
    return b.buildDocument().toXmlString();
  }

  static String _worksheetXml(ClassAttendanceReport report) {
    final b = XmlBuilder();
    b.processing('xml', 'version="1.0" encoding="UTF-8" standalone="yes"');
    b.element(
      'worksheet',
      nest: () {
        b.attribute(
          'xmlns',
          'http://schemas.openxmlformats.org/spreadsheetml/2006/main',
        );
        b.element('cols', nest: () {
          void col(int min, int max, double width) {
            b.element('col', nest: () {
              b.attribute('min', '$min');
              b.attribute('max', '$max');
              b.attribute('width', '$width');
              b.attribute('customWidth', '1');
            });
          }

          col(1, 1, 6);
          col(2, 2, 16);
          col(3, 3, 28);
          col(4, 9, 13);
        });
        b.element('sheetData', nest: () {
          var rowNum = 1;

          void writeRow(List<Object?> values, {int style = 0}) {
            b.element('row', nest: () {
              b.attribute('r', '$rowNum');
              for (var i = 0; i < values.length; i++) {
                final val = values[i];
                if (val == null) continue;
                final ref = '${_colLetter(i)}$rowNum';
                b.element('c', nest: () {
                  b.attribute('r', ref);
                  if (style != 0) b.attribute('s', '$style');
                  if (val is num) {
                    b.element('v', nest: val.toString());
                  } else {
                    b.attribute('t', 'inlineStr');
                    b.element('is', nest: () {
                      b.element('t', nest: val.toString());
                    });
                  }
                });
              }
            });
            rowNum++;
          }

          writeRow(['REKAP ABSENSI KELAS ${report.className}']);
          writeRow(['Wali Kelas', report.homeroomTeacher]);
          writeRow([
            'Periode',
            '${AttendanceDateUtils.formatShortDate(report.startDate)} - ${AttendanceDateUtils.formatShortDate(report.endDate)}',
          ]);
          writeRow([]);
          writeRow(
            const [
              'No',
              'NISN',
              'Nama Siswa',
              'Hadir',
              'Izin',
              'Sakit',
              'Alpha',
              'Dispensasi',
              'Total',
            ],
            style: 1,
          );

          for (var i = 0; i < report.students.length; i++) {
            final s = report.students[i];
            writeRow([
              i + 1,
              s.nisn,
              s.studentName,
              s.hadir,
              s.izin,
              s.sakit,
              s.alpha,
              s.dispensasi,
              s.totalSessions,
            ]);
          }

          writeRow([]);
          writeRow([
            '',
            '',
            'TOTAL KELAS',
            report.totalHadir,
            report.totalIzin,
            report.totalSakit,
            report.totalAlpha,
            report.totalDispensasi,
            report.totalAll,
          ]);
        });
      },
    );
    return b.buildDocument().toXmlString();
  }

  static String _colLetter(int index) {
    return String.fromCharCode(65 + index);
  }
}
