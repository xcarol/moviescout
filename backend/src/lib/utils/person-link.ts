export interface PersonLinkContext {
	title: string;
	role?: string;
	department?: string;
	isCrew?: boolean;
}

export function buildPersonHref(personId: number, ctx?: PersonLinkContext): string {
	const base = `/person/${personId}`;
	if (!ctx?.title) return base;

	const params = new URLSearchParams();
	params.set('in', ctx.title);
	if (ctx.role) params.set('role', ctx.role);
	if (ctx.isCrew) {
		params.set('crew', '1');
		if (ctx.department) params.set('dept', ctx.department);
	}
	return `${base}?${params.toString()}`;
}
