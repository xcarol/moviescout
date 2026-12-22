import { env } from '$env/dynamic/private';
import {
	TMDB_REQUEST_COOKIE_MAX_AGE_SECONDS,
	TMDB_REQUEST_COOKIE_NAME,
	TMDB_SESSION_COOKIE_MAX_AGE_SECONDS,
	TMDB_SESSION_COOKIE_NAME,
	TMDB_TIMEOUT_MS
} from '$lib/constants/app';
import {
	GRAVATAR_BASE_URL,
	TMDB_API_BASE_URL,
	TMDB_API_V4_BASE_URL,
	TMDB_AUTH_ACCESS_URL,
	tmdbImageUrl
} from '$lib/constants/urls';
import { TmdbConfigError, TmdbUpstreamError, type RawRecord } from '$lib/server/core/tmdb-client';
import type { TmdbConnectedAccount } from '$lib/types/import';
import type { Cookies } from '@sveltejs/kit';

export interface TmdbRequestCookiePayload {
	requestToken: string;
}

export interface TmdbSessionData {
	accessToken: string;
	v4AccountId: string;
	v3Id: number;
	sessionId: string;
	account: TmdbConnectedAccount;
}

const textEncoder = new TextEncoder();
const textDecoder = new TextDecoder();

function getTmdbReadToken(): string {
	const token = env.TMDB_API_RAT?.trim();
	if (!token) {
		throw new TmdbConfigError();
	}
	return token;
}

