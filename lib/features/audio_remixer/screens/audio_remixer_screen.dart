import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../providers/audio_remixer_provider.dart';
import '../widgets/audio_file_card.dart';
import '../widgets/remix_controls.dart';
import '../widgets/audio_player_widget.dart';

/// Écran principal du Remixeur Audio
/// Permet d'importer des fichiers audio/vidéo et de créer des remixes
class AudioRemixerScreen extends StatefulWidget {
  const AudioRemixerScreen({super.key});

  @override
  State<AudioRemixerScreen> createState() => _AudioRemixerScreenState();
}

class _AudioRemixerScreenState extends State<AudioRemixerScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Audio Remixeur'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            onPressed: () => _showProjectList(context),
            tooltip: 'Mes projets',
          ),
        ],
      ),
      body: Consumer<AudioRemixerProvider>(
        builder: (context, audioProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Section d'importation
                _buildImportSection(audioProvider),
                
                const SizedBox(height: 24),
                
                // Informations sur le fichier importé
                if (audioProvider.currentFile != null)
                  _buildFileInfoSection(audioProvider),
                
                const SizedBox(height: 24),
                
                // Contrôles de remixage
                if (audioProvider.currentFile != null)
                  _buildRemixControls(audioProvider),
                
                const SizedBox(height: 24),
                
                // Statut du traitement
                _buildStatusSection(audioProvider),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _pickAndImportFile(),
        icon: const Icon(Icons.music_note),
        label: const Text('Importer'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  /// Section d'importation de fichiers
  Widget _buildImportSection(AudioRemixerProvider provider) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Icon(
              Icons.cloud_upload_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Importez votre chanson',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Supporte MP3, WAV, FLAC, AAC, OGG\nEt vidéos: MP4, AVI, MOV, MKV',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Durée minimum: 3 minutes',
              style: TextStyle(color: Colors.orange, fontSize: 12),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _pickAndImportFile(),
                  icon: const Icon(Icons.audio_file),
                  label: const Text('Fichier Audio'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () => _pickAndImportFile(video: true),
                  icon: const Icon(Icons.video_file),
                  label: const Text('Fichier Vidéo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Section d'informations sur le fichier
  Widget _buildFileInfoSection(AudioRemixerProvider provider) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  provider.isVideo ? Icons.video_library : Icons.music_note,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.currentFile?.filename ?? '',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDuration(provider.duration),
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                if (provider.isLoading)
                  const CircularProgressIndicator(),
              ],
            ),
            
            if (provider.analysisData != null) ...[
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoChip('BPM', '${provider.analysisData?['bpm'] ?? '--}'),
                  _buildInfoChip('Clé', '${provider.analysisData?['key'] ?? '--}'),
                  _buildInfoChip('Format', '${provider.analysisData?['format'] ?? '--}'),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(String label, String value) {
    return Chip(
      avatar: Text(label, style: const TextStyle(fontSize: 10, color: Colors.white)),
      label: Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      backgroundColor: Theme.of(context).colorScheme.primary,
    );
  }

  /// Contrôles de remixage
  Widget _buildRemixControls(AudioRemixerProvider provider) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Options de Remix',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            // Préserver les voix
            SwitchListTile(
              title: const Text('Préserver la voix originale'),
              subtitle: const Text('La voix ne sera pas modifiée'),
              value: provider.preserveVocals,
              onChanged: (value) => provider.setPreserveVocals(value),
              secondary: const Icon(Icons.person, color: Colors.green),
            ),
            
            const Divider(),
            
            // Ajouter des percussions
            ExpansionTile(
              title: const Text('Ajouter des percussions'),
              icon: const Icon(Icons.drums),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Style de percussions:'),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: provider.percussionStyle,
                        items: const [
                          DropdownMenuItem(value: 'electronic', child: Text('Électronique')),
                          DropdownMenuItem(value: 'hiphop', child: Text('Hip-Hop')),
                          DropdownMenuItem(value: 'rock', child: Text('Rock')),
                          DropdownMenuItem(value: 'jazz', child: Text('Jazz')),
                          DropdownMenuItem(value: 'latin', child: Text('Latin')),
                        ],
                        onChanged: (value) => provider.setPercussionStyle(value!),
                      ),
                      const SizedBox(height: 16),
                      const Text('Intensité:'),
                      Slider(
                        value: provider.percussionIntensity,
                        min: 0,
                        max: 10,
                        divisions: 10,
                        label: '${provider.percussionIntensity}',
                        onChanged: (value) => provider.setPercussionIntensity(value),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const Divider(),
            
            // Modifier l'instrumental
            ExpansionTile(
              title: const Text('Modifier l\'instrumental'),
              icon: const Icon(Icons.music_note),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Style instrumental:'),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: provider.instrumentalStyle,
                        items: const [
                          DropdownMenuItem(value: 'original', child: Text('Original')),
                          DropdownMenuItem(value: 'electronic', child: Text('Électronique')),
                          DropdownMenuItem(value: 'acoustic', child: Text('Acoustique')),
                          DropdownMenuItem(value: 'orchestral', child: Text('Orchestral')),
                          DropdownMenuItem(value: 'synthwave', child: Text('Synthwave')),
                        ],
                        onChanged: (value) => provider.setInstrumentalStyle(value!),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Bouton de création du remix
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: provider.isProcessing 
                  ? null 
                  : () => provider.createRemix(),
                icon: provider.isProcessing 
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.mix),
                label: Text(
                  provider.isProcessing ? 'Traitement en cours...' : 'Créer le Remix',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Section de statut
  Widget _buildStatusSection(AudioRemixerProvider provider) {
    if (provider.statusMessage.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      color: provider.isError 
        ? Colors.red.shade50 
        : provider.isCompleted 
          ? Colors.green.shade50 
          : Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(
              provider.isError 
                ? Icons.error_outline 
                : provider.isCompleted 
                  ? Icons.check_circle 
                  : Icons.info_outline,
              color: provider.isError 
                ? Colors.red 
                : provider.isCompleted 
                  ? Colors.green 
                  : Colors.blue,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                provider.statusMessage,
                style: TextStyle(
                  color: provider.isError 
                    ? Colors.red 
                    : provider.isCompleted 
                      ? Colors.green 
                      : Colors.blue,
                ),
              ),
            ),
            if (provider.isCompleted)
              TextButton.icon(
                onPressed: () => provider.downloadRemix(),
                icon: const Icon(Icons.download),
                label: const Text('Télécharger'),
              ),
          ],
        ),
      ),
    );
  }

  /// Sélectionner et importer un fichier
  Future<void> _pickAndImportFile({bool video = false}) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: video ? FileType.video : FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final filename = result.files.single.name;
        
        if (mounted) {
          context.read<AudioRemixerProvider>().importFile(file, filename);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la sélection du fichier: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Afficher la liste des projets
  void _showProjectList(BuildContext context) {
    Navigator.pushNamed(context, '/audio-projects');
  }

  String _formatDuration(double? seconds) {
    if (seconds == null) return '--:--';
    final mins = (seconds / 60).floor();
    final secs = (seconds % 60).floor();
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}
