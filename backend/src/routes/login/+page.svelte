<script lang="ts">
	import { goto } from '$app/navigation';
	import SeoHead from '$lib/components/core/SeoHead.svelte';
	import {
		GOOGLE_LOGO_ASSET,
		PRIVACY_POLICY_PATH,
		TERMS_OF_SERVICE_PATH
	} from '$lib/constants/urls';
	import { t } from '$lib/i18n';
	import { showSnackBar } from '$lib/stores/snackbar.svelte';
	import { untrack } from 'svelte';
	import type { PageData } from './$types';

	interface Props {
		data: PageData;
	}

	const OTP_LENGTH = 8;
	const RESEND_COOLDOWN_SECONDS = 60;
	const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

	let { data }: Props = $props();

	let email = $state('');
	let sentEmail = $state('');
	let otpCode = $state('');
	let step = $state<'email' | 'otp'>('email');
	let submittingGoogle = $state(false);
	let submittingOtp = $state(false);
	let resendCountdown = $state(0);
	let lastAutoSubmittedCode = $state('');
	let errorMessage = $state<string | null>(
		untrack(() => (data.authError ? t(data.locale, 'errorMessageGeneric') : null))
	);

	const uid = $props.id();
	const emailInputId = `${uid}-email`;
	const otpInputId = `${uid}-otp`;

	const isBusy = $derived(submittingGoogle || submittingOtp);
	const canVerify = $derived(otpCode.length === OTP_LENGTH);

	$effect(() => {
		if (resendCountdown <= 0) return;
		const timer = setTimeout(() => {
			resendCountdown = Math.max(0, resendCountdown - 1);
		}, 1000);
		return () => clearTimeout(timer);
	});

	async function sendOtp(isResend = false) {
		const targetEmail = (isResend ? sentEmail : email).trim();
		if (!EMAIL_REGEX.test(targetEmail)) {
			errorMessage = t(data.locale, 'emailInvalidError');
			return;
		}
		if (isBusy) return;

		submittingOtp = true;
		errorMessage = null;
		try {
			const response = await fetch('/api/auth/otp/send', {
				method: 'POST',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({ email: targetEmail })
			});
			const payload = (await response.json().catch(() => ({}))) as { error?: string };

			if (response.ok) {
				sentEmail = targetEmail;
				otpCode = '';
				lastAutoSubmittedCode = '';
				step = 'otp';
				resendCountdown = RESEND_COOLDOWN_SECONDS;
			} else if (response.status === 429 || payload.error === 'rate_limited') {
				errorMessage = t(data.locale, 'otpRateLimitError');
			} else if (payload.error === 'invalid_email') {
				errorMessage = t(data.locale, 'emailInvalidError');
			} else {
				errorMessage = t(data.locale, 'otpSendFailedError');
			}
		} catch {
			errorMessage = t(data.locale, 'otpSendFailedError');
		} finally {
			submittingOtp = false;
		}
	}

	async function verifyOtp() {
		if (otpCode.length !== OTP_LENGTH || isBusy) return;

		lastAutoSubmittedCode = otpCode;
		submittingOtp = true;
		errorMessage = null;
		try {
			const response = await fetch('/api/auth/otp/verify', {
				method: 'POST',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({ email: sentEmail, token: otpCode })
			});
			const payload = (await response.json().catch(() => ({}))) as { error?: string };

			if (response.ok) {
				const target = data.next || '/watchlist';
				showSnackBar(t(data.locale, 'loginSuccess'));
				await goto(target, { invalidateAll: true });
			} else if (response.status === 429 || payload.error === 'rate_limited') {
				errorMessage = t(data.locale, 'otpRateLimitError');
			} else {
				errorMessage = t(data.locale, 'otpInvalidCodeError');
			}
		} catch {
			errorMessage = t(data.locale, 'errorMessageGeneric');
		} finally {
			submittingOtp = false;
		}
	}

	function handleOtpInput(event: Event) {
		const input = event.currentTarget as HTMLInputElement;
		const digits = input.value.replace(/\D/g, '').slice(0, OTP_LENGTH);
		if (input.value !== digits) {
			input.value = digits;
		}
		otpCode = digits;
		if (errorMessage) errorMessage = null;

		if (digits.length < OTP_LENGTH) {
			lastAutoSubmittedCode = '';
			return;
		}
		if (digits !== lastAutoSubmittedCode && !isBusy) {
			void verifyOtp();
		}
	}

	function handleChangeEmail() {
		step = 'email';
		otpCode = '';
		errorMessage = null;
		resendCountdown = 0;
		lastAutoSubmittedCode = '';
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

<section class="login-page" aria-labelledby="login-heading">
	<div class="login-box">
		<h1 id="login-heading" class="visually-hidden">{t(data.locale, 'loginTitle')}</h1>

		{#if step === 'email'}
			<p class="login-subtitle">{t(data.locale, 'loginSubtitle')}</p>

			{#if errorMessage}
				<p class="login-error" role="alert">{errorMessage}</p>
			{/if}

			<form
				class="otp-form"
				onsubmit={(e) => {
					e.preventDefault();
					void sendOtp(false);
				}}
			>
				<label for={emailInputId} class="visually-hidden">
					{t(data.locale, 'emailAddressLabel')}
				</label>
				<input
					id={emailInputId}
					type="email"
					class="text-field"
					autocomplete="email"
					placeholder={t(data.locale, 'emailAddressHint')}
					disabled={isBusy}
					bind:value={email}
					oninput={() => {
						if (errorMessage) errorMessage = null;
					}}
				/>

				<button type="submit" class="primary-btn" disabled={isBusy}>
					{#if submittingOtp}
						<span class="btn-spinner is-on-primary" aria-hidden="true"></span>
					{/if}
					<span>{t(data.locale, 'otpSendCodeButton')}</span>
				</button>
			</form>

			<div class="or-divider" role="separator">
				<span class="divider-line" aria-hidden="true"></span>
				<span class="divider-text">{t(data.locale, 'loginOrDivider')}</span>
				<span class="divider-line" aria-hidden="true"></span>
			</div>

			<form
				class="google-form"
				method="POST"
				action={`/auth/login?next=${encodeURIComponent(data.next)}`}
				onsubmit={() => {
					submittingGoogle = true;
				}}
			>
				<button type="submit" class="google-btn" disabled={isBusy}>
					{#if submittingGoogle}
						<span class="btn-spinner" aria-hidden="true"></span>
					{:else}
						<img src={GOOGLE_LOGO_ASSET} alt="" width="18" height="18" class="google-icon" />
					{/if}
					<span>{t(data.locale, 'googleSignInButton')}</span>
				</button>
			</form>
		{:else}
			<p class="login-subtitle">
				{t(data.locale, 'otpCodeSentMessage', { email: sentEmail })}
			</p>

			{#if errorMessage}
				<p class="login-error" role="alert">{errorMessage}</p>
			{/if}

			<form
				class="otp-form"
				onsubmit={(e) => {
					e.preventDefault();
					void verifyOtp();
				}}
			>
				<label for={otpInputId} class="visually-hidden">
					{t(data.locale, 'otpCodeLabel')}
				</label>
				<!-- svelte-ignore a11y_autofocus -->
				<input
					id={otpInputId}
					type="text"
					inputmode="numeric"
					autocomplete="one-time-code"
					pattern="\d{8}"
					maxlength={OTP_LENGTH}
					class="text-field otp-input"
					placeholder="••••••••"
					autofocus
					disabled={isBusy}
					value={otpCode}
					oninput={handleOtpInput}
				/>

				<button type="submit" class="primary-btn" disabled={isBusy || !canVerify}>
					{#if submittingOtp}
						<span class="btn-spinner is-on-primary" aria-hidden="true"></span>
					{/if}
					<span>{t(data.locale, 'otpVerifyButton')}</span>
				</button>
			</form>

			<div class="otp-actions">
				<button
					type="button"
					class="link-btn"
					disabled={isBusy || resendCountdown > 0}
					onclick={() => void sendOtp(true)}
				>
					{resendCountdown > 0
						? t(data.locale, 'otpResendCooldown', { seconds: resendCountdown })
						: t(data.locale, 'otpResendButton')}
				</button>

				<button type="button" class="link-btn" disabled={isBusy} onclick={handleChangeEmail}>
					{t(data.locale, 'otpChangeEmailButton')}
				</button>
			</div>
		{/if}

		<p class="consent-copy">
			{t(data.locale, 'loginConsentText')}<a class="consent-link" href={PRIVACY_POLICY_PATH}
				>{t(data.locale, 'privacyDisclaimer')}</a
			>{t(data.locale, 'andThe')}<a class="consent-link" href={TERMS_OF_SERVICE_PATH}
				>{t(data.locale, 'termsOfService')}</a
			>.
		</p>
	</div>
</section>

<style>
	.login-page {
		display: flex;
		align-items: center;
		justify-content: center;
		min-block-size: calc(100dvh - var(--site-header-height) - 72px);
		padding: var(--space-xl);
		box-sizing: border-box;
	}

	.login-box {
		display: flex;
		flex-direction: column;
		align-items: stretch;
		gap: var(--space-xl);
		inline-size: 100%;
		max-inline-size: 380px;
		padding: var(--space-xl);
		text-align: center;
	}

	.login-subtitle {
		color: var(--color-text-muted);
		font-size: var(--text-body-md);
		line-height: 1.5;
	}

	.login-error {
		inline-size: 100%;
		box-sizing: border-box;
		padding: var(--space-sm) var(--space-md);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-error);
		background-color: color-mix(in srgb, var(--color-error) 14%, var(--color-surface));
		color: var(--color-text);
		font-size: var(--text-body-sm);
	}

	.otp-form,
	.google-form {
		display: flex;
		flex-direction: column;
		gap: var(--space-md);
	}

	.text-field {
		box-sizing: border-box;
		inline-size: 100%;
		min-block-size: 46px;
		padding: var(--space-sm) var(--space-lg);
		border-radius: var(--radius-sm);
		border: 1px solid var(--color-outline);
		background-color: var(--color-surface-elevated);
		color: var(--color-text);
		font-size: var(--text-body-lg);
		outline: none;
		transition: border-color 150ms ease;
	}

	.text-field:focus {
		border-color: var(--color-primary);
	}

	.text-field:disabled {
		opacity: 0.6;
	}

	.otp-input {
		text-align: center;
		font-size: var(--text-title-lg);
		font-weight: 700;
		letter-spacing: 0.35em;
		font-variant-numeric: tabular-nums;
	}

	.primary-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--space-sm);
		min-block-size: 42px;
		padding: var(--space-sm) var(--space-xl);
		border-radius: var(--radius-full);
		border: none;
		background-color: var(--color-primary);
		color: var(--color-on-primary);
		font-size: var(--text-body-md);
		font-weight: 700;
		cursor: pointer;
		transition: background-color 150ms ease;
	}

	.primary-btn:hover:not(:disabled) {
		background-color: var(--color-primary-hover);
	}

	.primary-btn:disabled {
		opacity: 0.55;
		cursor: not-allowed;
	}

	.or-divider {
		display: flex;
		align-items: center;
		gap: var(--space-md);
	}

	.divider-line {
		flex: 1 1 auto;
		block-size: 1px;
		background-color: var(--color-border);
	}

	.divider-text {
		color: var(--color-text-muted);
		font-size: var(--text-body-sm);
	}

	.google-btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--space-sm);
		inline-size: 100%;
		min-block-size: 42px;
		padding: var(--space-sm) var(--space-xl);
		border-radius: var(--radius-full);
		border: 1px solid var(--color-outline);
		background-color: transparent;
		color: var(--color-primary);
		font-size: var(--text-body-md);
		font-weight: 600;
		cursor: pointer;
		transition:
			background-color 150ms ease,
			border-color 150ms ease;
	}

	.google-btn:hover:not(:disabled) {
		background-color: var(--color-surface);
		border-color: var(--color-primary);
	}

	.google-btn:disabled {
		opacity: 0.7;
		cursor: wait;
	}

	.google-icon {
		flex-shrink: 0;
	}

	.otp-actions {
		display: flex;
		flex-direction: column;
		align-items: stretch;
		gap: var(--space-sm);
	}

	.link-btn {
		inline-size: 100%;
		min-block-size: 40px;
		padding: var(--space-sm) var(--space-lg);
		border: 1px solid var(--color-outline);
		border-radius: var(--radius-full);
		background-color: var(--color-surface-elevated);
		color: var(--color-text);
		font-size: var(--text-body-md);
		font-weight: 600;
		cursor: pointer;
		transition:
			background-color 150ms ease,
			border-color 150ms ease;
	}

	.link-btn:hover:not(:disabled) {
		background-color: var(--color-secondary);
		border-color: var(--color-outline);
	}

	.link-btn:disabled {
		opacity: 0.55;
		color: var(--color-text-muted);
		cursor: not-allowed;
	}

	.btn-spinner {
		inline-size: 18px;
		block-size: 18px;
		border-radius: var(--radius-full);
		border: 2px solid var(--color-outline);
		border-block-start-color: var(--color-primary);
		animation: spin 700ms linear infinite;
		flex-shrink: 0;
	}

	.btn-spinner.is-on-primary {
		border-color: color-mix(in srgb, var(--color-on-primary) 30%, transparent);
		border-block-start-color: var(--color-on-primary);
	}

	@keyframes spin {
		to {
			transform: rotate(360deg);
		}
	}

	.consent-copy {
		padding-inline: var(--space-lg);
		color: var(--color-text-muted);
		font-size: var(--text-body-sm);
		line-height: 1.55;
	}

	.consent-link {
		color: var(--color-text);
		text-decoration: underline;
	}

	.consent-link:hover {
		color: var(--color-primary);
	}
</style>
