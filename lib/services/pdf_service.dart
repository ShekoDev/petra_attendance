import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/site_model.dart';
import '../models/employee_model.dart';
import 'package:flutter/foundation.dart';

class PdfService {
  Future<void> generateAttendanceReport({
    required DateTime date,
    required List<ProjectSite> sites,
    required Map<int, List<Employee>> siteAssignments,
    required List<Map<String, dynamic>> vacations,
    String preparedBy = "م. عبد الناصر",
    String departureTime = "4:40 AM",
    String role = "صباحي",
  }) async {
    final pdf = pw.Document();

    pw.Font amiriRegular;
    pw.Font amiriBold;

    try {
      final fontData = await rootBundle.load("assets/fonts/Amiri-Regular.ttf");
      amiriRegular = pw.Font.ttf(fontData);
      final boldFontData = await rootBundle.load("assets/fonts/Amiri-Bold.ttf");
      amiriBold = pw.Font.ttf(boldFontData);
    } catch (e) {
      debugPrint("Font load failed: $e");
      amiriRegular = pw.Font.courier();
      amiriBold = pw.Font.courierBold();
    }

    final dayName = _getArabicDayName(date.weekday);
    final dateStr = '${date.day}-${date.month}-${date.year}';

    // Image-matched Palette
    final headerBg = PdfColor.fromHex('#D9EAD3');
    final darkGreenLabel = PdfColor.fromHex('#38761D');
    final goldLabel = PdfColor.fromHex('#BF9000');
    final yellowBg = PdfColor.fromHex('#FFFF00');
    final areaBlue = PdfColor.fromHex('#CFE2F3');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(10),
        build: (pw.Context context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              children: [
                // Day and Date Header
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text(dayName, style: pw.TextStyle(font: amiriBold, fontSize: 16, color: PdfColors.red)),
                      pw.Text(dateStr, style: pw.TextStyle(font: amiriBold, fontSize: 12, color: PdfColors.red)),
                    ],
                  ),
                ),
                pw.SizedBox(height: 5),

                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.black, width: 0.5),
                  children: [
                    // Row 1: Site Names
                    pw.TableRow(
                      decoration: pw.BoxDecoration(color: headerBg),
                      children: [
                        _buildCell('اسم الموقع', amiriBold, isLabel: true),
                        ...sites.map((s) => _buildCell(s.siteName, amiriBold)),
                        _buildCell('إجازة', amiriBold, bgColor: yellowBg),
                        _buildCell('إجازة دولية', amiriBold, bgColor: headerBg),
                      ],
                    ),

                    // Row 2: Car Numbers
                    pw.TableRow(
                      children: [
                        _buildCell('رقم السيارة', amiriBold, isLabel: true),
                        ...sites.map((s) => _buildCell(s.carsCount?.toString() ?? '-', amiriRegular)),
                        _buildCell('-', amiriRegular),
                        _buildCell('-', amiriRegular),
                      ],
                    ),

                    // Row 3: Prepared By
                    pw.TableRow(
                      children: [
                        _buildCell('تم التجهيز من', amiriBold, isLabel: true),
                        ...sites.map((s) => _buildCell(preparedBy, amiriRegular)),
                        _buildCell('-', amiriRegular),
                        _buildCell('-', amiriRegular),
                      ],
                    ),

                    // Row 4: Role
                    pw.TableRow(
                      children: [
                        _buildCell('الدور', amiriBold, isLabel: true, fontColor: PdfColors.red),
                        ...sites.map((s) => _buildCell(role, amiriBold, fontColor: PdfColors.green)),
                        _buildCell('-', amiriRegular),
                        _buildCell('-', amiriRegular),
                      ],
                    ),

                    // Row 5-19: Employees (15 slots for pixel perfection)
                    for (int i = 0; i < 15; i++)
                      pw.TableRow(
                        children: [
                          _buildCell(i == 0 ? 'الفنيين' : '', amiriBold, isLabel: true),
                          ...sites.map((s) {
                            final emps = siteAssignments[s.id]?.where((e) => !e.isDriver).toList() ?? [];
                            if (i < emps.length) {
                              final e = emps[i];
                              return _buildCell(e.name, amiriRegular, bgColor: e.skillLevel.contains('معلم') ? yellowBg : null);
                            }
                            return _buildCell('', amiriRegular);
                          }),
                          _buildCell(_getVacationName(siteAssignments[-1], i), amiriRegular),
                          _buildCell(_getVacationName(siteAssignments[-2], i), amiriRegular),
                        ],
                      ),

                    // Row: Equipment
                    pw.TableRow(
                      decoration: pw.BoxDecoration(color: yellowBg),
                      children: [
                        _buildCell('المعدات', amiriBold, isLabel: true),
                        ...sites.map((s) => _buildCell('ماكينة كور + قص', amiriRegular)),
                        _buildCell('-', amiriRegular),
                        _buildCell('-', amiriRegular),
                      ],
                    ),

                    // Row: Drivers
                    pw.TableRow(
                      children: [
                        _buildCell('السائقين', amiriBold, isLabel: true, bgColor: darkGreenLabel, fontColor: PdfColors.white),
                        ...sites.map((s) {
                          final emps = siteAssignments[s.id] ?? [];
                          final driver = emps.any((e) => e.isDriver) ? emps.firstWhere((e) => e.isDriver).name : '-';
                          return _buildCell(driver, amiriBold, fontColor: PdfColors.green900);
                        }),
                        _buildCell('-', amiriRegular),
                        _buildCell('-', amiriRegular),
                      ],
                    ),

                    // Row: Departure Time
                    pw.TableRow(
                      children: [
                        _buildCell('الوقت', amiriBold, isLabel: true, bgColor: goldLabel, fontColor: PdfColors.white),
                        ...sites.map((s) => _buildCell(departureTime, amiriBold, fontColor: PdfColors.blue)),
                        _buildCell('-', amiriRegular),
                        _buildCell('-', amiriRegular),
                      ],
                    ),

                    // Row: Area Name
                    pw.TableRow(
                      children: [
                        _buildCell('المنطقة', amiriBold, isLabel: true, bgColor: areaBlue),
                        ...sites.map((s) => _buildCell('دبي / الشارقة', amiriRegular)),
                        _buildCell('-', amiriRegular),
                        _buildCell('-', amiriRegular),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save(), name: 'Petra_Report_$dateStr.pdf');
  }

  String _getVacationName(List<Employee>? emps, int index) {
    if (emps == null || index >= emps.length) return '';
    return emps[index].name;
  }

  pw.Widget _buildCell(String text, pw.Font font, {PdfColor? bgColor, PdfColor? fontColor, bool isLabel = false}) {
    return pw.Container(
      alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 2),
      decoration: pw.BoxDecoration(color: bgColor),
      child: pw.Text(text, textAlign: pw.TextAlign.center, 
        style: pw.TextStyle(font: font, fontSize: isLabel ? 8 : 7, color: fontColor ?? PdfColors.black)),
    );
  }

  String _getArabicDayName(int weekday) {
    const days = {1: 'الاثنين', 2: 'الثلاثاء', 3: 'الأربعاء', 4: 'الخميس', 5: 'الجمعة', 6: 'السبت', 7: 'الأحد'};
    return days[weekday] ?? '';
  }
}
