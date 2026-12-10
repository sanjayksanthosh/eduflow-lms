import { Prisma } from '@prisma/client';
import { prisma } from '../config/prisma';
import { ApiError } from '../utils/ApiError';
import { getPagination, buildSearchFilter } from '../utils/pagination';

export const batchList = async (query: Record<string, unknown>) => {
  const { page, limit, skip, sortOrder } = getPagination(query);
  const search = (query.search as string) ?? undefined;
  const status = (query.status as string) ?? undefined;
  const mentorId = (query.mentorId as string) ?? undefined;
  const courseId = (query.courseId as string) ?? undefined;

  const orFilter = buildSearchFilter(search, ['name', 'code', 'description']);

  const courseFilter: Prisma.BatchWhereInput | undefined = courseId
    ? { OR: [{ courseId }, { courseIds: { has: courseId } }] }
    : undefined;

  const where: Prisma.BatchWhereInput = {
    status: status ?? undefined,
    mentorId: mentorId ?? undefined,
    ...(courseFilter ?? {}),
    ...(orFilter ? { AND: [...(courseFilter ? [courseFilter] : []), { OR: orFilter }] } : {}),
  };

  const [total, batches] = await Promise.all([
    prisma.batch.count({ where }),
    prisma.batch.findMany({
      where,
      skip,
      take: limit,
      orderBy: { createdAt: sortOrder },
      include: {
        course: { select: { id: true, title: true, code: true, color: true } },
        mentor: {
          select: { id: true, user: { select: { firstName: true, lastName: true, email: true } } },
        },
        _count: { select: { students: true, assignments: true } },
      },
    }),
  ]);

  const courseIds = [...new Set(batches.flatMap((b) => batchCourseIds(b)))];
  const courses = courseIds.length
    ? await prisma.course.findMany({
        where: { id: { in: courseIds } },
        select: { id: true, title: true, code: true, color: true },
      })
    : [];
  const byId = new Map(courses.map((c) => [c.id, c]));
  const data = batches.map((b) => {
    const ids = batchCourseIds(b);
    return { ...b, courseIds: ids, courses: ids.map((id) => byId.get(id)).filter(Boolean) };
  });

  return { data, meta: { page, limit, total, totalPages: Math.ceil(total / limit) || 1 } };
};

const toDate = (value: unknown) => {
  if (value === null || value === undefined || value === '') return null;
  const date = new Date(value as string);
  if (Number.isNaN(date.getTime())) throw ApiError.badRequest('Enter a valid date.');
  return date;
};

const generateBatchCode = async (course: { code: string }) => {
  const prefix = (course.code || 'BATCH')
    .replace(/[^a-zA-Z0-9]/g, '')
    .toUpperCase()
    .slice(0, 6);
  for (let attempt = 0; attempt < 10; attempt += 1) {
    const suffix = Math.random().toString(36).slice(2, 6).toUpperCase();
    const code = `${prefix}-${suffix}`;
    const existing = await prisma.batch.findUnique({ where: { code } });
    if (!existing) return code;
  }
  return `${prefix}-${Date.now().toString(36).toUpperCase()}`;
};

const batchCourseIds = (batch: { courseId: string; courseIds?: string[] | null }) => {
  const ids = Array.isArray(batch.courseIds) ? batch.courseIds.filter(Boolean) : [];
  return [...new Set([batch.courseId, ...ids])].filter(Boolean);
};

const syncBatchEnrollments = async (studentId: string, batchId: string, courseIds: string[]) => {
  const desired = [...new Set(courseIds.filter(Boolean))];
  const existing = await prisma.courseEnrollment.findMany({
    where: { studentId, batchId },
    select: { id: true, courseId: true },
  });
  const keep = new Set(desired);
  const toDelete = existing.filter((e) => !keep.has(e.courseId)).map((e) => e.id);
  if (toDelete.length > 0)
    await prisma.courseEnrollment.deleteMany({ where: { id: { in: toDelete } } });
  for (const courseId of desired) {
    const match = existing.find((e) => e.courseId === courseId);
    if (!match) {
      try {
        await prisma.courseEnrollment.create({ data: { studentId, courseId, batchId } });
      } catch {
        // ignore unique-race; enrollment already exists
      }
    }
  }
};

const resolveCourseIds = async (input: Record<string, unknown>) => {
  const raw = Array.isArray(input.courseIds)
    ? (input.courseIds as unknown[]).map(String).filter(Boolean)
    : [];
  const primary = input.courseId ? String(input.courseId) : '';
  const courseIds = [...new Set([...(primary ? [primary] : []), ...raw])];
  if (courseIds.length === 0) throw ApiError.badRequest('Select at least one course.');
  const courses = await prisma.course.findMany({
    where: { id: { in: courseIds } },
    select: { id: true, code: true },
  });
  if (courses.length !== courseIds.length)
    throw ApiError.notFound('One or more courses not found.');
  const primaryCourseId = primary && courseIds.includes(primary) ? primary : courseIds[0];
  const primaryCourse = courses.find((c) => c.id === primaryCourseId) ?? courses[0];
  return { courseIds, primaryCourseId, primaryCourse };
};

