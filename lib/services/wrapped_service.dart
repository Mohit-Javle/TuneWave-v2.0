import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'auth_service.dart';
import 'music_service.dart';
import 'personalization_service.dart';

class WrappedSongStat {
  final SongModel song;
  final int playCount;
  final int listenedSeconds;

  const WrappedSongStat({
    required this.song,
    required this.playCount,
    required this.listenedSeconds,
  });
}

class WrappedArtistStat {
  final String name;
  final String? artistId;
  final String? imageUrl;
  final int playCount;
  final int listenedSeconds;
  final String? topSongName;
  final SongModel? sampleSong;

  const WrappedArtistStat({
    required this.name,
    this.artistId,
    this.imageUrl,
    required this.playCount,
    required this.listenedSeconds,
    this.topSongName,
    this.sampleSong,
  });
}

class WrappedAlbumStat {
  final String name;
  final String? albumId;
  final String artist;
  final String imageUrl;
  final int playCount;
  final int listenedSeconds;

  const WrappedAlbumStat({
    required this.name,
    this.albumId,
    required this.artist,
    required this.imageUrl,
    required this.playCount,
    required this.listenedSeconds,
  });
}

class WrappedGenreStat {
  final String name;
  final int count;
  final SongModel? sampleSong;

  const WrappedGenreStat({
    required this.name,
    required this.count,
    this.sampleSong,
  });
}

class WrappedSoundStatus {
  final String title;
  final String description;
  final String iconKind; // 'dice', 'heart', 'bolt', 'moon'
  final int moodSwingsCount;

  const WrappedSoundStatus({
    required this.title,
    required this.description,
    required this.iconKind,
    required this.moodSwingsCount,
  });
}

class WrappedSummary {
  final int year;
  final String userName;
  final int totalMinutes;
  final int totalSeconds;
  final int totalPlays;
  final SongModel? firstSong;
  final DateTime? firstSongPlayedAt;
  final List<WrappedSongStat> topSongs;
  final List<WrappedArtistStat> topArtists;
  final List<WrappedAlbumStat> topAlbums;
  final List<WrappedGenreStat> topGenres;
  final int totalGenresCount;
  final int totalAlbumsCount;
  final int totalArtistsCount;
  final int peakMonth; // 1..12
  final int peakHour; // 0..23
  final WrappedSoundStatus soundStatus;
  final bool isUsingLocalFallback;

  const WrappedSummary({
    required this.year,
    required this.userName,
    required this.totalMinutes,
    required this.totalSeconds,
    required this.totalPlays,
    this.firstSong,
    this.firstSongPlayedAt,
    required this.topSongs,
    required this.topArtists,
    required this.topAlbums,
    required this.topGenres,
    required this.totalGenresCount,
    required this.totalAlbumsCount,
    this.totalArtistsCount = 0,
    required this.peakMonth,
    required this.peakHour,
    required this.soundStatus,
    required this.isUsingLocalFallback,
  });

  bool get hasData =>
      totalPlays > 0 || topSongs.isNotEmpty || totalMinutes > 0;
}

class WrappedService {
  WrappedService._internal();
  static final WrappedService instance = WrappedService._internal();

  final Set<String> _firstSongCheckedKeys = <String>{};

  /// Wrapped UI is visible only during December (Dec 1 - Dec 31) and automatically
  /// hides itself on Jan 1 while background tracking continues all year for the next Wrapped.
  static bool isWrappedSeasonAvailable([DateTime? now]) {
    final current = now ?? DateTime.now();
    return current.month == DateTime.december;
  }

  static String _sanitizeDocId(String raw, {String fallbackPrefix = 'item'}) {
    final normalized = raw
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    if (normalized.isEmpty || normalized == '.' || normalized == '..') {
      return '${fallbackPrefix}_${raw.hashCode.abs()}';
    }
    return normalized.length > 96 ? normalized.substring(0, 96) : normalized;
  }

  static String _sanitizeMapKey(String raw) {
    final cleaned = raw
        .trim()
        .replaceAll(RegExp(r'[./\[\]*~]'), '_')
        .replaceAll(RegExp(r'\s+'), ' ');
    return cleaned.isEmpty ? 'Unknown' : cleaned;
  }

