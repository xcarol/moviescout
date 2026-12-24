export function normalizeForSearch(value: string): string {
	return value
		.normalize('NFD')
		.replace(/[\u0300-\u036f]/g, '')
		.toLowerCase()
		.replace(/ß/g, 'ss')
		.replace(/ø/g, 'o')
		.replace(/ł/g, 'l')
		.replace(/đ/g, 'd')
		.replace(/ð/g, 'd')
		.replace(/æ/g, 'ae')
		.replace(/œ/g, 'oe')
		.replace(/ı/g, 'i')
		.replace(/þ/g, 'th');
}
