import multer from 'multer';
import { ApiError } from '../utils/ApiError';

const storage = multer.memoryStorage();

const limits = {
  fileSize: 50 * 1024 * 1024, // 50 MB
};

const ALLOWED_EXT =
  /\.(jpe?g|png|webp|gif|heic|heif|bmp|svg|pdf|txt|csv|doc|docx|xls|xlsx|ppt|pptx|zip|rar|7z|mp4|mov|avi|mkv|webm|mp3|wav|m4a|aac|ogg)$/i;

const isAllowedUpload = (file: Express.Multer.File) => {
  const mime = (file.mimetype || '').toLowerCase();
  const name = file.originalname || '';
  if (/^(image|video|audio)\//.test(mime)) return true;
  if (/^text\//.test(mime)) return true;
  if (mime === 'application/pdf') return true;
  if (
    mime === 'application/zip' ||
    mime === 'application/x-zip-compressed' ||
    mime === 'application/x-rar-compressed' ||
    mime === 'application/vnd.rar' ||
    mime === 'application/x-7z-compressed'
  )
    return true;
  if (
    mime === 'application/msword' ||
    mime === 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
  )
    return true;
  if (
    mime === 'application/vnd.ms-excel' ||
    mime === 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
  )
    return true;
  if (
    mime === 'application/vnd.ms-powerpoint' ||
    mime === 'application/vnd.openxmlformats-officedocument.presentationml.presentation'
  )
    return true;
  if (mime === 'application/octet-stream' && ALLOWED_EXT.test(name)) return true; // some browsers/clients send generic mime
  if (ALLOWED_EXT.test(name)) return true;
  return false;
};

const fileFilter = (
  _req: Express.Request,
  file: Express.Multer.File,
  cb: multer.FileFilterCallback
) => {
  if (!isAllowedUpload(file)) {
    cb(new ApiError(400, `File type '${file.mimetype}' is not allowed.`));
    return;
  }
  cb(null, true);
};

export const upload = multer({ storage, limits, fileFilter });

// Assignment attachments previously accepted any MIME type. Reuse the same
// allowlist so an authenticated user cannot upload executables or HTML.
export const uploadAny = multer({
  storage,
  limits,
  fileFilter,
});

export const uploadImage = multer({
  storage,
  limits: { fileSize: 5 * 1024 * 1024 },
  fileFilter: (_req, file, cb) => {
    if (!/^image\/(jpeg|png|webp|gif)$/.test(file.mimetype)) {
      cb(new ApiError(400, 'Only JPEG, PNG, WEBP or GIF images are allowed.'));
      return;
    }
    cb(null, true);
  },
});

export const uploadVideo = multer({
  storage,
  limits: { fileSize: 200 * 1024 * 1024 },
  fileFilter: (_req, file, cb) => {
    if (!/^video\/mp4$/.test(file.mimetype)) {
      cb(new ApiError(400, 'Only MP4 videos are allowed.'));
      return;
    }
    cb(null, true);
  },
});
