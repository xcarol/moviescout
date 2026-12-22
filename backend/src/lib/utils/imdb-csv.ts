import type { ImdbParsedCsv, ImdbParsedRow } from '$lib/types/import';

const IMDB_ID_RE = /^tt\d+$/i;
const DATE_ONLY_RE = /^(\d{4})-(\d{2})-(\d{2})$/;

function decodeCsvBytes(buffer: ArrayBuffer): string {
	const bytes = new Uint8Array(buffer);
	try {
		const utf8 = new TextDecoder('utf-8', { fatal: true }).decode(bytes);
		return utf8.replace(/^\uFEFF/, '');
	} catch {
		try {
			return new TextDecoder('windows-1252').decode(bytes).replace(/^\uFEFF/, '');
		} catch {
			return new TextDecoder('iso-8859-1').decode(bytes).replace(/^\uFEFF/, '');
		}
	}
}

export function parseCsvRecords(input: string): string[][] {
	const records: string[][] = [];
	let currentRow: string[] = [];
	let currentField = '';
	let inQuotes = false;

	const normalized = input.replace(/\r\n/g, '\n').replace(/\r/g, '\n');

	for (let i = 0; i < normalized.length; i++) {
		const ch = normalized[i];

		if (inQuotes) {
			if (ch === '"') {
				if (normalized[i + 1] === '"') {
					currentField += '"';
					i++;
				} else {
					inQuotes = false;
				}
			} else {
				currentField += ch;
			}
			continue;
		}

		if (ch === '"') {
			inQuotes = true;
		} else if (ch === ',') {
			currentRow.push(currentField);
			currentField = '';
		} else if (ch === '\n') {
			currentRow.push(currentField);
			records.push(currentRow);
			currentRow = [];
			currentField = '';
		} else {
			currentField += ch;
		}
	}

	if (currentField.length > 0 || currentRow.length > 0) {
		currentRow.push(currentField);
		records.push(currentRow);
	}

	return records.filter((row) => !(row.length === 1 && row[0].trim() === ''));
}

export function normalizeImdbRatedDate(raw: string | undefined): string | null {
	if (!raw) return null;
	const trimmed = raw.trim();
	if (!trimmed) return null;

	const match = DATE_ONLY_RE.exec(trimmed);
	if (match) {
		const year = Number(match[1]);
		const month = Number(match[2]);
		const day = Number(match[3]);
		if (year < 1900 || month < 1 || month > 12 || day < 1 || day > 31) {
			return null;
		}
		const date = new Date(Date.UTC(year, month - 1, day, 12, 0, 0));
		if (
			Number.isNaN(date.getTime()) ||
			date.getUTCFullYear() !== year ||
			date.getUTCMonth() !== month - 1 ||
			date.getUTCDate() !== day
		) {
			return null;
		}
		return date.toISOString();
	}

	const parsed = new Date(trimmed);
	if (Number.isNaN(parsed.getTime()) || parsed.getUTCFullYear() < 1900) {
		return null;
	}
	return parsed.toISOString();
}

export function parseImdbCsvText(rawText: string): ImdbParsedCsv {
	const cleaned = rawText.replace(/^\uFEFF/, '');
	const records = parseCsvRecords(cleaned);
	if (records.length < 2) {
		return { rows: [], isRateList: false };
	}

	const headers = records[0].map((header) => header.trim().toLowerCase());
	const constIdx = headers.indexOf('const');
	const titleIdx = headers.indexOf('title');
	const ratingIdx = headers.indexOf('your rating');
	const dateRatedIdx = headers.indexOf('date rated');

	if (constIdx === -1 || titleIdx === -1) {
		return { rows: [], isRateList: false };
	}

	const rows: ImdbParsedRow[] = [];
	let ratedRowCount = 0;

	for (let i = 1; i < records.length; i++) {
		const row = records[i];
		if (row.length <= constIdx || row.length <= titleIdx) continue;

		const imdbId = row[constIdx]?.trim() ?? '';
		if (!IMDB_ID_RE.test(imdbId)) continue;

		const title = row[titleIdx]?.trim() ?? '';
		let rating: number | null = null;
		if (ratingIdx !== -1 && row.length > ratingIdx) {
			const rawRating = row[ratingIdx]?.trim() ?? '';
			if (rawRating !== '') {
				const parsedRating = Number.parseFloat(rawRating);
				if (Number.isFinite(parsedRating) && parsedRating > 0 && parsedRating <= 10) {
					rating = parsedRating;
					ratedRowCount++;
				}
			}
		}

		const ratedDate =
			dateRatedIdx !== -1 && row.length > dateRatedIdx
				? normalizeImdbRatedDate(row[dateRatedIdx])
				: null;

		rows.push({
			imdbId,
			title,
			rating,
			ratedDate
		});
	}

	const isRateList = ratingIdx !== -1 && rows.length > 0 && ratedRowCount === rows.length;

	return { rows, isRateList };
}

export async function parseImdbCsvBuffer(buffer: ArrayBuffer): Promise<ImdbParsedCsv> {
	return parseImdbCsvText(decodeCsvBytes(buffer));
}
