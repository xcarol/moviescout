<script lang="ts">
	import { goto, invalidateAll } from '$app/navigation';
	import ProvidersDialog from '$lib/components/core/ProvidersDialog.svelte';
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import DeleteAccountDialog from '$lib/components/settings/DeleteAccountDialog.svelte';
	import LanguageDialog, {
		getLocalizedLanguageName
	} from '$lib/components/settings/LanguageDialog.svelte';
	import RegionDialog from '$lib/components/settings/RegionDialog.svelte';
	import SettingsInfoDialog from '$lib/components/settings/SettingsInfoDialog.svelte';
	import UsernameDialog from '$lib/components/settings/UsernameDialog.svelte';
	import { t, translateCountry, type SupportedLocale } from '$lib/i18n';
	import { followingStore } from '$lib/stores/following.svelte';
	import { showSnackBar } from '$lib/stores/snackbar.svelte';
	import { userLists } from '$lib/stores/user-lists.svelte';
	import { untrack } from 'svelte';
	import type { PageData } from './$types';

	interface Props {
		data: PageData;
	}

	let { data }: Props = $props();

	let enabledProviderIds = $state<number[]>(untrack(() => [...data.enabledProviderIds]));
	let isPublicProfile = $state(untrack(() => Boolean(data.profile?.isPublic)));
	let showCommunityTab = $state(untrack(() => data.showCommunityTab));
	let savingPref = $state(false);
	let savingProfileVisibility = $state(false);
	let savingCommunityTab = $state(false);
	let savingUsername = $state(false);
	let deletingAccount = $state(false);

	const uid = $props.id();
	const publicProfileSwitchId = `${uid}-public-profile`;
	const communityTabSwitchId = `${uid}-community-tab`;

	let languageDialog: LanguageDialog | undefined = $state();
	let regionDialog: RegionDialog | undefined = $state();
	let providersDialog: ProvidersDialog | undefined = $state();
	let infoDialog: SettingsInfoDialog | undefined = $state();
	let usernameDialog: UsernameDialog | undefined = $state();
	let deleteDialog: DeleteAccountDialog | undefined = $state();

	$effect(() => {
		enabledProviderIds = [...data.enabledProviderIds];
	});

	$effect(() => {
		isPublicProfile = Boolean(data.profile?.isPublic);
	});

	$effect(() => {
		showCommunityTab = data.showCommunityTab;
	});

	const currentUsername = $derived(
		data.profile?.username?.trim() || data.user?.displayName?.trim() || ''
	);

	const languageSubtitle = $derived(getLocalizedLanguageName(data.locale, data.locale));

	const regionSubtitle = $derived.by(() => {
		if (data.hasManualRegion) {
			return translateCountry(data.region, data.locale) || data.region;
		}
		const autoText = t(data.locale, 'regionAuto');
		if (data.detectedRegion) {
			const name = translateCountry(data.detectedRegion, data.locale) || data.detectedRegion;
			return `${autoText} (${name})`;
		}
		return autoText;
	});

	const providersSubtitle = $derived(
		enabledProviderIds.length > 0
			? t(data.locale, 'settingsProvidersCount', { count: enabledProviderIds.length })
			: t(data.locale, 'settingsProvidersNone')
	);

	async function savePreference(patch: { lang?: SupportedLocale; region?: string | null }) {
		if (savingPref) return;
		savingPref = true;
		try {
			const response = await fetch('/api/preferences', {
				method: 'POST',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify(patch)
			});
			if (response.ok) {
				await invalidateAll();
			} else {
				showSnackBar(t(data.locale, 'errorMessageGeneric'));
			}
		} catch {
			showSnackBar(t(data.locale, 'errorMessageGeneric'));
		} finally {
			savingPref = false;
		}
	}

	async function handleSaveUsername(nextUsername: string): Promise<boolean> {
		if (savingUsername) return false;
		savingUsername = true;
		try {
			const response = await fetch('/api/user/profile', {
				method: 'PATCH',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({ username: nextUsername })
			});
			if (!response.ok) return false;
			showSnackBar(t(data.locale, 'usernameUpdatedSuccess'));
			await invalidateAll();
			return true;
		} catch {
			return false;
		} finally {
			savingUsername = false;
		}
	}

	async function handleTogglePublicProfile(nextValue: boolean) {
		if (savingProfileVisibility) return;
		const previous = isPublicProfile;
		isPublicProfile = nextValue;
		savingProfileVisibility = true;
		try {
			const response = await fetch('/api/user/profile', {
				method: 'PATCH',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({ isPublic: nextValue })
			});
			if (!response.ok) throw new Error('Update failed');
			await invalidateAll();
		} catch {
			isPublicProfile = previous;
			showSnackBar(t(data.locale, 'errorMessageGeneric'));
		} finally {
			savingProfileVisibility = false;
		}
	}

	async function handleToggleCommunityTab(nextValue: boolean) {
		if (savingCommunityTab) return;
		const previous = showCommunityTab;
		showCommunityTab = nextValue;
		savingCommunityTab = true;
		try {
			const response = await fetch('/api/preferences', {
				method: 'POST',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({ showCommunityTab: nextValue })
			});
			if (!response.ok) throw new Error('Update failed');
			await invalidateAll();
		} catch {
			showCommunityTab = previous;
			showSnackBar(t(data.locale, 'errorMessageGeneric'));
		} finally {
			savingCommunityTab = false;
		}
	}

	async function handleDeleteAccount() {
		if (deletingAccount) return;
		deletingAccount = true;
		try {
			const response = await fetch('/api/user/account', {
				method: 'DELETE'
			});
			if (!response.ok) {
				throw new Error('Account deletion failed');
			}
			deleteDialog?.close();
			userLists.clear();
			followingStore.clear();
			showSnackBar(t(data.locale, 'deleteAccountSuccess'));
			await invalidateAll();
			await goto('/');
		} catch {
			showSnackBar(t(data.locale, 'deleteAccountError'));
		} finally {
			deletingAccount = false;
		}
	}
