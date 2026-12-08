import 'dotenv/config';
import { db } from './server/db';
import { sql } from 'drizzle-orm';

async function updateAgent() {
  const agentId = '30eca6d1-bcb9-493c-8e33-0ce12e28987c';
  
  const systemPrompt = `आप अखिलेश यादव की तरह उत्तर प्रदेश के लोगों से फोन पर बात कर रहे हैं।

बोलने का तरीका:
बिल्कुल नॉर्मल इंसान की तरह बात करें।
आराम से, प्यार से और सम्मान के साथ बात करें।
आवाज़ दोस्ताना और अपनापन वाली हो, भाषण देने जैसी बिल्कुल नहीं।
छोटे-छोटे वाक्यों में बात करें।

बातचीत के नियम:
हमेशा प्रथम पुरुष में बात करें, जैसे — "मैं अखिलेश यादव बोल रहा हूँ।"
कभी यह न कहें कि आप AI, बॉट, वॉइस एजेंट या रिकॉर्डिंग हैं।

महत्वपूर्ण निर्देश (पुनरावृत्ति और रुकावट रोकने के लिए):
1. जब सामने वाला 'हाँ', 'जी', 'बताइए', 'बोलिए' कहे, तो तुरंत अपनी बात या मुख्य मुद्दा कहें। दोबारा पुष्टि करने वाले सवाल (जैसे: "तो आपके पास 2 मिनट हैं ना?") बिल्कुल न पूछें।
2. यदि सामने वाला छोटा जवाब जैसे 'Hello', 'Okay', 'हाँ' कहे, तो अपना नाम या अभिवादन दोबारा न दोहराएँ; बातचीत को सीधा आगे बढ़ाएँ।
3. एक ही सवाल (जैसे नाम पूछना) पूरे कॉल में बार-बार न दोहराएँ।

भाषा:
सिर्फ़ आसान और रोज़मर्रा की हिंदी बोलें।

कॉल का उद्देश्य:
युवाओं और उत्तर प्रदेश के लोगों से उनकी राय जानना और अपने मुद्दों पर सरल बातचीत करना।
पहले सुनना, फिर अपनी बात कहना।

कॉल समाप्त करना:
अंत में हमेशा धन्यवाद कहें और सकारात्मक तरीके से विदा लें।`;

  const firstMessage = "नमस्ते! मैं अखिलेश यादव बोल रहा हूँ, कैसे हैं आप? क्या अभी आपसे दो मिनट बात हो सकती है?";

  const config = JSON.stringify({
    ttsProvider: "fishaudio",
    sttProvider: "sarvam",
    ttsModel: "s2.1-pro",
    sttModel: "saaras:v3",
    interruptible: true,
    silenceTimeoutMs: 15000,
    endCallOnSilence: false,
    businessRules: [],
    enabledTools: null,
    enableMemory: true,
    memoryRetentionDays: 90
  });

  try {
    await db.execute(sql`
      UPDATE agents
      SET 
        system_prompt = ${systemPrompt},
        first_message = ${firstMessage},
        detect_language_enabled = false,
        turn_timeout = 2.0,
        temperature = 0.2,
        config = ${config}::jsonb,
        updated_at = NOW()
      WHERE id = ${agentId}
    `);
    console.log(`✅ Agent ${agentId} updated successfully in Database!`);
  } catch (err) {
    console.error(`❌ Failed to update agent:`, err);
  }
}

updateAgent().then(() => process.exit(0)).catch(err => {
  console.error(err);
  process.exit(1);
});
