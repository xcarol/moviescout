# MovieScout Web Companion & Vercel Backend

This directory contains the **SvelteKit (Svelte 5) + TypeScript** web companion and Vercel configuration for `https://moviescout.xicra.com/`.

## Responsibilities

1. **Public SSR & Authenticated App Pages (SEO, OpenGraph, JSON-LD & App Shell)**:
   - `/` — Multi-language landing page (11 languages) for guests with quick search, Login CTA, and catalog discovery CTA; automatically redirects (`302`) authenticated users to `/watchlist`
   - `/watchlist` — Synchronized personal Watchlist with collapsible *"Watching now"* pinned row (up to 5 pinned titles), genre/provider/text filters, light metadata enrichment, and guest/empty states
   - `/rates` — Synchronized personal Ratings & Seen list with 4 rating filter tabs (*All*, *Rated* —default—, *Seen* `0.5`, and *Following* `notify_new_seasons`), sort by personal rating or rated date, and guest/empty states
   - `/discover` — Catalog discovery (17 themes, 4 modes, 6 eras, 5 durations, regional provider filtering, URL + `ms_discover` cookie sync, infinite scroll, and automatic exclusion + genre-weighted *"For you"* personalization when signed in)
   - `/following` — Community / Following tab with guest, private-profile banner, empty-state (user search + share MovieScout), and responsive followed-users list/grid
   - `/user/[id]` — Public user profile page (or own profile) with avatar, Watchlist/Ratings counts, Follow/Following & Share actions, *"Watching now"* pinned rail, and latest rated titles rail (`#2DD4BF` ratings)
   - `/search` — Parallel global search across movies, TV series, people, and collections, with recent search history (`localStorage`), genre/provider/text filters, and infinite scroll
   - `/settings` — Language, streaming region (manual or IP auto-detection), regional content platforms (`ms_providers` ↔ `profiles.providers_string`), editable username (`profiles.username`), community toggles (public profile & community tab visibility), Data & Import links (when signed in), and direct **Delete account** action (`delete_user_account()` RPC)
   - `/settings/import/imdb` — Authenticated IMDb `.csv` import (Watchlist & Ratings) with drag & drop upload, live row-by-row status table, cancellation, `Date Rated` preservation, and skip-existing protection
   - `/settings/import/tmdb` + `/auth/tmdb/callback` — Authenticated TMDB account import via one-click web OAuth (`ms_tmdb_req` / `ms_tmdb_sess` encrypted ephemeral `httpOnly` cookies), 4-step progress tracking (watchlist, ratings with v4 `created_at`, rated episodes, chunked sync), and automatic remote session revocation
   - `/login` + `/auth/{login,callback,logout}` + `/api/auth/otp/{send,verify}` — Passwordless 8-digit Email OTP and Google OAuth PKCE authentication via `@supabase/ssr`
   - `/movie/[id]` and `/tv/[id]` — Movie and TV series detail pages with synchronized Watchlist, Pin, Notify new seasons, 0.5-step personal rating / Seen controls, and public/private comments
   - `/movie/[id]/credits` and `/tv/[id]/credits` — Full cast & crew lists with sorting, text filter, and Card ↔ Chip grid view toggle
   - `/tv/[id]/season/[seasonNumber]` and `/tv/[id]/season/[seasonNumber]/episode/[episodeNumber]` (plus `/credits`) — Season, episode (with synchronized `user_episode_ratings`), and episode credits pages
   - `/person/[id]` and `/person/[id]/credits` — Person biography, gallery, and full filterable filmography
   - `/collection/[id]` — Movie collection page ordered chronologically