export const createBatch = async (input: Record<string, unknown>) => {
  const { courseIds, primaryCourseId, primaryCourse } = await resolveCourseIds(input);

  let code = (input.code as string)?.trim();
  if (code) {
    const existing = await prisma.batch.findUnique({ where: { code } });
    if (existing) throw ApiError.conflict('A batch with this code already exists.');
  } else {
    code = await generateBatchCode(primaryCourse);
  }

  if (input.mentorId) {
    const mentor = await prisma.mentor.findUnique({ where: { id: input.mentorId as string } });
    if (!mentor) throw ApiError.notFound('Mentor not found.');
  }

  return prisma.batch.create({
    data: {
      name: input.name as string,
      code,
      courseId: primaryCourseId,
      courseIds,
      mentorId: (input.mentorId as string) ?? null,
      startDate: toDate(input.startDate) ?? undefined,
      endDate: toDate(input.endDate) ?? undefined,
      capacity: (input.capacity as number) ?? 30,
      status: (input.status as string) ?? 'ACTIVE',
      description: (input.description as string) ?? undefined,
      classDays: Array.isArray(input.classDays)
        ? [...new Set((input.classDays as unknown[]).map(Number))].sort()
        : [],
      classTime: (input.classTime as string) || undefined,
    },
    include: { course: true, mentor: { include: { user: true } } },
  });
};

export const getBatch = async (batchId: string) => {
  const batch = await prisma.batch.findUnique({
    where: { id: batchId },
    include: {
      course: { include: { modules: { include: { lessons: true }, orderBy: { order: 'asc' } } } },
      mentor: { include: { user: true } },
      students: { include: { user: true } },
    },
  });
  if (!batch) throw ApiError.notFound('Batch not found.');
  const ids = batchCourseIds(batch);
  const courses = ids.length
    ? await prisma.course.findMany({
        where: { id: { in: ids } },
        select: { id: true, title: true, code: true, color: true, thumbnail: true },
      })
    : [];

  const attendance = await prisma.attendance.findMany({
    where: { batchId },
    select: { status: true },
  });

  const summary = attendance.reduce<Record<string, number>>((acc, a) => {
    acc[a.status] = (acc[a.status] ?? 0) + 1;
    return acc;
  }, {});

  const submissions = await prisma.assignmentSubmission.findMany({
    where: { assignment: { batchId } },
    select: { marks: true },
  });

  const graded = submissions.filter((s) => s.marks != null);

  return {
    ...batch,
    courseIds: ids,
    courses,
    analytics: {
      totalStudents: batch.students.length,
      capacity: batch.capacity,
      occupancyPercent:
        batch.capacity === 0 ? 0 : Math.round((batch.students.length / batch.capacity) * 100),
      attendance: summary,
      attendancePercent: attendance.length
        ? Math.round(
            (((summary['PRESENT'] ?? 0) + (summary['LATE'] ?? 0)) / attendance.length) * 100
          )
        : 0,
      averageMarks: graded.length
        ? Math.round(graded.reduce((a, s) => a + (s.marks ?? 0), 0) / graded.length)
        : 0,
    },
  };
};

