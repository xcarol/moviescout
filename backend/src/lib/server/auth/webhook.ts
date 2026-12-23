const DEFAULT_TOLERANCE_SECONDS = 300;
const textEncoder = new TextEncoder();

function decodeBase64(encoded: string): Uint8Array<ArrayBuffer> {
	const binary = atob(encoded);
	const bytes = new Uint8Array(new ArrayBuffer(binary.length));
	for (let i = 0; i < binary.length; i += 1) {
		bytes[i] = binary.charCodeAt(i);
	}
	return bytes;
}

function decodeWebhookSecret(rawSecret: string): Uint8Array<ArrayBuffer> {
	const cleaned = rawSecret.trim().replace(/^v1,/, '').replace(/^whsec_/, '');
	return decodeBase64(cleaned);
}

function timingSafeEqualBytes(a: Uint8Array, b: Uint8Array): boolean {
	if (a.length !== b.length) return false;
	let diff = 0;
	for (let i = 0; i < a.length; i += 1) {
		diff |= a[i] ^ b[i];
	}
	return diff === 0;
}

export async function verifyStandardWebhookSignature({
	rawBody,
	headers,
	secret,
	toleranceSeconds = DEFAULT_TOLERANCE_SECONDS
}: {
	rawBody: string;
	headers: Headers;
	secret: string;
	toleranceSeconds?: number;
}): Promise<boolean> {
	const msgId = headers.get('webhook-id')?.trim();
	const msgTimestamp = headers.get('webhook-timestamp')?.trim();
	const msgSignature = headers.get('webhook-signature')?.trim();

	if (!msgId || !msgTimestamp || !msgSignature || !secret.trim()) {
		return false;
	}

	const timestampSeconds = Number.parseInt(msgTimestamp, 10);
	if (!Number.isFinite(timestampSeconds) || String(timestampSeconds) !== msgTimestamp) {
		return false;
	}

	const nowSeconds = Math.floor(Date.now() / 1000);
	if (Math.abs(nowSeconds - timestampSeconds) > toleranceSeconds) {
		return false;
	}

	let keyBytes: Uint8Array<ArrayBuffer>;
	try {
		keyBytes = decodeWebhookSecret(secret);
	} catch {
		return false;
	}
	if (keyBytes.length === 0) return false;

	const cryptoKey = await crypto.subtle.importKey(
		'raw',
		keyBytes,
		{ name: 'HMAC', hash: 'SHA-256' },
		false,
		['sign']
	);
	const signedPayload = textEncoder.encode(`${msgId}.${msgTimestamp}.${rawBody}`);
	const expectedBuffer = await crypto.subtle.sign('HMAC', cryptoKey, signedPayload);
	const expectedBytes = new Uint8Array(expectedBuffer);

	// Supabase may include multiple space-separated signatures during secret rotation.
	const candidates = msgSignature.split(/\s+/);
	for (const candidate of candidates) {
		const [version, encoded] = candidate.split(',', 2);
		if (version !== 'v1' || !encoded) continue;
		let receivedBytes: Uint8Array;
		try {
			receivedBytes = decodeBase64(encoded);
		} catch {
			continue;
		}
		if (timingSafeEqualBytes(expectedBytes, receivedBytes)) {
			return true;
		}
	}

	return false;
}