2. **Server API Endpoints (`src/routes/api/`)**:
   - `POST /api/preferences` — Persists first-party user preferences (`ms_lang`, `ms_region`, multi-region `ms_providers` synced with `profiles.providers_string` when signed in, `ms_discover`, and `ms_community`)
   - `GET /api/providers` — Returns the deduplicated regional streaming provider catalog and active enabled IDs for the current region
   - `GET /api/discover` — Paginated discovery batches for infinite scroll (personalized when signed in)
   - `GET /api/search` — Debounced parallel TMDB search (`movie`, `tv`, `person`, `collection`) keeping `TMDB_API_RAT` server-only
   - `POST /api/titles/light` — Batched lightweight metadata enrichment (up to 20 titles per call, 6 h server cache) for card localized titles, release dates, genres, runtimes, season counts, statuses, and 30×30 streamable provider logos
   - `POST|PATCH|DELETE /api/user/watchlist` — Authenticated Watchlist and Pin (max 5) mutations
   - `POST|PATCH|DELETE /api/user/rates` — Authenticated Title Rating (`0.5` Seen or `1.0..10.0`) and `notify_new_seasons` mutations
   - `POST|DELETE /api/user/episodes` — Authenticated Episode Rating (`user_episode_ratings`) mutations
   - `POST /api/auth/otp/send` & `POST /api/auth/otp/verify` — Passwordless 8-digit Email OTP login and session cookie creation (`@supabase/ssr`)
   - `POST /api/auth/email-hook` — Supabase *Send Email* Auth Hook receiver (Standard Webhooks HMAC-SHA256 verification) rendering localized 8-digit OTP emails in all 11 languages from the synced `.arb` files via SMTP (`nodemailer`)
   - `PATCH /api/user/profile` — Authenticated profile username and visibility (`is_public`) mutations
   - `POST|DELETE /api/user/avatar` — Authenticated custom avatar upload (magic-byte/size validated, stored in Supabase Storage `avatars` bucket with 1-year cache) and removal
   - `GET|POST|DELETE /api/user/follows` — Authenticated followed users list, follow, and unfollow mutations
   - `GET /api/users/search` — Authenticated search over public user profiles (`is_public = true`)
   - `GET|PUT|DELETE /api/user/comments` — Public/own title comments fetch and authenticated upsert/delete mutations
   - `POST /api/user/import/imdb` — Authenticated single-row IMDb ID resolution (`/3/find`) and non-overwriting insertion into `user_titles`
   - `POST|DELETE /api/user/import/tmdb/auth` — Authenticated TMDB v4 OAuth request-token initialization and manual session revocation
   - `POST /api/user/import/tmdb` — Authenticated 4-step TMDB import (`watchlist`, `rates`, `episodes`, chunked `upload` with `finalize` session revocation)
   - `DELETE /api/user/account` — Authenticated account deletion via Supabase `delete_user_account()` RPC + session sign-out

3. **Static Assets & Preserved Contracts (`static/`)**:
   - **Android App Links (`static/.well-known/assetlinks.json`)**: Digital Asset Links verification for Android deep linking (`Content-Type: application/json` via `vercel.json`).
   - **Legal & Verification**: `privacy.html`, `terms.html`, and `google5da2fd1c2b04afea.html`.
   - **Remote Config JSONs**: `ai-models.json`, `ai-prompts.json`, and `tmdb-edit-selectors.json` (served with `Access-Control-Allow-Origin: *` and `Cache-Control: public, max-age=0, must-revalidate`).

## Project Structure (Feature-First)

Following the Flutter app's **feature-first** organization (see [DEVELOP.md](../DEVELOP.md#architecture--directory-structure) and the official [Flutter Guide to App Architecture](https://docs.flutter.dev/app-architecture)), both `src/lib/components/` and `src/lib/server/` group shared primitives under `core/` and domain modules by feature:

