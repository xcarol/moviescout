# Development

## Architecture & Directory Structure

MovieScout follows a **Feature-First** + **Layered (UI / Data / Services)** architecture adapted from the official [**Flutter Guide to App Architecture**](https://docs.flutter.dev/app-architecture) ([Compass App case study](https://docs.flutter.dev/app-architecture/case-study/overview)):

- **`lib/core/`**: Cross-feature building blocks (`database/`, `models/`, `navigation/`, `services/`, `theme/`, `utils/`, `widgets/`).
- **`lib/features/<feature>/`**: Domain modules (`auth`, `discovery`, `home`, `import`, `notifications`, `people`, `seasons`, `settings`, `titles`, `watchlist`), each organized internally into `models/`, `repositories/`, `services/`, `screens/`, and `widgets/`.

The SvelteKit web companion (`backend/`) mirrors this same feature-first grouping (`core/`, `titles/`, `seasons/`, `people/`, `discovery/`) inside `backend/src/lib/components/` and `backend/src/lib/server/` (see [backend/README.md](backend/README.md)).

## Flutter installation

- Install Java 17: `sudo apt install openjdk-17-jdk`
- Install Android Studio using snap: `sudo snap install android-studio --classic`  
- Install flutter following this guide: [Start building Flutter Android apps on Linux](https://docs.flutter.dev/get-started/install/linux/android)  
- Add flutter path to _.zshrc_: `export PATH=$PATH:$HOME/workspace/devtools/flutter/bin`  
- Run `flutter doctor --android-licenses` to review and accept andriod licenses.  

### Only For Linux

- Install build tools: `sudo apt install build-essential cmake ninja-build clang pkg-config libgtk-3-dev`

## Firebase & Crashlytics

Got configuration steps from _<https://firebase.google.com/docs/crashlytics/get-started?platform=flutter>_  

Project configuration at Firebase [MovieScout](https://console.firebase.google.com/project/movie-scout-a6608/overview)

Install Flutter Fire

    dart pub global activate flutterfire_cli

Add its path to _.zshrc_

    export PATH=$PATH":"$HOME/.pub-cache/bin

Login to Firebase  

    firebase login

Configure project  

    flutterfire configure

Select  

✔ Select a Firebase project to configure your Flutter application with  

- movie-scout-a6608 (MovieScout)  

✔ Which platforms should your configuration support (use arrow keys & space to select)?  

- android  
- web

This process will generate the files:  

    google-services.json
    firebase_options.dart

## VSCODE

Useful _.vscode/launch.json_

```
{
  // Use IntelliSense to learn about possible attributes.
  // Hover to view descriptions of existing attributes.
  // For more information, visit: https://go.microsoft.com/fwlink/?linkid=830387
  "version": "0.2.0",
  "configurations": [

    {
      "name": "MovieScout Web",
      "request": "launch",
      "type": "dart",
      "program": "lib/main.dart",
      "args": ["--web-port", "8080", "--device-id", "chrome"],
    },
    {
      "name": "MovieScout Android",
      "request": "launch",
      "type": "dart",
      "program": "lib/main.dart",
      "args": ["--device-id", "RMX2001"]
    }
  ]
}
```

Add `"flutterMode": "profile"` parameter for profiling.  

On _MovieScout Web_ parameter `--web-port` is important to set it as the one defined at the [Authorized JavaScript origins](https://console.cloud.google.com/apis/credentials/oauthclient/522907829647-g3amo1mcfp0smq336kqsaf8826g3d418.apps.googleusercontent.com?inv=1&invt=AbpCsw&project=movie-scout-a6608)

On _MovieScout Android_ parameter `--device-id` set the desired device name.  

## Internationalization

Followed this guide: [i18n|Flutter](https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization)  

Run `flutter gen-l10n` to update the i18n generated files.

### Web Companion Sync & Adding Languages

The SvelteKit web companion in `backend/` reuses the Flutter `.arb` translations and `assets/l10n/*.json` metadata tables automatically at install and build time (`backend/scripts/sync-shared-assets.mjs`, gitignored outputs):

- **Modifying `.arb` literals or `assets/l10n/*.json`:** no manual sync is needed; `npm run dev`, `npm run check`, `npm run build`, and Vercel deployments regenerate them automatically.
- **When adding a new language:**
  1. Register the locale in `backend/src/lib/i18n/locales.ts` (`SUPPORTED_LOCALES`, `LOCALE_NATIVE_NAMES`, `LOCALE_OG_MAP`, `BASE_LANGUAGE_MAP`).
  2. Add web-specific translations in `backend/src/lib/i18n/web-messages.ts` (enforced by TypeScript).

## Shared Preferences

Used for local settings like list filters, sort order, region, language and more.  
The shared preferences are located at: _~/.local/share/com.xicra.moviescout_ folder.  

## Drift (SQLite)

Drift (SQLite) is used as the local persistence layer. It provides type-safe, asynchronous queries, relational tables (`user_list_entries` for list ordering and memberships), and fast JSON querying for genres and providers.

**NOTE:** Each time a Drift table schema changes (in `lib/database/drift_tables.dart` or `lib/database/app_database.dart`), run `dart run build_runner build` to regenerate `lib/database/app_database.g.dart`. This is also available by running the script `./flutter_tool.sh` with the `-s` or `--build-drift` parameter.

### Web Support (sqlite3.wasm & drift_worker.js)

To run or debug Drift on Flutter Web (`flutter run -d chrome`), two WebAssembly and worker assets must be placed inside the `web/` folder:

- `web/drift_worker.js`
- `web/sqlite3.wasm`

These files are committed to Git as part of the web application assets.

To automatically download or update them to the exact versions matching your `pubspec.lock` (e.g. after running `flutter pub upgrade`), use the provided helper option:

```bash
./flutter_tool.sh --drift-web
```

This command parses `pubspec.lock` to find the currently resolved versions of `drift` and `sqlite3`, and downloads the matching `drift_worker.js` and `sqlite3.wasm` from official GitHub releases directly into `web/`.

## Icons

The [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) tool is used to generate the icons for different platforms  

The file used as the app logo is _./assets/logo-icon.png_  defined in the _pubspec.yaml_ file under the _flutter_launcher_icons_ section.  

After updating the logo run:  $ `dart run flutter_launcher_icons`

## Environment Variables (.env)

Create a `.env` file in the root directory of the project. This file is required for the application to function correctly. It must contain the following variables:

```env
# TMDB (The Movie Database)
TMDB_API_RAT=your_tmdb_api_read_access_token

# OMDb (Open Movie Database)
OMDB_API_KEY=your_omdb_api_key

# Supabase & Google Cloud
SUPABASE_URL=https://<YOUR_PROJECT_REF>.supabase.co
SUPABASE_API_KEY=<YOUR_SUPABASE_ANON_KEY>
GOOGLE_WEB_CLIENT_ID=<YOUR_GOOGLE_WEB_CLIENT_ID>

# App Configuration
ENABLE_LOGS=false
```

Below you can find instructions on how to obtain each of these keys.

## Tmdb integration

Get the **API Read Access Token** (`TMDB_API_RAT`) from [The Movie DB API Settings](https://www.themoviedb.org/settings/api).

NOTICE! As stated in the [TMDB API Documentation about Providers](https://developer.themoviedb.org/reference/movie-watch-providers), the data source is [**JustWatch**](https://www.justwatch.com/).  

## OMDB integration

Get the **API Key** (`OMDB_API_KEY`) from [OMDb API](https://www.omdbapi.com/apikey.aspx).

## Vercel Deployment

MovieScout relies on a **SvelteKit (Svelte 5) + TypeScript** web companion hosted on Vercel in the `backend/` directory (`@sveltejs/adapter-vercel`) for:

1. **Public SSR Pages & Landing (`src/routes/`):** Serving a multi-language landing page (`/`) and server-rendered pages with SEO, OpenGraph, and JSON-LD for `/movie/[id]`, `/tv/[id]`, `/tv/[id]/season/[seasonNumber]`, `/tv/[id]/season/[seasonNumber]/episode/[episodeNumber]`, `/person/[id]`, and `/collection/[id]`.
2. **Android App Links verification:** Serving `backend/static/.well-known/assetlinks.json` (`Content-Type: application/json` via `vercel.json`) so Android can verify `moviescout.xicra.com` deep links belong to the app.
3. **Legal Pages, Verification & Remote Config (`backend/static/`):** Serving `privacy.html`, `terms.html`, `google5da2fd1c2b04afea.html`, and CORS-enabled remote JSONs (`ai-models.json`, `ai-prompts.json`, `tmdb-edit-selectors.json`).

### Environment Variables & Build Sync

- In the Vercel Dashboard (_Project Settings → Environment Variables_), configure `TMDB_API_RAT` (required, server-only), `OMDB_API_KEY` (optional, server-only), and `PUBLIC_GA_MEASUREMENT_ID` (optional, public GA4 Web Data Stream ID `G-...` for consent-gated web analytics).
- In **Settings → Build and Deployment → Root Directory**, keep `backend` with **Include files outside the Root Directory in the Build Step** enabled.
- `backend/vercel.json` defines `ignoreCommand` so changes in `backend/`, `lib/l10n/`, `assets/l10n/`, or `assets/` trigger deploys and `npm run build` syncs shared assets automatically.
- See `backend/README.md` for local development commands (`npm run dev`, `npm run check`, `npm run build`, `npm run preview`).

### How Deployment Works

- **Automatic Deploy (via Git):** The Vercel project is linked to the GitHub repository (`xcarol/moviescout`) with **Root Directory** set to `backend` and **Framework Preset** set to **SvelteKit**. Pushing commits to the tracked branch (`master`) automatically builds and deploys changes to production (`https://moviescout.xicra.com/`).
- **Manual Deploy (via CLI):** If deploying without pushing, execute:

  ```bash
  cd backend
  npx -y vercel --prod
  ```

### Domain & Google Verification

- **Custom Domain:** Configured as `moviescout.xicra.com` in Vercel settings, pointing via DNS CNAME to Vercel.
- **Google Search Console:** Verified using the URL prefix method (`https://moviescout.xicra.com/`) via the static verification file `backend/static/google*.html`.
- **Google Cloud OAuth Consent Screen:** `moviescout.xicra.com` is added as an **Authorized Domain**, allowing `https://moviescout.xicra.com/privacy.html` and `https://moviescout.xicra.com/terms.html` to be valid for Google Sign-In and Google Play verification.
- **App Links Fingerprints:** Ensure `backend/static/.well-known/assetlinks.json` contains the SHA-256 certificate fingerprints for both your local debug keystore and Google Play App Signing key.

_(Note: The legacy Firebase Custom Auth serverless function previously hosted on Vercel has been deprecated and removed, as all authentication and user data are now handled by Supabase)._

## Supabase & Google Cloud Configuration

This section documents the steps required to configure the backend and authentication environment for MovieScout (Supabase migration and Google Sign-In). Follow these steps if you ever need to rebuild the environment from scratch.

### 1. Google Cloud & Firebase Setup

Google Sign-In in Flutter apps requires specific configuration in the Google Cloud Platform (GCP). If your project uses Firebase (e.g., for Crashlytics), it is highly recommended to link them.

#### A. Debug SHA-1 Fingerprint (Crucial for Android)

Without this, the app will throw a `[16] Account reauth failed` or `provider_disabled` error when returning from the Google popup.

1. Extract the SHA-1 fingerprint from your development machine:

   ```bash
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
   ```

2. Go to the [Firebase Console](https://console.firebase.google.com).
3. Navigate to **Project Settings** (gear icon) > **General** tab.
4. Under the "Your apps" section, select the MovieScout Android app (`com.xicra.moviescout`).
5. Click **Add fingerprint** and paste the SHA-1 generated in step 1.

#### B. Obtain Web Credentials (Client ID and Secret)

Despite being an Android/iOS app, Supabase uses the Google **Web Client** token to validate the session.

1. Go to [Google Cloud Console > Credentials](https://console.cloud.google.com/apis/credentials).
2. Ensure you have selected the correct project.
3. In the **OAuth 2.0 Client IDs** list, find the one of type **Web application**.
4. Click on it and copy two values:
   - **Client ID**
   - **Client Secret**
5. Save the Client ID in the `.env` file of the app using the key `GOOGLE_WEB_CLIENT_ID`.

### 2. Supabase Configuration

Supabase needs to allow Google logins and accept the token generated by our app.

1. Go to your project dashboard on [Supabase](https://supabase.com/dashboard).
2. Navigate to **Authentication** > **Providers**.
3. Find **Google** and toggle **Enable Google** to on.
4. Fill in the fields with the information obtained in Step 1.B:
   - **Client ID**: (Your Web _Client ID_).
   - **Client Secret**: (Your Web _Client Secret_).
5. Save the changes.

#### A. Authorize the Callback URL

To ensure secure communication between Google and Supabase without being blocked:

1. In the same Supabase menu where you just enabled Google, copy the provided **Callback URL** (it ends in `/auth/v1/callback`).
2. Go back to the Google Cloud Console, to the page of your _Web application_.
3. Scroll down to the **Authorized redirect URIs** section and click "Add URI".
4. Paste the Supabase Callback URL and save the changes in Google Cloud.

#### B. URL Configuration (Redirect URLs)

By default, Supabase projects redirect to `http://localhost:3000`. Since MovieScout Web runs on port `8080` (or your custom domain):

1. In the Supabase Dashboard, navigate to **Authentication** > **URL Configuration**.
2. Set **Site URL** to `http://localhost:8080` (or `https://moviescout.xicra.com`).
3. Under **Redirect URLs**, click "Add URL" and add:
   - `http://localhost:8080/**`
   - `https://moviescout.xicra.com/**`
4. Save the changes.

### 3. Obtaining the Environment Variables

Once you have completed the Google Cloud and Supabase configuration, ensure your global `.env` file contains the remaining corresponding values:

- **`SUPABASE_URL`** & **`SUPABASE_API_KEY`**: Found in your Supabase Dashboard under **Project Settings** > **API**. Use the `anon` / `public` key.

## Assets

Images like tvshow-poster.png are created with [Cool Text](https://cooltext.com/) tool using [FUN](https://cooltext.com/Logo-Design-Fun) text style.  

Shared PNG brand and fallback assets used by the web companion are copied automatically to `backend/static/assets/` during `npm run dev` / `npm run build` (`backend/scripts/sync-shared-assets.mjs`).

## Flutter tool box

Use the shell script `./flutter_tool.sh` to execute most used commands in the project.  
Run `./flutter_tool.sh --help` to view the tool options.

## Application signing and publishing

Setup this file in the path _./android_:  

- _key.properties_

    storePassword=(Stored in BitWarden with the name _Android signing_)  
    keyPassword=(Stored in BitWarden with the name _Android signing_)  
    keyAlias=upload  
    storeFile=/home/xcarol/workspace/moviescout/upload-keystore.jks (Stored in BitWarden with the name _Android signing_)  

### Check app > build.gradle

This attribute shuld be like this

```
    buildTypes {
        release {
            signingConfig = signingConfigs.release
        }
    }
```

it is worth comparing it with the same Overmaps file to imitate it as much as possible.

### Publishing a new version for internal test

- Create a new branch with the version number (e.g. `git checkout -b release/1.6.3`)
- In the _pubspec.yaml_ file modify the last (build) number in _version: 1.6.3+**X**_ by adding 1 to it.
- Commit changes, publish and merge the new branch to GitHub
- Got to GitHub [Releases](https://github.com/xcarol/moviescout/releases) and create a new release:
  - Click on _Draft a new release_
  - Click on _Tag_ button and copy the version number (e.g. `1.6.3+20`) from the _pubspec.yaml_ file and click on _Create new tag_
  - Click on _Generate release notes_ and then click on _Publish release_
- Build the bundle `./flutter_tool.sh -b`.
- Go to: [Create an internal test version](https://play.google.com/console/u/0/developers/5602401961225582177/app/4972075179053080011/app-dashboard) crate a new version and upload the bundle (`./build/app/outputs/bundle/release/app-release.aab`).

## Troubleshooting

### Neverending builds or Gradle stuck (Low CPU usage)

If the build takes an eternity and CPU usage is very low (e.g., < 10%), it is usually caused by a corrupted Gradle Kotlin DSL cache causing the Gradle daemon to freeze indefinitely.

**Solution:**
You can resolve this by running the provided script, which safely clears the broken cache and rebuilds the project:

```bash
./clean-gradle.sh
```

Alternatively, if you want to perform the fix manually:

1. Stop the current build process (`Ctrl + C`).
2. Kill all Gradle daemons: `pkill -f "gradle"`.
3. Remove the corrupted Kotlin DSL cache folder: `rm -rf ~/.gradle/caches/8.14/kotlin-dsl/` (Check your current gradle version if it differs from 8.14).
4. Run the Gradle build again; the cache will be regenerated correctly.

### Watchlist worker logs

By default logs are disabled. You can see what watchlist worker is doing by enabling the logs in _.env_ file with:

```
ENABLE_LOGS=true
```

### adb cannot start a debug session with error: Access Denied  

With the mobile connected and developer option _Enable USB install_ ON

- Run `lsusb` to see the Android device.
- It will output something like `Bus 001 Device 005: ID 18d1:4ee2 Google Inc.` we need the ID, usually the `18d1`.
- Create or open the file _/etc/udev/rules.d/51-android.rules_ and add

```
SUBSYSTEM=="usb", ATTR{idVendor}=="18d1", MODE="0666", GROUP="plugdev"
```

Check the `ATTR{idVendor}` corresponds with the ouput of `lsusb`.

- Give read permissions if the file didn't exist  
`sudo chmod a+r /etc/udev/rules.d/51-android.rules`
- Restart _udev_

```
sudo udevadm control --reload-rules
sudo udevadm trigger
```

Now the device should appear in the output of `adb devices` and debugger should be able to connect.  

## Other

### IMDB Import Export

To import titles from IMDB go to your Imdb account > [Watchlist](https://www.imdb.com/user/ur49413795/watchlist/) > Export  
and Imdb account > [Ratings](https://www.imdb.com/es-es/user/ur49413795/ratings) > Export.  

Download the CSV files from [Exports](https://www.imdb.com/exports/?ref_=wl) and import them with the menu option _Import From IMDB_.
