# Audio Remixeur - Application de Remixage Audio avec IA

## 📋 Vue d'ensemble

Cette application permet de remixer des fichiers audio et vidéo en **préservant la voix originale** tout en modifiant l'instrumental selon les préférences de l'utilisateur.

---

## 🎯 Fonctionnalités Principales

### 1. **Importation de Fichiers**
- **Formats audio supportés**: MP3, WAV, FLAC, AAC, OGG
- **Formats vidéo supportés**: MP4, AVI, MOV, MKV (extraction audio automatique)
- **Durée minimale**: 3 minutes (180 secondes)
- **Taille maximale**: 100 MB

### 2. **Analyse Audio IA**
- Séparation vocale/instrumentale (stem separation)
- Détection du tempo (BPM)
- Détection de la tonalité (key detection)
- Identification des instruments
- Structure de la chanson (intro, verse, chorus, bridge, outro)

### 3. **Options de Remixage**

#### ✅ Préserver la Voix
- La voix originale reste **inchangée**
- Les paroles ne sont pas modifiées
- Le timbre vocal est préservé

#### 🥁 Ajouter des Percussions
- Styles disponibles:
  - Électronique
  - Hip-Hop
  - Rock
  - Jazz
  - Latin
- Intensité réglable (0-10)

#### 🎹 Modifier l'Instrumental
- Styles instrumentaux:
  - Original
  - Électronique
  - Acoustique
  - Orchestral
  - Synthwave
- Ajout/suppression d'éléments:
  - Lignes de basse
  - Synthétiseurs
  - Guitares
  - Piano

#### 🎚️ Effets Audio
- Reverb
- Delay
- Égalisation (EQ)
- Compression

### 4. **Export**
- **Formats**: MP3, WAV, FLAC
- **Qualités**: 128kbps, 320kbps, Lossless
- **Option vidéo**: Export avec ou sans vidéo

---

## 🏗️ Architecture Technique

### Backend (Node.js/Express)

#### Models
- `AudioProject`: Stocke les projets de remix avec métadonnées

#### Routes API
```
POST   /api/audio/upload          - Importer un fichier audio/vidéo
GET    /api/audio/projects        - Lister les projets
GET    /api/audio/projects/:id    - Détails d'un projet
POST   /api/audio/:id/analyze     - Analyser la structure audio
POST   /api/audio/:id/remix       - Créer un remix
POST   /api/audio/:id/add-percussions - Ajouter des percussions
POST   /api/audio/:id/export      - Exporter le projet
GET    /api/audio/:id/download    - Télécharger le résultat
DELETE /api/audio/projects/:id    - Supprimer un projet
```

#### Services
- `audioRemixerService.js`: Traitement audio (FFmpeg)
- `audioRemixerFeatures.js`: Documentation des fonctionnalités

#### Dependencies Additionnelles
```json
{
  "multer": "^1.4.5-lts.1",      // Upload de fichiers
  "fluent-ffmpeg": "^2.1.2"      // Traitement audio/vidéo
}
```

### Frontend (Flutter)

#### Structure
```
lib/features/audio_remixer/
├── screens/
│   └── audio_remixer_screen.dart    # Écran principal
├── widgets/
│   ├── audio_file_card.dart         # Carte fichier audio
│   ├── audio_player_widget.dart     # Lecteur audio
│   └── remix_controls.dart          # Contrôles de remix
├── providers/
│   └── audio_remixer_provider.dart  # Gestion d'état
└── services/
    └── audio_api_service.dart       # Appels API (à implémenter)
```

---

## 🚀 Installation

### Backend
```bash
cd backend
npm install
npm install multer fluent-ffmpeg
```

**Note**: FFmpeg doit être installé sur le serveur:
- Ubuntu/Debian: `sudo apt-get install ffmpeg`
- macOS: `brew install ffmpeg`
- Windows: Télécharger depuis https://ffmpeg.org/

### Frontend
```bash
flutter pub get
```

---

## 📡 Exemples d'Utilisation API

### 1. Upload d'un fichier
```javascript
POST /api/audio/upload
Content-Type: multipart/form-data

file: [fichier audio/vidéo]
Authorization: Bearer <token>

Response:
{
  "success": true,
  "message": "Fichier uploadé avec succès. Analyse en cours...",
  "data": {
    "projectId": "60d5ecb9c7f12a001f8e4b2c",
    "filename": "ma-chanson.mp3",
    "duration": 240,
    "isVideo": false,
    "status": "analyzing"
  }
}
```

### 2. Créer un remix
```javascript
POST /api/audio/:id/remix
Content-Type: application/json
Authorization: Bearer <token>

{
  "preserveVocals": true,
  "addPercussions": {
    "enabled": true,
    "style": "electronic",
    "intensity": 7
  },
  "modifyInstrumental": {
    "enabled": true,
    "style": "synthwave",
    "elements": [
      {
        "type": "bass",
        "action": "enhance",
        "parameters": {"gain": 3}
      }
    ]
  },
  "effects": [
    {
      "type": "reverb",
      "parameters": {"roomSize": 0.5, "damping": 0.3}
    }
  ]
}
```

### 3. Télécharger le remix
```javascript
GET /api/audio/:id/download
Authorization: Bearer <token>

→ Télécharge le fichier remixé
```

---

## 🔮 Fonctionnalités Futures (Roadmap)

### Phase 2 - IA Avancée
- [ ] Intégration de modèles IA réels (Demucs, Spleeter)
- [ ] Transfert de style musical
- [ ] Synchronisation automatique du beat
- [ ] Arrangement intelligent

### Phase 3 - Collaboration
- [ ] Remixage collaboratif en temps réel
- [ ] Partage de projets
- [ ] Bibliothèque de samples
- [ ] Préréglages de styles

### Phase 4 - Premium
- [ ] Traitement prioritaire
- [ ] Qualité studio (24-bit/96kHz)
- [ ] Stems illimités
- [ ] API rate limit augmenté

---

## 📝 Notes Importantes

### Préservation Vocale
L'application garantit que:
- ✅ La voix n'est JAMAIS modifiée
- ✅ Les paroles restent intactes
- ✅ Seul l'instrumental est transformé

### Performance
- Traitement asynchrone pour les fichiers longs
- Progress indication en temps réel
- Support des fichiers jusqu'à 100MB

### Sécurité
- Authentification requise pour toutes les routes
- Validation des types de fichiers
- Nettoyage automatique des fichiers temporaires

---

## 🛠️ Développement

### Lancer le backend
```bash
cd backend
npm run dev
```

### Lancer le frontend
```bash
flutter run
```

---

## 📞 Support

Pour toute question ou problème, ouvrez une issue sur le repository.