```text
src/lib/
├── components/
│   ├── core/        # Shared UI & App Shell (AppShell, AppTopBar, NavigationRail, BottomNavBar, AppDrawer, AboutDialog, SnackBar, AppHeader, AppFooter, PosterImage, ListInfoBar, ListFilterPanel, GenresDialog, ProvidersDialog, ...)
│   ├── titles/      # Movie & TV UI (TitleDetailView, TitleCard, TitleChip, TitleActionButtons, UserRateControls, RateDialog, NotifyDialog, RatingBadges, TrailerModal, WatchProviders, TitleCommentsSection, CommentDialog)
│   ├── community/   # Community & Following UI (UserCard, UserSearchDialog)
│   ├── watchlist/   # Watchlist & Rates UI (PinnedTitleChip, RatingFilterTabs)
│   ├── settings/    # Settings dialogs (LanguageDialog, RegionDialog, SettingsInfoDialog, UsernameDialog, DeleteAccountDialog)
│   ├── import/      # Data import UI (ImportStepTile)
│   ├── people/      # Person UI (PersonCard, PersonChip, TitleCreditsView)
│   └── discovery/   # Discovery & search UI (DiscoveryControlPanel, CollectionCard)
├── server/
│   ├── core/        # Shared server utilities (supabase, cache, omdb, tmdb-client, routing, base seo)
│   ├── auth/        # Supabase Send Email Auth Hook verification and localized OTP email renderer/sender (webhook, otp-email)
│   ├── titles/      # Movie & TV loaders, light enrichment, comments repo, TMDB client, and SEO (tmdb-titles, tmdb-title-light, comments-repo, title-loader, title-seo)
│   ├── community/   # Supabase profiles, sign-in profile sync & user_follows repository (community-repo, profile-sync)
│   ├── watchlist/   # Supabase user_titles & user_episode_ratings repository (user-titles-repo)
│   ├── import/      # IMDb CSV & TMDB OAuth/import services (imdb-import, tmdb-oauth, tmdb-import)
│   ├── seasons/     # Season & episode TMDB client and SEO (tmdb-seasons, season-seo)
│   ├── people/      # Person TMDB client and SEO (tmdb-people, person-seo)
│   └── discovery/   # Discovery, search, providers, collections, and SEO (tmdb-discover, tmdb-search, tmdb-providers, tmdb-collections, discover-seo, search-seo, collection-seo)
├── stores/          # Global Svelte 5 reactive stores (user-lists.svelte.ts, following.svelte.ts, snackbar.svelte.ts)
├── constants/       # Shared URLs, image sizes, discovery definitions, and app constants
├── i18n/            # Locale/region resolution, metadata helpers, and synced Flutter translations + APP_VERSION
├── styles/          # Dark-mode CSS tokens (aligned with STYLE_GUIDE.md) and global styles
├── types/           # TypeScript domain contracts (tmdb.ts, user.ts)
└── utils/           # Pure shared helpers (credits filtering, date formatting, light enrichment, search history, GA4 consent & pageviews)
```

For UI rules, colors, spacing, radii, and fallback assets, see [STYLE_GUIDE.md](../STYLE_GUIDE.md).

## Local Development

1. Install dependencies (automatically runs `npm run sync` via `postinstall`):

   ```bash
   cd backend
   npm install
   ```

2. Configure environment variables for SSR routes (copy `.env.example` to `.env` in `backend/`):

   ```env
   TMDB_API_RAT=your_tmdb_api_read_access_token
   OMDB_API_KEY=your_omdb_api_key
   PUBLIC_SUPABASE_URL=https://your-project-id.supabase.co
   PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key
   SUPABASE_AUTH_HOOK_SECRET=v1,whsec_your_generated_hook_secret
   SMTP_HOST=mail.xicra.com
   SMTP_PORT=465
   SMTP_USER=no-reply@xicra.com
   SMTP_PASS=your_smtp_password
   AUTH_EMAIL_FROM=MovieScout <no-reply@xicra.com>
   PUBLIC_GA_MEASUREMENT_ID=G-XXXXXXXXXX
   ```

   - `TMDB_API_RAT` is required for `/movie/*`, `/tv/*`, `/person/*`, `/collection/*`, `/discover`, and `/search`.
   - `PUBLIC_SUPABASE_URL` and `PUBLIC_SUPABASE_ANON_KEY` enable Google OAuth login (`/login`, `/auth/callback`) and personal Watchlist / Ratings synchronization (`/watchlist`, `/rates`, `/api/user/*`). Ensure `https://moviescout.xicra.com/**` and `http://localhost:5173/**` are listed under *Authentication → URL Configuration → Redirect URLs* in Supabase.
   - `OMDB_API_KEY` is optional (pages render without OMDb scores if omitted or rate-limited).
   - `SUPABASE_AUTH_HOOK_SECRET`, `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS`, and `AUTH_EMAIL_FROM` are server-only variables used by `POST /api/auth/email-hook` (configure the *Send Email* hook in Supabase *Authentication → Hooks* to point to `https://moviescout.xicra.com/api/auth/email-hook`).
   - `PUBLIC_GA_MEASUREMENT_ID` is optional (Google Analytics 4 Measurement ID `G-...` for web analytics). When omitted, neither `gtag.js` nor the consent banner loads.

