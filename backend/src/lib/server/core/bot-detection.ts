const BOT_USER_AGENT_PATTERN =
	/\b(bot|crawler|spider|slurp|mediapartners|adsbot|meta-externalagent|meta-externalfetcher|meta-webindexer|facebookexternalhit|whatsapp|telegrambot|discordbot|slackbot|linkedinbot|twitterbot|applebot|bytespider|gptbot|chatgpt-user|oai-searchbot|claudebot|anthropic-ai|perplexitybot|exasearchbot|amazonbot|semrushbot|ahrefsbot|petalbot|yandex|baiduspider|headlesschrome|puppeteer|playwright)\b|curl\/|wget\/|python-requests|httpx|aiohttp|go-http-client/i;

export function isBotUserAgent(userAgent: string | null): boolean {
	if (!userAgent || userAgent.trim().length === 0) {
		return true;
	}
	return BOT_USER_AGENT_PATTERN.test(userAgent);
}
