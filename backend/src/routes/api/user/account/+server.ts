import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';

const NO_STORE_HEADERS = { 'cache-control': 'private, no-store' };

export const DELETE: RequestHandler = async ({ locals }) => {
	if (!locals.user || !locals.supabase) {
		return json({ error: 'Unauthorized' }, { status: 401, headers: NO_STORE_HEADERS });
	}

	try {
		const userId = locals.user.id;
		await locals.supabase.storage
			.from('avatars')
			.remove([`${userId}/avatar.webp`, `${userId}/avatar.png`, `${userId}/avatar.jpg`])
			.catch(() => {});

		const { error } = await locals.supabase.rpc('delete_user_account');
		if (error) {
			return json({ error: 'Failed to delete account' }, { status: 500, headers: NO_STORE_HEADERS });
		}

		try {
			await locals.supabase.auth.signOut();
		} catch {
			// Ignore post-deletion signOut cleanup errors.
		}

		return json({ ok: true }, { headers: NO_STORE_HEADERS });
	} catch {
		return json({ error: 'Failed to delete account' }, { status: 500, headers: NO_STORE_HEADERS });
	}
};