export const updateBatch = async (batchId: string, input: Record<string, unknown>) => {
  const batch = await prisma.batch.findUnique({ where: { id: batchId } });
  if (!batch) throw ApiError.notFound('Batch not found.');

  let nextCourseIds: string[] | undefined;
  let nextPrimaryCourseId: string | undefined;
  if (input.courseIds !== undefined || input.courseId !== undefined) {
    const resolved = await resolveCourseIds({
      courseId: input.courseId ?? batch.courseId,
      courseIds:
        input.courseIds ??
        (batch.courseIds && batch.courseIds.length ? batch.courseIds : [batch.courseId]),
    });
    nextCourseIds = resolved.courseIds;
    nextPrimaryCourseId = resolved.primaryCourseId;
  }

  if (input.mentorId) {
    const mentor = await prisma.mentor.findUnique({ where: { id: input.mentorId as string } });
    if (!mentor) throw ApiError.notFound('Mentor not found.');
  }

  if (input.code && input.code !== batch.code) {
    const existing = await prisma.batch.findUnique({ where: { code: input.code as string } });
    if (existing) throw ApiError.conflict('A batch with this code already exists.');
  }

  const startDate = Object.prototype.hasOwnProperty.call(input, 'startDate')
    ? toDate(input.startDate)
    : batch.startDate;
  const endDate = Object.prototype.hasOwnProperty.call(input, 'endDate')
    ? toDate(input.endDate)
    : batch.endDate;
  if (startDate && endDate && startDate > endDate) {
    throw ApiError.badRequest('End date must be after the start date.');
  }

  const capacity = (input.capacity as number | undefined) ?? batch.capacity;
  const currentStudents = await prisma.student.count({ where: { batchId } });
  if (currentStudents > capacity) {
    throw ApiError.badRequest(
      'Capacity cannot be lower than the number of students in this batch.'
    );
  }

  const updated = await prisma.batch.update({
    where: { id: batchId },
    data: {
      name: input.name as string | undefined,
      code: input.code as string | undefined,
      courseId: nextPrimaryCourseId,
      courseIds: nextCourseIds,
      mentorId: input.mentorId !== undefined ? ((input.mentorId as string) ?? null) : undefined,
      startDate,
      endDate,
      capacity,
      status: input.status as string | undefined,
      description: input.description as string | undefined,
      classDays: Array.isArray(input.classDays)
        ? [...new Set((input.classDays as unknown[]).map(Number))].sort()
        : undefined,
      classTime: input.classTime !== undefined ? (input.classTime as string) || null : undefined,
    },
    include: { course: true, mentor: { include: { user: true } } },
  });

  // Sync enrollments for all students in this batch when courses change.
  if (nextCourseIds) {
    const students = await prisma.student.findMany({ where: { batchId }, select: { id: true } });
    for (const s of students) {
      await syncBatchEnrollments(s.id, batchId, nextCourseIds);
    }
  }

  return updated;
};

export const deleteBatch = async (batchId: string) => {
  const batch = await prisma.batch.findUnique({ where: { id: batchId } });
  if (!batch) throw ApiError.notFound('Batch not found.');

  const assignments = await prisma.assignment.findMany({
    where: { batchId },
    select: { id: true },
  });
  const assignmentIds = assignments.map((a) => a.id);
  if (assignmentIds.length > 0) {
    await prisma.assignmentSubmission.deleteMany({
      where: { assignmentId: { in: assignmentIds } },
    });
    await prisma.assignment.deleteMany({ where: { id: { in: assignmentIds } } });
  }
  await prisma.attendance.deleteMany({ where: { batchId } });
  await prisma.announcement.updateMany({ where: { batchId }, data: { batchId: null } });
  await prisma.message.deleteMany({ where: { batchId } });
  await prisma.student.updateMany({
    where: { batchId },
    data: { batchId: null },
  });
  await prisma.courseEnrollment.deleteMany({ where: { batchId } });

  return prisma.batch.delete({ where: { id: batchId } });
};

export const assignStudentsToBatch = async (batchId: string, studentIds: string[]) => {
  const batch = await prisma.batch.findUnique({
    where: { id: batchId },
    include: { _count: { select: { students: true } } },
  });
  if (!batch) throw ApiError.notFound('Batch not found.');

  const ids = [...new Set(studentIds)];
  const students = await prisma.student.findMany({
    where: { id: { in: ids } },
    select: { id: true, batchId: true },
  });
  if (students.length !== ids.length) {
    throw ApiError.badRequest('One or more students were not found.');
  }

  const existingIds = new Set(
    students.filter((student) => student.batchId === batchId).map((student) => student.id)
  );
  const newStudentIds = ids.filter((id) => !existingIds.has(id));
  if (batch._count.students + newStudentIds.length > batch.capacity) {
    throw ApiError.badRequest('This batch has reached its capacity.');
  }

  if (newStudentIds.length > 0) {
    await prisma.student.updateMany({
      where: { id: { in: newStudentIds } },
      data: { batchId },
    });
  }

  const courseIds = batchCourseIds(batch);
  for (const studentId of ids) {
    await syncBatchEnrollments(studentId, batchId, courseIds);
  }

  return getBatch(batchId);
};

export const removeStudentFromBatch = async (batchId: string, studentId: string) => {
  const batch = await prisma.batch.findUnique({ where: { id: batchId } });
  if (!batch) throw ApiError.notFound('Batch not found.');

  await prisma.student.update({
    where: { id: studentId },
    data: { batchId: null },
  });
  await prisma.courseEnrollment.updateMany({
    where: { studentId, batchId },
    data: { batchId: null },
  });

  return getBatch(batchId);
};

export const getBatchAnalytics = async (batchId: string) => {
  const batch = await prisma.batch.findUnique({ where: { id: batchId } });
  if (!batch) throw ApiError.notFound('Batch not found.');

  const [students, assignments, attendance] = await Promise.all([
    prisma.student.count({ where: { batchId } }),
    prisma.assignment.count({ where: { batchId } }),
    prisma.attendance.groupBy({
      by: ['status'],
      where: { batchId },
      _count: { _all: true },
    }),
  ]);

  return { batchId, students, assignments, attendance };
};
