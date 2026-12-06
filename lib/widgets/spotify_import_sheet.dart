import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../services/spotify_import_service.dart';

class SpotifyImportSheet extends StatefulWidget {
  const SpotifyImportSheet({super.key});

  @override
  State<SpotifyImportSheet> createState() => _SpotifyImportSheetState();
}

class _SpotifyImportSheetState extends State<SpotifyImportSheet> {
  final TextEditingController _linkController = TextEditingController();
  final TextEditingController _csvController = TextEditingController();
  int _selectedTab = 0; // 0 = Link, 1 = CSV File / Text

  @override
  void initState() {
    super.initState();
    final service = Provider.of<SpotifyImportService>(context, listen: false);
    final status = service.progressNotifier.value.status;
    if (status == ImportStatus.complete || status == ImportStatus.error) {
      service.reset();
    }
  }

  @override
  void dispose() {
    _linkController.dispose();
    _csvController.dispose();
    super.dispose();
  }

  Future<void> _pickCsvFile(SpotifyImportService service) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'txt'],
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        String? content;
        if (file.bytes != null) {
          try {
            content = utf8.decode(file.bytes!);
          } catch (_) {
            content = latin1.decode(file.bytes!);
          }
        } else if (file.path != null) {
          final f = File(file.path!);
          try {
            content = await f.readAsString();
          } catch (_) {
            final bytes = await f.readAsBytes();
            content = latin1.decode(bytes);
          }
        }
        if (content != null && content.isNotEmpty) {
          final name = file.name.replaceAll('.csv', '').replaceAll('_', ' ');
          service.startImportFromCsv(content, playlistName: name);
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Selected CSV file is empty")),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error picking CSV file: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final importService = Provider.of<SpotifyImportService>(context);
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: ValueListenableBuilder<ImportProgress>(
            valueListenable: importService.progressNotifier,
            builder: (context, progress, child) {
              switch (progress.status) {
                case ImportStatus.initial:
                  return _buildInstructionView(context, importService, theme);
                case ImportStatus.picking:
                case ImportStatus.parsing:
                case ImportStatus.searching:
                case ImportStatus.saving:
                  return _buildProgressView(context, progress, theme);
                case ImportStatus.complete:
                  return _buildCompleteView(context, progress, theme);
                case ImportStatus.error:
                  return _buildErrorView(context, progress, theme, importService);
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionView(BuildContext context, SpotifyImportService service, ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF1DB954).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.playlist_add_rounded, color: Color(0xFF1DB954), size: 30),
            ),
            const SizedBox(width: 14),
            Text(
              "Import Playlist",
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 20),
        
        // Custom Segmented Control
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedTab = 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _selectedTab == 0 ? const Color(0xFF1DB954) : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.link_rounded, size: 18, color: _selectedTab == 0 ? Colors.white : theme.colorScheme.onSurface),
                        const SizedBox(width: 6),
                        Text(
                          "Spotify Link",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _selectedTab == 0 ? Colors.white : theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedTab = 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _selectedTab == 1 ? const Color(0xFF1DB954) : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.insert_drive_file_rounded, size: 18, color: _selectedTab == 1 ? Colors.white : theme.colorScheme.onSurface),
                        const SizedBox(width: 6),
                        Text(
                          "CSV File",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _selectedTab == 1 ? Colors.white : theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        
        if (_selectedTab == 0) ...[
          TextField(
            controller: _linkController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: "Paste Spotify playlist link...",
              prefixIcon: const Icon(Icons.link_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFF1DB954), width: 2),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Supports open.spotify.com and spotify.link URLs (Smart Scraper included)",
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final url = _linkController.text.trim();
                if (url.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please paste a Spotify playlist link")),
                  );
                  return;
                }
                service.startImport(url);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1DB954),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text(
                "Import via Link",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ] else ...[
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _pickCsvFile(service),
              icon: const Icon(Icons.upload_file_rounded, color: Color(0xFF1DB954)),
              label: const Text("Select .csv File (Unlimited Songs)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF1DB954),
                side: const BorderSide(color: Color(0xFF1DB954), width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Divider(color: theme.colorScheme.onSurface.withValues(alpha: 0.15))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text("OR PASTE CSV TEXT", style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withValues(alpha: 0.5), fontWeight: FontWeight.bold)),
              ),
              Expanded(child: Divider(color: theme.colorScheme.onSurface.withValues(alpha: 0.15))),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _csvController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: "Track Name, Artist Name\nSong 1, Artist 1\nSong 2, Artist 2...",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFF1DB954), width: 2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final text = _csvController.text.trim();
                if (text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please select a .csv file or paste CSV text")),
                  );
                  return;
                }
                service.startImportFromCsv(text, playlistName: 'Pasted CSV Playlist');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1DB954),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text(
                "Import CSV Text",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildProgressView(BuildContext context, ImportProgress progress, ThemeData theme) {
    String statusText = "Preparing...";
    if (progress.status == ImportStatus.picking) statusText = "Resolving Spotify link...";
    if (progress.status == ImportStatus.parsing) statusText = "Fetching Spotify playlist...";
    if (progress.status == ImportStatus.searching) statusText = "Searching songs on Tunewave...";
    if (progress.status == ImportStatus.saving) statusText = "Saving playlist to Cloud...";

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 16),
        const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(Color(0xFF1DB954))),
        const SizedBox(height: 24),
        Text(
          statusText,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (progress.total > 0) ...[
          const SizedBox(height: 12),
          Text(
            "Song ${progress.current} of ${progress.total}",
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.current / progress.total,
              backgroundColor: theme.colorScheme.onSurface.withValues(alpha: 0.1),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF1DB954)),
              minHeight: 8,
            ),
          ),
          if (progress.currentSongName.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              "Current: ${progress.currentSongName}",
              textAlign: TextAlign.center,
              style: const TextStyle(fontStyle: FontStyle.italic),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
        const SizedBox(height: 32),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Continue in background"),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildCompleteView(BuildContext context, ImportProgress progress, ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 16),
        const Icon(Icons.check_circle_rounded, color: Colors.green, size: 80),
        const SizedBox(height: 24),
        const Text(
          "Import Complete!",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(
          "Successfully imported ${progress.current} songs to your library.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
        ),
        const SizedBox(height: 40),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => progress.status == ImportStatus.complete ? Provider.of<SpotifyImportService>(context, listen: false).reset() : null,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text("Import Another"),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  Provider.of<SpotifyImportService>(context, listen: false).reset();
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6600),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text("Done"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildErrorView(BuildContext context, ImportProgress progress, ThemeData theme, SpotifyImportService service) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 16),
        const Icon(Icons.error_outline_rounded, color: Colors.red, size: 64),
        const SizedBox(height: 24),
        const Text(
          "Import Failed",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(
          progress.errorMessage ?? "An unexpected error occurred.",
          textAlign: TextAlign.center,
          style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  service.reset();
                  Navigator.pop(context);
                },
                child: const Text("Close"),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () => service.reset(),
                child: const Text("Try Again"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
