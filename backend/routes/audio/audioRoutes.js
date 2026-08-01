const express = require('express');
const router = express.Router();
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const AudioProject = require('../models/AudioProject');
const audioRemixerService = require('../services/audioRemixerService');
const authMiddleware = require('../middleware/authMiddleware');

// Configuration de multer pour l'upload de fichiers
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const uploadDir = path.join(__dirname, '../uploads/audio');
    if (!fs.existsSync(uploadDir)) {
      fs.mkdirSync(uploadDir, { recursive: true });
    }
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    cb(null, `audio-${uniqueSuffix}${path.extname(file.originalname)}`);
  }
});

// Filtre pour accepter uniquement les fichiers audio/vidéo
const fileFilter = (req, file, cb) => {
  const allowedAudioTypes = ['audio/mpeg', 'audio/wav', 'audio/flac', 'audio/aac', 'audio/ogg'];
  const allowedVideoTypes = ['video/mp4', 'video/avi', 'video/quicktime', 'video/x-matroska'];
  
  if (allowedAudioTypes.includes(file.mimetype) || allowedVideoTypes.includes(file.mimetype)) {
    cb(null, true);
  } else {
    cb(new Error('Type de fichier non supporté. Utilisez MP3, WAV, FLAC, AAC, OGG, MP4, AVI, MOV ou MKV.'), false);
  }
};

const upload = multer({
  storage: storage,
  limits: {
    fileSize: 100 * 1024 * 1024 // 100MB max
  },
  fileFilter: fileFilter
});

/**
 * @route   POST /api/audio/upload
 * @desc    Importer un fichier audio ou vidéo
 * @access  Privé
 */
router.post('/upload', authMiddleware, upload.single('file'), async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ success: false, message: 'Aucun fichier uploadé' });
    }
    
    // Analyser le fichier
    const fileInfo = await audioRemixerService.analyzeAudio(req.file.path);
    
    // Vérifier la durée (minimum 3 minutes = 180 secondes)
    if (fileInfo.duration < 180) {
      // Supprimer le fichier uploadé
      fs.unlinkSync(req.file.path);
      return res.status(400).json({ 
        success: false, 
        message: `Durée insuffisante. Minimum 3 minutes requises. Durée actuelle: ${Math.round(fileInfo.duration)}s` 
      });
    }
    
    // Créer le projet dans la base de données
    const project = new AudioProject({
      userId: req.user.id,
      originalFile: {
        filename: req.file.filename,
        path: req.file.path,
        mimetype: req.file.mimetype,
        size: req.file.size,
        duration: fileInfo.duration,
        isVideo: fileInfo.isVideo
      },
      status: 'analyzing'
    });
    
    await project.save();
    
    // Lancer l'analyse en arrière-plan
    (async () => {
      try {
        // Séparer les stems
        const stemsDir = path.join(__dirname, '../uploads/audio/stems', project._id.toString());
        if (!fs.existsSync(stemsDir)) {
          fs.mkdirSync(stemsDir, { recursive: true });
        }
        
        const stems = await audioRemixerService.separateStems(req.file.path, stemsDir);
        
        // Mettre à jour le projet avec les stems
        project.analysis.stems = stems;
        project.status = 'ready';
        await project.save();
      } catch (error) {
        project.status = 'failed';
        await project.save();
        console.error('Erreur analyse audio:', error);
      }
    })();
    
    res.status(201).json({
      success: true,
      message: 'Fichier uploadé avec succès. Analyse en cours...',
      data: {
        projectId: project._id,
        filename: req.file.filename,
        duration: fileInfo.duration,
        isVideo: fileInfo.isVideo,
        status: project.status
      }
    });
  } catch (error) {
    console.error('Erreur upload audio:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erreur lors de l\'upload du fichier',
      error: error.message 
    });
  }
});

/**
 * @route   GET /api/audio/projects
 * @desc    Récupérer tous les projets d'un utilisateur
 * @access  Privé
 */
router.get('/projects', authMiddleware, async (req, res) => {
  try {
    const projects = await AudioProject.find({ userId: req.user.id })
      .sort({ createdAt: -1 })
      .select('-analysis.stems'); // Ne pas inclure les chemins des stems
    
    res.json({
      success: true,
      count: projects.length,
      data: projects
    });
  } catch (error) {
    console.error('Erreur récupération projets:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erreur lors de la récupération des projets',
      error: error.message 
    });
  }
});

