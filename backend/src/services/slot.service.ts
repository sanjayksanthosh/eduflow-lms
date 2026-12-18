import { prisma } from '../config/prisma';
import { ApiError } from '../utils/ApiError';
import { createNotification, notifyMany } from './notification.service';
import { NOTIFICATION_TYPE } from '../constants/enums';

export type SlotType = 'PROJECT_DISCUSSION' | 'MOCK_INTERVIEW';

const fmtWhen = (d: Date) => d.toLocaleString('en-IN', { dateStyle: 'medium', timeStyle: 'short' });
const slotDetails = (slot: any) => {
  const when = slot.startsAt ? fmtWhen(new Date(slot.startsAt)) : '';
  const mode = slot.mode === 'ONLINE' ? 'Online' : 'Offline';
  const place = slot.mode === 'ONLINE' ? (slot.meetingLink ? `Link: ${slot.meetingLink}` : '') : (slot.location ? `Location: ${slot.location}` : '');
  return { when, mode, place };
};

const ACTIVE_BOOKING_STATUSES = ['BOOKED', 'PENDING_ADMIN_APPROVAL', 'PENDING_STUDENT_CONFIRMATION'] as const;

export const listMentorStudents = async (mentorUserId: string) => {
  const batches = await prisma.batch.findMany({ where: { mentorId: mentorUserId }, select: { id: true } });
  const batchIds = batches.map((b) => b.id);
  const where: any = batchIds.length > 0 ? { batchId: { in: batchIds } } : {};
  return prisma.student.findMany({
    where,
    orderBy: { admissionNumber: 'asc' },
    select: {
      id: true,
      admissionNumber: true,
      userId: true,
      user: { select: { firstName: true, lastName: true, email: true } },
      batch: { select: { id: true, name: true } },
    },
  });
};

export const assignSlotToStudent = async (mentorUserId: string, slotId: string, studentUserId: string) => {
  const slot = await prisma.mentorSlot.findUnique({ where: { id: slotId }, include: { bookings: { where: { status: { in: [...ACTIVE_BOOKING_STATUSES] } } }, mentor: { select: { firstName: true, lastName: true } } } });
  if (!slot || slot.mentorId !== mentorUserId) throw new ApiError(404, 'Slot not found');
  if (slot.status !== 'OPEN') throw new ApiError(400, 'Slot is not open');

  let studentFull = await prisma.student.findFirst({ where: { userId: studentUserId }, include: { user: { select: { firstName: true, lastName: true, email: true } } } });
  if (!studentFull) {
    studentFull = await prisma.student.findUnique({ where: { id: studentUserId }, include: { user: { select: { firstName: true, lastName: true, email: true } } } });
  }
  if (!studentFull) throw new ApiError(404, 'Student not found');
  const targetUserId = studentFull.userId;

  const existing = await prisma.slotBooking.findFirst({ where: { slotId, studentId: targetUserId, status: { in: [...ACTIVE_BOOKING_STATUSES] } } });
  if (existing) return prisma.slotBooking.findUnique({ where: { id: existing.id }, include: { slot: { include: { mentor: { select: { id: true, firstName: true, lastName: true, email: true } } } }, student: { select: { id: true, firstName: true, lastName: true, email: true } } } });
  if (slot.bookings.length >= slot.capacity) throw new ApiError(409, 'Slot is full');

  const booking = await prisma.slotBooking.create({
    data: { slotId, studentId: targetUserId, status: 'PENDING_ADMIN_APPROVAL', notes: null },
    include: { slot: { include: { mentor: { select: { id: true, firstName: true, lastName: true, email: true } } } }, student: { select: { id: true, firstName: true, lastName: true, email: true } } },
  });

  const mentorName = (slot.mentor?.firstName ?? '') + ' ' + (slot.mentor?.lastName ?? '');
  const mentorNameTrim = mentorName.trim() || 'A mentor';
  const studentName = ((studentFull.user?.firstName ?? '') + ' ' + (studentFull.user?.lastName ?? '')).trim() || 'A student';
  const details = slotDetails(slot);
  const typeLabel = slot.type === 'MOCK_INTERVIEW' ? 'Mock interview' : 'Project discussion';

  // Notify admins for approval; student will be notified after admin approves.
  const admins = await prisma.user.findMany({ where: { role: 'ADMIN', status: 'ACTIVE' }, select: { id: true } });
  await notifyMany(admins.map(a => a.id), {
    title: 'Slot assignment needs approval',
    body: mentorNameTrim + ' assigned ' + studentName + ' to "' + slot.title + '" on ' + details.when + ' (' + details.mode + '). Please review and approve.',
    type: NOTIFICATION_TYPE.SYSTEM,
    link: '/slot-approvals',
  });

  return booking;
};

