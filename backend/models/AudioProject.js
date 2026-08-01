const mongoose = require('mongoose');

const audioProjectSchema = new mongoose.Schema({
  // Informations utilisateur
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  
  // Fichier original
  originalFile: {
    filename: String,
    path: String,
    mimetype: String,
    size: Number,
    duration: Number, // en secondes
    isVideo: {
      type: Boolean,
      default: false
    }
  },
  
  // Analyse audio
  analysis: {
    bpm: Number,
    key: String,
    stems: {
      vocals: String, // chemin du fichier
      instrumental: String,
      drums: String,
      bass: String,
      other: String
    },
    structure: [{
      type: String, // intro, verse, chorus, bridge, outro
      startTime: Number,
      endTime: Number
    }]
  },
  
  // Paramètres de remix
  remixSettings: {
    preserveVocals: {
      type: Boolean,
      default: true
    },
    addPercussions: {
      enabled: Boolean,
      style: String, // hiphop, electronic, rock, jazz, etc.
      intensity: {
        type: Number,
        min: 0,
        max: 10
      }
    },
    modifyInstrumental: {
      enabled: Boolean,
      style: String,
      elements: [{
        type: String, // bass, synth, guitar, piano, etc.
        action: String, // add, remove, enhance, replace
        parameters: Object
      }]
    },
    effects: [{
      type: String, // reverb, delay, eq, compression
      parameters: Object
    }],
    tempo: {
      change: Number, // pourcentage de changement
      syncToBpm: Number
    }
  },
  
  // Statut du traitement
  status: {
    type: String,
    enum: ['uploaded', 'analyzing', 'ready', 'processing', 'completed', 'failed'],
    default: 'uploaded'
  },
  
  // Fichiers générés
  outputFiles: [{
    filename: String,
    path: String,
    format: String,
    quality: String,
    createdAt: Date
  }],
  
  // Métadonnées
  title: String,
  description: String,
  tags: [String],
  
  // Timestamps
  createdAt: {
    type: Date,
    default: Date.now
  },
  updatedAt: {
    type: Date,
    default: Date.now
  }
});

// Index pour la recherche
audioProjectSchema.index({ userId: 1, createdAt: -1 });
audioProjectSchema.index({ status: 1 });
audioProjectSchema.index({ 'analysis.bpm': 1 });

module.exports = mongoose.model('AudioProject', audioProjectSchema);
