import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:asphalt/claim.dart';
import 'package:asphalt/claim_pack.dart';

/// The notice every claim pack opens with, because the pack is only a preparation aid.
const notice =
    'This claim pack is a preparation aid. It is not proof that an insurer '
    'received or accepted the claim.';

/// A small JPEG, so the PDF has a real photograph to embed.
final tinyJpeg = base64Decode(
  '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAMCAgICAgMCAgIDAwMDBAYEBAQEBAgGBgUGCQgKCgkICQkKDA8MCgsOCwkJDRENDg8QEBEQCgwSExIQEw8QEBD/2wBDAQMDAwQDBAgEBAgQCwkLEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBD/wAARCAAIAAgDAREAAhEBAxEB/8QAFAABAAAAAAAAAAAAAAAAAAAAB//EABQQAQAAAAAAAAAAAAAAAAAAAAD/xAAVAQEBAAAAAAAAAAAAAAAAAAAHCP/EABQRAQAAAAAAAAAAAAAAAAAAAAD/2gAMAwEAAhEDEQA/ADxXoUf/2Q==',
);

/// The claim the two tests work with: two photographs, a witness and a dashcam
/// reference, at 20 November 2026, 08:15.
final claim = Claim(
  id: '0123456789abcdef0123456789abcdef',
  reference: 'AS-7K3QXM',
  status: 'draft',
  missing: const [],
  occurredAt: DateTime(2026, 11, 20, 8, 15),
  location: 'N1 Bellville off-ramp',
  incidentType: 'collision',
  description: '',
  policeCaseNumber: '',
  insurerName: 'Example Insure',
  policyNumber: 'POL-0042',
  vehicles: const [
    Vehicle(registration: 'CA 123-456', makeModel: 'Toyota Corolla'),
  ],
  people: const [Person(role: 'witness', name: 'Lee Naidoo', phone: '')],
  dashcamRefs: const [DashcamRef(description: 'SD card in the glovebox')],
  photos: [
    Photo(
      id: 'photo-1',
      contentType: 'image/jpeg',
      addedAt: DateTime(2026, 11, 20, 6, 16),
    ),
    Photo(
      id: 'photo-2',
      contentType: 'image/jpeg',
      addedAt: DateTime(2026, 11, 20, 6, 17),
    ),
  ],
  createdAt: DateTime(2026, 11, 20, 6, 16),
  updatedAt: DateTime(2026, 11, 20, 6, 17),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'the pack opens with the notice, then the summary and the evidence list',
    () {
      final pack = ClaimPack.of(claim);

      expect(pack.sections.first.lines.first, notice);

      final summary = pack.sections
          .firstWhere((section) => section.title == 'Summary')
          .lines
          .join('\n');
      expect(summary, contains('AS-7K3QXM'));
      expect(summary, contains('20 November 2026, 08:15'));
      expect(summary, contains('N1 Bellville off-ramp'));
      expect(summary, contains('Collision with another vehicle'));

      final evidence = pack.sections
          .firstWhere((section) => section.title == 'Evidence')
          .lines
          .join('\n');
      expect(evidence, contains('2 accident photographs'));
      expect(evidence, contains('Lee Naidoo'));
      expect(evidence, contains('SD card in the glovebox'));
    },
  );

  test('the PDF embeds the Nunito font', () async {
    final bytes = await ClaimPack.of(claim)
        .toPdf([Uint8List.fromList(tinyJpeg)]);

    expect(latin1.decode(bytes), contains('Nunito'));
  });

  test('the PDF has the summary and one page per photograph', () async {
    final bytes = await ClaimPack.of(claim)
        .toPdf([Uint8List.fromList(tinyJpeg), Uint8List.fromList(tinyJpeg)]);

    expect(bytes.sublist(0, 4), [0x25, 0x50, 0x44, 0x46]);
    final text = latin1.decode(bytes);
    expect(RegExp(r'/Type\s*/Page(?!s)').allMatches(text).length, 3);
  });
}
