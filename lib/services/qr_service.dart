import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/missing_person_model.dart';
import '../utils/app_colors.dart';

class QRService {
  static Widget generateQRCodeWidget(MissingPerson person, {double size = 200}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Missing Person QR Code',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          QrImageView(
            data: _generateQRData(person),
            version: QrVersions.auto,
            size: size,
            gapless: false,
            errorStateBuilder: (cxt, err) {
              return Container(
                child: Center(
                  child: Text(
                    'Something went wrong...',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            person.name,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  static String _generateQRData(MissingPerson person) {
    // Create a structured data string for the QR code
    return 'MISSING_PERSON:'
        'NAME:${person.name}|'
        'AGE:${person.age}|'
        'GENDER:${person.gender}|'
        'LAST_SEEN:${person.lastSeenLocation}|'
        'DATE:${person.lastSeenDate.toString()}|'
        'REPORTER:${person.reporterName}|'
        'PHONE:${person.reporterPhone}|'
        'EMAIL:${person.reporterEmail}|'
        'DESCRIPTION:${person.description}';
  }

  static Future<Uint8List?> generateQRCodeImage(
    MissingPerson person, {
    double size = 200,
  }) async {
    try {
      final qrValidationResult = QrValidator.validate(
        data: _generateQRData(person),
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.L,
      );

      if (qrValidationResult.status == QrValidationStatus.valid) {
        final qrCode = qrValidationResult.qrCode!;
        final painter = QrPainter.withQr(
          qr: qrCode,
          color: const Color(0xFF000000),
          gapless: true,
          embeddedImageStyle: null,
          embeddedImage: null,
        );

        final picData = await painter.toImageData(size);
        return picData!.buffer.asUint8List();
      }
    } catch (e) {
      print('Error generating QR code: $e');
    }
    return null;
  }

  static Future<Widget> generateQRCodeFromGlobalKey(
    GlobalKey key, {
    double size = 200,
  }) async {
    try {
      RenderRepaintBoundary? boundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      
      if (boundary != null) {
        ui.Image image = await boundary.toImage(pixelRatio: 3.0);
        ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        
        if (byteData != null) {
          Uint8List pngBytes = byteData.buffer.asUint8List();
          return Image.memory(pngBytes);
        }
      }
    } catch (e) {
      print('Error converting widget to image: $e');
    }
    
    return Container(
      width: size,
      height: size,
      color: Colors.grey[300],
      child: const Center(
        child: Text('Error generating QR'),
      ),
    );
  }
}