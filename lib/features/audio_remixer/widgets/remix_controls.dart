import 'package:flutter/material.dart';

/// Widget des contrôles de remixage
class RemixControls extends StatelessWidget {
  final bool preserveVocals;
  final Function(bool) onPreserveVocalsChanged;
  final String percussionStyle;
  final Function(String) onPercussionStyleChanged;
  final double percussionIntensity;
  final Function(double) onPercussionIntensityChanged;
  final String instrumentalStyle;
  final Function(String) onInstrumentalStyleChanged;
  final bool isProcessing;
  final VoidCallback onCreateRemix;
  
  const RemixControls({
    super.key,
    required this.preserveVocals,
    required this.onPreserveVocalsChanged,
    required this.percussionStyle,
    required this.onPercussionStyleChanged,
    required this.percussionIntensity,
    required this.onPercussionIntensityChanged,
    required this.instrumentalStyle,
    required this.onInstrumentalStyleChanged,
    required this.isProcessing,
    required this.onCreateRemix,
  });
  
  @override
  Widget build(BuildContext context) {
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
              value: preserveVocals,
              onChanged: onPreserveVocalsChanged,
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
                        value: percussionStyle,
                        items: const [
                          DropdownMenuItem(value: 'electronic', child: Text('Électronique')),
                          DropdownMenuItem(value: 'hiphop', child: Text('Hip-Hop')),
                          DropdownMenuItem(value: 'rock', child: Text('Rock')),
                          DropdownMenuItem(value: 'jazz', child: Text('Jazz')),
                          DropdownMenuItem(value: 'latin', child: Text('Latin')),
                        ],
                        onChanged: (value) => onPercussionStyleChanged(value!),
                      ),
                      const SizedBox(height: 16),
                      const Text('Intensité:'),
                      Slider(
                        value: percussionIntensity,
                        min: 0,
                        max: 10,
                        divisions: 10,
                        label: '${percussionIntensity.round()}',
                        onChanged: onPercussionIntensityChanged,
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
                        value: instrumentalStyle,
                        items: const [
                          DropdownMenuItem(value: 'original', child: Text('Original')),
                          DropdownMenuItem(value: 'electronic', child: Text('Électronique')),
                          DropdownMenuItem(value: 'acoustic', child: Text('Acoustique')),
                          DropdownMenuItem(value: 'orchestral', child: Text('Orchestral')),
                          DropdownMenuItem(value: 'synthwave', child: Text('Synthwave')),
                        ],
                        onChanged: (value) => onInstrumentalStyleChanged(value!),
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
                onPressed: isProcessing ? null : onCreateRemix,
                icon: isProcessing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.mix),
                label: Text(
                  isProcessing ? 'Traitement en cours...' : 'Créer le Remix',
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
}
