import { Pool } from 'pg';
import * as dotenv from 'dotenv';
dotenv.config();

const pool = new Pool({
  connectionString: process.env.DATABASE_URL || 'postgresql://postgres:admin@localhost:5432/agentlab_v2',
});

async function main() {
  console.log('--- Querying All Agents sorted by created_at DESC ---');
  const agentRes = await pool.query('SELECT id, name, type, eleven_labs_agent_id, created_at FROM agents ORDER BY created_at DESC');
  console.log(`Found ${agentRes.rows.length} agents:`);
  for (const row of agentRes.rows) {
    console.log(`Agent ID: ${row.id}, Name: "${row.name}", Type: ${row.type}, ElevenLabs ID: ${row.eleven_labs_agent_id}, Created At: ${row.created_at}`);
  }

  console.log('\n--- Querying All Flows ---');
  const flowRes = await pool.query('SELECT id, name, nodes FROM flows');
  console.log(`Found ${flowRes.rows.length} flows:`);
  for (const row of flowRes.rows) {
    console.log(`Flow ID: ${row.id}, Name: "${row.name}"`);
    const nodesStr = JSON.stringify(row.nodes);
    if (/july/i.test(nodesStr)) {
      console.log(`  ⚠️ Found "july" in Flow ${row.id} nodes!`);
    }
  }

  console.log('\n--- Querying ElevenLabs API for agent_7101ksnhgp32f8fbgxd9jwty5rbf ---');
  // Get API key from database
  const credentialRes = await pool.query('SELECT api_key FROM eleven_labs_credentials WHERE id = (SELECT eleven_labs_credential_id FROM agents WHERE id = $1)', ['ff9a784f-e4d4-4919-8e3f-2ff27ce8a8e6']);
  if (credentialRes.rows.length > 0) {
    const apiKey = credentialRes.rows[0].api_key;
    const agentId = 'agent_7101ksnhgp32f8fbgxd9jwty5rbf';
    try {
      const response = await fetch(`https://api.elevenlabs.io/v1/convai/agents/${agentId}`, {
        headers: { 'xi-api-key': apiKey }
      });
      if (response.ok) {
        const data = await response.json();
        console.log(`ElevenLabs Agent Name: ${data.name}`);
        console.log(`ElevenLabs Prompt:`);
        console.log(data.conversation_config?.agent?.prompt?.prompt);
        console.log(`\nElevenLabs First Message: ${data.conversation_config?.agent?.first_message}`);
      } else {
        console.error(`Failed to fetch agent from ElevenLabs: ${response.status} ${response.statusText}`);
        const errText = await response.text();
        console.error(errText);
      }
    } catch (e: any) {
      console.error(`Error fetching from ElevenLabs: ${e.message}`);
    }
  } else {
    console.log('No credential found for agent.');
  }

  await pool.end();
}

main().catch(console.error);