export const createSlot = async (mentorUserId: string, data: {
  type: SlotType;
  title: string;
  description?: string;
  startsAt: string;
  endsAt: string;
  mode?: 'ONLINE' | 'OFFLINE';
  meetingLink?: string;
  location?: string;
  capacity?: number;
  studentId?: string; // mentor-picked student
}) => {
  const startsAt = new Date(data.startsAt);
  const endsAt = new Date(data.endsAt);
  if (isNaN(startsAt.getTime()) || isNaN(endsAt.getTime()) || endsAt <= startsAt) {
    throw new ApiError(400, 'Invalid slot time range');
  }
  if (!['PROJECT_DISCUSSION', 'MOCK_INTERVIEW'].includes(data.type)) {
    throw new ApiError(400, 'Invalid slot type');
  }
  const slot = await prisma.mentorSlot.create({
    data: {
      mentorId: mentorUserId,
      type: data.type,
      title: data.title,
      description: data.description || null,
      startsAt,
      endsAt,
      mode: data.mode || 'ONLINE',
      meetingLink: data.meetingLink || null,
      location: data.location || null,
      capacity: Math.max(1, Number(data.capacity || 1)),
      status: 'OPEN',
    },
    include: { mentor: { select: { firstName: true, lastName: true } } },
  });

  if (data.studentId) {
    await assignSlotToStudent(mentorUserId, slot.id, data.studentId);
    return prisma.mentorSlot.findUnique({
      where: { id: slot.id },
      include: { mentor: { select: { firstName: true, lastName: true } }, bookings: { include: { student: { select: { id: true, email: true, firstName: true, lastName: true } } } } },
    });
  }

  return slot;
};

export const listMentorSlots = async (mentorUserId: string) => {
  return prisma.mentorSlot.findMany({
    where: { mentorId: mentorUserId },
    orderBy: { startsAt: 'asc' },
    include: {
      bookings: {
        include: { student: { select: { id: true, email: true, firstName: true, lastName: true } } },
      },
    },
  });
};

export const listOpenSlots = async (type?: string) => {
  return prisma.mentorSlot.findMany({
    where: { status: 'OPEN', startsAt: { gte: new Date() }, ...(type ? { type } : {}) },
    orderBy: { startsAt: 'asc' },
    include: {
      mentor: { select: { id: true, firstName: true, lastName: true, email: true } },
      bookings: { where: { status: { in: [...ACTIVE_BOOKING_STATUSES] } }, select: { id: true, studentId: true, status: true } },
    },
  });
};

// Student-visible slots: only slots assigned to this student AND approved by admin (awaiting confirmation) or already booked.
export const listMyVisibleSlots = async (studentUserId: string, type?: string) => {
  const bookings = await prisma.slotBooking.findMany({
    where: { studentId: studentUserId, status: { in: ['PENDING_STUDENT_CONFIRMATION', 'BOOKED'] }, ...(type ? { slot: { type } } : {}) },
    orderBy: { createdAt: 'desc' },
    include: { slot: { include: { mentor: { select: { id: true, firstName: true, lastName: true, email: true } } } } },
  });
  // Return slot-shaped items with booking status attached for UI convenience.
  return bookings.map(b => ({ ...b.slot, myBookingStatus: b.status, myBookingId: b.id }));
};

