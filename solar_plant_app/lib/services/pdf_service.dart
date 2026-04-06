import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class PdfService {
  final _db = FirebaseFirestore.instance;

  String _formatDate(DateTime dt) =>
      DateFormat('dd MMM yyyy').format(dt);

  // ─── Header ───────────────────────────────────────────────────
  pw.Widget _buildHeader(
      pw.Font font, String title, String subtitle) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: const pw.BoxDecoration(
        color: PdfColor.fromInt(0xFF1976D2),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Solar Plant Management',
                style: pw.TextStyle(
                  font: font,
                  fontSize: 10,
                  color: PdfColors.white,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                title,
                style: pw.TextStyle(
                  font: font,
                  fontSize: 18,
                  color: PdfColors.white,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                subtitle,
                style: pw.TextStyle(
                  font: font,
                  fontSize: 11,
                  color: PdfColors.white,
                ),
              ),
            ],
          ),
          pw.Text(
            _formatDate(DateTime.now()),
            style: pw.TextStyle(
              font: font,
              fontSize: 11,
              color: PdfColors.white,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // 1. DAILY DATA SHEET
  // ─────────────────────────────────────────────────────────────
  Future<File> generateDailyDataSheet(String plantId) async {
    final font = await PdfGoogleFonts.poppinsRegular();
    final fontBold = await PdfGoogleFonts.poppinsBold();

    final snap = await _db
        .collection('plants')
        .doc(plantId)
        .collection('hourly_data')
        .orderBy('time')
        .get();

    final plantSnap =
        await _db.collection('plants').doc(plantId).get();
    final plantName =
        plantSnap.data()?['name'] ?? plantId;

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Column(
          children: [
            _buildHeader(
                fontBold, 'Daily Data Sheet', plantName),
            pw.Padding(
              padding: const pw.EdgeInsets.all(20),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(height: 16),
                  pw.Table(
                    border: pw.TableBorder.all(
                      color: PdfColor.fromInt(0xFFE0E0E0),
                      width: 0.5,
                    ),
                    columnWidths: {
                      0: const pw.FlexColumnWidth(1.2),
                      1: const pw.FlexColumnWidth(1),
                      2: const pw.FlexColumnWidth(1),
                      3: const pw.FlexColumnWidth(1),
                      4: const pw.FlexColumnWidth(1),
                    },
                    children: [
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(
                          color: PdfColor.fromInt(0xFF1976D2),
                        ),
                        children: [
                          _tableCell('Time', fontBold,
                              isHeader: true),
                          _tableCell('MW', fontBold,
                              isHeader: true),
                          _tableCell('MWh', fontBold,
                              isHeader: true),
                          _tableCell('kV', fontBold,
                              isHeader: true),
                          _tableCell('POA (W/m²)', fontBold,
                              isHeader: true),
                        ],
                      ),
                      ...snap.docs.asMap().entries.map((entry) {
                        final i = entry.key;
                        final d = entry.value.data();
                        final isEven = i % 2 == 0;
                        return pw.TableRow(
                          decoration: pw.BoxDecoration(
                            color: isEven
                                ? PdfColor.fromInt(0xFFF5F5F5)
                                : PdfColors.white,
                          ),
                          children: [
                            _tableCell(
                                d['time'] ?? '', font),
                            _tableCell(
                                (d['mw'] ?? 0)
                                    .toStringAsFixed(1),
                                font),
                            _tableCell(
                                (d['mwh'] ?? 0)
                                    .toStringAsFixed(1),
                                font),
                            _tableCell(
                                (d['kv'] ?? 0)
                                    .toInt()
                                    .toString(),
                                font),
                            _tableCell(
                                (d['poa'] ?? 0)
                                    .toStringAsFixed(0),
                                font),
                          ],
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return _saveFile(pdf, '${plantName}_daily_data');
  }

  // ─────────────────────────────────────────────────────────────
  // 2. PLANT STATISTICS
  // ─────────────────────────────────────────────────────────────
  Future<File> generatePlantStatistics(String plantId) async {
    final font = await PdfGoogleFonts.poppinsRegular();
    final fontBold = await PdfGoogleFonts.poppinsBold();

    final plantSnap =
        await _db.collection('plants').doc(plantId).get();
    final data = plantSnap.data() ?? {};
    final plantName = data['name'] ?? plantId;

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Column(
          children: [
            _buildHeader(
                fontBold, 'Plant Statistics', plantName),
            pw.Padding(
              padding: const pw.EdgeInsets.all(20),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(height: 16),
                  pw.Text(
                    'Performance Overview',
                    style: pw.TextStyle(
                        font: fontBold, fontSize: 14),
                  ),
                  pw.SizedBox(height: 12),
                  pw.Row(
                    children: [
                      _statBox(
                        fontBold,
                        font,
                        'Daily Generation',
                        '${data['dailyMWh'] ?? 0} MWh',
                        PdfColor.fromInt(0xFF1976D2),
                      ),
                      pw.SizedBox(width: 10),
                      _statBox(
                        fontBold,
                        font,
                        'Peak Power',
                        '${data['peakMW'] ?? 0} MW',
                        PdfColor.fromInt(0xFF43A047),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 10),
                  pw.Row(
                    children: [
                      _statBox(
                        fontBold,
                        font,
                        'Total POA',
                        '${data['totalPOA'] ?? 0} W/m²',
                        PdfColor.fromInt(0xFFFB8C00),
                      ),
                      pw.SizedBox(width: 10),
                      _statBox(
                        fontBold,
                        font,
                        'Voltage',
                        '${data['voltage'] ?? 0} kV',
                        PdfColor.fromInt(0xFF8E24AA),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 10),
                  pw.Row(
                    children: [
                      _statBox(
                        fontBold,
                        font,
                        'Status',
                        (data['hasFault'] ?? false)
                            ? 'FAULT'
                            : 'Normal',
                        (data['hasFault'] ?? false)
                            ? PdfColor.fromInt(0xFFE53935)
                            : PdfColor.fromInt(0xFF43A047),
                      ),
                      pw.SizedBox(width: 10),
                      _statBox(
                        fontBold,
                        font,
                        'Capacity',
                        '${((data['capacityPercent'] ?? 0) * 100).toStringAsFixed(0)}%',
                        PdfColor.fromInt(0xFF00ACC1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return _saveFile(pdf, '${plantName}_statistics');
  }

  // ─────────────────────────────────────────────────────────────
  // 3. O&M REPORT — client side filter (no index needed)
  // ─────────────────────────────────────────────────────────────
  Future<File> generateOmReport(String plantId) async {
    final font = await PdfGoogleFonts.poppinsRegular();
    final fontBold = await PdfGoogleFonts.poppinsBold();

    // Saare tickets fetch karo pehle
    final snap = await _db
        .collection('om_tickets')
        .orderBy('createdAt', descending: true)
        .get();

    // Client side filter ✅
    final docs = snap.docs.where((doc) {
      if (plantId == 'all') return true;
      final d = doc.data() as Map<String, dynamic>;
      return (d['plant'] ?? '')
              .toString()
              .toLowerCase() ==
          plantId.toLowerCase();
    }).toList();

    final displayName = plantId == 'all'
        ? 'All Plants'
        : plantId[0].toUpperCase() + plantId.substring(1);

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Column(
          children: [
            _buildHeader(fontBold, 'O&M Report', displayName),
            pw.Padding(
              padding: const pw.EdgeInsets.all(20),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(height: 16),
                  // Summary row
                  pw.Row(
                    children: [
                      _statBox(
                        fontBold,
                        font,
                        'Total Tickets',
                        '${docs.length}',
                        PdfColor.fromInt(0xFF1976D2),
                      ),
                      pw.SizedBox(width: 10),
                      _statBox(
                        fontBold,
                        font,
                        'Open',
                        '${docs.where((d) => (d.data() as Map)['status'] == 'open').length}',
                        PdfColor.fromInt(0xFFFB8C00),
                      ),
                      pw.SizedBox(width: 10),
                      _statBox(
                        fontBold,
                        font,
                        'Resolved',
                        '${docs.where((d) => (d.data() as Map)['status'] == 'resolved').length}',
                        PdfColor.fromInt(0xFF43A047),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 16),
                  // Tickets table
                  docs.isEmpty
                      ? pw.Text(
                          'No tickets found for $displayName',
                          style: pw.TextStyle(
                              font: font, fontSize: 12),
                        )
                      : pw.Table(
                          border: pw.TableBorder.all(
                            color: PdfColor.fromInt(0xFFE0E0E0),
                            width: 0.5,
                          ),
                          columnWidths: {
                            0: const pw.FlexColumnWidth(0.8),
                            1: const pw.FlexColumnWidth(2),
                            2: const pw.FlexColumnWidth(0.8),
                            3: const pw.FlexColumnWidth(0.8),
                            4: const pw.FlexColumnWidth(0.8),
                          },
                          children: [
                            pw.TableRow(
                              decoration: const pw.BoxDecoration(
                                color:
                                    PdfColor.fromInt(0xFF1976D2),
                              ),
                              children: [
                                _tableCell('ID', fontBold,
                                    isHeader: true),
                                _tableCell('Title', fontBold,
                                    isHeader: true),
                                _tableCell('Type', fontBold,
                                    isHeader: true),
                                _tableCell('Plant', fontBold,
                                    isHeader: true),
                                _tableCell('Status', fontBold,
                                    isHeader: true),
                              ],
                            ),
                            ...docs.asMap().entries.map((entry) {
                              final i = entry.key;
                              final d = entry.value.data()
                                  as Map<String, dynamic>;
                              final isEven = i % 2 == 0;
                              return pw.TableRow(
                                decoration: pw.BoxDecoration(
                                  color: isEven
                                      ? PdfColor.fromInt(
                                          0xFFF5F5F5)
                                      : PdfColors.white,
                                ),
                                children: [
                                  _tableCell(
                                      entry.value.id.length >= 6
                                          ? entry.value.id
                                              .substring(0, 6)
                                          : entry.value.id,
                                      font),
                                  _tableCell(
                                      d['title'] ?? '', font),
                                  _tableCell(
                                      (d['type'] ?? '')
                                          .toString()
                                          .toUpperCase(),
                                      font),
                                  _tableCell(
                                      d['plant'] ?? '', font),
                                  _tableCell(
                                      d['status'] ?? '', font),
                                ],
                              );
                            }),
                          ],
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return _saveFile(pdf, 'om_report_$plantId');
  }

  // ─────────────────────────────────────────────────────────────
  // 4. PRODUCTION SUMMARY
  // ─────────────────────────────────────────────────────────────
  Future<File> generateProductionSummary(String plantId) async {
    final font = await PdfGoogleFonts.poppinsRegular();
    final fontBold = await PdfGoogleFonts.poppinsBold();

    final plantsSnap = await _db.collection('plants').get();

    // Client side filter
    final docs = plantsSnap.docs.where((doc) {
      if (plantId == 'all') return true;
      return doc.id.toLowerCase() == plantId.toLowerCase();
    }).toList();

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Column(
          children: [
            _buildHeader(
              fontBold,
              'Production Summary',
              plantId == 'all'
                  ? 'All Plants'
                  : plantId[0].toUpperCase() +
                      plantId.substring(1),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(20),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(height: 16),
                  pw.Table(
                    border: pw.TableBorder.all(
                      color: PdfColor.fromInt(0xFFE0E0E0),
                      width: 0.5,
                    ),
                    columnWidths: {
                      0: const pw.FlexColumnWidth(1.5),
                      1: const pw.FlexColumnWidth(1),
                      2: const pw.FlexColumnWidth(1),
                      3: const pw.FlexColumnWidth(1),
                      4: const pw.FlexColumnWidth(1),
                    },
                    children: [
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(
                          color: PdfColor.fromInt(0xFF1976D2),
                        ),
                        children: [
                          _tableCell('Plant', fontBold,
                              isHeader: true),
                          _tableCell('Daily MWh', fontBold,
                              isHeader: true),
                          _tableCell('Peak MW', fontBold,
                              isHeader: true),
                          _tableCell('Capacity', fontBold,
                              isHeader: true),
                          _tableCell('Status', fontBold,
                              isHeader: true),
                        ],
                      ),
                      ...docs.asMap().entries.map((entry) {
                        final i = entry.key;
                        final d = entry.value.data();
                        final isEven = i % 2 == 0;
                        return pw.TableRow(
                          decoration: pw.BoxDecoration(
                            color: isEven
                                ? PdfColor.fromInt(0xFFF5F5F5)
                                : PdfColors.white,
                          ),
                          children: [
                            _tableCell(
                                d['name'] ?? '', font),
                            _tableCell(
                                '${d['dailyMWh'] ?? 0} MWh',
                                font),
                            _tableCell(
                                '${d['peakMW'] ?? 0} MW',
                                font),
                            _tableCell(
                                '${((d['capacityPercent'] ?? 0) * 100).toStringAsFixed(0)}%',
                                font),
                            _tableCell(
                                (d['hasFault'] ?? false)
                                    ? 'Fault'
                                    : 'Normal',
                                font),
                          ],
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return _saveFile(pdf, 'production_summary_$plantId');
  }

  // ─────────────────────────────────────────────────────────────
  // 5. MONTHLY ENERGY
  // ─────────────────────────────────────────────────────────────
  Future<File> generateMonthlyEnergy(String plantId) async {
    final font = await PdfGoogleFonts.poppinsRegular();
    final fontBold = await PdfGoogleFonts.poppinsBold();

    final summarySnap =
        await _db.collection('summary').doc('today').get();
    final data = summarySnap.data() ?? {};

    // Agar specific plant select hai to us plant ki data bhi fetch karo
    Map<String, dynamic> plantData = {};
    if (plantId != 'all') {
      final plantSnap =
          await _db.collection('plants').doc(plantId).get();
      plantData = plantSnap.data() ?? {};
    }

    final displayName = plantId == 'all'
        ? 'All Plants'
        : plantId[0].toUpperCase() + plantId.substring(1);

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Column(
          children: [
            _buildHeader(
              fontBold,
              'Monthly Energy Report',
              '${DateFormat('MMMM yyyy').format(DateTime.now())} — $displayName',
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(20),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(height: 16),
                  // Summary stats
                  pw.Row(
                    children: [
                      _statBox(
                        fontBold,
                        font,
                        'Monthly MWh',
                        '${data['monthlyMWh'] ?? 0} MWh',
                        PdfColor.fromInt(0xFF1976D2),
                      ),
                      pw.SizedBox(width: 10),
                      _statBox(
                        fontBold,
                        font,
                        "Today's MWh",
                        '${data['totalMWh'] ?? 0} MWh',
                        PdfColor.fromInt(0xFF43A047),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 10),
                  pw.Row(
                    children: [
                      _statBox(
                        fontBold,
                        font,
                        'Irradiance',
                        '${data['irradiance'] ?? 0} W/m²',
                        PdfColor.fromInt(0xFFFB8C00),
                      ),
                      pw.SizedBox(width: 10),
                      _statBox(
                        fontBold,
                        font,
                        'Ambient Temp',
                        '${data['ambientTemp'] ?? 0}°C',
                        PdfColor.fromInt(0xFFE53935),
                      ),
                    ],
                  ),
                  // Specific plant data
                  if (plantId != 'all') ...[
                    pw.SizedBox(height: 10),
                    pw.Row(
                      children: [
                        _statBox(
                          fontBold,
                          font,
                          'Plant Daily MWh',
                          '${plantData['dailyMWh'] ?? 0} MWh',
                          PdfColor.fromInt(0xFF8E24AA),
                        ),
                        pw.SizedBox(width: 10),
                        _statBox(
                          fontBold,
                          font,
                          'Peak MW',
                          '${plantData['peakMW'] ?? 0} MW',
                          PdfColor.fromInt(0xFF00ACC1),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return _saveFile(pdf, 'monthly_energy_$plantId');
  }

  // ─────────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────────
  Future<File> _saveFile(pw.Document pdf, String name) async {
    final dir = await getApplicationDocumentsDirectory();
    final dateStr =
        DateFormat('yyyy-MM-dd').format(DateTime.now());
    final file =
        File('${dir.path}/${name}_$dateStr.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  Future<void> shareFile(File file) async {
    await Share.shareXFiles([XFile(file.path)]);
  }

  Future<void> previewPdf(File file) async {
    await Printing.sharePdf(
        bytes: await file.readAsBytes());
  }

  pw.Widget _tableCell(String text, pw.Font font,
      {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(
          horizontal: 8, vertical: 6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          font: font,
          fontSize: isHeader ? 10 : 9,
          color:
              isHeader ? PdfColors.white : PdfColors.black,
        ),
      ),
    );
  }

  pw.Widget _statBox(pw.Font fontBold, pw.Font font,
      String label, String value, PdfColor color) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(14),
        decoration: pw.BoxDecoration(
          color: color,
          borderRadius: const pw.BorderRadius.all(
              pw.Radius.circular(8)),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              label,
              style: pw.TextStyle(
                font: font,
                fontSize: 10,
                color: PdfColors.white,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              value,
              style: pw.TextStyle(
                font: fontBold,
                fontSize: 16,
                color: PdfColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}