import { prisma } from '../config/prisma';
import { ApiError } from '../utils/ApiError';

export const createProjectSubmission = async (studentUserId: string, data: {
  title: string;
  description?: string;
  projectUrl?: string;
  fileUrl?: string;
  fileName?: string;
  fileType?: string;
  courseId?: string;
  batchId?: string;
}) => {
  if (!data.title?.trim()) throw new ApiError(400, 'Title is required');
  if (!data.projectUrl && !data.fileUrl) throw new ApiError(400, 'Provide a project link or upload a file');
  return prisma.projectSubmission.create({
    data: {
      studentId: studentUserId,
      title: data.title.trim(),
      description: data.description?.trim() || null,
      projectUrl: data.projectUrl?.trim() || null,
      fileUrl: data.fileUrl || null,
      fileName: data.fileName || null,
      fileType: data.fileType || null,
      courseId: data.courseId || null,
      batchId: data.batchId || null,
      status: 'SUBMITTED',
    },
  });
};

export const listMyProjectSubmissions = async (studentUserId: string) => {
  return prisma.projectSubmission.findMany({
    where: { studentId: studentUserId },
    orderBy: { submittedAt: 'desc' },
  });
};

export const listProjectSubmissionsForMentor = async (mentorUserId: string) => {
  // show submissions for batches/courses mentor teaches, or all if none linked (simple)
  const mentor = await prisma.mentor.findUnique({ where: { userId: mentorUserId } });
  const batches = mentor ? await prisma.batch.findMany({ where: { mentorId: mentor.id }, select: { id: true, courseId: true } }) : [];
  const batchIds = batches.map(b => b.id);
  const courseIds = batches.map(b => b.courseId);
  return prisma.projectSubmission.findMany({
    where: batchIds.length || courseIds.length ? { OR: [{ batchId: { in: batchIds } }, { courseId: { in: courseIds } }, { mentorId: mentorUserId }] } : {},
    orderBy: { submittedAt: 'desc' },
    include: { student: { select: { id: true, email: true, firstName: true, lastName: true } }, course: { select: { id: true, title: true } }, batch: { select: { id: true, name: true } } },
  });
};

export const reviewProjectSubmission = async (mentorUserId: string, id: string, data: { status?: string; feedback?: string }) => {
  const sub = await prisma.projectSubmission.findUnique({ where: { id } });
  if (!sub) throw new ApiError(404, 'Submission not found');
  const status = data.status && ['SUBMITTED', 'REVIEWED', 'APPROVED', 'REJECTED'].includes(data.status) ? data.status : sub.status;
  return prisma.projectSubmission.update({
    where: { id },
    data: { status, feedback: data.feedback?.trim() || sub.feedback, mentorId: mentorUserId, reviewedAt: new Date() },
  });
};
