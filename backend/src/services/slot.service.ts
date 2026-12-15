import { prisma } from '../config/prisma';
import { ApiError } from '../utils/ApiError';

export type SlotType = 'PROJECT_DISCUSSION' | 'MOCK_INTERVIEW';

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
}) => {
  const startsAt = new Date(data.startsAt);
  const endsAt = new Date(data.endsAt);
  if (isNaN(startsAt.getTime()) || isNaN(endsAt.getTime()) || endsAt <= startsAt) {
    throw new ApiError(400, 'Invalid slot time range');
  }
  if (!['PROJECT_DISCUSSION', 'MOCK_INTERVIEW'].includes(data.type)) {
    throw new ApiError(400, 'Invalid slot type');
  }
  return prisma.mentorSlot.create({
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
  });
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
      bookings: { where: { status: 'BOOKED' }, select: { id: true, studentId: true, status: true } },
    },
  });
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
  const slot = await prisma.mentorSlot.findUnique({ where: { id: slotId }, include: { bookings: { where: { status: 'BOOKED' } } } });
  if (!slot || slot.status !== 'OPEN') throw new ApiError(404, 'Slot not available');
  if (slot.startsAt <= new Date()) throw new ApiError(400, 'Slot has already started');
  const existing = await prisma.slotBooking.findFirst({ where: { slotId, studentId: studentUserId, status: 'BOOKED' } });
  if (existing) throw new ApiError(409, 'You already booked this slot');
  if (slot.bookings.length >= slot.capacity) throw new ApiError(409, 'Slot is full');
  return prisma.slotBooking.create({
    data: { slotId, studentId: studentUserId, status: 'BOOKED', notes: notes || null },
    include: { slot: true },
  });
};

export const listStudentBookings = async (studentUserId: string) => {
  return prisma.slotBooking.findMany({
    where: { studentId: studentUserId },
    orderBy: { createdAt: 'desc' },
    include: { slot: { include: { mentor: { select: { id: true, firstName: true, lastName: true, email: true } } } } },
  });
};

export const cancelBooking = async (studentUserId: string, bookingId: string) => {
  const booking = await prisma.slotBooking.findUnique({ where: { id: bookingId } });
  if (!booking || booking.studentId !== studentUserId) throw new ApiError(404, 'Booking not found');
  return prisma.slotBooking.update({ where: { id: bookingId }, data: { status: 'CANCELLED' } });
};