  static String _primaryArtistName(String artist) {
    final names = extractArtistNames(artist);
    return names.first;
  }

  static List<String> extractArtistNames(String artist) {
    final rawParts = artist.split(
      RegExp(r'\s*,\s*|\s+&\s+|\s+feat\.?\s+|\s+ft\.?\s+', caseSensitive: false),
    );
    final seen = <String>{};
    final result = <String>[];
    for (final part in rawParts) {
      final cleaned = part.trim();
      if (cleaned.isEmpty) continue;
      final lower = cleaned.toLowerCase();
      if (lower == 'unknown' || lower == 'unknown artist') continue;
      if (seen.add(lower)) {
        result.add(cleaned);
      }
    }
    if (result.isEmpty) {
      return const ['Unknown Artist'];
    }
    return result;
  }

  static String _normalizeGenre(String? genre, String? language) {
    final g = genre?.trim() ?? '';
    if (g.isNotEmpty && g.toLowerCase() != 'null' && g.toLowerCase() != 'unknown') {
      return _titleCase(g);
    }
    final lang = language?.trim() ?? '';
    if (lang.isNotEmpty && lang.toLowerCase() != 'null' && lang.toLowerCase() != 'unknown') {
      return '${_titleCase(lang)} Hits';
    }
    return '';
  }

