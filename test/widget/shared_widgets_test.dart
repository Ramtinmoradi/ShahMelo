import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melora/core/design_system/theme/app_theme.dart';
import 'package:melora/core/design_system/widgets/artwork_widget.dart';
import 'package:melora/core/design_system/widgets/selection_checkbox.dart';
import 'package:melora/core/design_system/widgets/state_widgets.dart';
import 'package:melora/core/design_system/widgets/track_tile.dart';

void main() {
  testWidgets('ArtworkWidget passes the explicit album-art URI to its loader', (
    tester,
  ) async {
    String? requestedArtworkUri;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ArtworkWidget(
            contentUri: 'content://media/external/audio/media/501',
            artworkUri: 'content://media/external/audio/albumart/42',
            size: 64,
            loader: (uri, {String? artworkUri}) async {
              requestedArtworkUri = artworkUri;
              return null;
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      requestedArtworkUri,
      'content://media/external/audio/albumart/42',
    );
  });

  testWidgets('ArtworkWidget falls back when artwork bytes are invalid', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ArtworkWidget(
            contentUri: 'content://media/external/audio/media/invalid-artwork',
            size: 64,
            loader: (_, {String? artworkUri}) async =>
                Uint8List.fromList([0, 1, 2, 3]),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.music_note_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ArtworkWidget falls back when its loader fails', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ArtworkWidget(
            contentUri: 'content://media/external/audio/media/loader-error',
            size: 64,
            loader: (_, {String? artworkUri}) =>
                Future<Uint8List?>.error(StateError('Artwork unavailable')),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.music_note_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'TrackTile renders title, artist, and tabular duration in light theme',
    (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: TrackTile(
              title: 'Blinding Lights',
              artist: 'The Weeknd',
              duration: const Duration(minutes: 3, seconds: 20),
              showDivider: true,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Blinding Lights'), findsOneWidget);
      expect(find.text('The Weeknd'), findsOneWidget);
      expect(find.text('03:20'), findsOneWidget);

      await tester.tap(find.text('Blinding Lights'));
      expect(tapped, isTrue);
    },
  );

  testWidgets('SelectionCheckbox toggles in dark theme', (tester) async {
    var selected = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: SelectionCheckbox(
              selected: selected,
              onChanged: (value) => setState(() => selected = value),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(SelectionCheckbox));
    await tester.pumpAndSettle();
    expect(selected, isTrue);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });

  testWidgets('EmptyStateWidget invokes primary action CTA', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: EmptyStateWidget(
            icon: Icons.library_music_outlined,
            title: 'No local music found',
            message: 'Add audio files and scan again.',
            primaryActionLabel: 'Scan music',
            onPrimaryAction: () => retried = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Scan music'));
    expect(retried, isTrue);
  });
}