function toBase64Url(bytes: Uint8Array): string {
	let binary = '';
	for (let i = 0; i < bytes.length; i++) {
		binary += String.fromCharCode(bytes[i]);
	}
	return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

function fromBase64Url(encoded: string): Uint8Array<ArrayBuffer> {
	const base64 = encoded.replace(/-/g, '+').replace(/_/g, '/');
	const padded = base64 + '='.repeat((4 - (base64.length % 4)) % 4);
	const binary = atob(padded);
	const buffer = new ArrayBuffer(binary.length);
	const bytes = new Uint8Array(buffer);
	for (let i = 0; i < binary.length; i++) {
		bytes[i] = binary.charCodeAt(i);
	}
	return bytes;
}

async function deriveAesKey(userId: string): Promise<CryptoKey> {
	const secret = getTmdbReadToken();
	const hmacKey = await crypto.subtle.importKey(
		'raw',
		textEncoder.encode(secret),
		{ name: 'HMAC', hash: 'SHA-256' },
		false,
		['sign']
	);
	const keyMaterial = await crypto.subtle.sign(
		'HMAC',
		hmacKey,
		textEncoder.encode(`moviescout:tmdb-import:v1:${userId}`)
	);
	return crypto.subtle.importKey('raw', keyMaterial, { name: 'AES-GCM' }, false, [
		'encrypt',
		'decrypt'
	]);
}

async function encryptPayload(payload: object, userId: string): Promise<string> {
	const key = await deriveAesKey(userId);
	const iv = new Uint8Array(new ArrayBuffer(12));
	crypto.getRandomValues(iv);
	const plaintext = textEncoder.encode(JSON.stringify(payload));
	const encrypted = new Uint8Array(
		await crypto.subtle.encrypt({ name: 'AES-GCM', iv }, key, plaintext)
	);
	return `${toBase64Url(iv)}.${toBase64Url(encrypted)}`;
}

async function decryptPayload<T>(token: string | undefined, userId: string): Promise<T | null> {
	if (!token) return null;
	const parts = token.split('.');
	if (parts.length !== 2) return null;

	try {
		const [ivPart, dataPart] = parts;
		const iv = fromBase64Url(ivPart);
		const ciphertext = fromBase64Url(dataPart);
		if (iv.length !== 12 || ciphertext.length < 16) return null;

		const key = await deriveAesKey(userId);
		const decrypted = await crypto.subtle.decrypt({ name: 'AES-GCM', iv }, key, ciphertext);
		return JSON.parse(textDecoder.decode(decrypted)) as T;
	} catch {
		return null;
	}
}

function buildCookieOptions(maxAge: number, isSecure: boolean) {
	return {
		path: '/',
		httpOnly: true,
		sameSite: 'lax' as const,
		secure: isSecure,
		maxAge
	};
}

export async function setTmdbRequestCookie(
	cookies: Cookies,
	userId: string,
	requestToken: string,
	isSecure: boolean
): Promise<void> {
	const value = await encryptPayload(
		{ requestToken } satisfies TmdbRequestCookiePayload,
		userId
	);
	cookies.set(
		TMDB_REQUEST_COOKIE_NAME,
		value,
		buildCookieOptions(TMDB_REQUEST_COOKIE_MAX_AGE_SECONDS, isSecure)
	);
}

export async function readTmdbRequestCookie(
	cookies: Cookies,
	userId: string
): Promise<TmdbRequestCookiePayload | null> {
	const parsed = await decryptPayload<TmdbRequestCookiePayload>(
		cookies.get(TMDB_REQUEST_COOKIE_NAME),
		userId
	);
	if (!parsed || typeof parsed.requestToken !== 'string' || !parsed.requestToken.trim()) {
		return null;
	}
	return { requestToken: parsed.requestToken.trim() };
}

export function clearTmdbRequestCookie(cookies: Cookies): void {
	cookies.delete(TMDB_REQUEST_COOKIE_NAME, { path: '/' });
}

export async function setTmdbSessionCookie(
	cookies: Cookies,
	userId: string,
	session: TmdbSessionData,
	isSecure: boolean
): Promise<void> {
	const value = await encryptPayload(session, userId);
	cookies.set(
		TMDB_SESSION_COOKIE_NAME,
		value,
		buildCookieOptions(TMDB_SESSION_COOKIE_MAX_AGE_SECONDS, isSecure)
	);
}

export async function readTmdbSessionCookie(
	cookies: Cookies,
	userId: string
): Promise<TmdbSessionData | null> {
	const parsed = await decryptPayload<TmdbSessionData>(
		cookies.get(TMDB_SESSION_COOKIE_NAME),
		userId
	);
	if (
		!parsed ||
		typeof parsed.accessToken !== 'string' ||
		!parsed.accessToken ||
		typeof parsed.v4AccountId !== 'string' ||
		!parsed.v4AccountId ||
		typeof parsed.sessionId !== 'string' ||
		!parsed.sessionId ||
		!Number.isSafeInteger(parsed.v3Id) ||
		parsed.v3Id <= 0 ||
		!parsed.account
	) {
		return null;
	}
	return parsed;
}

export function clearTmdbSessionCookie(cookies: Cookies): void {
	cookies.delete(TMDB_SESSION_COOKIE_NAME, { path: '/' });
}

export async function createTmdbRequestToken(
	redirectTo: string
): Promise<{ requestToken: string; authUrl: string }> {
	const token = getTmdbReadToken();
	const response = await fetch(`${TMDB_API_V4_BASE_URL}/auth/request_token`, {
		method: 'POST',
		headers: {
			Authorization: `Bearer ${token}`,
			'Content-Type': 'application/json',
			Accept: 'application/json'
		},
		body: JSON.stringify({ redirect_to: redirectTo }),
		signal: AbortSignal.timeout(TMDB_TIMEOUT_MS)
	});

	if (!response.ok) {
		throw new TmdbUpstreamError(response.status, '/4/auth/request_token');
	}

	const data = (await response.json()) as RawRecord;
	const requestToken = typeof data.request_token === 'string' ? data.request_token.trim() : '';
	if (!requestToken) {
		throw new TmdbUpstreamError(502, '/4/auth/request_token');
	}

	return {
		requestToken,
		authUrl: `${TMDB_AUTH_ACCESS_URL}?request_token=${encodeURIComponent(requestToken)}`
	};
}

export async function exchangeTmdbTokens(requestToken: string): Promise<TmdbSessionData> {
	const token = getTmdbReadToken();

	const tokenRes = await fetch(`${TMDB_API_V4_BASE_URL}/auth/access_token`, {
		method: 'POST',
		headers: {
			Authorization: `Bearer ${token}`,
			'Content-Type': 'application/json',
			Accept: 'application/json'
		},
		body: JSON.stringify({ request_token: requestToken }),
		signal: AbortSignal.timeout(TMDB_TIMEOUT_MS)
	});

	if (!tokenRes.ok) {
		throw new TmdbUpstreamError(tokenRes.status, '/4/auth/access_token');
	}

	const tokenData = (await tokenRes.json()) as RawRecord;
	const accessToken = typeof tokenData.access_token === 'string' ? tokenData.access_token : '';
	const v4AccountId = typeof tokenData.account_id === 'string' ? tokenData.account_id : '';
	if (!accessToken || !v4AccountId) {
		throw new TmdbUpstreamError(502, '/4/auth/access_token');
	}

	const sessionRes = await fetch(`${TMDB_API_BASE_URL}/authentication/session/convert/4`, {
		method: 'POST',
		headers: {
			Authorization: `Bearer ${token}`,
			'Content-Type': 'application/json',
			Accept: 'application/json'
		},
		body: JSON.stringify({ access_token: accessToken }),
		signal: AbortSignal.timeout(TMDB_TIMEOUT_MS)
	});

	if (!sessionRes.ok) {
		throw new TmdbUpstreamError(sessionRes.status, '/3/authentication/session/convert/4');
	}

	const sessionData = (await sessionRes.json()) as RawRecord;
	const sessionId = typeof sessionData.session_id === 'string' ? sessionData.session_id : '';
	if (!sessionId) {
		throw new TmdbUpstreamError(502, '/3/authentication/session/convert/4');
	}

	const accountUrl = new URL(`${TMDB_API_BASE_URL}/account/${encodeURIComponent(v4AccountId)}`);
	accountUrl.searchParams.set('session_id', sessionId);
	const accountRes = await fetch(accountUrl, {
		headers: {
			Authorization: `Bearer ${token}`,
			Accept: 'application/json'
		},
		signal: AbortSignal.timeout(TMDB_TIMEOUT_MS)
	});

	if (!accountRes.ok) {
		throw new TmdbUpstreamError(accountRes.status, '/3/account');
	}

	const details = (await accountRes.json()) as RawRecord;
	const v3Id = Number(details.id ?? 0);
	if (!Number.isSafeInteger(v3Id) || v3Id <= 0) {
		throw new TmdbUpstreamError(502, '/3/account');
	}

	const username = typeof details.username === 'string' ? details.username.trim() : '';
	const rawName = typeof details.name === 'string' ? details.name.trim() : '';
	const avatarPath =
		typeof details.avatar?.tmdb?.avatar_path === 'string'
			? details.avatar.tmdb.avatar_path.trim()
			: '';
	const gravatarHash =
		typeof details.avatar?.gravatar?.hash === 'string'
			? details.avatar.gravatar.hash.trim()
			: '';

	let avatarUrl: string | null = null;
	if (avatarPath) {
		avatarUrl = tmdbImageUrl(avatarPath, 'w185');
	} else if (gravatarHash) {
		avatarUrl = `${GRAVATAR_BASE_URL}/${encodeURIComponent(gravatarHash)}?s=200&d=404`;
	}

	return {
		accessToken,
		v4AccountId,
		v3Id,
		sessionId,
		account: {
			username,
			name: rawName || username,
			avatarUrl
		}
	};
}

export async function revokeTmdbSession(session: TmdbSessionData): Promise<void> {
	let token = '';
	try {
		token = getTmdbReadToken();
	} catch {
		return;
	}

	await Promise.allSettled([
		fetch(`${TMDB_API_BASE_URL}/authentication/session`, {
			method: 'DELETE',
			headers: {
				Authorization: `Bearer ${token}`,
				'Content-Type': 'application/json',
				Accept: 'application/json'
			},
			body: JSON.stringify({ session_id: session.sessionId }),
			signal: AbortSignal.timeout(TMDB_TIMEOUT_MS)
		}),
		fetch(`${TMDB_API_V4_BASE_URL}/auth/access_token`, {
			method: 'DELETE',
			headers: {
				Authorization: `Bearer ${token}`,
				'Content-Type': 'application/json',
				Accept: 'application/json'
			},
			body: JSON.stringify({ access_token: session.accessToken }),
			signal: AbortSignal.timeout(TMDB_TIMEOUT_MS)
		})
	]);
}
