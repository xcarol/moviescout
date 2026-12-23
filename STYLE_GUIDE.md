# MovieScout — Design System & Style Guide

This document is the **Single Source of Truth** for User Interface (UI), User Experience (UX), and component architecture in MovieScout.
**All contributors and agents must follow these guidelines strictly to ensure visual and functional consistency across the entire application.**

---

## 1. Core Principles

1. **Strictly Dark Mode Only (Cinematic Visual Design):**
   - MovieScout is exclusively a **Dark Mode Only** application.
   - Rich cinema artwork (posters, backdrops, and video stills) has high color saturation and dark contrast. Light backgrounds cause severe visual glare, eye strain, and destroy cinematic immersion.
   - All screens, cards, dialogs, and components must be styled using semantic tokens (`Theme.of(context).colorScheme` and `Theme.of(context).extension<CustomColors>()!`) over dark surfaces (`#1E1E1E` surface, `#121212` backgrounds, `#2B2B2B` containers).
   - Never implement light mode variants or hardcode bright white backgrounds for cards, lists, or containers.
   - Never hardcode raw color hex values (`Color(0x...)`, `Colors.black`, `Colors.white`), except for specific semi-transparent overlays rendered directly on top of images.

2. **Brand Fallback Assets:**
   - **Strictly forbidden** to replace missing posters, thumbnails, or avatars with generic icons or symbols (`Icons.movie`, `Icons.person`, etc.).
   - Always use [`AppPosterImage`](lib/core/widgets/app_poster_image.dart) with the appropriate fallback asset.

3. **Adaptive & Responsive Layouts (Flutter Build Responsive Layout):**
   - Never assume the app runs solely on a vertical phone screen. It runs on phones, foldables, tablets, desktop, resizable windows, and in landscape orientation.
   - Base all adaptive layout decisions on available screen space (`LayoutBuilder` and `BoxConstraints`), never on platform checks or physical device hardware dimensions.

4. **Web Companion Follows Android as UI Model:**
   - The Android (Flutter) app is the primary visual and structural model for the web companion (`backend/`).
   - Replicate its layout structure, information hierarchy, design tokens, and brand fallback assets, adapting only when needed for web coherence and usability (URL navigation, native web controls, keyboard/hover ergonomics, SEO/OpenGraph).

---

## 2. Design Tokens

All visual constants are centralized under `lib/core/theme/`:

### 2.1 Colors (`ColorScheme` & `CustomColors`)

Location: [`lib/core/theme/custom_colors.dart`](lib/core/theme/custom_colors.dart) and [`lib/core/theme/theme_service.dart`](lib/core/theme/theme_service.dart).

- **Material Color Scheme (`Theme.of(context).colorScheme`):**
  - `primary`: Accent emerald (`#10B981`) for primary actions, prominent buttons, and active indicators.
  - `surface`: Background color for screens, scaffolds, and cards (`#1E1E1E`).
  - `surfaceContainerHighest`: Elevated containers, dialogs, bottom sheets, input backgrounds, and image placeholders (`#2B2B2B`).
  - `onSurface`: Text and icons on surface backgrounds (`#F5F5F5`).
  - `onSurfaceVariant`: Secondary text, subtitles, timestamps, and helper labels (`#9E9E9E`).
  - `error` / `onError`: Destructive actions, warnings, and error messages (`#EF4444` / `#FFFFFF`).
- **Semantic Extensions (`Theme.of(context).extension<CustomColors>()!`):**
  - `appBarBackground` / `appBarText`: Main app bar background (`#121212`) and title/icon color (`#F5F5F5`).
  - `ratedTitle`: Community / TMDB vote average (golden `#E5BA73`).
  - `userRatedTitle`: Logged-in user's personal rating (`#10B981`).
  - `followingUserRatedTitle`: Rating from followed community users (`#2DD4BF`).
  - `chipCardBackground`: Background for vertical chip cards (`#2B2B2B`).
  - `watchedOverlayColor`: Darkened overlay (`Colors.black54`) for watched titles.
  - `dividerColor`: Color for dividers and borders (`#333333`).
  - `navigationBarSelected` / `navigationBarNotSelected`: Active (`#10B981`) and inactive (`#8E8E8E`) navigation colors.

### 2.2 Spacing (`AppSpacing`)

Location: [`lib/core/theme/app_spacing.dart`](lib/core/theme/app_spacing.dart).
Mathematical 4dp / 8dp scale. **Never hardcode arbitrary raw padding or margin values.**