/**
 * @route   GET /api/audio/projects/:id
 * @desc    Récupérer les détails d'un projet
 * @access  Privé
 */
router.get('/projects/:id', authMiddleware, async (req, res) => {
  try {
    const project = await AudioProject.findOne({ 
      _id: req.params.id, 
      userId: req.user.id 
    });
    
    if (!project) {
      return res.status(404).json({ 
        success: false, 
        message: 'Projet non trouvé' 
      });
    }
    
    res.json({
      success: true,
      data: project
    });
  } catch (error) {
    console.error('Erreur récupération projet:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erreur lors de la récupération du projet',
      error: error.message 
    });
  }
});

/**
 * @route   POST /api/audio/:id/analyze
 * @desc    Analyser la structure audio d'un projet
 * @access  Privé
 */
router.post('/:id/analyze', authMiddleware, async (req, res) => {
  try {
    const project = await AudioProject.findOne({ 
      _id: req.params.id, 
      userId: req.user.id 
    });
    
    if (!project) {
      return res.status(404).json({ 
        success: false, 
        message: 'Projet non trouvé' 
      });
    }
    
    if (project.status !== 'ready') {
      return res.status(400).json({ 
        success: false, 
        message: 'Le projet n\'est pas prêt pour l\'analyse' 
      });
    }
    
    // Analyse détaillée (BPM, key, structure)
    // Pour l'instant, simulation
    project.analysis.bpm = Math.floor(Math.random() * 60) + 80; // BPM entre 80 et 140
    project.analysis.key = ['C', 'D', 'E', 'F', 'G', 'A', 'B'][Math.floor(Math.random() * 7)];
    project.status = 'analyzing';
    await project.save();
    
    res.json({
      success: true,
      message: 'Analyse lancée',
      data: {
        bpm: project.analysis.bpm,
        key: project.analysis.key
      }
    });
  } catch (error) {
    console.error('Erreur analyse:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erreur lors de l\'analyse',
      error: error.message 
    });
  }
});

/**
 * @route   POST /api/audio/:id/remix
 * @desc    Créer un remix avec les paramètres spécifiés
 * @access  Privé
 */
router.post('/:id/remix', authMiddleware, async (req, res) => {
  try {
    const project = await AudioProject.findOne({ 
      _id: req.params.id, 
      userId: req.user.id 
    });
    
    if (!project) {
      return res.status(404).json({ 
        success: false, 
        message: 'Projet non trouvé' 
      });
    }
    
    const { 
      preserveVocals = true,
      addPercussions,
      modifyInstrumental,
      effects,
      tempo
    } = req.body;
    
    // Mettre à jour les paramètres de remix
    project.remixSettings = {
      preserveVocals,
      addPercussions: addPercussions || { enabled: false },
      modifyInstrumental: modifyInstrumental || { enabled: false },
      effects: effects || [],
      tempo: tempo || {}
    };
    
    project.status = 'processing';
    await project.save();
    
    // Traiter le remix en arrière-plan
    (async () => {
      try {
        let currentTrack = project.originalFile.path;
        
        // Ajouter des percussions si demandé
        if (addPercussions?.enabled) {
          currentTrack = await audioRemixerService.addPercussions(currentTrack, addPercussions);
        }
        
        // Modifier l'instrumental si demandé
        if (modifyInstrumental?.enabled && project.analysis.stems) {
          currentTrack = await audioRemixerService.modifyInstrumental(
            project.analysis.stems.vocals,
            project.analysis.stems.instrumental,
            modifyInstrumental
          );
        }
        
        // Exporter le résultat final
        const exportOptions = { format: 'mp3', quality: '320k' };
        const finalPath = await audioRemixerService.exportProject(currentTrack, exportOptions);
        
        // Ajouter aux fichiers de sortie
        project.outputFiles.push({
          filename: path.basename(finalPath),
          path: finalPath,
          format: 'mp3',
          quality: '320k',
          createdAt: new Date()
        });
        
        project.status = 'completed';
        await project.save();
      } catch (error) {
        project.status = 'failed';
        await project.save();
        console.error('Erreur remix:', error);
      }
    })();
    
    res.json({
      success: true,
      message: 'Remix en cours de traitement...',
      data: {
        projectId: project._id,
        status: project.status
      }
    });
  } catch (error) {
    console.error('Erreur création remix:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erreur lors de la création du remix',
      error: error.message 
    });
  }
});