export const updateSlot = async (mentorUserId: string, slotId: string, data: Partial<{
  title: string; description: string; startsAt: string; endsAt: string; mode: 'ONLINE' | 'OFFLINE';
  meetingLink: string; location: string; capacity: number; status: string;
}>) => {
  const slot = await prisma.mentorSlot.findUnique({ where: { id: slotId } });
  if (!slot || slot.mentorId !== mentorUserId) throw new ApiError(404, 'Slot not found');
  const patch: any = {};
  if (data.title !== undefined) patch.title = data.title;
  if (data.description !== undefined) patch.description = data.description || null;
  if (data.startsAt) patch.startsAt = new Date(data.startsAt);
  if (data.endsAt) patch.endsAt = new Date(data.endsAt);
  if (data.mode) patch.mode = data.mode;
  if (data.meetingLink !== undefined) patch.meetingLink = data.meetingLink || null;
  if (data.location !== undefined) patch.location = data.location || null;
  if (data.capacity !== undefined) patch.capacity = Math.max(1, Number(data.capacity));
  if (data.status) patch.status = data.status;
  if (patch.startsAt && patch.endsAt && patch.endsAt <= patch.startsAt) throw new ApiError(400, 'Invalid slot time range');
  return prisma.mentorSlot.update({ where: { id: slotId }, data: patch });
};

export const deleteSlot = async (mentorUserId: string, slotId: string) => {
  const slot = await prisma.mentorSlot.findUnique({ where: { id: slotId } });
  if (!slot || slot.mentorId !== mentorUserId) throw new ApiError(404, 'Slot not found');
  await prisma.slotBooking.deleteMany({ where: { slotId } });
  await prisma.mentorSlot.delete({ where: { id: slotId } });
  return { deleted: true };
};

export const bookSlot = async (studentUserId: string, slotId: string, notes?: string) => {
  // Booking is no longer open/public; mentor assigns and admin approves.
  throw new ApiError(403, 'Slots are assigned by your mentor and require admin approval.');
};

export const listStudentBookings = async (studentUserId: string) => {
  // Student sees only their own bookings, and only after admin approval (or already booked/completed history).
  return prisma.slotBooking.findMany({
    where: { studentId: studentUserId, status: { in: ['PENDING_STUDENT_CONFIRMATION', 'BOOKED', 'COMPLETED', 'CANCELLED', 'NO_SHOW'] } },
    orderBy: { createdAt: 'desc' },
    include: { slot: { include: { mentor: { select: { id: true, firstName: true, lastName: true, email: true } } } } },
  });
};

export const confirmBooking = async (studentUserId: string, bookingId: string) => {
  const booking = await prisma.slotBooking.findUnique({ where: { id: bookingId }, include: { slot: { include: { mentor: { select: { firstName: true, lastName: true } } } }, student: { select: { firstName: true, lastName: true } } } });
  if (!booking || booking.studentId !== studentUserId) throw new ApiError(404, 'Booking not found');
  if (booking.status !== 'PENDING_STUDENT_CONFIRMATION') throw new ApiError(400, 'This slot is not awaiting your confirmation');
  const updated = await prisma.slotBooking.update({ where: { id: bookingId }, data: { status: 'BOOKED' }, include: { slot: { include: { mentor: { select: { id: true, firstName: true, lastName: true, email: true } } } } } });
  const studentName = ((booking.student?.firstName ?? '') + ' ' + (booking.student?.lastName ?? '')).trim() || 'A student';
  await createNotification({
    userId: booking.slot.mentorId,
    title: 'Student confirmed slot',
    body: studentName + ' confirmed "' + booking.slot.title + '".',
    type: NOTIFICATION_TYPE.SYSTEM,
    link: '/slots',
  });
  return updated;
};

