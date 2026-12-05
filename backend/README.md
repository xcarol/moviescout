# MovieScout Web Companion & Vercel Backend

This directory contains the **SvelteKit (Svelte 5) + TypeScript** web companion and Vercel configuration for `https://moviescout.xicra.com/`.

## Responsibilities

1. **Public SSR Pages (SEO, OpenGraph & JSON-LD)**:
   - `/` — Multi-language landing page (11 languages) with quick search and catalog discovery CTA
   - `/discover` — Catalog discovery (17 themes, 4 modes, 6 eras, 5 durations, regional provider filtering, URL + `ms_discover` cookie sync, and infinite scroll)
   - `/search` — Parallel global search across movies, TV series, people, and collections, with recent search history (`localStorage`), genre/provider/text filters, and infinite scroll
   - `/movie/[id]` and `/tv/[id]` — Movie and TV series detail pages (supports slugs like `/movie/550-fight-club` with canonical URLs and 302 redirects for unknown sub-paths)
   - `/movie/[id]/credits` and `/tv/[id]/credits` — Full cast & crew lists with sorting, text filter, and Card ↔ Chip grid view toggle
   - `/tv/[id]/season/[seasonNumber]` and `/tv/[id]/season/[seasonNumber]/episode/[episodeNumber]` (plus `/credits`) — Season, episode, and episode credits pages
   - `/person/[id]` and `/person/[id]/credits` — Person biography, gallery, and full filterable filmography
   - `/collection/[id]` — Movie collection page ordered chronologically

2. **Server API Endpoints (`src/routes/api/`)**:
   - `POST /api/preferences` — Persists first-party user preferences (`ms_lang`, `ms_region`, multi-region `ms_providers`, and `ms_discover`)
   - `GET /api/providers` — Returns the deduplicated regional streaming provider catalog and active enabled IDs for the current region
   - `GET /api/discover` — Paginated discovery batches for infinite scroll
   - `GET /api/search` — Debounced parallel TMDB search (`movie`, `tv`, `person`, `collection`) keeping `TMDB_API_RAT` server-only
   - `POST /api/titles/light` — Batched lightweight metadata enrichment (up to 20 titles per call, 6 h server cache) for card runtimes, season counts, and 30×30 streamable provider logos

3. **Static Assets & Preserved Contracts (`static/`)**:
   - **Android App Links (`static/.well-known/assetlinks.json`)**: Digital Asset Links verification for Android deep linking (`Content-Type: application/json` via `vercel.json`).
   - **Legal & Verification**: `privacy.html`, `terms.html`, and `google5da2fd1c2b04afea.html`.
   - **Remote Config JSONs**: `ai-models.json`, `ai-prompts.json`, and `tmdb-edit-selectors.json` (served with `Access-Control-Allow-Origin: *` and `Cache-Control: public, max-age=0, must-revalidate`).

## Project Structure (Feature-First)

Following the Flutter app's **feature-first** organization (see [DEVELOP.md](../DEVELOP.md#architecture--directory-structure) and the official [Flutter Guide to App Architecture](https://docs.flutter.dev/app-architecture)), both `src/lib/components/` and `src/lib/server/` group shared primitives under `core/` and domain modules by feature:

```text
src/lib/
├── components/
│   ├── core/        # Shared UI components (AppHeader, AppFooter, PosterImage, ListInfoBar, ListFilterPanel, GenresDialog, ProvidersDialog, AdaptiveCardGrid, AppEmptyState, AppErrorView, InfiniteScrollSentinel, ...)
│   ├── titles/      # Movie & TV UI (TitleDetailView, TitleCard, TitleChip, RatingBadges, TrailerModal, WatchProviders)
│   ├── people/      # Person UI (PersonCard, PersonChip, TitleCreditsView)
│   └── discovery/   # Discovery & search UI (DiscoveryControlPanel, CollectionCard)
├── server/
│   ├── core/        # Shared server utilities (cache, omdb, tmdb-client, routing, base seo)
│   ├── titles/      # Movie & TV loaders, light enrichment, TMDB client, and SEO (tmdb-titles, tmdb-title-light, title-loader, title-seo)
│   ├── seasons/     # Season & episode TMDB client and SEO (tmdb-seasons, season-seo)
│   ├── people/      # Person TMDB client and SEO (tmdb-people, person-seo)
│   └── discovery/   # Discovery, search, providers, collections, and SEO (tmdb-discover, tmdb-search, tmdb-providers, tmdb-collections, discover-seo, search-seo, collection-seo)
├── constants/       # Shared URLs, image sizes, discovery definitions, and app constants
├── i18n/            # Locale/region resolution, metadata helpers, and synced Flutter translations
├── styles/          # Dark-mode CSS tokens (aligned with STYLE_GUIDE.md) and global styles
├── types/           # TypeScript domain contracts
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
   PUBLIC_GA_MEASUREMENT_ID=G-XXXXXXXXXX
   ```
   - `TMDB_API_RAT` is required for `/movie/*`, `/tv/*`, `/person/*`, and `/collection/*`.
   - `OMDB_API_KEY` is optional (pages render without OMDb scores if omitted or rate-limited).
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
- **Ignored Build Step**: Configured in `vercel.json` (`ignoreCommand`) so changes in `backend/`, `lib/l10n/`, `assets/l10n/`, or `assets/` trigger a deploy automatically.
- **Environment Variables** (*Project Settings → Environment Variables*):
  - `TMDB_API_RAT` (required, server-only)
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
  - `ms_lang` — Explicit display language override (`SupportedLocale`).
  - `ms_region` — Explicit streaming region override (ISO 3166-1 alpha-2 country code).
  - `ms_providers` — Global comma-separated list of enabled TMDB provider IDs (same format as `profiles.providers_string` in Supabase). Updating providers in a region (e.g. `ES`) via `POST /api/preferences` merges against that region's catalog (`mergeRegionalProviders`) so IDs selected in other regions (e.g. `US`) are never overwritten or lost.
  - `ms_discover` — Last selected Discovery filter combination (`theme`, `mode`, `epoch`, `duration`, `filterByProviders`). URL query params on `/discover` take precedence when present; visiting `/discover` without query params restores `ms_discover`.
- **`localStorage` (client-only):**
  - `ms_search_history` — Recent search queries (up to 40 items).
  - `person_list_is_grid_view` — Card (`PersonCard`) vs Chip grid (`PersonChip`) preference on credits pages.
  - `ms_list_prefs:*` — Per-list `ListInfoBar` and `ListFilterPanel` state (`showFilters`, `selectedType`, `selectedSort`, `sortAsc`, `selectedGenreIds`, `excludeGenres`, `filterByProviders`, `localFilterText`), mirroring Flutter's `ListController`.
  - `ms_analytics_consent` — Optional GA4 consent choice (`granted` | `denied`).

## Google Analytics 4 & Cookie Consent

To enable web usage statistics using an existing Google Analytics 4 property (such as the MovieScout Firebase/GA4 property):

1. In [Google Analytics](https://analytics.google.com/), go to **Admin → Data collection and modification → Data streams**.
2. Find an existing _Web Data Stream_ (**movie_scout (web)**) or click **Add stream → Web**, enter `https://moviescout.xicra.com`, name the stream (e.g. `MovieScout Web Companion`), keep **Enhanced measurement** enabled, and click **Create stream**.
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
