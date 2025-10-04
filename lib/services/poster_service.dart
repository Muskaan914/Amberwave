import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/missing_person_model.dart';

class PosterService {
  static Future<Uint8List> generateMissingPersonPoster(
    MissingPerson person,
    Uint8List? imageBytes,
  ) async {
    final pdf = pw.Document();
    
    // Load fonts
    final fontRegular = await rootBundle.load('fonts/Roboto-Regular.ttf');
    final fontBold = await rootBundle.load('fonts/Roboto-Bold.ttf');
    
    final ttfRegular = pw.Font.ttf(fontRegular);
    final ttfBold = pw.Font.ttf(fontBold);
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#FFC107'),
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Column(
                  children: [
                    pw.Text(
                      'MISSING PERSON',
                      style: pw.TextStyle(
                        font: ttfBold,
                        fontSize: 36,
                        color: PdfColors.white,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Please help us find this person',
                      style: pw.TextStyle(
                        font: ttfRegular,
                        fontSize: 16,
                        color: PdfColors.white,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                  ],
                ),
              ),
              
              pw.SizedBox(height: 30),
              
              // Main Content Row
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Left Column - Image
                  pw.Expanded(
                    flex: 2,
                    child: pw.Column(
                      children: [
                        if (imageBytes != null) ...[
                          pw.Container(
                            width: 200,
                            height: 250,
                            decoration: pw.BoxDecoration(
                              border: pw.Border.all(
                                color: PdfColor.fromHex('#E2E8F0'),
                                width: 2,
                              ),
                              borderRadius: pw.BorderRadius.circular(10),
                            ),
                            child: pw.Image(
                              pw.MemoryImage(imageBytes),
                              fit: pw.BoxFit.cover,
                            ),
                          ),
                        ] else ...[
                          pw.Container(
                            width: 200,
                            height: 250,
                            decoration: pw.BoxDecoration(
                              color: PdfColor.fromHex('#F7FAFC'),
                              border: pw.Border.all(
                                color: PdfColor.fromHex('#E2E8F0'),
                                width: 2,
                              ),
                              borderRadius: pw.BorderRadius.circular(10),
                            ),
                            child: pw.Center(
                              child: pw.Text(
                                'No Photo\nAvailable',
                                style: pw.TextStyle(
                                  font: ttfRegular,
                                  fontSize: 16,
                                  color: PdfColor.fromHex('#718096'),
                                ),
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                        
                        pw.SizedBox(height: 20),
                        
                        // Status Badge
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: pw.BoxDecoration(
                            color: person.isFound 
                                ? PdfColor.fromHex('#38A169')
                                : PdfColor.fromHex('#E53E3E'),
                            borderRadius: pw.BorderRadius.circular(20),
                          ),
                          child: pw.Text(
                            person.isFound ? 'FOUND' : 'STILL MISSING',
                            style: pw.TextStyle(
                              font: ttfBold,
                              fontSize: 14,
                              color: PdfColors.white,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  pw.SizedBox(width: 30),
                  
                  // Right Column - Details
                  pw.Expanded(
                    flex: 3,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        // Name
                        pw.Text(
                          person.name.toUpperCase(),
                          style: pw.TextStyle(
                            font: ttfBold,
                            fontSize: 32,
                            color: PdfColor.fromHex('#2D3748'),
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        
                        pw.SizedBox(height: 20),
                        
                        // Basic Info
                        _buildInfoRow('Age:', '${person.age} years old', ttfBold, ttfRegular),
                        _buildInfoRow('Gender:', person.gender, ttfBold, ttfRegular),
                        _buildInfoRow('Height:', person.additionalInfo['height'] ?? 'Unknown', ttfBold, ttfRegular),
                        _buildInfoRow('Weight:', person.additionalInfo['weight'] ?? 'Unknown', ttfBold, ttfRegular),
                        
                        pw.SizedBox(height: 20),
                        
                        // Last Seen Information
                        pw.Container(
                          padding: const pw.EdgeInsets.all(15),
                          decoration: pw.BoxDecoration(
                            color: PdfColor.fromHex('#FFF9C4'),
                            borderRadius: pw.BorderRadius.circular(8),
                            border: pw.Border.all(
                              color: PdfColor.fromHex('#FFC107'),
                              width: 1,
                            ),
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'LAST SEEN',
                                style: pw.TextStyle(
                                  font: ttfBold,
                                  fontSize: 16,
                                  color: PdfColor.fromHex('#FF8F00'),
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.SizedBox(height: 8),
                              pw.Text(
                                'Location: ${person.lastSeenLocation}',
                                style: pw.TextStyle(
                                  font: ttfRegular,
                                  fontSize: 14,
                                  color: PdfColor.fromHex('#2D3748'),
                                ),
                              ),
                              pw.SizedBox(height: 4),
                              pw.Text(
                                'Date: ${DateFormat('MMMM dd, yyyy').format(person.lastSeenDate)}',
                                style: pw.TextStyle(
                                  font: ttfRegular,
                                  fontSize: 14,
                                  color: PdfColor.fromHex('#2D3748'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        pw.SizedBox(height: 20),
                        
                        // Description
                        pw.Text(
                          'DESCRIPTION',
                          style: pw.TextStyle(
                            font: ttfBold,
                            fontSize: 16,
                            color: PdfColor.fromHex('#2D3748'),
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          person.description,
                          style: pw.TextStyle(
                            font: ttfRegular,
                            fontSize: 14,
                            color: PdfColor.fromHex('#4A5568'),
                            lineSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              pw.Spacer(),
              
              // Contact Information Footer
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#2D3748'),
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Column(
                  children: [
                    pw.Text(
                      'IF YOU HAVE ANY INFORMATION',
                      style: pw.TextStyle(
                        font: ttfBold,
                        fontSize: 18,
                        color: PdfColors.white,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 10),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                      children: [
                        pw.Column(
                          children: [
                            pw.Text(
                              'Contact Person',
                              style: pw.TextStyle(
                                font: ttfBold,
                                fontSize: 12,
                                color: PdfColor.fromHex('#FFC107'),
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              person.reporterName,
                              style: pw.TextStyle(
                                font: ttfRegular,
                                fontSize: 14,
                                color: PdfColors.white,
                              ),
                            ),
                          ],
                        ),
                        pw.Column(
                          children: [
                            pw.Text(
                              'Phone Number',
                              style: pw.TextStyle(
                                font: ttfBold,
                                fontSize: 12,
                                color: PdfColor.fromHex('#FFC107'),
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              person.reporterPhone,
                              style: pw.TextStyle(
                                font: ttfBold,
                                fontSize: 16,
                                color: PdfColors.white,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        pw.Column(
                          children: [
                            pw.Text(
                              'Email',
                              style: pw.TextStyle(
                                font: ttfBold,
                                fontSize: 12,
                                color: PdfColor.fromHex('#FFC107'),
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              person.reporterEmail,
                              style: pw.TextStyle(
                                font: ttfRegular,
                                fontSize: 14,
                                color: PdfColors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 15),
                    pw.Text(
                      'Please contact local authorities: Police (100) • Emergency (112)',
                      style: pw.TextStyle(
                        font: ttfRegular,
                        fontSize: 12,
                        color: PdfColor.fromHex('#A0AEC0'),
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Report Date: ${DateFormat('MMMM dd, yyyy').format(person.reportDate)} • Case ID: ${person.id}',
                      style: pw.TextStyle(
                        font: ttfRegular,
                        fontSize: 10,
                        color: PdfColor.fromHex('#718096'),
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
    
    return pdf.save();
  }

  static pw.Widget _buildInfoRow(String label, String value, pw.Font boldFont, pw.Font regularFont) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 80,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                font: boldFont,
                fontSize: 14,
                color: PdfColor.fromHex('#4A5568'),
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                font: regularFont,
                fontSize: 14,
                color: PdfColor.fromHex('#2D3748'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Future<Uint8List> generateCompactPoster(MissingPerson person, Uint8List? imageBytes) async {
    final pdf = pw.Document();
    
    // Load fonts
    final fontRegular = await rootBundle.load('fonts/Roboto-Regular.ttf');
    final fontBold = await rootBundle.load('fonts/Roboto-Bold.ttf');
    
    final ttfRegular = pw.Font.ttf(fontRegular);
    final ttfBold = pw.Font.ttf(fontBold);
    
    pdf.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(210 * PdfPageFormat.mm, 297 * PdfPageFormat.mm), // A4
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) {
          return pw.Column(
            children: [
              // Generate 2 compact posters per A4 page
              _buildCompactPosterContent(person, imageBytes, ttfBold, ttfRegular),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 20),
              _buildCompactPosterContent(person, imageBytes, ttfBold, ttfRegular),
            ],
          );
        },
      ),
    );
    
    return pdf.save();
  }

  static pw.Widget _buildCompactPosterContent(
    MissingPerson person,
    Uint8List? imageBytes,
    pw.Font boldFont,
    pw.Font regularFont,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColor.fromHex('#E2E8F0'), width: 2),
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Row(
        children: [
          // Image
          if (imageBytes != null) ...[
            pw.Container(
              width: 80,
              height: 100,
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Image(
                pw.MemoryImage(imageBytes),
                fit: pw.BoxFit.cover,
              ),
            ),
          ] else ...[
            pw.Container(
              width: 80,
              height: 100,
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#F7FAFC'),
                border: pw.Border.all(color: PdfColor.fromHex('#E2E8F0')),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Center(
                child: pw.Text(
                  'No Photo',
                  style: pw.TextStyle(
                    font: regularFont,
                    fontSize: 8,
                    color: PdfColor.fromHex('#718096'),
                  ),
                ),
              ),
            ),
          ],
          
          pw.SizedBox(width: 15),
          
          // Details
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'MISSING PERSON',
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 16,
                    color: PdfColor.fromHex('#E53E3E'),
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  person.name,
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 20,
                    color: PdfColor.fromHex('#2D3748'),
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  'Age: ${person.age} • Gender: ${person.gender}',
                  style: pw.TextStyle(
                    font: regularFont,
                    fontSize: 12,
                    color: PdfColor.fromHex('#4A5568'),
                  ),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  'Last seen: ${person.lastSeenLocation}',
                  style: pw.TextStyle(
                    font: regularFont,
                    fontSize: 11,
                    color: PdfColor.fromHex('#4A5568'),
                  ),
                  maxLines: 2,
                ),
                pw.SizedBox(height: 8),
                pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#2D3748'),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Text(
                    'Contact: ${person.reporterPhone}',
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 12,
                      color: PdfColors.white,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}