export const cancelBooking = async (studentUserId: string, bookingId: string) => {
  const booking = await prisma.slotBooking.findUnique({ where: { id: bookingId }, include: { slot: true, student: { select: { firstName: true, lastName: true } } } });
  if (!booking || booking.studentId !== studentUserId) throw new ApiError(404, 'Booking not found');
  const updated = await prisma.slotBooking.update({ where: { id: bookingId }, data: { status: 'CANCELLED' } });
  const studentName = ((booking.student?.firstName ?? '') + ' ' + (booking.student?.lastName ?? '')).trim() || 'A student';
  await createNotification({
    userId: booking.slot.mentorId,
    title: 'Slot booking cancelled',
    body: studentName + ' cancelled "' + booking.slot.title + '".',
    type: NOTIFICATION_TYPE.SYSTEM,
    link: '/slots',
  });
  return updated;
};

// Admin
export const listPendingSlotApprovals = async () => {
  return prisma.slotBooking.findMany({
    where: { status: 'PENDING_ADMIN_APPROVAL' },
    orderBy: { createdAt: 'desc' },
    include: {
      slot: { include: { mentor: { select: { id: true, firstName: true, lastName: true, email: true } } } },
      student: { select: { id: true, firstName: true, lastName: true, email: true } },
    },
  });
};

export const approveSlotBooking = async (bookingId: string, adminUserId: string) => {
  const booking = await prisma.slotBooking.findUnique({ where: { id: bookingId }, include: { slot: { include: { mentor: { select: { id: true, firstName: true, lastName: true } } } }, student: { select: { id: true, firstName: true, lastName: true } } } });
  if (!booking) throw new ApiError(404, 'Booking not found');
  if (booking.status !== 'PENDING_ADMIN_APPROVAL') throw new ApiError(400, 'Booking is not pending approval');
  const updated = await prisma.slotBooking.update({
    where: { id: bookingId },
    data: { status: 'PENDING_STUDENT_CONFIRMATION' },
    include: { slot: { include: { mentor: { select: { id: true, firstName: true, lastName: true, email: true } } } }, student: { select: { id: true, firstName: true, lastName: true, email: true } } },
  });

  const details = slotDetails(updated.slot);
  const typeLabel = updated.slot.type === 'MOCK_INTERVIEW' ? 'Mock interview' : 'Project discussion';
  const mentorName = ((updated.slot.mentor?.firstName ?? '') + ' ' + (updated.slot.mentor?.lastName ?? '')).trim() || 'A mentor';
  await createNotification({
    userId: booking.studentId,
    title: typeLabel + ' slot approved',
    body: mentorName + ' assigned you "' + updated.slot.title + '" on ' + details.when + ' (' + details.mode + '). ' + (details.place ? details.place + '. ' : '') + 'Please confirm it in Projects & Interviews.',
    type: NOTIFICATION_TYPE.SYSTEM,
    link: '/projects',
  });
  await createNotification({
    userId: booking.slot.mentorId,
    title: 'Slot assignment approved',
    body: 'Admin approved "' + booking.slot.title + '" for ' + (((booking.student?.firstName ?? '') + ' ' + (booking.student?.lastName ?? '')).trim() || 'student') + '. Waiting for student confirmation.',
    type: NOTIFICATION_TYPE.SYSTEM,
    link: '/slots',
  });
  return updated;
};

export const rejectSlotBooking = async (bookingId: string, adminUserId: string, reason?: string) => {
  const booking = await prisma.slotBooking.findUnique({ where: { id: bookingId }, include: { slot: true, student: { select: { id: true, firstName: true, lastName: true } } } });
  if (!booking) throw new ApiError(404, 'Booking not found');
  if (booking.status !== 'PENDING_ADMIN_APPROVAL') throw new ApiError(400, 'Booking is not pending approval');
  const updated = await prisma.slotBooking.update({ where: { id: bookingId }, data: { status: 'CANCELLED', notes: reason || booking.notes } });
  await createNotification({
    userId: booking.slot.mentorId,
    title: 'Slot assignment rejected',
    body: 'Admin rejected the slot assignment for "' + booking.slot.title + '"' + (reason ? (': ' + reason) : '.'),
    type: NOTIFICATION_TYPE.SYSTEM,
    link: '/slots',
  });
  return updated;
};

