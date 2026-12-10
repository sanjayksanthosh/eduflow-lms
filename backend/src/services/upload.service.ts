import fs from 'fs';
import path from 'path';
import crypto from 'crypto';
import { env } from '../config/env';
import { uploadFile, isCloudinaryConfigured } from './cloudinary.service';

// Vercel's task directory is read-only. Local uploads are non-persistent there,
// so use /tmp when running as a serverless function. Production uploads should
// use Cloudinary when configured.
export const UPLOAD_DIR = process.env.VERCEL
  ? path.join('/tmp', 'uploads')
  : path.join(process.cwd(), 'uploads');

try {
  fs.mkdirSync(UPLOAD_DIR, { recursive: true });
} catch (error) {
  console.warn(`Unable to create upload directory at ${UPLOAD_DIR}:`, error);
}

const ephemeralStorage =
  env.isProduction && Boolean(process.env.VERCEL) && !isCloudinaryConfigured();

if (ephemeralStorage) {
  console.warn(
    '[uploads] Cloudinary is not configured. Files written on Vercel are stored in /tmp ' +
      'and disappear on the next cold start or deployment. Set CLOUDINARY_* for durable uploads.'
  );
}

const getExtension = (mimetype: string, originalName = ''): string => {
  const map: Record<string, string> = {
    'image/jpeg': 'jpg',
    'image/jpg': 'jpg',
    'image/png': 'png',
    'image/webp': 'webp',
    'image/gif': 'gif',
    'image/heic': 'heic',
    'image/heif': 'heif',
    'image/bmp': 'bmp',
    'image/svg+xml': 'svg',
    'application/pdf': 'pdf',
    'application/zip': 'zip',
    'application/x-zip-compressed': 'zip',
    'application/x-rar-compressed': 'rar',
    'application/vnd.rar': 'rar',
    'application/x-7z-compressed': '7z',
    'application/msword': 'doc',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document': 'docx',
    'application/vnd.ms-excel': 'xls',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet': 'xlsx',
    'application/vnd.ms-powerpoint': 'ppt',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation': 'pptx',
    'text/plain': 'txt',
    'text/csv': 'csv',
    'video/mp4': 'mp4',
    'video/quicktime': 'mov',
    'video/x-msvideo': 'avi',
    'video/x-matroska': 'mkv',
    'video/webm': 'webm',
    'audio/mpeg': 'mp3',
    'audio/wav': 'wav',
    'audio/mp4': 'm4a',
    'audio/aac': 'aac',
    'audio/ogg': 'ogg',
  };
  if (map[mimetype]) return map[mimetype];
  const fromName =
    originalName
      .split('.')
      .pop()
      ?.toLowerCase()
      .replace(/[^a-z0-9]/g, '') ?? '';
  return fromName || 'bin';
};

// Folder names are supplied by backend code, never directly by clients, but
// sanitize anyway so a future caller cannot escape UPLOAD_DIR.
const safeFolder = (folder: string): string => folder.replace(/[^a-zA-Z0-9_-]/g, '') || 'files';

/**
 * Handles an uploaded buffer. Uses Cloudinary when configured; otherwise
 * persists the file locally under ./uploads (served by express static).
 */
export const storeUpload = async (
  file: { buffer: Buffer; originalname: string; mimetype: string },
  folder: string
) => {
  const targetFolder = safeFolder(folder);
  const filename = `${targetFolder}-${crypto.randomBytes(8).toString('hex')}.${getExtension(file.mimetype, file.originalname)}`;

  if (isCloudinaryConfigured()) {
    const uploaded = await uploadFile(file.buffer, {
      folder: targetFolder,
      resourceType: file.mimetype.startsWith('video')
        ? 'video'
        : file.mimetype.startsWith('image')
          ? 'image'
          : 'raw',
    });
    return {
      url: uploaded.secureUrl,
      name: file.originalname,
      contentType: file.mimetype,
      size: file.buffer.length,
    };
  }

  const subDir = path.join(UPLOAD_DIR, targetFolder);
  await fs.promises.mkdir(subDir, { recursive: true });
  const filePath = path.join(subDir, filename);
  await fs.promises.writeFile(filePath, file.buffer);
  return {
    url: `/uploads/${targetFolder}/${filename}`,
    name: file.originalname,
    contentType: file.mimetype,
    size: file.buffer.length,
  };
};
