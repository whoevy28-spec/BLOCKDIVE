const TOP_LIMIT = 8;
const MAX_SCORE = 1400;
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'apikey, content-type, x-client-info',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Cache-Control': 'no-store'
};

function reply(status: number, data: unknown) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json; charset=utf-8' }
  });
}

async function databaseRequest(path: string, init: RequestInit = {}) {
  const projectUrl = Deno.env.get('SUPABASE_URL');
  const secret = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  if (!projectUrl || !secret) throw new Error('Missing Supabase server environment');
  const response = await fetch(`${projectUrl.replace(/\/$/, '')}/rest/v1/${path}`, {
    ...init,
    headers: {
      apikey: secret,
      Authorization: `Bearer ${secret}`,
      'Content-Type': 'application/json',
      Accept: 'application/json',
      ...(init.headers || {})
    }
  });
  const text = await response.text();
  let data: any = null;
  try { data = text ? JSON.parse(text) : null; } catch { data = text; }
  if (!response.ok) {
    console.error('Supabase REST error', response.status, data);
    throw new Error('Supabase database request failed');
  }
  return data;
}

async function topRecords() {
  return await databaseRequest(
    `blockdive_leaderboard?select=nickname,best_score&order=best_score.desc,updated_at.asc&limit=${TOP_LIMIT}`
  );
}

Deno.serve(async (request: Request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });
  if (request.method === 'GET') {
    try { return reply(200, { leaderboard: await topRecords() }); }
    catch (error) {
      console.error('Leaderboard GET failed', error);
      return reply(503, { error: 'Leaderboard database is unavailable.' });
    }
  }
  if (request.method !== 'POST') return reply(405, { error: 'Method not allowed' });

  try {
    const body = await request.json();
    const nickname = typeof body?.nickname === 'string'
      ? body.nickname.trim().replace(/\s+/g, ' ')
      : '';
    const score = Number(body?.score);
    if (!/^[A-Za-z0-9 _.-]{2,20}$/.test(nickname)) {
      return reply(400, { error: 'Nickname must be 2–20 English letters, numbers, spaces, dots, dashes, or underscores.' });
    }
    if (!Number.isInteger(score) || score < 0 || score > MAX_SCORE) {
      return reply(400, { error: `Score must be a whole number between 0 and ${MAX_SCORE}.` });
    }

    const result = await databaseRequest('rpc/submit_blockdive_score', {
      method: 'POST',
      body: JSON.stringify({ p_nickname: nickname, p_score: score })
    });
    const improved = Array.isArray(result) ? Boolean(result[0]?.improved) : Boolean(result?.improved);
    return reply(200, { improved, leaderboard: await topRecords() });
  } catch (error) {
    console.error('Leaderboard POST failed', error);
    return reply(503, { error: 'Leaderboard database is unavailable.' });
  }
});