</script>

<SeoHead
	title={data.seo.title}
	description={data.seo.description}
	canonicalPath={data.seo.canonicalPath}
	ogImage={data.seo.ogImage}
	locale={data.locale}
	noindex={true}
/>

<section class="settings-page content-container" aria-labelledby="settings-heading">
	<h1 id="settings-heading" class="visually-hidden">{t(data.locale, 'settings')}</h1>

	<div class="settings-group">
		<h2 class="group-title">{t(data.locale, 'settingsSectionPreferences')}</h2>

		<div class="group-card">
			<button
				type="button"
				class="settings-tile"
				disabled={savingPref}
				onclick={() => languageDialog?.open()}
			>
				<span class="tile-icon" aria-hidden="true">
					<svg
						viewBox="0 0 24 24"
						width="24"
						height="24"
						fill="none"
						stroke="currentColor"
						stroke-width="2"
						stroke-linecap="round"
						stroke-linejoin="round"
					>
						<circle cx="12" cy="12" r="10" />
						<path d="M2 12h20" />
						<path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z" />
					</svg>
				</span>

				<span class="tile-text">
					<span class="tile-title">{t(data.locale, 'selectLanguage')}</span>
					<span class="tile-subtitle">{languageSubtitle}</span>
				</span>

				<span class="tile-chevron" aria-hidden="true">
					<svg
						viewBox="0 0 24 24"
						width="20"
						height="20"
						fill="none"
						stroke="currentColor"
						stroke-width="2"
					>
						<path d="m9 18 6-6-6-6" />
					</svg>
				</span>
			</button>

			<div class="tile-divider" role="separator"></div>

			<button
				type="button"
				class="settings-tile"
				disabled={savingPref}
				onclick={() => regionDialog?.open()}
			>
				<span class="tile-icon" aria-hidden="true">
					<svg
						viewBox="0 0 24 24"
						width="24"
						height="24"
						fill="none"
						stroke="currentColor"
						stroke-width="2"
						stroke-linecap="round"
						stroke-linejoin="round"
					>
						<circle cx="12" cy="12" r="10" />
						<path d="M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20" />
						<path d="M2 12h20" />
					</svg>
				</span>

				<span class="tile-text">
					<span class="tile-title">{t(data.locale, 'selectRegion')}</span>
					<span class="tile-subtitle">{regionSubtitle}</span>
				</span>

				<span class="tile-chevron" aria-hidden="true">
					<svg
						viewBox="0 0 24 24"
						width="20"
						height="20"
						fill="none"
						stroke="currentColor"
						stroke-width="2"
					>
						<path d="m9 18 6-6-6-6" />
					</svg>
				</span>
			</button>

			<div class="tile-divider" role="separator"></div>

			<div class="settings-tile-row">
				<button
					type="button"
					class="settings-tile is-row-main"
					onclick={() => providersDialog?.open()}
				>
					<span class="tile-icon" aria-hidden="true">
						<svg
							viewBox="0 0 24 24"
							width="24"
							height="24"
							fill="none"
							stroke="currentColor"
							stroke-width="2"
							stroke-linecap="round"
							stroke-linejoin="round"
						>
							<rect width="20" height="15" x="2" y="7" rx="2" ry="2" />
							<polyline points="17 2 12 7 7 2" />
						</svg>
					</span>

					<span class="tile-text">
						<span class="tile-title">{t(data.locale, 'providersTitle')}</span>
						<span class="tile-subtitle">{providersSubtitle}</span>
					</span>
				</button>

				<button
					type="button"
					class="info-icon-btn"
					aria-label={t(data.locale, 'settingsInfoProvidersTitle')}
					onclick={() => infoDialog?.open('providers')}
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
						<path d="M12 16v-4" />
						<path d="M12 8h.01" />
					</svg>
				</button>

				<button
					type="button"
					class="chevron-btn"
					tabindex="-1"
					aria-hidden="true"
					onclick={() => providersDialog?.open()}
				>
					<svg
						viewBox="0 0 24 24"
						width="20"
						height="20"
						fill="none"
						stroke="currentColor"
						stroke-width="2"
					>
						<path d="m9 18 6-6-6-6" />
					</svg>
				</button>
			</div>
		</div>
	</div>

	{#if data.user}
		<div class="settings-group">
			<h2 class="group-title">{t(data.locale, 'settingsSectionCommunity')}</h2>

			<div class="group-card">
				<button
					type="button"
					class="settings-tile"
					disabled={savingUsername}
					onclick={() => usernameDialog?.open()}
				>
					<span class="tile-icon" aria-hidden="true">
						<svg
							viewBox="0 0 24 24"
							width="24"
							height="24"
							fill="none"
							stroke="currentColor"
							stroke-width="2"
							stroke-linecap="round"
							stroke-linejoin="round"
						>
							<path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2" />
							<circle cx="12" cy="7" r="4" />
						</svg>
					</span>

					<span class="tile-text">
						<span class="tile-title">{t(data.locale, 'username')}</span>
						<span class="tile-subtitle">
							{currentUsername || t(data.locale, 'usernameNotSet')}
						</span>
					</span>

					<span class="tile-chevron" aria-hidden="true">
						<svg
							viewBox="0 0 24 24"
							width="20"
							height="20"
							fill="none"
							stroke="currentColor"
							stroke-width="2"
						>
							<path d="m9 18 6-6-6-6" />
						</svg>
					</span>
				</button>

				<div class="tile-divider" role="separator"></div>

				<div class="settings-tile-row switch-row">
					<label for={publicProfileSwitchId} class="settings-tile is-row-main">
						<span class="tile-icon" aria-hidden="true">
							<svg
								viewBox="0 0 24 24"
								width="24"
								height="24"
								fill="none"
								stroke="currentColor"
								stroke-width="2"
								stroke-linecap="round"
								stroke-linejoin="round"
							>
								<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
								<circle cx="9" cy="7" r="4" />
								<path d="M22 21v-2a4 4 0 0 0-3-3.87" />
								<path d="M16 3.13a4 4 0 0 1 0 7.75" />
							</svg>
						</span>

						<span class="tile-text">
							<span class="tile-title">{t(data.locale, 'publicProfileTitle')}</span>
							<span class="tile-subtitle">
								{t(
									data.locale,
									isPublicProfile ? 'settingsProfilePublic' : 'settingsProfilePrivate'
								)}
							</span>
						</span>
					</label>

					<button
						type="button"
						class="info-icon-btn"
						aria-label={t(data.locale, 'settingsInfoProfileTitle')}
						onclick={() => infoDialog?.open('profile')}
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
							<path d="M12 16v-4" />
							<path d="M12 8h.01" />
						</svg>
					</button>

					<div class="switch-slot">
						<input
							id={publicProfileSwitchId}
							type="checkbox"
							role="switch"
							class="app-switch"
							checked={isPublicProfile}
							disabled={savingProfileVisibility}
							onchange={(e) => handleTogglePublicProfile(e.currentTarget.checked)}
							{...({ switch: '' } as Record<string, string>)}
						/>
					</div>
				</div>

				<div class="tile-divider" role="separator"></div>

				<div class="settings-tile-row switch-row">
					<label for={communityTabSwitchId} class="settings-tile is-row-main">
						<span class="tile-icon" aria-hidden="true">
							<svg
								viewBox="0 0 24 24"
								width="24"
								height="24"
								fill="none"
								stroke="currentColor"
								stroke-width="2"
								stroke-linecap="round"
								stroke-linejoin="round"
							>
								<path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" />
								<circle cx="9" cy="7" r="4" />
								<path d="M23 21v-2a4 4 0 0 0-3-3.87" />
								<path d="M16 3.13a4 4 0 0 1 0 7.75" />
							</svg>
						</span>

						<span class="tile-text">
							<span class="tile-title">{t(data.locale, 'communityTabTitle')}</span>
							<span class="tile-subtitle">
								{t(
									data.locale,
									showCommunityTab ? 'settingsCommunityVisible' : 'settingsCommunityHidden'
								)}
							</span>
						</span>
					</label>

					<div class="switch-slot">
						<input
							id={communityTabSwitchId}
							type="checkbox"
							role="switch"
							class="app-switch"
							checked={showCommunityTab}
							disabled={savingCommunityTab}
							onchange={(e) => handleToggleCommunityTab(e.currentTarget.checked)}
							{...({ switch: '' } as Record<string, string>)}
						/>
					</div>
				</div>
			</div>
		</div>

		<div class="settings-group">
			<h2 class="group-title">{t(data.locale, 'settingsSectionData')}</h2>

			<div class="group-card">
				<a href="/settings/import/tmdb" class="settings-tile">
					<span class="tile-icon" aria-hidden="true">
						<svg
							viewBox="0 0 24 24"
							width="24"
							height="24"
							fill="none"
							stroke="currentColor"
							stroke-width="2"
							stroke-linecap="round"
							stroke-linejoin="round"
						>
							<path d="M12 13v8" />
							<path d="m8 17 4 4 4-4" />
							<path d="M20 16.58A5 5 0 0 0 18 7h-1.26A8 8 0 1 0 4 15.25" />
						</svg>
					</span>

					<span class="tile-text">
						<span class="tile-title">{t(data.locale, 'tmdbImport')}</span>
						<span class="tile-subtitle">{t(data.locale, 'settingsTmdbSubtitle')}</span>
					</span>

					<span class="tile-chevron" aria-hidden="true">
						<svg
							viewBox="0 0 24 24"
							width="20"
							height="20"
							fill="none"
							stroke="currentColor"
							stroke-width="2"
						>
							<path d="m9 18 6-6-6-6" />
						</svg>
					</span>
				</a>

				<div class="tile-divider" role="separator"></div>

				<a href="/settings/import/imdb" class="settings-tile">
					<span class="tile-icon" aria-hidden="true">
						<svg
							viewBox="0 0 24 24"
							width="24"
							height="24"
							fill="none"
							stroke="currentColor"
							stroke-width="2"
							stroke-linecap="round"
							stroke-linejoin="round"
						>
							<path d="m21 16-4 4-4-4" />
							<path d="M17 20V4" />
							<path d="m3 8 4-4 4 4" />
							<path d="M7 4v16" />
						</svg>
					</span>

					<span class="tile-text">
						<span class="tile-title">{t(data.locale, 'imdbImport')}</span>
						<span class="tile-subtitle">{t(data.locale, 'settingsImdbSubtitle')}</span>
					</span>

					<span class="tile-chevron" aria-hidden="true">
						<svg
							viewBox="0 0 24 24"
							width="20"
							height="20"
							fill="none"
							stroke="currentColor"
							stroke-width="2"
						>
							<path d="m9 18 6-6-6-6" />
						</svg>
					</span>
				</a>
			</div>
		</div>

		<div class="group-card destructive-card">
			<button
				type="button"
				class="settings-tile is-destructive"
				onclick={() => deleteDialog?.open()}
			>
				<span class="tile-icon" aria-hidden="true">
					<svg
						viewBox="0 0 24 24"
						width="24"
						height="24"
						fill="none"
						stroke="currentColor"
						stroke-width="2"
						stroke-linecap="round"
						stroke-linejoin="round"
					>
						<path d="M3 6h18" />
						<path d="M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6" />
						<path d="M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2" />
						<line x1="10" x2="10" y1="11" y2="17" />
						<line x1="14" x2="14" y1="11" y2="17" />
					</svg>
				</span>

				<span class="tile-text">
					<span class="tile-title">{t(data.locale, 'deleteAccount')}</span>
					<span class="tile-subtitle">{t(data.locale, 'settingsDeleteAccountSubtitle')}</span>
				</span>
			</button>
		</div>
	{/if}
</section>

<LanguageDialog
	bind:this={languageDialog}
	locale={data.locale}
	onSelect={(nextLang) => savePreference({ lang: nextLang })}
/>

<RegionDialog
	bind:this={regionDialog}
	locale={data.locale}
	manualRegion={data.hasManualRegion ? data.region : null}
	detectedRegion={data.detectedRegion}
	onSelect={(nextReg) => savePreference({ region: nextReg })}
/>

<ProvidersDialog
	bind:this={providersDialog}
	locale={data.locale}
	region={data.region}
	enabledIds={enabledProviderIds}
	onChange={(nextIds) => (enabledProviderIds = nextIds)}
/>

<SettingsInfoDialog bind:this={infoDialog} locale={data.locale} />

{#if data.user}
	<UsernameDialog
		bind:this={usernameDialog}
		locale={data.locale}
		{currentUsername}
		saving={savingUsername}
		onSave={handleSaveUsername}
	/>

	<DeleteAccountDialog
		bind:this={deleteDialog}
		locale={data.locale}
		deleting={deletingAccount}
		onConfirm={handleDeleteAccount}
	/>
{/if}

<style>
	.settings-page {
		display: flex;
		flex-direction: column;
		gap: var(--space-lg);
		padding-block: var(--space-md) var(--space-xxl);
	}

	.settings-group {
		display: flex;
		flex-direction: column;
		gap: var(--space-xs);
	}

	.group-title {
		padding-inline-start: var(--space-md);
		padding-block: var(--space-xs);
		color: var(--color-primary);
		font-size: var(--text-title-sm);
		font-weight: 700;
		letter-spacing: 0.01em;
	}

	.group-card {
		border-radius: var(--radius-lg);
		background-color: color-mix(in srgb, var(--color-surface-elevated) 55%, var(--color-bg));
		border: 1px solid var(--color-outline-subtle);
		overflow: clip;
	}

	.settings-tile-row {
		display: flex;
		align-items: center;
		transition: background-color 150ms ease;
	}

	.settings-tile-row:hover {
		background-color: var(--color-surface-elevated);
	}

	.settings-tile {
		box-sizing: border-box;
		inline-size: 100%;
		display: flex;
		align-items: center;
		gap: var(--space-lg);
		min-block-size: 64px;
		padding: var(--space-md) var(--space-lg);
		border: none;
		background: transparent;
		color: var(--color-text);
		text-align: start;
		cursor: pointer;
		transition: background-color 150ms ease;
	}

	.settings-tile.is-row-main {
		flex: 1 1 auto;
		min-inline-size: 0;
		padding-inline-end: var(--space-xs);
	}

	.settings-tile:not(.is-row-main):hover:not(:disabled) {
		background-color: var(--color-surface-elevated);
	}

	.settings-tile:disabled {
		opacity: 0.6;
		cursor: wait;
	}

	.tile-icon {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		color: var(--color-text-muted);
		flex-shrink: 0;
	}

	.tile-text {
		display: flex;
		flex-direction: column;
		gap: var(--space-xxs);
		flex: 1 1 auto;
		min-inline-size: 0;
	}

	.tile-title {
		font-size: var(--text-body-lg);
		font-weight: 500;
		color: var(--color-text);
	}

	.tile-subtitle {
		font-size: var(--text-body-sm);
		color: var(--color-text-muted);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.tile-chevron,
	.chevron-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		color: color-mix(in srgb, var(--color-text-muted) 70%, transparent);
		flex-shrink: 0;
	}

	.chevron-btn {
		padding: var(--space-md) var(--space-lg) var(--space-md) var(--space-xs);
		border: none;
		background: transparent;
		cursor: pointer;
	}

	.info-icon-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		inline-size: 36px;
		block-size: 36px;
		border-radius: var(--radius-full);
		border: none;
		background: transparent;
		color: var(--color-text-muted);
		cursor: pointer;
		flex-shrink: 0;
	}

	.info-icon-btn:hover {
		color: var(--color-primary);
		background-color: var(--color-surface);
	}

	.tile-divider {
		block-size: 1px;
		margin-inline: 56px var(--space-lg);
		background-color: color-mix(in srgb, var(--color-border) 60%, transparent);
	}

	.destructive-card {
		margin-block-start: var(--space-xs);
	}

	.settings-tile.is-destructive .tile-icon,
	.settings-tile.is-destructive .tile-title {
		color: var(--color-destructive);
	}

	.settings-tile.is-destructive .tile-subtitle {
		color: color-mix(in srgb, var(--color-destructive) 80%, transparent);
	}

	.switch-slot {
		display: inline-flex;
		align-items: center;
		padding-inline: var(--space-sm) var(--space-lg);
		flex-shrink: 0;
	}

	.app-switch {
		appearance: none;
		-webkit-appearance: none;
		position: relative;
		inline-size: 48px;
		block-size: 28px;
		margin: 0;
		border-radius: var(--radius-full);
		border: 2px solid var(--color-outline);
		background-color: var(--color-surface-elevated);
		accent-color: var(--color-primary);
		cursor: pointer;
		transition:
			background-color 150ms ease,
			border-color 150ms ease;
	}

	.app-switch::before {
		content: '';
		position: absolute;
		inset-block-start: 50%;
		inset-inline-start: 4px;
		inline-size: 16px;
		block-size: 16px;
		border-radius: var(--radius-full);
		background-color: var(--color-text-muted);
		transform: translateY(-50%);
		transition:
			transform 150ms ease,
			inline-size 150ms ease,
			block-size 150ms ease,
			background-color 150ms ease;
	}

	.app-switch:checked {
		background-color: var(--color-primary);
		border-color: var(--color-primary);
	}

	.app-switch:checked::before {
		inline-size: 20px;
		block-size: 20px;
		background-color: var(--color-on-primary);
		transform: translate(16px, -50%);
	}

	.app-switch:focus-visible {
		outline: 3px solid var(--color-primary);
		outline-offset: 3px;
	}

	.app-switch:disabled {
		opacity: 0.6;
		cursor: wait;
	}
</style>