| Token | Value | Typical Usage |
| :--- | :--- | :--- |
| `AppSpacing.xxs` | `2.0` | Minimal internal spacing (badges, micro-icons) |
| `AppSpacing.xs` | `4.0` | Gap between label and icon, card margins |
| `AppSpacing.sm` | `8.0` | Standard internal spacing, chip spacing, grid gaps |
| `AppSpacing.md` | `12.0` | Gap between form fields, list item paddings |
| `AppSpacing.lg` | `16.0` | Standard screen margin on mobile, section padding |
| `AppSpacing.xl` | `24.0` | Wide margins, detail headers |
| `AppSpacing.xxl` | `32.0` | Empty states and error view paddings |
| `AppSpacing.xxxl` | `48.0` | Maximum block separation |

### 2.3 Border Radii (`AppRadius`)

Location: [`lib/core/theme/app_radius.dart`](lib/core/theme/app_radius.dart).

| Token | Value | Target Components |
| :--- | :--- | :--- |
| `AppRadius.card` (`0.0`) | `BorderRadius.zero` | Large content cards (`TitleCard`, `PersonCard`, `CollectionCard`, `UserCard`, `EpisodeCard`) |
| `AppRadius.xs` (`4.0`) | `Radius.circular(4.0)` | Small thumbnails, mini-posters in lists |
| `AppRadius.sm` (`8.0`) | `AppRadius.borderSm` | Standard buttons, selection tiles (`RadioListTile`) |
| `AppRadius.chip` (`12.0`) | `AppRadius.chip` | Content chips (`TitleChip`, `PersonChip`, `PinnedTitleChip`) |
| `AppRadius.lg` (`16.0`) | `AppRadius.dialog` | Dialogs and alerts (`AlertDialog`, `Dialog`) |
| `AppRadius.xl` (`24.0`) | `AppRadius.bottomSheet` | Bottom modal sheets (`showModalBottomSheet`, top radius) |
| `AppRadius.full` (`999.0`) | `AppRadius.borderFull` | Pills, tags, and circular avatars |

### 2.4 Typography & Text Scaling

Location: [`lib/core/theme/app_typography.dart`](lib/core/theme/app_typography.dart) and [`lib/core/utils/ui_utils.dart`](lib/core/utils/ui_utils.dart).

- Always use styles from `Theme.of(context).textTheme`:
  - `titleLarge` (20sp bold): Screen titles and major headers.
  - `titleMedium` (16sp bold/w600): Card titles (`TitleCard`, `PersonCard`, `CollectionCard`).
  - `titleSmall` (14sp bold/w600): Vertical chip titles (`TitleChip`, `PersonChip`).
  - `bodyLarge` / `bodyMedium` (16sp / 14sp): Body text, reviews, and overviews.
  - `bodySmall` (12sp): Subtitles, release dates, genres, and runtimes.
  - `labelMedium` (12sp bold/medium): Compact chip labels and secondary buttons.
- **Accessibility Bounds:** When rendering text in layout-critical or fixed-size containers, wrap with [`UiUtils.clampedTextScale(context)`](lib/core/utils/ui_utils.dart) to clamp text scaling between `1.0` and `1.3`.

### 2.5 Responsive Breakpoints (`AppBreakpoints`)

Location: [`lib/core/theme/app_breakpoints.dart`](lib/core/theme/app_breakpoints.dart).

- `AppBreakpoints.largeScreenMinWidth` (`600.0`): Breakpoint between mobile and wide display (tablet/desktop/web).
- `AppBreakpoints.maxContentWidth` (`800.0`): Maximum content width for detail screens, forms, and settings.
- `AppBreakpoints.maxGridCrossAxisExtent` (`480.0`): Maximum card width for adaptive lists in grid mode.

---

## 3. Mandatory Reusable Components

### 3.1 Images & Fallbacks: [`AppPosterImage`](lib/core/widgets/app_poster_image.dart)

Every catalog poster, thumbnail, person photo, or avatar **must use** `AppPosterImage`. It handles memory cache sizing, disk caching, 200ms smooth fade-in, and brand fallback assets automatically:

```dart
// Movies or TV Shows (2/3 aspect ratio)
AppPosterImage(
  imageUrl: title.posterPath,
  fallbackType: title.isMovie ? PosterFallbackType.movie : PosterFallbackType.tvShow,
  aspectRatio: 2 / 3,
)

// Episodes (16/9 aspect ratio)
AppPosterImage(
  imageUrl: episode.stillPath,
  fallbackType: PosterFallbackType.tvShowBackdrop,
  aspectRatio: 16 / 9,
)

// Actors / Crew (2/3 aspect ratio)
AppPosterImage(
  imageUrl: person.posterPath,
  fallbackType: PosterFallbackType.person,
  aspectRatio: 2 / 3,
)

// Community User Profile (3rd person — circular avatar)
AppPosterImage(
  imageUrl: user.avatarUrl,
  fallbackType: PosterFallbackType.user, // assets/user.png
  aspectRatio: 1.0,
)

// Own Account Profile (1st person — AppDrawer)
AppPosterImage(
  imageUrl: currentAccount.avatarUrl,
  fallbackType: PosterFallbackType.account, // assets/account.png
  aspectRatio: 1.0,
)
```

