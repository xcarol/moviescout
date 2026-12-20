import type { SupportedLocale } from '$lib/i18n';
import type { DiscoveryOptions } from '$lib/types/tmdb';
import type { AuthUser, UserProfile } from '$lib/types/user';
import type { SupabaseClient } from '@supabase/supabase-js';

declare global {
	namespace App {
		interface Locals {
			supabase: SupabaseClient | null;
			user: AuthUser | null;
			profile: UserProfile | null;
			locale: SupportedLocale;
			region: string;
			detectedRegion: string;
			hasManualRegion: boolean;
			providerIds: number[];
			discoverPrefs: DiscoveryOptions | null;
			showCommunityTab: boolean;
			hasCustomPrefs: boolean;
		}
	}
}

export {};
