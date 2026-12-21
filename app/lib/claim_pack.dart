import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'claim.dart';

/// The start of the claim pack line that names the incident type.
const incidentLinePrefix = 'What happened: ';

/// One part of the claim pack, with the lines it shows.
class ClaimPackSection {
  const ClaimPackSection({required this.title, required this.lines});

  final String title;
  final List<String> lines;
}

/// The claim pack: the preparation-aid notice, a summary of the claim and its evidence list,
/// which the PDF prints, followed by one page per photograph.
class ClaimPack {
  const ClaimPack({required this.claim, required this.sections});

  /// Builds the sections once, so the review step and the PDF always say the same thing.
  factory ClaimPack.of(Claim claim) {
    final photographs = claim.photos.length;
    return ClaimPack(
      claim: claim,
      sections: [
        const ClaimPackSection(title: 'About this claim pack', lines: [notice]),
        ClaimPackSection(
          title: 'Summary',
          lines: [
            'Reference: ${claim.reference}',
            'When: ${formatClaimDate(claim.occurredAt)}',
            'Where: ${claim.location}',
            '$incidentLinePrefix'
                '${_incidentTypeLabels[claim.incidentType] ?? claim.incidentType}',
            if (claim.description.isNotEmpty)
              'Description: ${claim.description}',
            if (claim.policeCaseNumber.isNotEmpty)
              'Police case number: ${claim.policeCaseNumber}',
            if (claim.insurerName.isNotEmpty) 'Insurer: ${claim.insurerName}',
            if (claim.policyNumber.isNotEmpty)
              'Policy number: ${claim.policyNumber}',
            for (final vehicle in claim.vehicles)
              'Vehicle: ${vehicle.registration}, ${vehicle.makeModel}',
            for (final person in claim.people)
              '${_roleLabels[person.role] ?? person.role}: ${person.name}',
          ],
        ),
        ClaimPackSection(
          title: 'Evidence',
          lines: [
            photographs == 1
                ? '1 accident photograph'
                : '$photographs accident photographs',
            for (final person in claim.people.where((p) => p.role == 'witness'))
              'Witness: ${person.name}',
            for (final ref in claim.dashcamRefs) 'Dashcam: ${ref.description}',
          ],
        ),
      ],
    );
  }

  /// The notice every claim pack opens with. The pack is a preparation aid, not proof of
  /// anything the insurer did.
  static const notice =
      'This claim pack is a preparation aid. It is not proof that an insurer '
      'received or accepted the claim.';

  final Claim claim;
  final List<ClaimPackSection> sections;

  /// Prints the sections on A4 with the bundled Nunito font, then one page per photograph.
  Future<Uint8List> toPdf(List<Uint8List> photos) async {
    final base = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Nunito-400.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Nunito-700.ttf'),
    );
    final document = pw.Document(
      title: 'Claim pack ${claim.reference}',
      theme: pw.ThemeData.withFont(base: base, bold: bold),
    );
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          for (final section in sections) ...[
            pw.Header(level: 0, text: section.title),
            for (final line in section.lines) pw.Text(line),
            pw.SizedBox(height: 12),
          ],
        ],
      ),
    );
    for (final photo in photos) {
      final image = pw.MemoryImage(photo);
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          build: (context) =>
              pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
        ),
      );
    }
    return document.save();
  }
}

const _incidentTypeLabels = {
  'collision': 'Collision with another vehicle',
  'single_vehicle': 'Single-vehicle accident',
  'hit_and_run': 'Hit and run',
  'parked_damage': 'Damage while parked',
  'other': 'Other',
};

const _roleLabels = {
  'driver': 'Driver',
  'passenger': 'Passenger',
  'other_party': 'Other party',
  'witness': 'Witness',
};
