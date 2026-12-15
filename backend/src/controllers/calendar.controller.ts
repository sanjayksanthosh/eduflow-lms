import { Request, Response } from 'express';
import { asyncHandler } from '../utils/asyncHandler';
import { prisma } from '../config/prisma';
import { getSettings } from '../services/settings.service';

export const getCalendar = asyncHandler(async (req: Request, res: Response) => {
  const settings = await getSettings() as any;
  const role = req.user!.role;
  const userId = req.user!.id;

  // announcements visible to this user
  const visibility: any[] = [{ isActive: true }];
  if (role === 'STUDENT') {
    const student = await prisma.student.findUnique({ where: { userId } });
    visibility.push({ OR: [{ target: 'ALL' }, { target: 'BATCH', batchId: student?.batchId }, { target: 'STUDENT', studentId: userId }] });
  } else if (role === 'MENTOR') {
    visibility.push({ OR: [{ target: 'ALL' }, { authorId: userId }] });
  }
  // ADMIN sees all

  const announcements = await prisma.announcement.findMany({
    where: { AND: visibility },
    orderBy: [{ scheduledAt: 'asc' }, { publishedAt: 'asc' }, { createdAt: 'desc' }],
    select: { id: true, title: true, content: true, target: true, scheduledAt: true, publishedAt: true, createdAt: true, batch: { select: { name: true } } },
    take: 200,
  });

  res.json({
    success: true,
    data: {
      academicYear: settings?.academicYear ?? '',
      semester: settings?.semester ?? '',
      instituteName: settings?.instituteName ?? '',
      holidays: Array.isArray(settings?.holidays) ? settings.holidays : [],
      announcements,
    },
  });
});
