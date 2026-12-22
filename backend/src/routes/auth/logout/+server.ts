import { json, redirect } from '@sveltejs/kit';
import type { RequestHandler } from './$types';

export const POST: RequestHandler = async ({ request, locals }) => {
	if (locals.supabase) {
		try {
			await locals.supabase.auth.signOut({ scope: 'local' });
		} catch {
			// Ignore signOut errors when clearing cookies.
		}
	}

	if (request.headers.get('accept')?.includes('application/json')) {
		return json(
			{ ok: true },
			{
				headers: {
					'cache-control': 'private, no-store'
				}
			}
		);
	}

	redirect(303, '/');
};
