import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../services/api_service.dart';
import '../../services/music_service.dart';
import '../../services/personalization_service.dart';
import '../../services/wrapped_service.dart';
import '../../widgets/music_toast.dart';
import 'wrapped_painters.dart';
import 'wrapped_slides.dart';

class WrappedScreen extends StatefulWidget {
  final int? year;
  const WrappedScreen({super.key, this.year});

  @override
  State<WrappedScreen> createState() => _WrappedScreenState();
}

class _WrappedScreenState extends State<WrappedScreen> {
  static const int _totalSlides = 16;

  final PageController _pageController = PageController();
  final GlobalKey _captureKey = GlobalKey();

  WrappedSummary? _summary;
  bool _isLoading = true;
  bool _isSharing = false;
  bool _isMuted = false;
  bool _startedPreviewAudio = false;
  int _currentPage = 0;
  SongModel? _previewSong;
  late final MusicService _musicService;

  @override
  void initState() {
    super.initState();
    _musicService = Provider.of<MusicService>(context, listen: false);
    _loadWrapped();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _musicService.endWrappedPreviewSession(pausePlayback: _startedPreviewAudio);
    super.dispose();
  }

  Future<void> _loadWrapped() async {
    final personalizationService = Provider.of<PersonalizationService>(
      context,
      listen: false,
    );

    final summary = await WrappedService.instance.loadWrapped(
      musicService: _musicService,
      personalizationService: personalizationService,
      year: widget.year,
    );

    if (!mounted) return;
    setState(() {
      _summary = summary;
      _isLoading = false;
    });

    if (summary.hasData && !_isMuted) {
      final initialSong = summary.firstSong ??
          (summary.topSongs.isNotEmpty ? summary.topSongs.first.song : null);
      if (initialSong != null) {
        _playPreviewSong(initialSong);
      }
    }
  }

  Future<void> _playPreviewSong(SongModel song) async {
    if (_isMuted || song.id.isEmpty) return;
    if (_previewSong?.id == song.id && _musicService.isPlaying) return;

    setState(() => _previewSong = song);

    try {
      SongModel resolved = song;
      if (resolved.downloadUrl.isEmpty) {
        final fresh = await ApiService().getSongDetails(song.id);
        if (fresh != null) {
          resolved = fresh;
        }
      }
      if (!mounted || _isMuted) return;
      _startedPreviewAudio = true;
      _musicService.playWrappedPreview(resolved);
    } catch (e) {
      debugPrint('WrappedScreen: preview play failed: $e');
    }
  }

  Future<void> _toggleMute() async {
    setState(() => _isMuted = !_isMuted);
    if (_isMuted) {
      await _musicService.endWrappedPreviewSession(pausePlayback: true);
    } else {
      final songToPlay = _previewSong ??
          _summary?.firstSong ??
          (_summary != null && _summary!.topSongs.isNotEmpty
              ? _summary!.topSongs.first.song
              : null);
      if (songToPlay != null) {
        await _playPreviewSong(songToPlay);
      }
    }
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
    final summary = _summary;
    if (summary == null || _isMuted) return;

    if (index == 2 && summary.firstSong != null) {
      _playPreviewSong(summary.firstSong!);
    } else if (index == 5 &&
        summary.topGenres.isNotEmpty &&
        summary.topGenres.first.sampleSong != null) {
      _playPreviewSong(summary.topGenres.first.sampleSong!);
    } else if (index == 9 && summary.topSongs.isNotEmpty) {
      _playPreviewSong(summary.topSongs.first.song);
    } else if ((index == 11 || index == 14) &&
        summary.topArtists.isNotEmpty &&
        summary.topArtists.first.sampleSong != null) {
      _playPreviewSong(summary.topArtists.first.sampleSong!);
    }
  }

  void _goNext() {
    if (_currentPage < _totalSlides - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    } else {
      _pageController.animateToPage(
        0,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
      );
    }
  }

  bool _isShareableSlide(int index) {
    return index == 2 ||
        index == 4 ||
        index == 5 ||
        index == 8 ||
        index == 9 ||
        index == 10 ||
        index == 11 ||
        index == 13 ||
        index == 14 ||
        index == 15;
  }

  String? _topPillLabel(int index, WrappedSummary summary) {
    if (index == 11) {
      final n = math.min(4, summary.topAlbums.length);
      return n > 0 ? 'TOP\n$n' : null;
    }
    if (index == 14) {
      final n = math.min(5, summary.topArtists.length);
      return n > 0 ? 'TOP\n$n' : null;
    }
    return null;
  }