#### Brand Fallback Assets Map

- `assets/movie.png`: Fallback for 2:3 movie posters (cards, chips, lists, and detail views).
- `assets/tvshow.png`: Fallback for 2:3 TV show posters (cards, chips, lists, seasons, and detail views).
- `assets/movie-backdrop.png`: Full 16:9 horizontal fallback for movie and collection detail banners.
- `assets/tvshow-backdrop.png`: Full 16:9 horizontal fallback for TV show banners, episode carousels, and episode cards.
- `assets/person.png`: Fallback for actors, directors, and crew members.
- `assets/user.png`: Fallback for 3rd-person community user profiles.
- `assets/account.png`: Fallback for the 1st-person logged-in user account.
- `assets/backdrop-placeholder.png`: Generic 16:9 widescreen fallback (e.g. person galleries).
- `assets/provider-placeholder.png`: Fallback for 1:1 square streaming provider logos.

### 3.2 Empty States: [`AppEmptyState`](lib/core/widgets/app_empty_state.dart)

Never display bare, unstyled `Text` widgets when a list or search result is empty. Always use `AppEmptyState` with its themed illustration:

```dart
AppEmptyState(
  imageAsset: 'assets/empty-search.png',
  title: localizations.emptySearchTitle,
  message: localizations.emptySearchMessage, // optional
  actionLabel: localizations.explore,     // optional
  onAction: () => ...                      // optional
)
```

**Illustration Map:**

- `assets/empty-watchlist.png`: Watchlist screen when no titles are added.
- `assets/empty-rates.png`: Rated / Seen list when no titles have been rated.
- `assets/empty-search.png`: Search and catalog discovery when filters return no matches.
- `assets/empty-community.png`: Following / Community when the user doesn't follow anyone.
- `assets/empty-notifications.png`: Notifications screen when history is empty.

### 3.3 Error Views with Retry: [`AppErrorView`](lib/core/widgets/app_error_view.dart)

When an asynchronous request fails (network timeout, offline, API error), replace infinite loading spinners or blank screens with `AppErrorView`:

```dart
AppErrorView(
  imageAsset: 'assets/error-network.png', // default
  title: loc.errorMessageGeneric,
  message: loc.networkErrorMessage,
  onRetry: () => _retryLoadingData(),
)
```

### 3.4 Floating Feedback: [`SnackMessage`](lib/core/utils/snack_bar.dart)

- For user feedback: `SnackMessage.showSnackBar(loc.itemSaved)`.
- Automatically clears previous queued snackbars and enforces standard durations (4s standard, 8s for interactive action snacks).

---

## 4. Layout Patterns & Responsive Architecture

### 4.1 Adaptive Navigation

In root navigation screens:

- If `constraints.maxWidth > AppBreakpoints.largeScreenMinWidth` (`600px`): render a side `NavigationRail` inside a `Row`.
- If `constraints.maxWidth <= 600px`: render a bottom `NavigationBar` on the `Scaffold`.

### 4.2 Adaptive Lists and Grids

- On compact screens (`<= 600px`): use `ListView.builder` with `Divider` separation.
- On wide screens (`> 600px`): adapt to `GridView.builder` with `SliverGridDelegateWithMaxCrossAxisExtent` (`maxCrossAxisExtent: AppBreakpoints.maxGridCrossAxisExtent`, fixed card height, and `AppSpacing.sm` padding/spacing).

### 4.3 Detail Views & Forms

Every detail view ([`TitleDetails`](lib/features/titles/screens/title_details.dart), [`PersonDetails`](lib/features/people/screens/person_details.dart), [`SeasonDetails`](lib/features/seasons/screens/season_details.dart), [`EpisodeDetails`](lib/features/seasons/screens/episode_details.dart), [`SettingsScreen`](lib/features/settings/screens/settings.dart), [`UserDetails`](lib/features/auth/screens/user_details.dart)) must constrain its body horizontally so content does not stretch across wide desktop monitors:

```dart
body: SingleChildScrollView(
  child: Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: AppBreakpoints.maxContentWidth, // 800.0
      ),
      child: _detailsBody(...),
    ),
  ),
)
```
