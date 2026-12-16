// Vercel serverless function: GET /api/config
// Gives the page the public Supabase settings. The anon key is meant to be
// public: what it can do is limited by the rules in supabase-setup.sql.
module.exports = function handler(req, res) {
  const url = process.env.SUPABASE_URL || process.env.NEXT_PUBLIC_SUPABASE_URL || '';
  const key = process.env.SUPABASE_ANON_KEY || process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY
    || process.env.SUPABASE_PUBLISHABLE_KEY || process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY || '';
  res.setHeader('Cache-Control', 'public, max-age=300');
  if (!/^https:\/\/[a-z0-9.-]+$/i.test(url.replace(/\/+$/, '')) || !key) {
    return res.status(200).json({ supabaseUrl: null, supabaseAnonKey: null });
  }
  return res.status(200).json({ supabaseUrl: url.replace(/\/+$/, ''), supabaseAnonKey: key });
};
