import 'package:clone_mp/models/song_model.dart';
import 'package:clone_mp/screen/wrapped/wrapped_slides.dart';
import 'package:clone_mp/services/wrapped_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

WrappedSummary _sampleSummary() {
  final songs = List.generate(5, (i) {
    final song = SongModel(
      id: 'song_$i',
      name: 'Track $i',
      artist: 'Artist $i',
      album: 'Album $i',
      imageUrl: '',
      downloadUrl: '',
      hasLyrics: false,
      genre: 'Desi Hip Hop',
      language: 'Hindi',
      playedAt: DateTime(2026, 1, 1, 9, 15),
    );
    return WrappedSongStat(
      song: song,
      playCount: 25 - i * 3,
      listenedSeconds: (25 - i * 3) * 180,
    );
  });

  return WrappedSummary(
    year: 2026,
    userName: 'Mohit',
    totalMinutes: 2035,
    totalSeconds: 2035 * 60,
    totalPlays: 142,
    firstSong: songs.first.song,
    firstSongPlayedAt: DateTime(2026, 1, 1, 9, 15),
    topSongs: songs,
    topArtists: [
      const WrappedArtistStat(
        name: 'Seedhe Maut',
        playCount: 40,
        listenedSeconds: 7200,
      ),
      const WrappedArtistStat(
        name: 'Karma',
        playCount: 30,
        listenedSeconds: 5400,
      ),
    ],
    topAlbums: [
      const WrappedAlbumStat(
        name: 'Nayaab',
        artist: 'Seedhe Maut',
        imageUrl: '',
        playCount: 35,
        listenedSeconds: 6300,
      ),
      const WrappedAlbumStat(
        name: 'Lunch Break',
        artist: 'Seedhe Maut',
        imageUrl: '',
        playCount: 20,
        listenedSeconds: 3600,
      ),
    ],
    topGenres: [
      WrappedGenreStat(
        name: 'Desi Hip Hop',
        count: 55,
        sampleSong: songs.first.song,
      ),
      WrappedGenreStat(
        name: 'Desi Pop',
        count: 25,
        sampleSong: songs[1].song,
      ),
    ],
    totalGenresCount: 12,
    totalAlbumsCount: 4,
    peakMonth: 7,
    peakHour: 23,
    soundStatus: const WrappedSoundStatus(
      title: "It's Complicated",
      description: 'Your listening swung between 38 moods.',
      iconKind: 'dice',
      moodSwingsCount: 38,
    ),
    isUsingLocalFallback: true,
  );
}

void main() {
  testWidgets('Wrapped slides render cleanly without layout errors',
      (WidgetTester tester) async {
    final summary = _sampleSummary();
    SongModel? playedGenreSong;
    SongModel? playedTopSong;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WrappedGreetingSlide(userName: summary.userName),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.textContaining('Buckle up, Mohit'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WrappedMinutesRevealSlide(summary: summary),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text('2,035'), findsOneWidget);
    expect(find.text('minutes listened'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WrappedTopGenresSlide(
            summary: summary,
            onPlayGenreTrack: (s) async {
              playedGenreSong = s;
            },
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Desi Hip Hop'), findsOneWidget);
    await tester.tap(find.text('Desi Pop'));
    await tester.pump();
    expect(playedGenreSong?.id, 'song_1');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WrappedTopSongsSlide(
            summary: summary,
            playingSongId: 'song_0',
            onPlaySong: (s) async {
              playedTopSong = s;
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Track 2'));
    await tester.pump();
    expect(playedTopSong?.id, 'song_2');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WrappedAlbumCrateSlide(summary: summary),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('You played 4 albums'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WrappedSummaryFinaleSlide(summary: summary),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Mohit’s Wrapped'), findsOneWidget);
    expect(find.textContaining('Seedhe Maut'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WrappedTopAlbumsCollageSlide(summary: summary),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Your top albums'), findsOneWidget);
    expect(find.text('Nayaab'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WrappedArtistsTeaserSlide(summary: summary),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('artists'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WrappedArtistPackSlide(summary: summary),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('TRADING CARD PACK'), findsOneWidget);
    await tester.tap(find.text('TRADING CARD PACK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    expect(find.text('#2'), findsOneWidget);
    expect(find.text('Karma'), findsOneWidget);

    await tester.ensureVisible(find.text('Reveal #1 →'));
    await tester.tap(find.text('Reveal #1 →'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Your top artist'), findsOneWidget);
    expect(find.text('Seedhe Maut'), findsOneWidget);

    await tester.ensureVisible(find.text('Seedhe Maut'));
    await tester.tap(find.text('Seedhe Maut'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('MINUTES TOGETHER'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WrappedTopArtistsSummarySlide(summary: summary),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Your top artists'), findsOneWidget);
    expect(find.text('Seedhe Maut'), findsOneWidget);
  });

  test('Artist aggregation credits collaborations accurately', () {
    final songs = [
      WrappedSongStat(
        song: SongModel(
          id: '1',
          name: 'MASKA',
          artist: 'Calm, DL91 Era, Seedhe Maut',
          album: 'DL91',
          imageUrl: '',
          downloadUrl: '',
          hasLyrics: false,
        ),
        playCount: 15,
        listenedSeconds: 2700,
      ),
      WrappedSongStat(
        song: SongModel(
          id: '2',
          name: 'Choti Soch',
          artist: 'Seedhe Maut, Sez on the Beat',
          album: 'Nayaab',
          imageUrl: '',
          downloadUrl: '',
          hasLyrics: false,
        ),
        playCount: 12,
        listenedSeconds: 2160,
      ),
    ];

    final artists = WrappedService.aggregateArtistsFromSongs(songs);
    expect(artists.first.name, 'Seedhe Maut');
    expect(artists.first.playCount, 27);
  });

  test('Wrapped UI is visible only during December and hides after Dec 31', () {
    expect(WrappedService.isWrappedSeasonAvailable(DateTime(2026, 12, 1)), isTrue);
    expect(WrappedService.isWrappedSeasonAvailable(DateTime(2026, 12, 31, 23, 59, 59)), isTrue);
    expect(WrappedService.isWrappedSeasonAvailable(DateTime(2027, 1, 1, 0, 0, 0)), isFalse);
    expect(WrappedService.isWrappedSeasonAvailable(DateTime(2027, 11, 30, 23, 59)), isFalse);
    expect(WrappedService.isWrappedSeasonAvailable(DateTime(2027, 12, 1, 0, 0)), isTrue);
  });
}
