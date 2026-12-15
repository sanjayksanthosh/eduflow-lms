import { Request, Response } from 'express';
import { asyncHandler } from '../utils/asyncHandler';
import { ApiResponse } from '../utils/ApiResponse';
import * as projectService from '../services/project.service';
import { ApiError } from '../utils/ApiError';

export const submitProject = asyncHandler(async (req: Request, res: Response) => {
  const file = req.file as (Express.Multer.File & { path?: string }) | undefined;
  const body = req.body || {};
  const submission = await projectService.createProjectSubmission(req.user!.id, {
    title: body.title,
    description: body.description,
    projectUrl: body.projectUrl || body.link || body.url,
    fileUrl: file?.path || body.fileUrl,
    fileName: file?.originalname || body.fileName,
    fileType: file?.mimetype || body.fileType,
    courseId: body.courseId || undefined,
    batchId: body.batchId || undefined,
  });
  res.status(201).json(new ApiResponse(submission, 'Project submitted'));
});

export const mySubmissions = asyncHandler(async (req: Request, res: Response) => {
  const items = await projectService.listMyProjectSubmissions(req.user!.id);
  res.json(new ApiResponse(items));
});

export const listForMentor = asyncHandler(async (req: Request, res: Response) => {
  const items = await projectService.listProjectSubmissionsForMentor(req.user!.id);
  res.json(new ApiResponse(items));
});

export const review = asyncHandler(async (req: Request, res: Response) => {
  const item = await projectService.reviewProjectSubmission(req.user!.id, req.params.id, req.body);
  res.json(new ApiResponse(item, 'Submission updated'));
});