3. Run locally or verify production build (`npm run sync` runs automatically before `dev`, `check`, and `build`):

   ```bash
   npm run dev      # Development server
   npm run check    # sync + svelte-kit sync + svelte-check
   npm run build    # sync + production build (@sveltejs/adapter-vercel)
   npm run preview  # Preview production build locally
   ```

## Automatic Shared i18n & Assets Sync

`scripts/sync-shared-assets.mjs` runs automatically on `postinstall`, `npm run dev`, `npm run check`, and `npm run build`. Its outputs (`src/lib/i18n/generated/` and `static/assets/`) are gitignored and generated fresh on every install/build:

- Discovers all locales from `../assets/l10n/countries_*.json` and reads matching `../lib/l10n/app_*.arb` files → generates `src/lib/i18n/generated/messages/<locale>.json`, `keys.ts`, and `registry.ts`.
- Copies `../assets/l10n/{countries,genres,languages,person_jobs,status}_*.json` → `src/lib/i18n/generated/metadata/`.
- Copies all root `*.png` assets from `../assets/` → `static/assets/`, plus localized feature graphics from `../assets/google-play/<lang>/imatge-destacada.png` → `static/assets/imatge-destacada-<lang>.png` (generating `src/lib/i18n/generated/feature-graphics.ts`).

When **adding a new language**, `sync-shared-assets.mjs` picks up its `.arb` and metadata tables automatically; you only need to register the locale in `src/lib/i18n/locales.ts` and add its web-only strings in `src/lib/i18n/web-messages.ts` (enforced by TypeScript).

## How to Deploy (Vercel)

