const MAX_AVATAR_BYTES = 204800;
const ATTEMPTS: Array<{ size: number; quality: number; type: 'image/webp' | 'image/jpeg' }> = [
	{ size: 256, quality: 0.82, type: 'image/webp' },
	{ size: 256, quality: 0.65, type: 'image/webp' },
	{ size: 192, quality: 0.72, type: 'image/webp' },
	{ size: 256, quality: 0.8, type: 'image/jpeg' }
];

function canvasToBlob(canvas: HTMLCanvasElement, type: string, quality: number): Promise<Blob | null> {
	return new Promise((resolve) => canvas.toBlob(resolve, type, quality));
}

export async function processAvatarFile(file: File): Promise<Blob | null> {
	const bitmap = await createImageBitmap(file);
	try {
		const cropSize = Math.min(bitmap.width, bitmap.height);
		const sx = (bitmap.width - cropSize) / 2;
		const sy = (bitmap.height - cropSize) / 2;

		for (const attempt of ATTEMPTS) {
			const canvas = document.createElement('canvas');
			canvas.width = attempt.size;
			canvas.height = attempt.size;
			const ctx = canvas.getContext('2d');
			if (!ctx) return null;

			// Drawing onto a canvas strips EXIF/GPS metadata and normalizes to a square avatar.
			ctx.drawImage(bitmap, sx, sy, cropSize, cropSize, 0, 0, attempt.size, attempt.size);
			const blob = await canvasToBlob(canvas, attempt.type, attempt.quality);
			if (blob && blob.size > 0 && blob.size <= MAX_AVATAR_BYTES) {
				return blob;
			}
		}
		return null;
	} finally {
		bitmap.close();
	}
}
