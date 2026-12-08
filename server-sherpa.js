/**
 * Sherpa-ONNX TTS Server - Debug
 */
import express from 'express';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import { createRequire } from 'module';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const require = createRequire(import.meta.url);

let sherpa;
try {
  sherpa = require('sherpa-onnx-node');
  console.log('✅ sherpa-onnx-node loaded');
} catch (err) {
  console.error('❌ Failed to load sherpa-onnx-node:', err.message);
  process.exit(1);
}

const app = express();
const PORT = process.env.SHERPA_PORT || 3002;

app.use(express.json());

const MODEL_DIR = '/home/memaana/app/protickai/plugins/custom-voice-engine/services/providers/sherpa/models/kokoro-multi-lang-v1_0';

console.log(`[Sherpa] Model path: ${MODEL_DIR}`);

// ✅ Check all files
const files = ['model.onnx', 'voices.bin', 'tokens.txt', 'lexicon-us-en.txt'];
for (const f of files) {
  const fullPath = path.join(MODEL_DIR, f);
  const exists = fs.existsSync(fullPath);
  console.log(`[Sherpa] ${f}: ${exists ? '✅' : '❌'}`);
  if (!exists) {
    console.error(`[Sherpa] ❌ Missing: ${fullPath}`);
    process.exit(1);
  }
}

console.log('[Sherpa] ✅ All model files present');

let ttsInstance = null;

function getTTS() {
  if (ttsInstance) return ttsInstance;
  
  try {
    const config = {
      model: path.join(MODEL_DIR, 'model.onnx'),
      voices: path.join(MODEL_DIR, 'voices.bin'),
      tokens: path.join(MODEL_DIR, 'tokens.txt'),
      dataDir: path.join(MODEL_DIR, 'espeak-ng-data'),
      dictDir: path.join(MODEL_DIR, 'dict'),
      lexicon: path.join(MODEL_DIR, 'lexicon-us-en.txt'),
    };
    
    console.log('[Sherpa] Loading model...');
    console.log('[Sherpa] Config:', JSON.stringify(config, null, 2));
    
    ttsInstance = new sherpa.OfflineTts({ 
      model: { kokoro: config }, 
      numThreads: 2, 
      debug: true 
    });
    
    const numSpeakers = ttsInstance.numSpeakers || 53;
    console.log(`[Sherpa] ✅ TTS initialized with ${numSpeakers} speakers`);
    return ttsInstance;
  } catch (err) {
    console.error('[Sherpa] ❌ Failed:', err.message);
    console.error('[Sherpa] Stack:', err.stack);
    return null;
  }
}

app.get('/api/health', (req, res) => {
  const status = ttsInstance ? 'ready' : 'loading';
  res.json({ 
    status, 
    service: 'sherpa-tts',
    port: PORT,
    loaded: ttsInstance !== null
  });
});

app.post('/api/speak', async (req, res) => {
  try {
    const { text, sid = 0, speed = 1.0 } = req.body;
    
    if (!text) {
      return res.status(400).json({ error: 'Text is required' });
    }

    const tts = getTTS();
    
    if (!tts) {
      return res.status(500).json({ error: 'TTS engine not initialized' });
    }

    const speakerId = parseInt(sid) || 0;
    const speedValue = parseFloat(speed) || 1.0;

    console.log(`[Sherpa] Generating: "${text.substring(0, 50)}..."`);
    console.log(`[Sherpa] Speaker: ${speakerId}, Speed: ${speedValue}`);

    const result = tts.generate({ 
      text: text.trim(), 
      sid: speakerId,
      speed: speedValue
    });
    
    const wavBuffer = sherpa.writeWave(result.samples, result.sampleRate || 16000);
    
    console.log(`[Sherpa] ✅ Generated ${(wavBuffer.length / 1024).toFixed(2)} KB`);

    res.setHeader('Content-Type', 'audio/wav');
    res.setHeader('Content-Length', wavBuffer.length);
    res.setHeader('Cache-Control', 'no-cache');
    res.setHeader('X-Speaker-ID', speakerId);
    res.send(wavBuffer);
    
  } catch (error) {
    console.error('[Sherpa] Error:', error.message);
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/voices', (req, res) => {
  try {
    const tts = getTTS();
    if (!tts) {
      return res.status(500).json({ error: 'TTS engine not initialized' });
    }
    const numSpeakers = tts.numSpeakers || 53;
    const voices = [];
    
    for (let i = 0; i < numSpeakers; i++) {
      const gender = i % 2 === 0 ? 'female' : 'male';
      voices.push({
        sid: i,
        name: `Speaker ${i}`,
        gender: gender,
      });
    }
    
    res.json({ voices, count: voices.length });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.listen(PORT, () => {
  console.log(`🚀 Sherpa TTS Server running on http://localhost:${PORT}`);
  console.log(`📁 Model: ${MODEL_DIR}`);
});
