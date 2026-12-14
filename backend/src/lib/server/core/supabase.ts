import { env } from '$env/dynamic/public';
import { createServerClient } from '@supabase/ssr';
import type { Cookies } from '@sveltejs/kit';
import type { SupabaseClient } from '@supabase/supabase-js';

export function isSupabaseConfigured(): boolean {
	return Boolean(env.PUBLIC_SUPABASE_URL?.trim() && env.PUBLIC_SUPABASE_ANON_KEY?.trim());
}

export function createSupabaseServerClient(cookies: Cookies): SupabaseClient | null {
	const supabaseUrl = env.PUBLIC_SUPABASE_URL?.trim();
	const supabaseAnonKey = env.PUBLIC_SUPABASE_ANON_KEY?.trim();

	if (!supabaseUrl || !supabaseAnonKey) {
		return null;
	}

	return createServerClient(supabaseUrl, supabaseAnonKey, {
		cookies: {
			getAll: () => cookies.getAll(),
			setAll: (cookiesToSet) => {
				for (const { name, value, options } of cookiesToSet) {
					try {
						cookies.set(name, value, { ...options, path: '/' });
					} catch {
						// Ignore cookie writes attempted after response headers have already been flushed.
					}
				}
			}
		}
	});
}
