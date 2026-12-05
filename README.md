# HarutoKage Manga

An original red and black manga discovery and reading platform built with React, TypeScript, Vite, Supabase, and Framer Motion. The catalog starts empty. Manga, chapters, and pages load from Supabase; publishing, authentication, uploads, and user data are enabled after connecting a project.

## Requirements

- Node.js 20 or newer and npm
- A Supabase project for database, authentication, and persistent manga images

## Run locally

1. Extract `RED-SHADOW-MANGA-WEBSITE.zip`.
2. In the project directory, install packages: `npm install`.
3. Copy `.env.example` to `.env` and set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` from your Supabase project. These are the public project URL and anon/publishable key; never put a service role key in a frontend environment file.
4. In Supabase SQL Editor, run `supabase/schema.sql`. Optionally run `supabase/seed.sql` to create genre filters. It does not add manga or chapters. If you previously ran the earlier demo seed, run `supabase/clean_demo_content.sql` once to remove those fictional titles and dependent chapter records.
5. In Supabase Authentication settings, enable email/password sign-in and configure the site URL and redirect URLs for local and deployed origins.
6. Start the dev server with `npm run dev` and open the local URL Vite prints.

Without Supabase environment variables, the site opens with an empty catalog. No sample titles or chapter pages are bundled.

## First administrator

1. Register a normal account in the app and confirm its email if email confirmation is enabled.
2. To grant the requested account, first confirm it has registered, then run supabase/grant_saleh_admin.sql in the Supabase SQL Editor. The script checks the exact email and reports the assigned role. To promote a different account, use the manual UUID query below.

   ```sql
   update public.profiles set role = 'admin' where id = 'YOUR_AUTH_USER_UUID';
   ```

3. Sign out and sign back in. The admin role is enforced in Supabase Row Level Security, so changing a browser-side flag does not grant write access.

Never allow public users to choose their role. Keep any service role credential on a trusted server and out of Vite variables.

## Storage

The schema creates a public `manga-media` bucket with a 20 MB per-image limit and image MIME type allowlist. Public reads serve cover art and chapter pages; upload, update, and delete operations require the admin role through RLS. For deployed production, configure a CDN/image transform if your catalog grows significantly.

## Build and deploy

- `npm run build` runs the TypeScript project build and creates `dist/`.
- `npm run preview` serves the local production build.
- Deploy the contents of `dist/` to any static host that supports SPA history fallback. Configure all routes to serve `index.html`, and set the same `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` at build time.
- Configure the production site URL and auth redirect URLs in Supabase.

## Deploy from GitHub

1. Create a GitHub repository and upload or push the extracted project files to the `main` branch.
2. In the repository, open **Settings → Pages** and select **GitHub Actions** as the deployment source.
3. If using Supabase, add repository Actions secrets named `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`. Do not add a service-role key.
4. Push to `main`. The included `.github/workflows/deploy.yml` builds and deploys the site. The workflow handles repository subpaths and direct-link refreshes such as `/manga` and `/admin`.
5. GitHub Pages shows the resulting site address under **Settings → Pages**. Add that URL to Supabase Authentication's site URL and redirect URL allowlist.

For a user site repository named `<account>.github.io`, the build uses the domain root. Other repositories use the repository-name path automatically. GitHub Pages deployment publishes the frontend only; Supabase still provides the database, authentication, and image storage.

## Included features

- Responsive home, catalog, genre, details, login/register, profile, favorites/history, reader, and admin screens.
- HarutoKage motion identity: short first-visit reveal, red panel accents, staggered cards, section reveals, cover sweeps, and reduced-motion support.
- Supabase catalog, genre links, chapters/pages, email/password auth, password reset, profile, favorite/history persistence, admin CRUD, live catalog change subscription, and persistent storage uploads.
- Database schema includes profiles, manga, genres, manga_genres, chapters, chapter_pages, favorites, reading_history, bookmarks, comments, ratings, and admin_activity with foreign keys and RLS.

## Notes

The project ships with no manga records, chapter records, or sample cover/page artwork. Manga and chapter create, edit, and delete operations require Supabase and an admin account. Upload chapter pages through the Studio after assigning an admin profile.



## Studio additions

- In **Studio → Chapters**, select a folder containing one chapter's page images, or select a parent folder with one subfolder per chapter. Name chapter folders with the chapter number, such as 'Chapter 1 - The Beginning'. Image files are sorted by filename, so use numbered names like '001.jpg', '002.jpg'. Upload progress is shown while pages are sent.
- Readers see a clear message if a series has no chapters, a chapter number is missing, or a chapter has no page images.
- Users can set a profile picture from their profile page. Regular users do not see the Studio link. Admins can select several genres with checkboxes and manage manga from the Manga library tab.
- To enable profile picture uploads, run 'supabase/profile_avatar_permissions.sql' once in the Supabase SQL Editor. The script lets signed-in users update their own profile row and write only to their own avatar folder in the public 'manga-media' bucket.
