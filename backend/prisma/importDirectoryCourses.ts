import 'dotenv/config';
import { PrismaClient } from '@prisma/client';
import { normalizeVideoUrl } from '../src/utils/videoUrl';
import raw from './data/courses_from_directory.json';

const prisma = new PrismaClient();

type LessonSeed = { title: string; videoUrl: string };
type ModuleSeed = { title: string; lessons: LessonSeed[] };
type CourseSeed = { name: string; slug: string; code: string; color: string; description: string; modules: ModuleSeed[] };

async function upsertCourse(seed: CourseSeed) {
  const course = await prisma.course.upsert({
    where: { slug: seed.slug },
    update: { title: seed.name, code: seed.code, color: seed.color, description: seed.description, isActive: true },
    create: { title: seed.name, slug: seed.slug, code: seed.code, color: seed.color, description: seed.description, isActive: true },
  });

  let lessonCount = 0;
  for (const [moduleIndex, mod] of seed.modules.entries()) {
    let module = await prisma.module.findFirst({ where: { courseId: course.id, title: mod.title, kind: 'STANDARD' } });
    if (!module) {
      module = await prisma.module.create({ data: { courseId: course.id, title: mod.title, order: moduleIndex + 1, kind: 'STANDARD' } });
    } else {
      module = await prisma.module.update({ where: { id: module.id }, data: { order: moduleIndex + 1 } });
    }

    for (const [lessonIndex, lesson] of mod.lessons.entries()) {
      const video = normalizeVideoUrl(lesson.videoUrl);
      const existing = await prisma.lesson.findFirst({ where: { moduleId: module.id, title: lesson.title } });
      if (!existing) {
        await prisma.lesson.create({ data: { moduleId: module.id, title: lesson.title, order: lessonIndex + 1, videoUrl: video.url, videoProvider: video.provider, contentType: 'VIDEO', isPublished: true } });
      } else {
        await prisma.lesson.update({ where: { id: existing.id }, data: { order: lessonIndex + 1, videoUrl: video.url ?? existing.videoUrl, videoProvider: video.provider ?? existing.videoProvider, contentType: existing.contentType || 'VIDEO' } });
      }
      lessonCount += 1;
    }
  }

  return { course, lessonCount, moduleCount: seed.modules.length };
}

async function removeOtherCourses(keepSlugs: Set<string>) {
  const others = await prisma.course.findMany({ where: { slug: { notIn: [...keepSlugs] } }, select: { id: true, slug: true, title: true } });
  const removed: string[] = [];
  const skipped: { slug: string; reason: string }[] = [];

  for (const c of others) {
    const [batches, enrollments, assignments, modules] = await Promise.all([
      prisma.batch.count({ where: { OR: [{ courseId: c.id }, { courseIds: { has: c.id } }] } }),
      prisma.enrollment.count({ where: { courseId: c.id } }),
      prisma.assignment.count({ where: { courseId: c.id } }),
      prisma.module.findMany({ where: { courseId: c.id }, select: { id: true } }),
    ]);
    const moduleIds = modules.map((m) => m.id);
    if (batches > 0 || enrollments > 0 || assignments > 0) {
      await prisma.course.update({ where: { id: c.id }, data: { isActive: false } }).catch(() => undefined);
      skipped.push({ slug: c.slug, reason: `in use (batches=${batches}, enrollments=${enrollments}, assignments=${assignments}); deactivated instead` });
      continue;
    }
    try {
      if (moduleIds.length) {
        await prisma.lesson.deleteMany({ where: { moduleId: { in: moduleIds } } });
        await prisma.module.deleteMany({ where: { courseId: c.id } });
      }
      await prisma.course.delete({ where: { id: c.id } });
      removed.push(c.slug);
      console.log(`Removed course ${c.slug}`);
    } catch (e: any) {
      await prisma.course.update({ where: { id: c.id }, data: { isActive: false } }).catch(() => undefined);
      skipped.push({ slug: c.slug, reason: `delete failed, deactivated: ${e?.message || e}` });
    }
  }
  return { removed, skipped };
}

async function main() {
  const seeds = raw as CourseSeed[];
  const keepSlugs = new Set(seeds.map((s) => s.slug));
  console.log(`Importing ${seeds.length} courses from directory...`);
  for (const seed of seeds) {
    const result = await upsertCourse(seed);
    console.log(`Upserted: ${result.course.title} (${result.moduleCount} modules, ${result.lessonCount} lessons)`);
  }
  if (process.env.REMOVE_OTHER_COURSES === 'true') {
    console.log('Removing/deactivating courses not in directory...');
    const { removed, skipped } = await removeOtherCourses(keepSlugs);
    console.log('Removed:', removed);
    console.log('Skipped/deactivated:', skipped);
  } else {
    console.log('Skipping removal of other courses (set REMOVE_OTHER_COURSES=true to enable).');
  }
  const total = await prisma.course.count();
  const active = await prisma.course.count({ where: { isActive: true } });
  console.log(`Done. Courses total=${total}, active=${active}`);
}

main().catch((e) => { console.error(e); process.exit(1); }).finally(async () => { await prisma.$disconnect(); });
