# Jone

Jone ("job done") helps people find a local tradesperson. Type a household problem in plain English, such as "leaking kitchen tap", and Jone works out which trade you need. It then ranks nearby plumbers, electricians, gardeners, carpenters, handymen, roofers and mechanics by skill match, distance and availability, and lets you book a time slot.

This is a static site: plain HTML, vanilla JavaScript and a prebuilt Tailwind stylesheet. It has no build step and no dependencies.

## Deploy on Vercel

1. Push this folder to a GitHub repo.
2. In Vercel, choose **Add New → Project** and import the repo.
3. Leave the framework preset as **Other**, leave the build command empty, and click **Deploy**.

## Edit the styles

`styles.css` is generated from the Tailwind classes in `index.html`. If you add new Tailwind classes, rebuild it:

```
npx tailwindcss@3 -c tailwind.config.js -i input.css -o styles.css --minify
```

## Current limits

- The tradespeople shown are fictional sample profiles.
- Bookings are not sent to anyone yet.
- Pro sign-ups show "open soon" until a backend (accounts and a database, for example Supabase) is connected.
