# Jone

Jone ("job done") helps people find a local tradesperson. Type a household problem in plain English, such as "leaking kitchen tap", and Jone works out which trade you need. It then ranks nearby plumbers, electricians, gardeners, carpenters, handymen, roofers and mechanics by skill match, distance and availability, and lets you book a time slot.

This is a static site: plain HTML, vanilla JavaScript and a prebuilt Tailwind stylesheet. It has no build step and no dependencies.

## Deploy on Vercel

1. Push this folder to a GitHub repo.
2. In Vercel, choose **Add New → Project** and import the repo.
3. Leave the framework preset as **Other**, leave the build command empty, and click **Deploy**.

## Turn on AI matching

When someone searches, the page asks `/api/match` (in the `api` folder) to send their problem and the nearby pros to Claude. Claude picks the trade, the skills, how urgent it is, and the best people for the job, with a short reason for each. If AI isn't set up or fails, the site uses its built-in keyword matching instead.

1. Get an API key from https://console.anthropic.com (it needs credit on the account).
2. In Vercel, open the project → **Settings → Environment Variables**.
3. Add `ANTHROPIC_API_KEY` with your key, then redeploy.

It uses the `claude-haiku-5-5` model by default. To use a different model, add a `JONE_AI_MODEL` variable.

## Turn on pro sign-ups (Supabase)

Tradespeople create an account with their email and a password, then publish, edit or remove their own listing. Listings are stored in a free Supabase database.

1. Create a free project at https://supabase.com.
2. Open **SQL Editor → New query**, paste everything from `supabase-setup.sql`, and press **Run**.
3. Go to **Authentication → Sign In / Providers → Email** and turn off **Confirm email**. Supabase's built-in email only sends a handful of emails an hour, so sign-ups would get stuck without this.
4. The site is already pointed at the Jone Supabase project (see `supabaseUrl` in `index.html`). To use a different project, add `SUPABASE_URL` and `SUPABASE_ANON_KEY` in Vercel's **Settings → Environment Variables** and redeploy.

To give someone the Verified badge, open **Table Editor → pros** in Supabase and tick `verified` on their row. Pros can't do this themselves.

## Edit the styles

`styles.css` is generated from the Tailwind classes in `index.html`. If you add new Tailwind classes, rebuild it:

```
npx tailwindcss@3 -c tailwind.config.js -i input.css -o styles.css --minify
```

## Current limits

- The tradespeople shown are fictional sample profiles.
- Bookings are not sent to anyone yet.
- Pro sign-ups show "open soon" until Supabase is connected (see above).
- There's no "forgot password" yet.