/**
 * @route   POST /api/audio/:id/add-percussions
 * @desc    Ajouter des percussions au projet
 * @access  Privé
 */
router.post('/:id/add-percussions', authMiddleware, async (req, res) => {
  try {
    const project = await AudioProject.findOne({ 
      _id: req.params.id, 
      userId: req.user.id 
    });
    
    if (!project) {
      return res.status(404).json({ 
        success: false, 
        message: 'Projet non trouvé' 
      });
    }
    
    const { style = 'electronic', intensity = 5 } = req.body;
    
    res.json({
      success: true,
      message: `Ajout de percussions demandé: style=${style}, intensité=${intensity}`,
      data: {
        style,
        intensity
      }
    });
  } catch (error) {
    console.error('Erreur ajout percussions:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erreur lors de l\'ajout des percussions',
      error: error.message 
    });
  }
});

/**
 * @route   POST /api/audio/:id/export
 * @desc    Exporter le projet dans un format spécifique
 * @access  Privé
 */
router.post('/:id/export', authMiddleware, async (req, res) => {
  try {
    const project = await AudioProject.findOne({ 
      _id: req.params.id, 
      userId: req.user.id 
    });
    
    if (!project) {
      return res.status(404).json({ 
        success: false, 
        message: 'Projet non trouvé' 
      });
    }
    
    if (project.status !== 'completed') {
      return res.status(400).json({ 
        success: false, 
        message: 'Le projet doit être terminé avant l\'export' 
      });
    }
    
    const { format = 'mp3', quality = '320k' } = req.body;
    
    res.json({
      success: true,
      message: `Export demandé en ${format.toUpperCase()} (${quality})`,
      data: {
        format,
        quality,
        outputFiles: project.outputFiles
      }
    });
  } catch (error) {
    console.error('Erreur export:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erreur lors de l\'export',
      error: error.message 
    });
  }
});

/**
 * @route   GET /api/audio/:id/download
 * @desc    Télécharger le fichier remixé
 * @access  Privé
 */
router.get('/:id/download', authMiddleware, async (req, res) => {
  try {
    const project = await AudioProject.findOne({ 
      _id: req.params.id, 
      userId: req.user.id 
    });
    
    if (!project) {
      return res.status(404).json({ 
        success: false, 
        message: 'Projet non trouvé' 
      });
    }
    
    if (project.status !== 'completed' || project.outputFiles.length === 0) {
      return res.status(400).json({ 
        success: false, 
        message: 'Aucun fichier disponible au téléchargement' 
      });
    }
    
    const latestFile = project.outputFiles[project.outputFiles.length - 1];
    
    res.download(latestFile.path, latestFile.filename);
  } catch (error) {
    console.error('Erreur téléchargement:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erreur lors du téléchargement',
      error: error.message 
    });
  }
});

/**
 * @route   DELETE /api/audio/projects/:id
 * @desc    Supprimer un projet
 * @access  Privé
 */
router.delete('/projects/:id', authMiddleware, async (req, res) => {
  try {
    const project = await AudioProject.findOneAndDelete({ 
      _id: req.params.id, 
      userId: req.user.id 
    });
    
    if (!project) {
      return res.status(404).json({ 
        success: false, 
        message: 'Projet non trouvé' 
      });
    }
    
    // Supprimer les fichiers associés
    try {
      fs.unlinkSync(project.originalFile.path);
      project.outputFiles.forEach(file => {
        if (fs.existsSync(file.path)) {
          fs.unlinkSync(file.path);
        }
      });
    } catch (error) {
      console.error('Erreur suppression fichiers:', error);
    }
    
    res.json({
      success: true,
      message: 'Projet supprimé avec succès'
    });
  } catch (error) {
    console.error('Erreur suppression projet:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erreur lors de la suppression du projet',
      error: error.message 
    });
  }
});

module.exports = router;
