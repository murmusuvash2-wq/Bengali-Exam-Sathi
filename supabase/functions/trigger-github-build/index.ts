import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
    const githubPat = Deno.env.get('GITHUB_WORKFLOW_PAT');

    if (!githubPat) {
      return jsonResponse({ error: 'GITHUB_WORKFLOW_PAT secret is not configured.' }, 500);
    }

    const authHeader = req.headers.get('Authorization') ?? '';
    const supabase = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });

    const { data: isAdmin, error: adminErr } = await supabase.rpc('is_admin');
    if (adminErr || !isAdmin) {
      return jsonResponse({ error: 'Admin privileges required.' }, 403);
    }

    const { versionName = '1.0.0', buildNumber = '1', releaseFlavor = 'both' } = await req.json();

    const ghRes = await fetch(
      'https://api.github.com/repos/murmusuvash2-wq/Bengali-Exam-Sathi/actions/workflows/android-release.yml/dispatches',
      {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${githubPat}`,
          Accept: 'application/vnd.github+json',
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          ref: 'main',
          inputs: {
            version_name: String(versionName),
            build_number: String(buildNumber),
            flavor: String(releaseFlavor),
          },
        }),
      }
    );

    if (!ghRes.ok) {
      const errText = await ghRes.text();
      return jsonResponse({ error: `GitHub API error: ${errText}` }, ghRes.status);
    }

    return jsonResponse({ ok: true, message: 'GitHub Actions APK/AAB build triggered.' });
  } catch (err) {
    return jsonResponse({ error: String(err) }, 500);
  }
});
