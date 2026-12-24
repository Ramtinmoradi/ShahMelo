import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:melora/features/music_library/domain/entities/track.dart';
import 'package:melora/features/music_library/presentation/widgets/library_content.dart';

void main() {
  testWidgets('renders discovered tracks with fallback artwork', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light(),
        home: LibraryContent(
          tracks: [
            Track(
              id: '1',
              title: 'Local song',
              artist: 'Local artist',
              durationMs: 185000,
              sizeBytes: 10,
              dateAdded: DateTime(2026),
              contentUri: 'content://track',
            ),
          ],
        ),
      ),
    );

    expect(find.text('Local song'), findsOneWidget);
    expect(find.text('Local artist'), findsOneWidget);
    expect(find.text('3:05'), findsOneWidget);
  });
}
