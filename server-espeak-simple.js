import express from 'express';
import { exec } from 'child_process';
import { promisify } from 'util';
import fs from 'fs';

const execAsync = promisify(exec);
const app = express();
app.use(express.json());

console.log('�� Starting Espeak TTS Server...\n');

app.get('/api/health', (req, res) => {
  res.json({ 
    status: 'ok', 
    provider: 'espeak-ng',
    message: 'Using system espeak-ng TTS'
  });
});

app.post('/api/speak', async (req, res) => {
  try {
    const { text, speed = 1.0 } = req.body;
    
    if (!text) {
      return res.status(400).json({ error: 'Text is required' });
    }
    
    console.log(`📝 Generating: "${text.substring(0, 50)}${text.length > 50 ? '...' : ''}"`);
    
    const tempFile = `/tmp/tts-${Date.now()}.wav`;
    await execAsync(`espeak-ng "${text.replace(/"/g, '\\"')}" -w ${tempFile}`);
    const audio = fs.readFileSync(tempFile);
    fs.unlinkSync(tempFile);
    
    console.log(`✅ Generated ${(audio.length / 1024).toFixed(2)} KB`);
    
    res.set({
      'Content-Type': 'audio/wav',
      'Content-Length': audio.length,
    });
    res.send(audio);
    
  } catch (err) {
    console.error('❌ Error:', err.message);
    res.status(500).json({ error: err.message });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`\n🚀 Server running on http://localhost:${PORT}`);
  console.log(`📁 Endpoints:`);
  console.log(`   GET  /api/health`);
  console.log(`   POST /api/speak (body: { text: "Hello" })`);
  console.log(`\n💡 Test: curl -X POST http://localhost:${PORT}/api/speak -H "Content-Type: application/json" -d '{"text":"Hello"}' --output test.wav\n`);
});