  Future<void> _shareCurrentSlide() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);
    try {
      await Future.delayed(const Duration(milliseconds: 40));
      final boundary = _captureKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final bytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final file = File(
        '${tempDir.path}/tunewave_wrapped_${_summary?.year ?? DateTime.now().year}_$_currentPage.png',
      );
      await file.writeAsBytes(bytes);

      if (!mounted) return;
      await Share.shareXFiles(
        [XFile(file.path)],
        text:
            'My TuneWave ${_summary?.year ?? DateTime.now().year} Wrapped 🎧✨',
      );
    } catch (e) {
      if (mounted) {
        showMusicToast(
          context,
          'Could not share story: $e',
          type: ToastType.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF121214),
        body: ThermalAuraBackground(
          style: WrappedAuraStyle.sonarPulse,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const IridescentLogoBadge(size: 110),
                const SizedBox(height: 24),
                Text(
                  'Unwrapping your year...',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final summary = _summary;
    if (summary == null || !summary.hasData) {
      return Scaffold(
        backgroundColor: const Color(0xFF121214),
        body: ThermalAuraBackground(
          style: WrappedAuraStyle.sonarPulse,
          child: SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 12,
                  left: 16,
                  child: _CircleChromeButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const IridescentLogoBadge(size: 108),
                        const SizedBox(height: 24),
                        const Text(
                          'Your Wrapped is warming up',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFA99CFF),
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Play a few songs first so TuneWave can build your top genres, sound status, and artist trading cards.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 15,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 28),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 14,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          child: const Text(
                            'Back to Music',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final double progressFraction = (_currentPage + 1) / _totalSlides;
    final String? topBadgeText = _topPillLabel(_currentPage, summary);

    return Scaffold(
      backgroundColor: const Color(0xFF121214),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Capturable story area (without overlay chrome)
          RepaintBoundary(
            key: _captureKey,
            child: PageView(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              physics: const BouncingScrollPhysics(),
              onPageChanged: _onPageChanged,
              children: [
                WrappedLogoIntroSlide(year: summary.year),
                WrappedGreetingSlide(userName: summary.userName),
                WrappedFirstSongSlide(
                  summary: summary,
                  onPlaySong: summary.firstSong != null
                      ? () => _playPreviewSong(summary.firstSong!)
                      : null,
                ),
                const WrappedMinutesTeaserSlide(),
                WrappedMinutesRevealSlide(summary: summary),
                WrappedTopGenresSlide(
                  summary: summary,
                  onPlayGenreTrack: _playPreviewSong,
                ),
                WrappedGenresJumpedSlide(summary: summary),
                const WrappedChemistryIntroSlide(),
                WrappedSoundStatusSlide(summary: summary),
                WrappedTopSongsSlide(
                  summary: summary,
                  playingSongId: _previewSong?.id,
                  onPlaySong: _playPreviewSong,
                ),
                WrappedAlbumCrateSlide(summary: summary),
                WrappedTopAlbumsCollageSlide(summary: summary),
                WrappedArtistsTeaserSlide(summary: summary),
                WrappedArtistPackSlide(
                  summary: summary,
                  onArtistPreview: _playPreviewSong,
                ),
                WrappedTopArtistsSummarySlide(summary: summary),
                WrappedSummaryFinaleSlide(summary: summary),
              ],
            ),
          ),

          // Top Chrome Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _CircleChromeButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Center(
                        child: _buildTopCenterChrome(),
                      ),
                    ),
                    _CircleChromeButton(
                      icon: _isMuted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      onTap: _toggleMute,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Chrome Controls + Progress Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 62,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: GestureDetector(
                              onTap: _goNext,
                              behavior: HitTestBehavior.opaque,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _currentPage == _totalSlides - 1
                                        ? 'Replay'
                                        : 'Next',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withValues(alpha: 0.14),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.14),
                                      ),
                                    ),
                                    child: Icon(
                                      _currentPage == _totalSlides - 1
                                          ? Icons.refresh_rounded
                                          : Icons.arrow_downward_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_isShareableSlide(_currentPage))
                            ElevatedButton(
                              onPressed: _isSharing ? null : _shareCurrentSlide,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF141416),
                                elevation: 4,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 26,
                                  vertical: 14,
                                ),
                                shape: const StadiumBorder(),
                              ),
                              child: _isSharing
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Color(0xFF141416),
                                      ),
                                    )
                                  : const Text(
                                      'Share this story',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                            ),
                          if (topBadgeText != null)
                            Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  topBadgeText,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF141416),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    height: 1.05,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        height: 3,
                        width: double.infinity,
                        color: Colors.white.withValues(alpha: 0.2),
                        alignment: Alignment.centerLeft,
                        child: AnimatedFractionallySizedBox(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOut,
                          widthFactor: progressFraction,
                          child: Container(
                            height: 3,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopCenterChrome() {
    final song = _previewSong;
    if (song != null && _currentPage >= 2 && !_isMuted) {
      return Container(
        constraints: const BoxConstraints(maxWidth: 220),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.42),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.14),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.equalizer_rounded,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '${song.name} • ${song.artist}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: 34,
      height: 34,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.92),
      ),
      child: Image.asset(
        'assets/images/logo.png',
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const Icon(
          Icons.graphic_eq_rounded,
          color: Colors.black,
          size: 18,
        ),
      ),
    );
  }
}

class _CircleChromeButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleChromeButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.14),
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}
