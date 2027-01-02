// Supabase Edge Function "login": sign in with a username without exposing emails
import { createClient } from 'npm:@supabase/supabase-js@2'

const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}
const url = Deno.env.get('SUPABASE_URL')!
const secret = JSON.parse(Deno.env.get('SUPABASE_SECRET_KEYS')!).default
const publishable = JSON.parse(Deno.env.get('SUPABASE_PUBLISHABLE_KEYS')!).default
const options = { auth: { persistSession: false } }

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors })
  const fail = () => Response.json({ error: 'Wrong username or password.' }, { status: 401, headers: cors })
  try {
    const { username, password } = await req.json()
    const admin = createClient(url, secret, options)
    const { data: profile } = await admin.from('profiles').select('id').eq('username', username).maybeSingle()
    if (!profile) return fail()
    const { data: found } = await admin.auth.admin.getUserById(profile.id)
    if (!found.user?.email) return fail()
    const client = createClient(url, publishable, options)
    const { data, error } = await client.auth.signInWithPassword({ email: found.user.email, password })
    if (error || !data.session) return fail()
    const { access_token, refresh_token } = data.session
    return Response.json({ access_token, refresh_token }, { headers: cors })
  } catch {
    return fail()
  }
})
