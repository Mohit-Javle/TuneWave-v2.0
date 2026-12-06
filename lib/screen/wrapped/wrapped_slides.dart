import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/song_model.dart';
import '../../services/api_service.dart';
import '../../services/wrapped_service.dart';
import 'wrapped_painters.dart';

const Color _periwinkle = Color(0xFFA99CFF);
const Color _acidLime = Color(0xFFC7EB5E);
const Color _coralPink = Color(0xFFFF8A80);

/// Slide 1: Pulsing Thermal Sonar Logo Intro
class WrappedLogoIntroSlide extends StatefulWidget {
  final int year;
  const WrappedLogoIntroSlide({super.key, required this.year});

  @override
  State<WrappedLogoIntroSlide> createState() => _WrappedLogoIntroSlideState();
}

class _WrappedLogoIntroSlideState extends State<WrappedLogoIntroSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThermalAuraBackground(
      style: WrappedAuraStyle.sonarPulse,
      child: Center(
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.05).animate(
            CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const IridescentLogoBadge(size: 142),
              const SizedBox(height: 28),
              Text(
                'TUNEWAVE WRAPPED ${widget.year}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Slide 2: "Buckle up, `Name` 🦋"
class WrappedGreetingSlide extends StatelessWidget {
  final String userName;
  const WrappedGreetingSlide({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return ThermalAuraBackground(
      style: WrappedAuraStyle.sonarPulse,
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.86, end: 1.0),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) {
            return Transform.scale(scale: scale, child: child);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Text(
              'Buckle up, $userName 🦋',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _periwinkle,
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
                shadows: [
                  Shadow(
                    color: _periwinkle.withValues(alpha: 0.35),
                    blurRadius: 24,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Slide 3: First Song Played in Year
class WrappedFirstSongSlide extends StatelessWidget {
  final WrappedSummary summary;
  final VoidCallback? onPlaySong;

  const WrappedFirstSongSlide({
    super.key,
    required this.summary,
    this.onPlaySong,
  });

  @override
  Widget build(BuildContext context) {
    final song = summary.firstSong;
    final date = summary.firstSongPlayedAt ?? DateTime.now();
    final dateLabel = DateFormat('MMMM d').format(date);
    final timeLabel = DateFormat('h:mm a').format(date);

    return ThermalAuraBackground(
      style: WrappedAuraStyle.thermalSwirl,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 92, 26, 118),
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: onPlaySong,
                  child: Hero(
                    tag: 'wrapped_first_song',
                    child: Container(
                      width: 248,
                      height: 248,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF4035).withValues(alpha: 0.35),
                            blurRadius: 42,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _WrappedArtwork(
                        imageUrl: song?.imageUrl ?? '',
                        size: 248,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'On $dateLabel at $timeLabel',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _coralPink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'The first song you played in ${summary.year}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _coralPink.withValues(alpha: 0.85),
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  song != null
                      ? '${song.name} by ${song.artist}'
                      : 'Your musical journey begins',
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _coralPink,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    height: 1.18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Slide 4: "You listened a lot this year / We kept a tally."
class WrappedMinutesTeaserSlide extends StatelessWidget {
  const WrappedMinutesTeaserSlide({super.key});

  @override
  Widget build(BuildContext context) {
    return ThermalAuraBackground(
      style: WrappedAuraStyle.limeCoralHeat,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'You listened a lot this\nyear',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _acidLime,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'We kept a tally.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _acidLime.withValues(alpha: 0.88),
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Slide 5: Huge Glowing Minutes Counter
class WrappedMinutesRevealSlide extends StatelessWidget {
  final WrappedSummary summary;
  const WrappedMinutesRevealSlide({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final target = summary.totalMinutes > 0 ? summary.totalMinutes : 1;
    final peakMonthName = DateFormat('MMMM').format(
      DateTime(summary.year, summary.peakMonth.clamp(1, 12)),
    );

    return ThermalAuraBackground(
      style: WrappedAuraStyle.limeCoralHeat,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                summary.totalMinutes >= 500 ? 'Bravo' : 'Locked in',
                style: const TextStyle(
                  color: _periwinkle,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: target),
                duration: const Duration(milliseconds: 1400),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  final formatted = NumberFormat('#,###').format(value);
                  return FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatted,
                      style: TextStyle(
                        color: _periwinkle,
                        fontSize: 82,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2.0,
                        height: 1.0,
                        shadows: [
                          Shadow(
                            color: _periwinkle.withValues(alpha: 0.45),
                            blurRadius: 34,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              const Text(
                'minutes listened',
                style: TextStyle(
                  color: _periwinkle,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _periwinkle.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  'Peak month: $peakMonthName  •  ${summary.totalPlays} plays',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Slide 6: Interactive Top Genres List
class WrappedTopGenresSlide extends StatefulWidget {
  final WrappedSummary summary;
  final Future<void> Function(SongModel song) onPlayGenreTrack;

  const WrappedTopGenresSlide({
    super.key,
    required this.summary,
    required this.onPlayGenreTrack,
  });

  @override
  State<WrappedTopGenresSlide> createState() => _WrappedTopGenresSlideState();
}

class _WrappedTopGenresSlideState extends State<WrappedTopGenresSlide> {
  int _activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    final genres = widget.summary.topGenres;

    return ThermalAuraBackground(
      style: WrappedAuraStyle.rainbowRipple,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 98, 26, 120),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Your top genres',
              style: TextStyle(
                color: _coralPink,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              height: 1,
              color: Colors.white.withValues(alpha: 0.28),
            ),
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: genres.length,
                separatorBuilder: (_, _) => Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.25),
                ),
                itemBuilder: (context, index) {
                  final genre = genres[index];
                  final isSelected = index == _activeIndex;
                  return InkWell(
                    onTap: () {
                      setState(() => _activeIndex = index);
                      if (genre.sampleSong != null) {
                        widget.onPlayGenreTrack(genre.sampleSong!);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: isSelected ? Colors.white : _coralPink,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  genre.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : _coralPink,
                                    fontSize: isSelected ? 27 : 25,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                if (isSelected) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tap to change tracks',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.78),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Icon(
                            isSelected
                                ? Icons.equalizer_rounded
                                : Icons.play_arrow_rounded,
                            color: isSelected ? Colors.white : _coralPink,
                            size: isSelected ? 26 : 24,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              height: 1,
              color: Colors.white.withValues(alpha: 0.28),
            ),
          ],
        ),
      ),
    );
  }
}

/// Slide 7: "You jumped between N genres"
class WrappedGenresJumpedSlide extends StatelessWidget {
  final WrappedSummary summary;
  const WrappedGenresJumpedSlide({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final count = summary.totalGenresCount;
    return ThermalAuraBackground(
      style: WrappedAuraStyle.rainbowRipple,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'You jumped between\n$count ${count == 1 ? "genre" : "genres"}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _coralPink,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                count >= 5
                    ? 'Your calves must be sore.'
                    : 'Pure focus, zero detours.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _coralPink.withValues(alpha: 0.85),
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Slide 8: "You and your music had chemistry" + Floating 3D Chromatic Icons
class WrappedChemistryIntroSlide extends StatefulWidget {
  const WrappedChemistryIntroSlide({super.key});

  @override
  State<WrappedChemistryIntroSlide> createState() =>
      _WrappedChemistryIntroSlideState();
}

class _WrappedChemistryIntroSlideState extends State<WrappedChemistryIntroSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float;

  @override
  void initState() {
    super.initState();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThermalAuraBackground(
      style: WrappedAuraStyle.violetChemistry,
      child: AnimatedBuilder(
        animation: _float,
        builder: (context, _) {
          final dy = (_float.value - 0.5) * 14;
          return Stack(
            children: [
              Positioned(
                top: 76 + dy,
                left: 0,
                right: 0,
                child: const Center(
                  child: Chromatic3DIcon(kind: ChromaticIconKind.dice, size: 126),
                ),
              ),
              Positioned(
                top: 196 - dy,
                left: 16,
                child: const Chromatic3DIcon(
                  kind: ChromaticIconKind.lock,
                  size: 104,
                ),
              ),
              Positioned(
                top: 204 + dy * 0.8,
                right: 16,
                child: const Chromatic3DIcon(
                  kind: ChromaticIconKind.binoculars,
                  size: 112,
                ),
              ),
              Positioned(
                bottom: 140 - dy,
                left: 22,
                child: const Chromatic3DIcon(
                  kind: ChromaticIconKind.clover,
                  size: 102,
                ),
              ),
              Positioned(
                bottom: 128 + dy * 0.9,
                right: 22,
                child: const Chromatic3DIcon(
                  kind: ChromaticIconKind.heart,
                  size: 110,
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'You and your music\nhad chemistry',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _periwinkle,
                          fontSize: 31,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'So, what’s your sound status?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _periwinkle.withValues(alpha: 0.72),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Slide 9: Sound Status Reveal ("It's Complicated", etc.)
class WrappedSoundStatusSlide extends StatelessWidget {
  final WrappedSummary summary;
  const WrappedSoundStatusSlide({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final status = summary.soundStatus;
    return ThermalAuraBackground(
      style: WrappedAuraStyle.violetChemistry,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 98, 26, 124),
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Your sound status',
                  style: TextStyle(
                    color: _periwinkle.withValues(alpha: 0.92),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    status.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _periwinkle,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.85, end: 1.0),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Chromatic3DIcon(
                    kind: Chromatic3DIcon.fromSoundStatus(status.iconKind),
                    size: 184,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  status.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _periwinkle.withValues(alpha: 0.88),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Slide 10: Album Mosaic Grid -> Top 5 Songs
class WrappedTopSongsSlide extends StatelessWidget {
  final WrappedSummary summary;
  final String? playingSongId;
  final Future<void> Function(SongModel song) onPlaySong;

  const WrappedTopSongsSlide({
    super.key,
    required this.summary,
    required this.playingSongId,
    required this.onPlaySong,
  });

  @override
  Widget build(BuildContext context) {
    final topFive = summary.topSongs.take(5).toList();

    return ThermalAuraBackground(
      style: WrappedAuraStyle.crimsonMosaic,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Faded album mosaic grid in the background
          if (summary.topSongs.isNotEmpty)
            Opacity(
              opacity: 0.14,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 80),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: 24,
                  itemBuilder: (_, idx) {
                    final s = summary.topSongs[idx % summary.topSongs.length].song;
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: _WrappedArtwork(imageUrl: s.imageUrl, size: 80),
                    );
                  },
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 98, 22, 110),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Your top songs',
                  style: TextStyle(
                    color: _coralPink,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 22),
                Expanded(
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: topFive.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = topFive[index];
                      final isPlaying = playingSongId == item.song.id;
                      return InkWell(
                        onTap: () => onPlaySong(item.song),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: isPlaying
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.transparent,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 28,
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    color: _coralPink,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: _WrappedArtwork(
                                  imageUrl: item.song.imageUrl,
                                  size: 68,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.song.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: _coralPink,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item.song.artist,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: _coralPink.withValues(alpha: 0.85),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                isPlaying
                                    ? Icons.equalizer_rounded
                                    : Icons.play_arrow_rounded,
                                color: _coralPink,
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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

/// Slide 11: Interactive Album Crate ("Swipe to browse" through top albums!)
class WrappedAlbumCrateSlide extends StatefulWidget {
  final WrappedSummary summary;
  const WrappedAlbumCrateSlide({super.key, required this.summary});

  @override
  State<WrappedAlbumCrateSlide> createState() => _WrappedAlbumCrateSlideState();
}

class _WrappedAlbumCrateSlideState extends State<WrappedAlbumCrateSlide> {
  late final PageController _crateController;
  int _crateIndex = 0;

  @override
  void initState() {
    super.initState();
    _crateController = PageController(viewportFraction: 0.78);
  }

  @override
  void dispose() {
    _crateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final albums = widget.summary.topAlbums.take(6).toList();
    // Card 0 is the iconic "<YEAR>" sonar cover sleeve, followed by top albums.
    final totalCards = 1 + albums.length;
    final activeAlbum = _crateIndex > 0 && (_crateIndex - 1) < albums.length
        ? albums[_crateIndex - 1]
        : null;

    return ThermalAuraBackground(
      style: WrappedAuraStyle.crateAurora,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 96, 0, 114),
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 256,
                  child: PageView.builder(
                    controller: _crateController,
                    onPageChanged: (i) => setState(() => _crateIndex = i),
                    itemCount: totalCards,
                    itemBuilder: (context, index) {
                      final bool isCurrent = index == _crateIndex;
                      return AnimatedScale(
                        scale: isCurrent ? 1.0 : 0.9,
                        duration: const Duration(milliseconds: 220),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.55),
                                blurRadius: 24,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: index == 0
                              ? _YearCrateCover(year: widget.summary.year)
                              : _AlbumCrateCard(
                                  album: albums[index - 1],
                                  rank: index,
                                ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '←  Swipe to browse  →',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.76),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    activeAlbum != null
                        ? '#$_crateIndex: ${activeAlbum.name}'
                        : 'You played ${widget.summary.totalAlbumsCount} ${widget.summary.totalAlbumsCount == 1 ? "album" : "albums"}',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _periwinkle,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Text(
                    activeAlbum != null
                        ? '${activeAlbum.artist}  •  ${activeAlbum.playCount} plays'
                        : 'Dig through your crate to find your number one.',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _periwinkle.withValues(alpha: 0.85),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _YearCrateCover extends StatelessWidget {
  final int year;
  const _YearCrateCover({required this.year});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          colors: [
            Color(0xFF141418),
            Color(0xFF4F2BFF),
            Color(0xFF1A1925),
          ],
          stops: [0.32, 0.65, 1.0],
        ),
      ),
      child: Center(
        child: Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF101014),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7B4DFF).withValues(alpha: 0.65),
                blurRadius: 28,
                spreadRadius: 8,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            '$year',
            style: const TextStyle(
              color: _periwinkle,
              fontSize: 34,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ),
    );
  }
}

class _AlbumCrateCard extends StatelessWidget {
  final WrappedAlbumStat album;
  final int rank;

  const _AlbumCrateCard({required this.album, required this.rank});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _WrappedArtwork(imageUrl: album.imageUrl, size: 280),
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: rank == 1 ? _acidLime : Colors.white24,
              ),
            ),
            child: Text(
              rank == 1 ? '#1 ALBUM' : '#$rank',
              style: TextStyle(
                color: rank == 1 ? _acidLime : Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Slide 12: Final Shareable Wrapped Summary Card (Top Artists + Top Songs + Stats)
class WrappedSummaryFinaleSlide extends StatelessWidget {
  final WrappedSummary summary;
  const WrappedSummaryFinaleSlide({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final topArtists = summary.topArtists.take(5).toList();
    final topSongs = summary.topSongs.take(5).toList();
    final heroImage = topSongs.isNotEmpty
        ? topSongs.first.song.imageUrl
        : (topArtists.isNotEmpty ? (topArtists.first.imageUrl ?? '') : '');

    return ThermalAuraBackground(
      style: WrappedAuraStyle.cyberFinale,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 88, 22, 114),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF15151B).withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF4D6D).withValues(alpha: 0.25),
                  blurRadius: 34,
                ),
                BoxShadow(
                  color: const Color(0xFF28E0FF).withValues(alpha: 0.2),
                  blurRadius: 34,
                ),
              ],
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: _WrappedArtwork(imageUrl: heroImage, size: 74),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TUNEWAVE ${summary.year}',
                              style: const TextStyle(
                                color: _acidLime,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.6,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${summary.userName}’s Wrapped',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              summary.soundStatus.title,
                              style: const TextStyle(
                                color: _periwinkle,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _MiniRankedColumn(
                          title: 'Top Artists',
                          accent: _coralPink,
                          items: topArtists.map((a) => a.name).toList(),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _MiniRankedColumn(
                          title: 'Top Songs',
                          accent: _acidLime,
                          items: topSongs.map((s) => s.song.name).toList(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF2B1C54),
                          Color(0xFF1A2B3C),
                        ],
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _BottomMetric(
                          label: 'MINUTES LISTENED',
                          value: NumberFormat('#,###').format(summary.totalMinutes),
                          color: _periwinkle,
                        ),
                        _BottomMetric(
                          label: 'TOP GENRE',
                          value: summary.topGenres.isNotEmpty
                              ? summary.topGenres.first.name
                              : 'Eclectic',
                          color: _coralPink,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/logo.png',
                            height: 18,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.music_note,
                              size: 16,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'TuneWave',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${summary.totalPlays} plays',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.55),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniRankedColumn extends StatelessWidget {
  final String title;
  final Color accent;
  final List<String> items;

  const _MiniRankedColumn({
    required this.title,
    required this.accent,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: accent,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const Text(
            'Play more music',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          )
        else
          ...List.generate(items.length, (i) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text(
                '${i + 1}  ${items[i]}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _BottomMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _BottomMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _WrappedArtwork extends StatelessWidget {
  final String imageUrl;
  final double size;

  const _WrappedArtwork({required this.imageUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF47259B), Color(0xFFFF4D6D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Icon(
          Icons.music_note_rounded,
          color: Colors.white.withValues(alpha: 0.7),
          size: size * 0.35,
        ),
      );
    }

    return Image.network(
      imageUrl,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        width: size,
        height: size,
        color: const Color(0xFF23232A),
        child: Icon(
          Icons.music_note_rounded,
          color: Colors.white.withValues(alpha: 0.45),
          size: size * 0.35,
        ),
      ),
    );
  }
}

/// Slide 11B: "Your top albums" overlapping collage + ranked list (matches screenshot #1)
class WrappedTopAlbumsCollageSlide extends StatelessWidget {
  final WrappedSummary summary;

  const WrappedTopAlbumsCollageSlide({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final albums = summary.topAlbums.take(4).toList();

    return ThermalAuraBackground(
      style: WrappedAuraStyle.crateAurora,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 92, 22, 114),
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Your top albums',
                  style: TextStyle(
                    color: _periwinkle,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 256,
                  width: 310,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      if (albums.isNotEmpty)
                        Positioned(
                          top: 0,
                          left: 8,
                          child: _TiltedAlbumArt(
                            imageUrl: albums[0].imageUrl,
                            size: 148,
                            angle: -0.02,
                          ),
                        ),
                      if (albums.length > 1)
                        Positioned(
                          top: 32,
                          right: 6,
                          child: _TiltedAlbumArt(
                            imageUrl: albums[1].imageUrl,
                            size: 142,
                            angle: 0.05,
                          ),
                        ),
                      if (albums.length > 2)
                        Positioned(
                          bottom: 12,
                          left: 44,
                          child: _TiltedAlbumArt(
                            imageUrl: albums[2].imageUrl,
                            size: 118,
                            angle: -0.04,
                          ),
                        ),
                      if (albums.length > 3)
                        Positioned(
                          bottom: 0,
                          right: 34,
                          child: _TiltedAlbumArt(
                            imageUrl: albums[3].imageUrl,
                            size: 106,
                            angle: 0.03,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ...List.generate(albums.length, (i) {
                  final album = albums[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 26,
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              color: _periwinkle.withValues(alpha: 0.8),
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                album.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: _periwinkle,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                album.artist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _periwinkle.withValues(alpha: 0.78),
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TiltedAlbumArt extends StatelessWidget {
  final String imageUrl;
  final double size;
  final double angle;

  const _TiltedAlbumArt({
    required this.imageUrl,
    required this.size,
    required this.angle,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.52),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: _WrappedArtwork(imageUrl: imageUrl, size: size),
      ),
    );
  }
}

/// Slide 12A: "You listened to N artists / Your top five are sealed inside."
class WrappedArtistsTeaserSlide extends StatelessWidget {
  final WrappedSummary summary;
  const WrappedArtistsTeaserSlide({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final count = summary.totalArtistsCount > 0
        ? summary.totalArtistsCount
        : summary.topArtists.length;

    return ThermalAuraBackground(
      style: WrappedAuraStyle.violetChemistry,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'You listened to $count\n${count == 1 ? "artist" : "artists"}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _periwinkle,
                      fontSize: 31,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Your top five are sealed inside.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _periwinkle.withValues(alpha: 0.8),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Foil trading pack peeking at the bottom edge
          Positioned(
            bottom: -245,
            left: 0,
            right: 0,
            child: Center(
              child: IgnorePointer(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _FoilTearStrip(),
                    _FoilPackBody(year: summary.year),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 12B: Holographic Trading Card Pack -> Rip Open -> 5 Flip Artist Cards (#5 -> #1)
class WrappedArtistPackSlide extends StatefulWidget {
  final WrappedSummary summary;
  final Future<void> Function(SongModel song)? onArtistPreview;

  const WrappedArtistPackSlide({
    super.key,
    required this.summary,
    this.onArtistPreview,
  });

  @override
  State<WrappedArtistPackSlide> createState() => _WrappedArtistPackSlideState();
}

class _WrappedArtistPackSlideState extends State<WrappedArtistPackSlide>
    with TickerProviderStateMixin {
  bool _packOpened = false;
  bool _isRipping = false;
  bool _isFlipped = false;
  int _revealedOffset = 0; // 0 = lowest rank (#5), N-1 = #1 Top Artist
  final Map<String, String> _resolvedArtistImages = {};

  late final AnimationController _ripController;
  late final AnimationController _flipController;

  @override
  void initState() {
    super.initState();
    _ripController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _fetchArtistPortraits();
  }

  Future<void> _fetchArtistPortraits() async {
    final top5 = widget.summary.topArtists.take(5).toList();
    for (final artist in top5) {
      if (artist.name.isEmpty) continue;
      try {
        final results = await ApiService().searchArtists(artist.name);
        if (results.isNotEmpty && mounted) {
          var url = results.first.imageUrl;
          url = url.replaceAll(RegExp(r'(?:150x150|50x50)'), '500x500');
          if (url.isNotEmpty) {
            setState(() => _resolvedArtistImages[artist.name] = url);
          }
        }
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _ripController.dispose();
    _flipController.dispose();
    super.dispose();
  }

  List<WrappedArtistStat> get _countdownArtists {
    // Take top 5 (1st..5th) and order them #5 -> #4 -> #3 -> #2 -> #1
    final top5 = widget.summary.topArtists.take(5).toList();
    return top5.reversed.toList();
  }

  void _triggerRipOpen() {
    if (_isRipping || _packOpened) return;
    setState(() => _isRipping = true);
    _ripController.forward(from: 0).then((_) {
      if (!mounted) return;
      setState(() {
        _packOpened = true;
        _isRipping = false;
        _revealedOffset = 0;
        _isFlipped = false;
      });
      _notifyArtistPreview();
    });
  }

  void _notifyArtistPreview() {
    final list = _countdownArtists;
    if (list.isEmpty || widget.onArtistPreview == null) return;
    final current = list[_revealedOffset];
    if (current.sampleSong != null) {
      widget.onArtistPreview!(current.sampleSong!);
    }
  }

  void _nextCard() {
    final list = _countdownArtists;
    if (list.isEmpty) return;
    if (_revealedOffset < list.length - 1) {
      _flipController.reset();
      setState(() {
        _isFlipped = false;
        _revealedOffset++;
      });
      _notifyArtistPreview();
    }
  }

  void _prevCard() {
    if (_revealedOffset > 0) {
      _flipController.reset();
      setState(() {
        _isFlipped = false;
        _revealedOffset--;
      });
      _notifyArtistPreview();
    }
  }

  void _toggleFlip() {
    if (_isFlipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() => _isFlipped = !_isFlipped);
  }

  @override
  Widget build(BuildContext context) {
    final cards = _countdownArtists;
    if (cards.isEmpty) {
      return const ThermalAuraBackground(
        style: WrappedAuraStyle.violetChemistry,
        child: Center(
          child: Text(
            'Play more artists to unlock your card pack',
            style: TextStyle(color: _periwinkle, fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
      );
    }

    if (!_packOpened) {
      return ThermalAuraBackground(
        style: WrappedAuraStyle.violetChemistry,
        child: GestureDetector(
          onHorizontalDragEnd: (_) => _triggerRipOpen(),
          onVerticalDragEnd: (details) {
            if ((details.primaryVelocity ?? 0) < -180) _triggerRipOpen();
          },
          onTap: _triggerRipOpen,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 96, 24, 114),
            child: Center(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _ripController,
                      builder: (context, _) {
                        final t = _ripController.value;
                        final stripDy = -t * 95;
                        final stripAngle = t * 0.16;
                        final packTilt = math.sin(t * math.pi) * 0.03;
                        final packScale = 1.0 - (t * 0.06);
                        return Transform.scale(
                          scale: packScale,
                          child: Transform.rotate(
                            angle: packTilt,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Tear-off foil top strip
                                Transform.translate(
                                  offset: Offset(t * 26, stripDy),
                                  child: Transform.rotate(
                                    angle: stripAngle,
                                    child: Opacity(
                                      opacity: (1.0 - t * 0.85).clamp(0.0, 1.0),
                                      child: const _FoilTearStrip(),
                                    ),
                                  ),
                                ),
                                Transform.translate(
                                  offset: Offset(0, -1),
                                  child: _FoilPackBody(year: widget.summary.year),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Swipe to rip open\n*crinkle crinkle*',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Stage 1: Revealed Stacked Artist Trading Cards (#5 -> #1)
    final total = cards.length;
    final currentArtist = cards[_revealedOffset];
    final rank = total - _revealedOffset; // 5 -> 4 -> 3 -> 2 -> 1
    final bool isNumberOne = rank == 1;
    final String portraitUrl = _resolvedArtistImages[currentArtist.name] ??
        (currentArtist.imageUrl ?? '');
    final int artistMinutes = math.max(1, (currentArtist.listenedSeconds / 60).round());
    final int totalPlays = math.max(1, widget.summary.totalPlays);
    final int sharePercent = ((currentArtist.playCount / totalPlays) * 100)
        .round()
        .clamp(1, 100);

    return ThermalAuraBackground(
      style: WrappedAuraStyle.violetChemistry,
      child: GestureDetector(
        onHorizontalDragEnd: (details) {
          final vx = details.primaryVelocity ?? 0;
          if (vx < -140) {
            _nextCard();
          } else if (vx > 140) {
            _prevCard();
          }
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 88, 20, 114),
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isNumberOne) ...[
                    const Text(
                      'Your top artist',
                      style: TextStyle(
                        color: _periwinkle,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        'You spent $artistMinutes minutes with them — $sharePercent% of your listening.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _periwinkle.withValues(alpha: 0.9),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    Text(
                      '#$rank',
                      style: const TextStyle(
                        color: _periwinkle,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Card stack + Sparkles for #1
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      // Stacked trailing edge cards peeking behind on the right
                      for (int layer = math.min(3, total - 1 - _revealedOffset);
                          layer >= 1;
                          layer--)
                        Transform.translate(
                          offset: Offset(layer * 9.0, layer * 2.0),
                          child: Container(
                            width: 278,
                            height: 306,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              color: Color.lerp(
                                const Color(0xFF3E356B),
                                const Color(0xFF94D53A),
                                layer / 4,
                              )!.withValues(alpha: 0.72),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                          ),
                        ),

                      // Active flippable trading card
                      GestureDetector(
                        onTap: _toggleFlip,
                        child: AnimatedBuilder(
                          animation: _flipController,
                          builder: (context, _) {
                            final angle = _flipController.value * math.pi;
                            final showBack = angle > math.pi / 2;
                            return Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.001)
                                ..rotateY(angle),
                              child: showBack
                                  ? Transform(
                                      alignment: Alignment.center,
                                      transform: Matrix4.identity()
                                        ..rotateY(math.pi),
                                      child: _ArtistTradingCardBack(
                                        artist: currentArtist,
                                        rank: rank,
                                        year: widget.summary.year,
                                        minutes: artistMinutes,
                                        sharePercent: sharePercent,
                                        onPlayTrack: currentArtist.sampleSong != null
                                            ? () => widget.onArtistPreview
                                                ?.call(currentArtist.sampleSong!)
                                            : null,
                                      ),
                                    )
                                  : _ArtistTradingCardFront(
                                      artist: currentArtist,
                                      portraitUrl: portraitUrl,
                                      rank: rank,
                                      year: widget.summary.year,
                                      minutes: artistMinutes,
                                      sharePercent: sharePercent,
                                    ),
                            );
                          },
                        ),
                      ),

                      if (isNumberOne) ...const [
                        Positioned(top: -12, left: 10, child: FourPointStarBadge(size: 24)),
                        Positioned(top: 18, right: -8, child: FourPointStarBadge(size: 36)),
                        Positioned(bottom: 16, right: 6, child: FourPointStarBadge(size: 30)),
                        Positioned(bottom: 42, left: -10, child: FourPointStarBadge(size: 20)),
                      ],
                    ],
                  ),

                  const SizedBox(height: 18),
                  Text(
                    isNumberOne
                        ? 'Tap to flip'
                        : 'Tap to flip\nSwipe right for next',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_revealedOffset > 0)
                        _CardNavChip(
                          label: '← #${rank + 1}',
                          onTap: _prevCard,
                        ),
                      if (_revealedOffset > 0 && _revealedOffset < total - 1)
                        const SizedBox(width: 10),
                      if (_revealedOffset < total - 1)
                        _CardNavChip(
                          label: 'Reveal #${rank - 1} →',
                          highlight: true,
                          onTap: _nextCard,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FoilTearStrip extends StatelessWidget {
  const _FoilTearStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 266,
      height: 28,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFD9FFFF),
            Color(0xFFA9F7EA),
            Color(0xFFE7C7FF),
            Color(0xFFC2FBFF),
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: Colors.black.withValues(alpha: 0.22),
            width: 1.5,
          ),
        ),
      ),
      child: const CustomPaint(painter: FoilPackCrimpPainter()),
    );
  }
}

class _FoilPackBody extends StatelessWidget {
  final int year;

  const _FoilPackBody({required this.year});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 266,
      height: 344,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(8),
        ),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFE9FFFF),
            Color(0xFFA7F7E5),
            Color(0xFFF3D1FF),
            Color(0xFFC0F8FF),
            Color(0xFFE6FFE8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9DF7FF).withValues(alpha: 0.25),
            blurRadius: 34,
            spreadRadius: 4,
          ),
        ],
      ),
      child: CustomPaint(
        painter: const FoilPackCrimpPainter(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 22, 14, 18),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Your\nTop 5\nArtists',
                      style: TextStyle(
                        color: Color(0xFF101013),
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        height: 0.96,
                        letterSpacing: -1.4,
                      ),
                    ),
                    Text(
                      'TRADING CARD PACK',
                      style: TextStyle(
                        color: Color(0xFF101013),
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF101013),
                        ),
                        child: Image.asset(
                          'assets/images/logo.png',
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.graphic_eq_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      RotatedBox(
                        quarterTurns: 1,
                        child: Text(
                          '${year}WRAPPED',
                          style: const TextStyle(
                            color: Color(0xFF101013),
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    '#1-5',
                    style: TextStyle(
                      color: Color(0xFF101013),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArtistTradingCardFront extends StatelessWidget {
  final WrappedArtistStat artist;
  final String portraitUrl;
  final int rank;
  final int year;
  final int minutes;
  final int sharePercent;

  const _ArtistTradingCardFront({
    required this.artist,
    required this.portraitUrl,
    required this.rank,
    required this.year,
    required this.minutes,
    required this.sharePercent,
  });

  String _ordinal(int r) {
    switch (r) {
      case 1:
        return '1ST TOP ARTIST';
      case 2:
        return '2ND TOP ARTIST';
      case 3:
        return '3RD TOP ARTIST';
      default:
        return '${r}TH TOP ARTIST';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 278,
      height: 306,
      decoration: BoxDecoration(
        color: const Color(0xFF0E1014),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: TradingCardSpecklePainter()),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 132,
                        height: 132,
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.72),
                            width: 1.5,
                          ),
                        ),
                        child: ClipOval(
                          child: _WrappedArtwork(
                            imageUrl: portraitUrl,
                            size: 128,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        artist.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFD9FFF5),
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          height: 1.08,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TOP SHARE',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$sharePercent%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 24),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PLAYS',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${artist.playCount}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Right vertical iridescent spine tab
              Container(
                width: 42,
                height: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF7D5CFF),
                      Color(0xFF91D9FF),
                      Color(0xFFA7D97E),
                      Color(0xFFFFC56D),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: RotatedBox(
                          quarterTurns: 1,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.graphic_eq_rounded,
                                color: Color(0xFF101013),
                                size: 13,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${year}WRAPPED',
                                style: const TextStyle(
                                  color: Color(0xFF101013),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: RotatedBox(
                          quarterTurns: 1,
                          child: Text(
                            _ordinal(rank),
                            style: const TextStyle(
                              color: Color(0xFF101013),
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: RotatedBox(
                          quarterTurns: 1,
                          child: Text(
                            '${minutes}M',
                            style: const TextStyle(
                              color: Color(0xFF101013),
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArtistTradingCardBack extends StatelessWidget {
  final WrappedArtistStat artist;
  final int rank;
  final int year;
  final int minutes;
  final int sharePercent;
  final VoidCallback? onPlayTrack;

  const _ArtistTradingCardBack({
    required this.artist,
    required this.rank,
    required this.year,
    required this.minutes,
    required this.sharePercent,
    this.onPlayTrack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 278,
      height: 306,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1C1635),
            Color(0xFF0E1016),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: _periwinkle.withValues(alpha: 0.5),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '#$rank ARTIST  •  TUNEWAVE $year',
            style: const TextStyle(
              color: _acidLime,
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            artist.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 18),
          _BackStatRow(label: 'MINUTES TOGETHER', value: '$minutes min'),
          const SizedBox(height: 10),
          _BackStatRow(label: 'TOTAL PLAYS', value: '${artist.playCount} plays'),
          const SizedBox(height: 10),
          _BackStatRow(label: 'LISTENING SHARE', value: '$sharePercent%'),
          if (artist.topSongName != null && artist.topSongName!.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'YOUR TOP TRACK',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              artist.topSongName!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _coralPink,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
          const Spacer(),
          if (onPlayTrack != null)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onPlayTrack,
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text(
                  'Preview Track',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF141416),
                  shape: const StadiumBorder(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BackStatRow extends StatelessWidget {
  final String label;
  final String value;
  const _BackStatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: _periwinkle,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _CardNavChip extends StatelessWidget {
  final String label;
  final bool highlight;
  final VoidCallback onTap;

  const _CardNavChip({
    required this.label,
    this.highlight = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: highlight
              ? _periwinkle.withValues(alpha: 0.24)
              : Colors.white.withValues(alpha: 0.1),
          border: Border.all(
            color: highlight ? _periwinkle : Colors.white24,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: highlight ? Colors.white : Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// Slide 12C: "Your top artists" 5-Bubble Collage + Ranked List (matches screenshot #11)
class WrappedTopArtistsSummarySlide extends StatefulWidget {
  final WrappedSummary summary;
  const WrappedTopArtistsSummarySlide({super.key, required this.summary});

  @override
  State<WrappedTopArtistsSummarySlide> createState() =>
      _WrappedTopArtistsSummarySlideState();
}

class _WrappedTopArtistsSummarySlideState
    extends State<WrappedTopArtistsSummarySlide> {
  final Map<String, String> _portraits = {};

  @override
  void initState() {
    super.initState();
    _loadPortraits();
  }

  Future<void> _loadPortraits() async {
    for (final a in widget.summary.topArtists.take(5)) {
      try {
        final res = await ApiService().searchArtists(a.name);
        if (res.isNotEmpty && mounted) {
          final url = res.first.imageUrl
              .replaceAll(RegExp(r'(?:150x150|50x50)'), '500x500');
          if (url.isNotEmpty) {
            setState(() => _portraits[a.name] = url);
          }
        }
      } catch (_) {}
    }
  }

  String _img(WrappedArtistStat a) => _portraits[a.name] ?? (a.imageUrl ?? '');

  @override
  Widget build(BuildContext context) {
    final artists = widget.summary.topArtists.take(5).toList();

    return ThermalAuraBackground(
      style: WrappedAuraStyle.violetChemistry,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 90, 26, 114),
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Your top artists',
                  style: TextStyle(
                    color: _periwinkle,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 340),
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF43377B),
                        Color(0xFF211B3F),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 215,
                        width: 280,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            if (artists.isNotEmpty)
                              Positioned(
                                top: 0,
                                left: 8,
                                child: _BubblePortrait(
                                  imageUrl: _img(artists[0]),
                                  size: 132,
                                ),
                              ),
                            if (artists.length > 1)
                              Positioned(
                                top: 28,
                                right: 6,
                                child: _BubblePortrait(
                                  imageUrl: _img(artists[1]),
                                  size: 112,
                                ),
                              ),
                            if (artists.length > 2)
                              Positioned(
                                bottom: 6,
                                left: 10,
                                child: _BubblePortrait(
                                  imageUrl: _img(artists[2]),
                                  size: 82,
                                ),
                              ),
                            if (artists.length > 3)
                              Positioned(
                                bottom: 18,
                                left: 102,
                                child: _BubblePortrait(
                                  imageUrl: _img(artists[3]),
                                  size: 72,
                                ),
                              ),
                            if (artists.length > 4)
                              Positioned(
                                bottom: 0,
                                right: 22,
                                child: _BubblePortrait(
                                  imageUrl: _img(artists[4]),
                                  size: 62,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      ...List.generate(artists.length, (i) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${i + 1}',
                                style: TextStyle(
                                  color: _periwinkle.withValues(alpha: 0.72),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  artists[i].name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _periwinkle,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BubblePortrait extends StatelessWidget {
  final String imageUrl;
  final double size;

  const _BubblePortrait({required this.imageUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.72), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.42),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipOval(
        child: _WrappedArtwork(imageUrl: imageUrl, size: size - 4),
      ),
    );
  }
}