- **Root Directory**: `backend`
- **Build & Deployment → Root Directory**: Ensure **"Include files outside the Root Directory in the Build Step"** is enabled (so Vercel's build can read `../lib/l10n` and `../assets`).
- **Framework Preset**: `SvelteKit` (detected automatically via `@sveltejs/adapter-vercel`)
- **Ignored Build Step**: Configured in `vercel.json` (`ignoreCommand`) so changes in `backend/`, `lib/l10n/`, `assets/l10n/`, `assets/`, or `pubspec.yaml` trigger a deploy automatically.
- **Environment Variables** (*Project Settings → Environment Variables*):
  - `TMDB_API_RAT` (required, server-only)
  - `PUBLIC_SUPABASE_URL` (required for account login & list sync)
  - `PUBLIC_SUPABASE_ANON_KEY` (required for account login & list sync)
  - `OMDB_API_KEY` (optional, server-only)
  - `PUBLIC_GA_MEASUREMENT_ID` (optional, public client-side GA4 Measurement ID)

1. **Automatic Deployment**: Pushing commits to the tracked branch builds and deploys `backend/` automatically to `https://moviescout.xicra.com/`.
2. **Manual CLI Deployment**:

   ```bash
   cd backend
   npx -y vercel --prod
   ```

## Preferences, Cookies & Browser Storage

First-party cookies are reserved strictly for preferences that SSR needs on the server (`SameSite=Lax`, 1-year TTL), while purely client-side UI preferences live in `localStorage`:

- **Cookies (SSR-readable):**
  - `sb-*-auth-token` — Supabase SSR authentication session cookies (set only after Google sign-in; authenticated HTML responses are served with `Cache-Control: private, no-store`).
  - `ms_lang` — Explicit display language override (`SupportedLocale`).
  - `ms_region` — Explicit streaming region override (ISO 3166-1 alpha-2 country code).
  - `ms_providers` — Global comma-separated list of enabled TMDB provider IDs (same format as `profiles.providers_string` in Supabase, synchronized bidirectionally when signed in). Updating providers in a region (e.g. `ES`) via `POST /api/preferences` merges against that region's catalog (`mergeRegionalProviders`) so IDs selected in other regions (e.g. `US`) are never overwritten or lost.
  - `ms_discover` — Last selected Discovery filter combination (`theme`, `mode`, `epoch`, `duration`, `filterByProviders`). URL query params on `/discover` take precedence when present; visiting `/discover` without query params restores `ms_discover`.
  - `ms_community` — Visibility preference for the Community / Following navigation tab (`'0'` when hidden; shown by default when absent).
  - `ms_tmdb_req` — Ephemeral `httpOnly` AES-256-GCM encrypted cookie (15 min TTL) holding the temporary TMDB OAuth request token during `/settings/import/tmdb` authorization; cleared immediately on `/auth/tmdb/callback`.
  - `ms_tmdb_sess` — Ephemeral `httpOnly` AES-256-GCM encrypted cookie (30 min TTL) holding the temporary TMDB access token and session ID during `/settings/import/tmdb` import; deleted and revoked on TMDB automatically when the import finishes (`finalize: true`).
- **`localStorage` (client-only):**
  - `ms_search_history` — Recent search queries (up to 40 items).
  - `person_list_is_grid_view` — Card (`PersonCard`) vs Chip grid (`PersonChip`) preference on credits pages.
  - `ms_list_prefs:*` — Per-list `ListInfoBar` and `ListFilterPanel` state (`showFilters`, `selectedType`, `selectedSort`, `sortAsc`, `selectedGenreIds`, `excludeGenres`, `filterByProviders`, `localFilterText`, `ratingFilter`), mirroring Flutter's `ListController`.
  - `isPinnedSectionExpanded` — Expanded/collapsed state of the *"Watching now"* pinned rail on `/watchlist`.
  - `ms_analytics_consent` — Optional GA4 consent choice (`granted` | `denied`).

## Google Analytics 4 & Cookie Consent

To enable web usage statistics using an existing Google Analytics 4 property (such as the MovieScout Firebase/GA4 property):

1. In [Google Analytics](https://analytics.google.com/), go to **Admin → Data collection and modification → Data streams**.
2. Find an existing *Web Data Stream* (**movie_scout (web)**) or click **Add stream → Web**, enter `https://moviescout.xicra.com`, name the stream (e.g. `MovieScout Web Companion`), keep **Enhanced measurement** enabled, and click **Create stream**.
3. Copy the existing (or new generated) **Measurement ID** (`G-...`) and configure it as `PUBLIC_GA_MEASUREMENT_ID` in both:
   - Local development (`backend/.env`) if you want to verify events locally.
   - Vercel Dashboard (*Project Settings → Environment Variables*) for production/preview builds.

How the integration behaves (`src/lib/utils/analytics.svelte.ts`, `ConsentBanner.svelte`, and `+layout.svelte`):

- **Privacy by default:** When `PUBLIC_GA_MEASUREMENT_ID` is set, a compact, non-modal consent bar is shown until the user accepts or declines. Zero requests to `googletagmanager.com` are made and no GA cookies are written before explicit acceptance.
- **SPA page tracking:** Initializes GA4 with `send_page_view: false` and dispatches `page_view` events on initial consented load and across client-side `afterNavigate` route transitions.
- **Easy opt-out:** Users can reopen the banner and update or revoke consent at any time via **Cookie settings** in `AppFooter.svelte` (which also clears `_ga*` cookies).

## Domain & Google Verification

- **Google Search Console**: Verified for `https://moviescout.xicra.com/` via `static/google5da2fd1c2b04afea.html`.
- **Google Cloud OAuth Consent Screen**: `moviescout.xicra.com` is an **Authorized Domain**, enabling verified links for `/privacy.html` and `/terms.html`.
- **Android App Links**: `static/.well-known/assetlinks.json` contains the SHA-256 certificate fingerprints for debug and Play App Signing keys.
