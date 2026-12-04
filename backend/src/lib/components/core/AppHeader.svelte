<script lang="ts">
	import { invalidateAll } from '$app/navigation';
	import { page } from '$app/state';
	import { APP_NAME } from '$lib/constants/app';
	import { LOGO_ICON_ASSET } from '$lib/constants/urls';
	import {
		getCountryOptions,
		LOCALE_NATIVE_NAMES,
		SUPPORTED_LOCALES,
		t,
		tw,
		type SupportedLocale
	} from '$lib/i18n';

	interface Props {
		locale: SupportedLocale;
		region: string;
	}

	let { locale, region }: Props = $props();

	let saving = $state(false);
	const countryOptions = $derived(getCountryOptions(locale));
	const pathname = $derived(page.url.pathname);
	const isDiscoverActive = $derived(pathname === '/discover' || pathname.startsWith('/discover/'));
	const isSearchActive = $derived(pathname === '/search' || pathname.startsWith('/search/'));

	async function updatePreference(patch: { lang?: string; region?: string }) {
		if (saving) return;
		saving = true;
		try {
			const response = await fetch('/api/preferences', {
				method: 'POST',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify(patch)
			});
			if (response.ok) {
				await invalidateAll();
			}
		} finally {
			saving = false;
		}
	}
</script>

<a class="skip-link" href="#main-content">{tw(locale, 'skipToContent')}</a>

<header class="site-header">
	<div class="list-container header-inner">
		<div class="header-start">
			<a class="brand" href="/">
				<img src={LOGO_ICON_ASSET} alt="" width="28" height="28" class="brand-logo" />
				<span class="brand-name">{APP_NAME}</span>
			</a>

			<nav class="primary-nav" aria-label="Primary">
				<a
					href="/discover"
					class="nav-link"
					class:is-active={isDiscoverActive}
					aria-current={pathname === '/discover' ? 'page' : undefined}
				>
					<svg
						viewBox="0 0 24 24"
						width="18"
						height="18"
						fill="none"
						stroke="currentColor"
						stroke-width="2"
						stroke-linecap="round"
						stroke-linejoin="round"
						aria-hidden="true"
					>
						<circle cx="12" cy="12" r="10" />
						<polygon points="16.24 7.76 14.12 14.12 7.76 16.24 9.88 9.88 16.24 7.76" />
					</svg>
					<span>{t(locale, 'discoverlistTitle')}</span>
				</a>

				<a
					href="/search"
					class="nav-link"
					class:is-active={isSearchActive}
					aria-current={pathname === '/search' ? 'page' : undefined}
				>
					<svg
						viewBox="0 0 24 24"
						width="18"
						height="18"
						fill="none"
						stroke="currentColor"
						stroke-width="2"
						stroke-linecap="round"
						stroke-linejoin="round"
						aria-hidden="true"
					>
						<circle cx="11" cy="11" r="8" />
						<path d="m21 21-4.3-4.3" />
					</svg>
					<span>{t(locale, 'searchTitle')}</span>
				</a>
			</nav>
		</div>

		<div class="header-controls">
			<label class="select-wrap">
				<span class="visually-hidden">{tw(locale, 'languageLabel')}</span>
				<select
					aria-label={tw(locale, 'languageLabel')}
					value={locale}
					disabled={saving}
					onchange={(e) => updatePreference({ lang: e.currentTarget.value })}
				>
					{#each SUPPORTED_LOCALES as code (code)}
						<option value={code}>{LOCALE_NATIVE_NAMES[code]}</option>
					{/each}
				</select>
			</label>

			<label class="select-wrap">
				<span class="visually-hidden">{tw(locale, 'regionLabel')}</span>
				<select
					aria-label={tw(locale, 'regionLabel')}
					value={region}
					disabled={saving}
					onchange={(e) => updatePreference({ region: e.currentTarget.value })}
				>
					{#each countryOptions as option (option.code)}
						<option value={option.code}>{option.code} · {option.name}</option>
					{/each}
				</select>
			</label>
		</div>
	</div>
</header>

<style>
	.site-header {
		position: sticky;
		top: 0;
		z-index: 40;
		background-color: var(--color-bg);
		border-block-end: 1px solid var(--color-border);
	}

	.header-inner {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: var(--space-md);
		min-height: 56px;
		padding-block: var(--space-sm);
		padding-inline: var(--space-lg);
		flex-wrap: wrap;
	}

	.header-start {
		display: flex;
		align-items: center;
		gap: var(--space-lg);
		flex-wrap: wrap;
	}

	.brand {
		display: inline-flex;
		align-items: center;
		gap: var(--space-sm);
		font-weight: 700;
		font-size: var(--text-title-lg);
		letter-spacing: -0.01em;
		color: var(--color-text);
	}

	.brand-logo {
		border-radius: var(--radius-xs);
		flex-shrink: 0;
	}

	.primary-nav {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xs);
	}

	.nav-link {
		display: inline-flex;
		align-items: center;
		gap: var(--space-xs);
		min-height: 36px;
		padding: var(--space-xs) var(--space-md);
		border-radius: var(--radius-sm);
		border: 1px solid transparent;
		color: var(--color-text-subtle);
		font-size: var(--text-body-md);
		font-weight: 600;
		transition: color 150ms ease, background-color 150ms ease, border-color 150ms ease;
	}

	.nav-link:hover {
		color: var(--color-text);
		background-color: var(--color-surface);
	}

	.nav-link.is-active {
		color: var(--color-primary);
		background-color: var(--color-surface);
		border-color: var(--color-primary);
	}

	.header-controls {
		display: flex;
		align-items: center;
		gap: var(--space-sm);
		flex-wrap: wrap;
	}

	.select-wrap {
		display: inline-flex;
		align-items: center;
	}

	select {
		min-height: 36px;
		max-width: 170px;
		padding: var(--space-xs) var(--space-sm);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface);
		color: var(--color-text);
		font-size: var(--text-body-sm);
		cursor: pointer;
	}

	select:hover:not(:disabled) {
		border-color: var(--color-primary);
	}

	select:disabled {
		opacity: 0.6;
		cursor: wait;
	}

	@media (max-width: 600px) {
		.header-inner {
			padding-inline: var(--space-md);
			gap: var(--space-sm);
		}

		.header-start {
			gap: var(--space-sm);
		}

		.nav-link {
			padding: var(--space-xs) var(--space-sm);
			font-size: var(--text-body-sm);
		}

		select {
			max-width: 132px;
		}
	}
</style>
