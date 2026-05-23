import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/employee_model.dart';
import '../models/site_model.dart';

class ReportService {
  static Future<void> generateDailyReport({
    required DateTime date,
    required String shift,
    required String preparedBy,
    required String departureTime,
    required List<ProjectSite> sites,
    required List<dynamic> distributions,
    required List<dynamic> vacations,
  }) async {
    final pdf = pw.Document();
    
    // Load Arabic Font
    final fontData = await rootBundle.load("assets/fonts/Amiri-Regular.ttf");
    final ttf = pw.Font.ttf(fontData);
    final fontBoldData = await rootBundle.load("assets/fonts/Amiri-Bold.ttf");
    final ttfBold = pw.Font.ttf(fontBoldData);

    final dateStr = DateFormat('yyyy/MM/dd').format(date);
    final dayName = _getDayNameArabic(date);

    // Filter sites to only show those that have workers today
    final activeSites = sites.where((s) => distributions.any((d) => d['site_id'] == s.id)).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(10),
        theme: pw.ThemeData.withFont(base: ttf, bold: ttfBold),
        textDirection: pw.TextDirection.rtl,
        build: (context) => [
          _buildHeader(dayName, dateStr, ttfBold),
          pw.SizedBox(height: 5),
          _buildExcelSheet(activeSites, distributions, vacations, preparedBy, departureTime, shift, ttf, ttfBold),
        ],
      ),
    );

    // This shows the preview where user can click SAVE or PRINT
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Petra_Sheet_${dateStr.replaceAll('/', '_')}.pdf',
    );
  }

  static pw.Widget _buildHeader(String day, String date, pw.Font fontBold) {
    return pw.Center(
      child: pw.Column(
        children: [
          pw.Text(day, style: pw.TextStyle(font: fontBold, fontSize: 16, color: PdfColors.red900)),
          pw.Text(date, style: pw.TextStyle(font: fontBold, fontSize: 12, color: PdfColors.red900)),
        ],
      ),
    );
  }

  static pw.Widget _buildExcelSheet(
    List<ProjectSite> sites,
    List<dynamic> distributions,
    List<dynamic> vacations,
    String preparedBy,
    String departureTime,
    String shift,
    pw.Font font,
    pw.Font fontBold,
  ) {
    // Colors based on the reference image
    const headerGreen = PdfColor.fromInt(0xFFC6EFCE);
    const subHeaderGrey = PdfColor.fromInt(0xFFF2F2F2);
    const locationBlue = PdfColor.fromInt(0xFFDDEBF7);
    const departureYellow = PdfColor.fromInt(0xFFFFF2CC);
    const vacationHeaderBlue = PdfColor.fromInt(0xFFD9E1F2);
    const footerGreen = PdfColor.fromInt(0xFFE2F0D9);

    // Grouping
    Map<int, List<Employee>> siteEmps = {};
    for (var d in distributions) {
      final sId = d['site_id'] as int;
      if (!siteEmps.containsKey(sId)) siteEmps[sId] = [];
      if (d['employees'] != null) siteEmps[sId]!.add(Employee.fromJson(d['employees']));
    }

    int maxRows = 15; // Standard Excel sheet height
    for (var emps in siteEmps.values) {
      if (emps.length > maxRows) maxRows = emps.length;
    }
    if (vacations.length > maxRows) maxRows = vacations.length;

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.black, width: 0.5),
      columnWidths: {
        for (int i = 0; i < sites.length; i++) i: const pw.FlexColumnWidth(1),
        sites.length: const pw.FixedColumnWidth(120), // Vacation column
      },
      children: [
        // Row 1: Site Names
        pw.TableRow(
          children: [
            ...sites.map((s) => _cell(s.siteName, fontBold, headerGreen, fontSize: 9)),
            _cell('إجازة', fontBold, vacationHeaderBlue, fontSize: 9),
          ],
        ),

        // Row 2: Prepared By
        pw.TableRow(
          children: [
            ...sites.map((s) => _cell('المسؤول: $preparedBy', font, subHeaderGrey, fontSize: 8)),
            _cell('', font, PdfColors.white),
          ],
        ),

        // Row 3: Shift
        pw.TableRow(
          children: [
            ...sites.map((s) => _cell('الدوام: $shift', font, subHeaderGrey, fontSize: 8)),
            _cell('', font, PdfColors.white),
          ],
        ),

        // Row 4: Location
        pw.TableRow(
          children: [
            ...sites.map((s) => _cell(s.location ?? 'غير محدد', font, locationBlue, fontSize: 7)),
            _cell('', font, PdfColors.white),
          ],
        ),

        // Row 5: Departure Time
        pw.TableRow(
          children: [
            ...sites.map((s) => _cell('الانطلاق: $departureTime', fontBold, departureYellow, fontSize: 8)),
            _cell('', font, PdfColors.white),
          ],
        ),

        // Technicians / Data Rows
        ...List.generate(maxRows, (rowIndex) {
          return pw.TableRow(
            children: [
              ...sites.map((site) {
                final emps = siteEmps[site.id] ?? [];
                final name = rowIndex < emps.length ? emps[rowIndex].name : '';
                return _cell(name, font, PdfColors.white, fontSize: 9);
              }),
              _cell(
                rowIndex < vacations.length ? (vacations[rowIndex]['employees']?['name'] ?? '') : '',
                font,
                PdfColors.white,
                fontSize: 9,
                textColor: PdfColors.red900,
              ),
            ],
          );
        }),

        // Summary Row: Machines
        pw.TableRow(
          children: [
            ...sites.map((s) => _cell('الماكينات: ${s.machinesCount ?? 0}', font, footerGreen, fontSize: 8)),
            _cell('', font, PdfColors.white),
          ],
        ),

        // Summary Row: Cars
        pw.TableRow(
          children: [
            ...sites.map((s) => _cell('السيارات: ${s.carsCount ?? 0}', font, departureYellow, fontSize: 8)),
            _cell('', font, PdfColors.white),
          ],
        ),

        // Total Count
        pw.TableRow(
          children: [
            ...sites.map((s) => _cell('عدد العمال: ${siteEmps[s.id]?.length ?? 0}', fontBold, headerGreen, fontSize: 8)),
            _cell('الإجمالي: ${vacations.length}', fontBold, vacationHeaderBlue, fontSize: 8),
          ],
        ),
      ],
    );
  }

  static pw.Widget _cell(String text, pw.Font font, PdfColor bgColor, {double fontSize = 9, PdfColor textColor = PdfColors.black}) {
    return pw.Container(
      alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 1),
      color: bgColor,
      height: 22,
      child: pw.Text(
        text,
        style: pw.TextStyle(font: font, fontSize: fontSize, color: textColor),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static String _getDayNameArabic(DateTime date) {
    switch (date.weekday) {
      case 1: return 'الاثنين';
      case 2: return 'الثلاثاء';
      case 3: return 'الأربعاء';
      case 4: return 'الخميس';
      case 5: return 'الجمعة';
      case 6: return 'السبت';
      case 7: return 'الأحد';
      default: return '';
    }
  }
}
