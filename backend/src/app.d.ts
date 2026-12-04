import type { SupportedLocale } from '$lib/i18n';
import type { DiscoveryOptions } from '$lib/types/tmdb';

declare global {
	namespace App {
		interface Locals {
			locale: SupportedLocale;
			region: string;
			providerIds: number[];
			discoverPrefs: DiscoveryOptions | null;
			hasCustomPrefs: boolean;
		}
	}
}

export {};
