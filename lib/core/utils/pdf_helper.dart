import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfHelper {
  static Future<void> generateAttendanceReport({
    required String employeeName,
    required String date,
    required String checkIn,
    required String checkOut,
    required String siteName,
  }) async {
    final pdf = pw.Document();

    // تحميل الخط العربي من الـ Assets
    final fontData = await rootBundle.load("assets/fonts/Amiri-Regular.ttf");
    final ttf = pw.Font.ttf(fontData);
    final boldFontData = await rootBundle.load("assets/fonts/Amiri-Bold.ttf");
    final ttfBold = pw.Font.ttf(boldFontData);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: ttf, bold: ttfBold),
        build: (pw.Context context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Header(
                  level: 0,
                  child: pw.Text(
                    'تقرير حضور وانصراف - شركة بترا',
                    style: pw.TextStyle(fontSize: 24, font: ttfBold),
                  ),
                ),
                pw.SizedBox(height: 20),
                _buildInfoRow('اسم الموظف:', employeeName, ttfBold, ttf),
                _buildInfoRow('التاريخ:', date, ttfBold, ttf),
                _buildInfoRow('الموقع:', siteName, ttfBold, ttf),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatusCard(
                      'وقت الحضور',
                      checkIn,
                      PdfColors.green,
                      ttfBold,
                      ttf,
                    ),
                    _buildStatusCard(
                      'وقت الانصراف',
                      checkOut,
                      PdfColors.red,
                      ttfBold,
                      ttf,
                    ),
                  ],
                ),
                pw.Spacer(),
                pw.Align(
                  alignment: pw.Alignment.centerLeft,
                  child: pw.Text(
                    'تم التوليد بواسطة نظام بترا للحضور الذكي',
                    style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    // عرض معاينة للـ PDF أو طباعته
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'attendance_report_$employeeName.pdf',
    );
  }

  static pw.Widget _buildInfoRow(
    String label,
    String value,
    pw.Font labelFont,
    pw.Font valueFont,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        children: [
          pw.Text(label, style: pw.TextStyle(font: labelFont, fontSize: 16)),
          pw.SizedBox(width: 10),
          pw.Text(value, style: pw.TextStyle(font: valueFont, fontSize: 16)),
        ],
      ),
    );
  }

  static pw.Widget _buildStatusCard(
    String label,
    String time,
    PdfColor color,
    pw.Font labelFont,
    pw.Font valueFont,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: color, width: 2),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
      ),
      child: pw.Column(
        children: [
          pw.Text(label, style: pw.TextStyle(font: labelFont, fontSize: 14)),
          pw.Text(
            time,
            style: pw.TextStyle(font: valueFont, fontSize: 18, color: color),
          ),
        ],
      ),
    );
  }
}