  static String _titleCase(String input) {
    return input
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + (w.length > 1 ? w.substring(1) : ''))
        .join(' ');
  }

  /// Logs a song play event into the user's yearly Wrapped Firestore collection.
  Future<void> recordSongPlay(SongModel song) async {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty || song.id.isEmpty) return;

    final now = DateTime.now();
    final year = now.year;
    final hourKey = now.hour.toString();
    final monthKey = now.month.toString();

    final db = FirebaseFirestore.instance;
    final yearDocRef = db
        .collection('users')
        .doc(uid)
        .collection('wrapped')
        .doc(year.toString());

    final genreLabel = _normalizeGenre(song.genre, song.language);
    final langLabel = (song.language ?? '').trim();

    try {
      // Ensure firstSong is captured once per user+year without overwriting earlier play.
      final firstSongKey = '${uid}_$year';
      if (!_firstSongCheckedKeys.contains(firstSongKey)) {
        _firstSongCheckedKeys.add(firstSongKey);
        final snap = await yearDocRef.get();
        final existing = snap.data();
        if (existing == null || existing['firstSong'] == null) {
          await yearDocRef.set({
            'year': year,
            'firstSong': {
              ...song.toJson(),
              'playedAt': now.toIso8601String(),
            },
            'firstSongPlayedAt': Timestamp.fromDate(now),
          }, SetOptions(merge: true));
        }
      }

      final Map<String, dynamic> yearUpdates = {
        'year': year,
        'totalPlays': FieldValue.increment(1),
        'hourlyPlays': {
          hourKey: FieldValue.increment(1),
        },
        'monthlyPlays': {
          monthKey: FieldValue.increment(1),
        },
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (genreLabel.isNotEmpty) {
        yearUpdates['genreCounts'] = {
          _sanitizeMapKey(genreLabel): FieldValue.increment(1),
        };
      }
      if (langLabel.isNotEmpty && langLabel.toLowerCase() != 'null') {
        yearUpdates['languageCounts'] = {
          _sanitizeMapKey(_titleCase(langLabel)): FieldValue.increment(1),
        };
      }

      await yearDocRef.set(yearUpdates, SetOptions(merge: true));

      // Song stat
      final songDocId = _sanitizeDocId(song.id, fallbackPrefix: 'song');
      await yearDocRef.collection('songs').doc(songDocId).set({
        'id': song.id,
        'name': song.name,
        'artist': song.artist,
        'artistId': song.artistId,
        'album': song.album,
        'albumId': song.albumId,
        'imageUrl': song.imageUrl,
        'downloadUrl': song.downloadUrl,
        'hasLyrics': song.hasLyrics,
        'duration': song.duration,
        'genre': genreLabel.isNotEmpty ? genreLabel : song.genre,
        'language': song.language,
        'playCount': FieldValue.increment(1),
        'lastPlayedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Credit all artists on the song (solo & collaborations) keyed consistently by name.
      final artists = extractArtistNames(song.artist);
      final primaryArtist = artists.first;
      for (int i = 0; i < artists.length; i++) {
        final artistName = artists[i];
        final artistDocId = _sanitizeDocId(
          artistName.toLowerCase(),
          fallbackPrefix: 'artist',
        );
        await yearDocRef.collection('artists').doc(artistDocId).set({
          'name': artistName,
          if (i == 0 && song.artistId != null) 'artistId': song.artistId,
          'imageUrl': song.imageUrl,
          'playCount': FieldValue.increment(1),
          'lastPlayedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      // Album stat
      final albumTitle = song.album.trim().isNotEmpty
          ? song.album.trim()
          : '${song.name} (Single)';
      final albumDocId = _sanitizeDocId(
        (song.albumId != null && song.albumId!.isNotEmpty)
            ? song.albumId!
            : albumTitle,
        fallbackPrefix: 'album',
      );
      await yearDocRef.collection('albums').doc(albumDocId).set({
        'name': albumTitle,
        'albumId': song.albumId,
        'artist': primaryArtist,
        'imageUrl': song.imageUrl,
        'playCount': FieldValue.increment(1),
        'lastPlayedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('WrappedService: recordSongPlay failed: $e');
    }
  }

  /// Records actual listened seconds into the yearly Wrapped aggregates.
  Future<void> recordListeningSeconds(SongModel? song, int seconds) async {
    if (seconds <= 0) return;
    final clampedSeconds = min(seconds, 3600);
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) return;

    final now = DateTime.now();
    final year = now.year;
    final monthKey = now.month.toString();

    final db = FirebaseFirestore.instance;
    final yearDocRef = db
        .collection('users')
        .doc(uid)
        .collection('wrapped')
        .doc(year.toString());

    try {
      await yearDocRef.set({
        'year': year,
        'totalSeconds': FieldValue.increment(clampedSeconds),
        'monthlySeconds': {
          monthKey: FieldValue.increment(clampedSeconds),
        },
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (song != null && song.id.isNotEmpty) {
        final songDocId = _sanitizeDocId(song.id, fallbackPrefix: 'song');
        await yearDocRef.collection('songs').doc(songDocId).set({
          'listenedSeconds': FieldValue.increment(clampedSeconds),
        }, SetOptions(merge: true));

        final artists = extractArtistNames(song.artist);
        for (final artistName in artists) {
          final artistDocId = _sanitizeDocId(
            artistName.toLowerCase(),
            fallbackPrefix: 'artist',
          );
          await yearDocRef.collection('artists').doc(artistDocId).set({
            'listenedSeconds': FieldValue.increment(clampedSeconds),
          }, SetOptions(merge: true));
        }

        final albumTitle = song.album.trim().isNotEmpty
            ? song.album.trim()
            : '${song.name} (Single)';
        final albumDocId = _sanitizeDocId(
          (song.albumId != null && song.albumId!.isNotEmpty)
              ? song.albumId!
              : albumTitle,
          fallbackPrefix: 'album',
        );
        await yearDocRef.collection('albums').doc(albumDocId).set({
          'listenedSeconds': FieldValue.increment(clampedSeconds),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('WrappedService: recordListeningSeconds failed: $e');
    }
  }

  /// Loads Wrapped summary from Firestore and seamlessly blends with local MusicService stats
  /// so existing listening history/play counts populate immediately.
  Future<WrappedSummary> loadWrapped({
    required MusicService musicService,
    required PersonalizationService personalizationService,
    int? year,
  }) async {
    final targetYear = year ?? DateTime.now().year;
    final user = AuthService.instance.currentUser;
    final rawName = (user?.name ?? '').trim();
    final firstName = rawName.isNotEmpty ? rawName.split(' ').first : 'Listener';

    Map<String, dynamic> yearData = {};
    List<WrappedSongStat> firestoreSongs = [];
    List<WrappedArtistStat> firestoreArtists = [];
    List<WrappedAlbumStat> firestoreAlbums = [];
    int totalAlbumDocsCount = 0;
    int totalArtistDocsCount = 0;

    final uid = user?.uid;
    if (uid != null && uid.isNotEmpty) {
      try {
        final yearDocRef = FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('wrapped')
            .doc(targetYear.toString());

        final results = await Future.wait([
          yearDocRef.get(),
          yearDocRef
              .collection('songs')
              .orderBy('playCount', descending: true)
              .limit(30)
              .get(),
          yearDocRef
              .collection('artists')
              .orderBy('playCount', descending: true)
              .limit(40)
              .get(),
          yearDocRef
              .collection('albums')
              .orderBy('playCount', descending: true)
              .limit(30)
              .get(),
        ]);

        final yearSnap = results[0] as DocumentSnapshot<Map<String, dynamic>>;
        yearData = yearSnap.data() ?? {};

        final songsSnap = results[1] as QuerySnapshot<Map<String, dynamic>>;
        firestoreSongs = songsSnap.docs.map((d) {
          final data = d.data();
          return WrappedSongStat(
            song: SongModel(
              id: data['id']?.toString() ?? d.id,
              name: data['name']?.toString() ?? 'Unknown',
              artist: data['artist']?.toString() ?? 'Unknown Artist',
              artistId: data['artistId']?.toString(),
              album: data['album']?.toString() ?? '',
              albumId: data['albumId']?.toString(),
              imageUrl: data['imageUrl']?.toString() ?? '',
              downloadUrl: data['downloadUrl']?.toString() ?? '',
              hasLyrics: data['hasLyrics'] == true,
              duration: data['duration']?.toString(),
              genre: data['genre']?.toString(),
              language: data['language']?.toString(),
            ),
            playCount: (data['playCount'] as num?)?.toInt() ?? 1,
            listenedSeconds: (data['listenedSeconds'] as num?)?.toInt() ?? 0,
          );
        }).toList();

        final artistsSnap = results[2] as QuerySnapshot<Map<String, dynamic>>;
        totalArtistDocsCount = artistsSnap.docs.length;
        firestoreArtists = artistsSnap.docs.map((d) {
          final data = d.data();
          return WrappedArtistStat(
            name: data['name']?.toString() ?? 'Unknown Artist',
            artistId: data['artistId']?.toString(),
            imageUrl: data['imageUrl']?.toString(),
            playCount: (data['playCount'] as num?)?.toInt() ?? 1,
            listenedSeconds: (data['listenedSeconds'] as num?)?.toInt() ?? 0,
          );
        }).toList();

        final albumsSnap = results[3] as QuerySnapshot<Map<String, dynamic>>;
        totalAlbumDocsCount = albumsSnap.docs.length;
        firestoreAlbums = albumsSnap.docs.map((d) {
          final data = d.data();
          return WrappedAlbumStat(
            name: data['name']?.toString() ?? 'Unknown Album',
            albumId: data['albumId']?.toString(),
            artist: data['artist']?.toString() ?? 'Unknown Artist',
            imageUrl: data['imageUrl']?.toString() ?? '',
            playCount: (data['playCount'] as num?)?.toInt() ?? 1,
            listenedSeconds: (data['listenedSeconds'] as num?)?.toInt() ?? 0,
          );
        }).toList();
      } catch (e) {
        debugPrint('WrappedService: Firestore load failed, using local fallback: $e');
      }
    }

    // Merge Firestore + local stats by song ID (max per song prevents data loss & double counting)
    final localSongs = _buildLocalSongStats(musicService);
    final bool usingLocalFallback = firestoreSongs.isEmpty;

    final Map<String, WrappedSongStat> mergedSongsMap = {};
    for (final s in localSongs) {
      mergedSongsMap[s.song.id] = s;
    }
    for (final fs in firestoreSongs) {
      final existing = mergedSongsMap[fs.song.id];
      if (existing == null) {
        mergedSongsMap[fs.song.id] = fs;
      } else {
        mergedSongsMap[fs.song.id] = WrappedSongStat(
          song: fs.song.imageUrl.isNotEmpty ? fs.song : existing.song,
          playCount: max(fs.playCount, existing.playCount),
          listenedSeconds: max(fs.listenedSeconds, existing.listenedSeconds),
        );
      }
    }

    final List<WrappedSongStat> topSongs = mergedSongsMap.values.toList()
      ..sort((a, b) {
        final c = b.playCount.compareTo(a.playCount);
        if (c != 0) return c;
        final s = b.listenedSeconds.compareTo(a.listenedSeconds);
        if (s != 0) return s;
        return a.song.name.compareTo(b.song.name);
      });

    // Merge artist stats derived from all merged songs + Firestore artist docs
    final derivedArtists = aggregateArtistsFromSongs(topSongs);
    final Map<String, WrappedArtistStat> mergedArtistsMap = {};
    for (final a in derivedArtists) {
      mergedArtistsMap[a.name.toLowerCase()] = a;
    }
    for (final fa in firestoreArtists) {
      final key = fa.name.trim().toLowerCase();
      if (key.isEmpty) continue;
      final existing = mergedArtistsMap[key];
      if (existing == null) {
        mergedArtistsMap[key] = fa;
      } else {
        mergedArtistsMap[key] = WrappedArtistStat(
          name: existing.name,
          artistId: fa.artistId ?? existing.artistId,
          imageUrl: (fa.imageUrl?.isNotEmpty ?? false)
              ? fa.imageUrl
              : existing.imageUrl,
          playCount: max(fa.playCount, existing.playCount),
          listenedSeconds: max(fa.listenedSeconds, existing.listenedSeconds),
        );
      }
    }

    final rawTopArtists = mergedArtistsMap.values.toList()
      ..sort((a, b) {
        final c = b.playCount.compareTo(a.playCount);
        if (c != 0) return c;
        final s = b.listenedSeconds.compareTo(a.listenedSeconds);
        if (s != 0) return s;
        return a.name.compareTo(b.name);
      });

    final List<WrappedArtistStat> topArtists = rawTopArtists.map((artist) {
      WrappedSongStat? matchingSong;
      final targetLower = artist.name.toLowerCase();
      for (final s in topSongs) {
        final credited = extractArtistNames(s.song.artist)
            .map((e) => e.toLowerCase());
        if (credited.contains(targetLower)) {
          matchingSong = s;
          break;
        }
      }
      return WrappedArtistStat(
        name: artist.name,
        artistId: artist.artistId,
        imageUrl: artist.imageUrl,
        playCount: artist.playCount,
        listenedSeconds: artist.listenedSeconds,
        topSongName: artist.topSongName ?? matchingSong?.song.name,
        sampleSong: artist.sampleSong ?? matchingSong?.song,
      );
    }).toList();

    // Merge album stats derived from merged songs + Firestore album docs
    final derivedAlbums = _buildLocalAlbumStats(topSongs);
    final Map<String, WrappedAlbumStat> mergedAlbumsMap = {};
    for (final al in derivedAlbums) {
      mergedAlbumsMap[al.name.toLowerCase()] = al;
    }
    for (final fal in firestoreAlbums) {
      final key = fal.name.trim().toLowerCase();
      if (key.isEmpty) continue;
      final existing = mergedAlbumsMap[key];
      if (existing == null) {
        mergedAlbumsMap[key] = fal;
      } else {
        mergedAlbumsMap[key] = WrappedAlbumStat(
          name: existing.name,
          albumId: fal.albumId ?? existing.albumId,
          artist: existing.artist,
          imageUrl: fal.imageUrl.isNotEmpty ? fal.imageUrl : existing.imageUrl,
          playCount: max(fal.playCount, existing.playCount),
          listenedSeconds: max(fal.listenedSeconds, existing.listenedSeconds),
        );
      }
    }

    final List<WrappedAlbumStat> topAlbums = mergedAlbumsMap.values.toList()
      ..sort((a, b) {
        final c = b.playCount.compareTo(a.playCount);
        if (c != 0) return c;
        final s = b.listenedSeconds.compareTo(a.listenedSeconds);
        if (s != 0) return s;
        return a.name.compareTo(b.name);
      });

    final int totalAlbumsCount = max(
      totalAlbumDocsCount,
      topAlbums.length,
    );
    final int totalArtistsCount = max(
      totalArtistDocsCount,
      topArtists.length,
    );

    // Total seconds & plays
    final int fsSeconds = (yearData['totalSeconds'] as num?)?.toInt() ?? 0;
    final int localSeconds = musicService.totalListeningTime.inSeconds;
    final int totalSeconds = max(fsSeconds, localSeconds);
    final int totalMinutes = (totalSeconds / 60).round();

    final int fsPlays = (yearData['totalPlays'] as num?)?.toInt() ?? 0;
    final int localPlays = musicService.playCounts.values.fold<int>(0, (a, b) => a + b);
    final int totalPlays = max(fsPlays, max(localPlays, topSongs.fold(0, (a, s) => a + s.playCount)));

    // First song of the year
    SongModel? firstSong;
    DateTime? firstPlayedAt;
    if (yearData['firstSong'] is Map) {
      final map = Map<String, dynamic>.from(yearData['firstSong'] as Map);
      firstSong = SongModel.fromJson(map);
      if (yearData['firstSongPlayedAt'] is Timestamp) {
        firstPlayedAt = (yearData['firstSongPlayedAt'] as Timestamp).toDate();
      } else {
        firstPlayedAt = firstSong.playedAt;
      }
    }
    if (firstSong == null) {
      final history = musicService.listeningHistory;
      if (history.isNotEmpty) {
        firstSong = history.last;
        firstPlayedAt = firstSong.playedAt ?? DateTime.now();
      } else if (topSongs.isNotEmpty) {
        firstSong = topSongs.first.song;
        firstPlayedAt = DateTime.now();
      }
    }

    // Genres + personalization enrichment
    Map<String, int> genreCounts = {};
    if (yearData['genreCounts'] is Map) {
      final rawMap = Map<String, dynamic>.from(yearData['genreCounts'] as Map);
      rawMap.forEach((k, v) {
        final count = (v as num?)?.toInt() ?? 0;
        if (count > 0) genreCounts[k] = count;
      });
    }

    for (final stat in topSongs) {
      final g = _normalizeGenre(stat.song.genre, stat.song.language);
      if (g.isNotEmpty && !genreCounts.containsKey(g)) {
        genreCounts[g] = stat.playCount;
      }
    }

    List<String> userMoods = [];
    if (uid != null && uid.isNotEmpty) {
      try {
        final pData = await personalizationService.getPersonalizationData(uid);
        if (pData != null) {
          if (pData['genres'] is List) {
            final pGenres = List<String>.from(pData['genres']);
            for (int i = 0; i < pGenres.length; i++) {
              final g = _titleCase(pGenres[i]);
              genreCounts.putIfAbsent(g, () => max(1, pGenres.length - i));
            }
          }
          if (pData['moods'] is List) {
            userMoods = List<String>.from(pData['moods']);
          }
        }
      } catch (_) {}
    }

    if (genreCounts.isEmpty && topSongs.isNotEmpty) {
      // Derive clean genre buckets from language / artist vibe if tags were absent
      genreCounts['Pop & Hits'] = max(1, totalPlays ~/ 2);
      genreCounts['Indie & Chill'] = max(1, totalPlays ~/ 4);
      genreCounts['Late Night Mix'] = max(1, totalPlays ~/ 6);
    }

    final sortedGenreEntries = genreCounts.entries.toList()
      ..sort((a, b) {
        final c = b.value.compareTo(a.value);
        return c != 0 ? c : a.key.compareTo(b.key);
      });

    final List<WrappedGenreStat> topGenres = sortedGenreEntries.take(5).map((entry) {
      SongModel? match;
      for (final s in topSongs) {
        final g = _normalizeGenre(s.song.genre, s.song.language);
        if (g.toLowerCase() == entry.key.toLowerCase()) {
          match = s.song;
          break;
        }
      }
      match ??= topSongs.isNotEmpty ? topSongs.first.song : null;
      return WrappedGenreStat(
        name: entry.key,
        count: entry.value,
        sampleSong: match,
      );
    }).toList();

    // Peak hour & peak month
    int peakHour = 21;
    if (yearData['hourlyPlays'] is Map) {
      final hourly = Map<String, dynamic>.from(yearData['hourlyPlays'] as Map);
      int bestVal = -1;
      hourly.forEach((k, v) {
        final val = (v as num?)?.toInt() ?? 0;
        final h = int.tryParse(k);
        if (h != null && val > bestVal) {
          bestVal = val;
          peakHour = h;
        }
      });
    } else if (musicService.listeningHistory.isNotEmpty) {
      final firstHist = musicService.listeningHistory.first;
      if (firstHist.playedAt != null) {
        peakHour = firstHist.playedAt!.toLocal().hour;
      }
    }

    int peakMonth = DateTime.now().month;
    if (yearData['monthlySeconds'] is Map) {
      final monthly = Map<String, dynamic>.from(yearData['monthlySeconds'] as Map);
      int bestVal = -1;
      monthly.forEach((k, v) {
        final val = (v as num?)?.toInt() ?? 0;
        final m = int.tryParse(k);
        if (m != null && val > bestVal) {
          bestVal = val;
          peakMonth = m;
        }
      });
    }

    final soundStatus = _computeSoundStatus(
      totalPlays: totalPlays,
      uniqueSongs: topSongs.length,
      genreCount: genreCounts.length,
      moodCount: userMoods.length,
      peakHour: peakHour,
    );

    return WrappedSummary(
      year: targetYear,
      userName: firstName,
      totalMinutes: totalMinutes,
      totalSeconds: totalSeconds,
      totalPlays: totalPlays,
      firstSong: firstSong,
      firstSongPlayedAt: firstPlayedAt,
      topSongs: topSongs,
      topArtists: topArtists,
      topAlbums: topAlbums,
      topGenres: topGenres,
      totalGenresCount: max(genreCounts.length, topGenres.length),
      totalAlbumsCount: totalAlbumsCount,
      totalArtistsCount: totalArtistsCount,
      peakMonth: peakMonth,
      peakHour: peakHour,
      soundStatus: soundStatus,
      isUsingLocalFallback: usingLocalFallback,
    );
  }

  List<WrappedSongStat> _buildLocalSongStats(MusicService musicService) {
    final playCounts = musicService.playCounts;
    final cache = musicService.songMetadataCache;
    final Map<String, SongModel> historyById = {
      for (final s in musicService.listeningHistory) s.id: s,
    };
    final Map<String, WrappedSongStat> merged = {};

    for (final entry in playCounts.entries) {
      final raw = cache[entry.key];
      SongModel? song;
      if (raw != null) {
        try {
          song = SongModel.fromJson(Map<String, dynamic>.from(raw));
        } catch (_) {}
      }
      song ??= historyById[entry.key];
      if (song != null) {
        merged[song.id] = WrappedSongStat(
          song: song,
          playCount: entry.value,
          listenedSeconds: entry.value * 180,
        );
      }
    }

    for (final song in musicService.listeningHistory) {
      merged.putIfAbsent(
        song.id,
        () => WrappedSongStat(
          song: song,
          playCount: playCounts[song.id] ?? 1,
          listenedSeconds: (playCounts[song.id] ?? 1) * 180,
        ),
      );
    }

    final list = merged.values.toList()
      ..sort((a, b) {
        final c = b.playCount.compareTo(a.playCount);
        return c != 0 ? c : a.song.name.compareTo(b.song.name);
      });
    return list;
  }

  static List<WrappedArtistStat> aggregateArtistsFromSongs(
      List<WrappedSongStat> songs) {
    final Map<String, WrappedArtistStat> map = {};
    for (final s in songs) {
      final artists = extractArtistNames(s.song.artist);
      for (int i = 0; i < artists.length; i++) {
        final artist = artists[i];
        final key = artist.toLowerCase();
        final existing = map[key];
        if (existing == null) {
          map[key] = WrappedArtistStat(
            name: artist,
            artistId: i == 0 ? s.song.artistId : null,
            imageUrl: s.song.imageUrl,
            playCount: s.playCount,
            listenedSeconds: s.listenedSeconds,
          );
        } else {
          map[key] = WrappedArtistStat(
            name: existing.name,
            artistId: existing.artistId ?? (i == 0 ? s.song.artistId : null),
            imageUrl: (existing.imageUrl?.isNotEmpty ?? false)
                ? existing.imageUrl
                : s.song.imageUrl,
            playCount: existing.playCount + s.playCount,
            listenedSeconds: existing.listenedSeconds + s.listenedSeconds,
          );
        }
      }
    }
    final list = map.values.toList()
      ..sort((a, b) {
        final c = b.playCount.compareTo(a.playCount);
        if (c != 0) return c;
        final s = b.listenedSeconds.compareTo(a.listenedSeconds);
        if (s != 0) return s;
        return a.name.compareTo(b.name);
      });
    return list;
  }

  List<WrappedAlbumStat> _buildLocalAlbumStats(List<WrappedSongStat> songs) {
    final Map<String, WrappedAlbumStat> map = {};
    for (final s in songs) {
      final album = s.song.album.trim().isNotEmpty
          ? s.song.album.trim()
          : '${s.song.name} (Single)';
      final existing = map[album];
      if (existing == null) {
        map[album] = WrappedAlbumStat(
          name: album,
          albumId: s.song.albumId,
          artist: _primaryArtistName(s.song.artist),
          imageUrl: s.song.imageUrl,
          playCount: s.playCount,
          listenedSeconds: s.listenedSeconds,
        );
      } else {
        map[album] = WrappedAlbumStat(
          name: existing.name,
          albumId: existing.albumId ?? s.song.albumId,
          artist: existing.artist,
          imageUrl: existing.imageUrl.isNotEmpty
              ? existing.imageUrl
              : s.song.imageUrl,
          playCount: existing.playCount + s.playCount,
          listenedSeconds: existing.listenedSeconds + s.listenedSeconds,
        );
      }
    }
    final list = map.values.toList()
      ..sort((a, b) => b.playCount.compareTo(a.playCount));
    return list;
  }

  WrappedSoundStatus _computeSoundStatus({
    required int totalPlays,
    required int uniqueSongs,
    required int genreCount,
    required int moodCount,
    required int peakHour,
  }) {
    final effectiveSwings = max(genreCount * 3 + moodCount * 2, 4);
    final repeatRatio = uniqueSongs > 0 ? totalPlays / uniqueSongs : 1.0;

    if (genreCount >= 6 || effectiveSwings >= 18) {
      return WrappedSoundStatus(
        title: "It's Complicated",
        description:
            'You’re an anomaly in headphones, the "mysterious type." Your listening swung between $effectiveSwings moods, keeping everyone guessing.',
        iconKind: 'dice',
        moodSwingsCount: effectiveSwings,
      );
    }
    if (peakHour >= 22 || peakHour < 4) {
      return WrappedSoundStatus(
        title: 'Midnight Frequencies',
        description:
            'Your speakers came alive after dark around ${_formatHour(peakHour)}, turning quiet nights into private concerts.',
        iconKind: 'moon',
        moodSwingsCount: effectiveSwings,
      );
    }
    if (repeatRatio >= 2.2) {
      return WrappedSoundStatus(
        title: 'Ride or Die',
        description:
            'When a track hits, you lock it in. You replayed your favorites on loop across $effectiveSwings moods all year.',
        iconKind: 'heart',
        moodSwingsCount: effectiveSwings,
      );
    }
    return WrappedSoundStatus(
      title: 'High Voltage',
      description:
          'Fast transitions and zero skips—you kept the energy moving across $genreCount genres and $effectiveSwings moods.',
      iconKind: 'bolt',
      moodSwingsCount: effectiveSwings,
    );
  }

  static String _formatHour(int hour) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    return '$h12 $period';
  }
}
