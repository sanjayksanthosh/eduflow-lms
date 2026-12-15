import { Request, Response } from 'express';
import { asyncHandler } from '../utils/asyncHandler';
import { ApiResponse } from '../utils/ApiResponse';
import * as slotService from '../services/slot.service';

export const createSlot = asyncHandler(async (req: Request, res: Response) => {
  const slot = await slotService.createSlot(req.user!.id, req.body);
  res.status(201).json(new ApiResponse(slot, 'Slot created'));
});

export const listMySlots = asyncHandler(async (req: Request, res: Response) => {
  const slots = await slotService.listMentorSlots(req.user!.id);
  res.json(new ApiResponse(slots));
});

export const updateSlot = asyncHandler(async (req: Request, res: Response) => {
  const slot = await slotService.updateSlot(req.user!.id, req.params.id, req.body);
  res.json(new ApiResponse(slot, 'Slot updated'));
});

export const deleteSlot = asyncHandler(async (req: Request, res: Response) => {
  const result = await slotService.deleteSlot(req.user!.id, req.params.id);
  res.json(new ApiResponse(result, 'Slot deleted'));
});

export const listOpenSlots = asyncHandler(async (req: Request, res: Response) => {
  const slots = await slotService.listOpenSlots(req.query.type as string | undefined);
  res.json(new ApiResponse(slots));
});

export const bookSlot = asyncHandler(async (req: Request, res: Response) => {
  const booking = await slotService.bookSlot(req.user!.id, req.params.id, req.body?.notes);
  res.status(201).json(new ApiResponse(booking, 'Slot booked'));
});

export const myBookings = asyncHandler(async (req: Request, res: Response) => {
  const bookings = await slotService.listStudentBookings(req.user!.id);
  res.json(new ApiResponse(bookings));
});

export const cancelBooking = asyncHandler(async (req: Request, res: Response) => {
  const booking = await slotService.cancelBooking(req.user!.id, req.params.id);
  res.json(new ApiResponse(booking, 'Booking cancelled'));
});
