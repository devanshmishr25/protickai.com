import { SherpaTtsProvider } from './plugins/custom-voice-engine/services/providers/sherpa/index.js';
import fs from 'fs';

const provider = new SherpaTtsProvider({
  modelsDir: './plugins/custom-voice-engine/services/providers/sherpa/models',
});

console.log('🔧 Testing Piper Model...\n');

try {
  await provider.initialize();
  console.log('✅ Sherpa ready!\n');

  const models = provider.getAvailableModels();
  console.log('📦 Available models:', models);

  // Test with piper-eng
  const text = 'Hello, this is a test of the Piper TTS engine.';
  console.log(`\n📝 English Text: "${text}"`);
  console.log('⏳ Generating...');

  const audio = await provider.synthesize(text, {
    model: 'piper-eng',
    sid: 0,
    speed: 1.0
  });

  fs.writeFileSync('test-piper-eng.wav', audio);
  
  const sampleRate = audio.readUInt32LE(24);
  const dataSize = audio.readUInt32LE(40);
  const duration = dataSize / (sampleRate * 2);
  
  console.log(`✅ Saved: test-piper-eng.wav`);
  console.log(`📊 Size: ${(audio.length / 1024).toFixed(2)} KB`);
  console.log(`🎵 Duration: ${duration.toFixed(2)}s`);

  // Try Hindi if available
  if (models.includes('piper-hin')) {
    const hinText = 'नमस्ते, यह हिंदी टेस्ट है।';
    console.log(`\n📝 Hindi Text: "${hinText}"`);
    console.log('⏳ Generating...');
    
    const hinAudio = await provider.synthesize(hinText, {
      model: 'piper-hin',
      sid: 0,
      speed: 1.0
    });
    
    fs.writeFileSync('test-piper-hin.wav', hinAudio);
    console.log(`✅ Saved: test-piper-hin.wav`);
    console.log(`📊 Size: ${(hinAudio.length / 1024).toFixed(2)} KB`);
  }

} catch (err) {
  console.error('❌ Error:', err.message);
  console.log('\n💡 Try using espeak-ng fallback:');
  console.log('   espeak-ng "Hello test" -w test.wav');
}
