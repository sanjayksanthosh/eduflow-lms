import { CalendarCheck, ClipboardCheck, Users, BookOpen, Plus, CalendarDays, ChevronLeft, ChevronRight } from "lucide-react"
import { useState } from "react"
import type { CSSProperties } from "react"
import { Link } from "react-router-dom"
import { PageHeader } from "@/components/shared/PageHeader"
import { StatCard } from "@/components/shared/StatCard"
import { PageLoader } from "@/components/shared/PageLoader"
import { ErrorState } from "@/components/shared/ErrorState"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { useApi } from "@/hooks/useApi"
import { formatDate, timeAgo } from "@/lib/format"
import type { Announcement, ClassSlot } from "@/lib/types"
import "@/pages/mentor/mentor-dashboard.css"

interface MentorBatchRow {
  id: string
  name: string
  code: string
  classDays?: number[]
  classTime?: string | null
  startDate?: string | null
  endDate?: string | null
  course: { id: string; title: string; color: string | null }
  _count: { students: number }
}

interface UpcomingAssignment {
  id: string
  title: string
  description?: string | null
  dueDate: string | null
  batch: { name: string; code: string }
  _count: { submissions: number }
}

interface MentorProgressRow {
  batch: string
  course: string
  color: string | null
  progressPercent: number
}

interface MentorDashboardData {
  stats: {
    batches: number
    totalStudents: number
    todayAttendanceMarked: number
    pendingReviews: number
    pendingAssignments: number
  }
  batches: MentorBatchRow[]
  assignments: UpcomingAssignment[]
  announcements: Announcement[]
  progressData: MentorProgressRow[]
  todayClasses?: ClassSlot[]
  currentBatch?: ClassSlot | null
  nextBatch?: ClassSlot | null
}

const DAY_NAMES = [
  "Sunday",
  "Monday",
  "Tuesday",
  "Wednesday",
  "Thursday",
  "Friday",
  "Saturday",
]

const formatTimeLabel = (value: string) => {
  const match = /^(\d{1,2}):(\d{2})$/.exec(value.trim())
  if (!match) return "9:00 AM"
  const hour = Number(match[1])
  const minute = Number(match[2])
  return `${hour % 12 || 12}:${String(minute).padStart(2, "0")} ${hour >= 12 ? "PM" : "AM"}`
}

const slotFromBatch = (batch: MentorBatchRow, day: Date): ClassSlot => {
  const time = batch.classTime?.trim() || "09:00"
  const match = /^(\d{1,2}):(\d{2})$/.exec(time)
  const hour = match ? Number(match[1]) : 9
  const minute = match ? Number(match[2]) : 0
  const occursAt = new Date(day.getFullYear(), day.getMonth(), day.getDate(), hour, minute)
  return {
    batchId: batch.id,
    batchName: batch.name,
    batchCode: batch.code,
    courseTitle: batch.course.title,
    courseCode: null,
    date: `${day.getFullYear()}-${String(day.getMonth() + 1).padStart(2, "0")}-${String(day.getDate()).padStart(2, "0")}`,
    occursAt: occursAt.toISOString(),
    day: DAY_NAMES[day.getDay()],
    time,
    timeLabel: formatTimeLabel(time),
    studentCount: batch._count.students,
    mentorName: null,
    status: "ACTIVE",
  }
}

export function MentorDashboardPage() {
  const { data, loading, error, refetch } = useApi<MentorDashboardData>("/mentor/dashboard")
  const [selectedDate, setSelectedDate] = useState(() => new Date())

  const weekStart = new Date(selectedDate)
  weekStart.setDate(selectedDate.getDate() - selectedDate.getDay())
  weekStart.setHours(0, 0, 0, 0)
  const weekDates = Array.from({ length: 7 }, (_, index) => {
    const date = new Date(weekStart)
    date.setDate(weekStart.getDate() + index)
    return date
  })

  if (loading) return <PageLoader />
  if (error || !data) {
    return (
      <div className="space-y-6">
        <PageHeader title="Dashboard" description="Overview of your batches and classes." />
        <ErrorState message={error ?? "Dashboard could not be loaded."} onRetry={refetch} />
      </div>
    )
  }

  const {
    stats,
    batches,
    assignments,
    announcements,
    progressData,
  } = data

  const selectedDateKey = `${selectedDate.getFullYear()}-${String(selectedDate.getMonth() + 1).padStart(2, "0")}-${String(selectedDate.getDate()).padStart(2, "0")}`
  const selectedClasses = batches
    .filter((batch) => {
      if (!(batch.classDays ?? []).includes(selectedDate.getDay())) return false
      const startsBefore = !batch.startDate || batch.startDate.slice(0, 10) <= selectedDateKey
      const endsAfter = !batch.endDate || batch.endDate.slice(0, 10) >= selectedDateKey
      return startsBefore && endsAfter
    })
    .map((batch) => slotFromBatch(batch, selectedDate))
    .sort((a, b) => a.time.localeCompare(b.time))

  const scheduleStartHour = 7
  const lastClassHour = selectedClasses.reduce((latest, slot) => {
    const hour = Number(slot.time.split(":")[0])
    return Number.isFinite(hour) ? Math.max(latest, hour) : latest
  }, 15)
  const scheduleEndHour = Math.min(24, Math.max(16, lastClassHour + 2))
  const timelineHours = Array.from(
    { length: scheduleEndHour - scheduleStartHour + 1 },
    (_, index) => scheduleStartHour + index
  )
  const monthLabel = selectedDate.toLocaleDateString(undefined, { month: "long", year: "numeric" })

  return (
    <div className="space-y-6">
      <PageHeader
        title="Dashboard"
        description="Overview of your batches, students and classes."
        actions={
          <Link to="/mentor/assignments">
            <Button>
              <Plus /> New assignment
            </Button>
          </Link>
        }
      />

      <div className="mentor-dashboard-overview-grid">
      <Card className="mentor-dashboard-classes">
        <CardHeader className="mentor-dashboard-classes-header">
          <div className="flex items-center gap-2">
            <CalendarDays className="size-4 text-primary" />
            <CardTitle>Classes</CardTitle>
          </div>
          <div className="flex items-center gap-3">
            <span className="text-xs font-medium text-muted-foreground">{monthLabel}</span>
            <div className="flex gap-1">
              <Button aria-label="Previous week" variant="outline" size="icon" className="size-8 rounded-full" onClick={() => setSelectedDate((date) => new Date(date.getFullYear(), date.getMonth(), date.getDate() - 7))}>
                <ChevronLeft className="size-4" />
              </Button>
              <Button aria-label="Next week" variant="outline" size="icon" className="size-8 rounded-full" onClick={() => setSelectedDate((date) => new Date(date.getFullYear(), date.getMonth(), date.getDate() + 7))}>
                <ChevronRight className="size-4" />
              </Button>
            </div>
          </div>
        </CardHeader>
        <CardContent className="space-y-5">
          <div className="mentor-dashboard-week">
            {weekDates.map((date) => {
              const count = batches.filter((batch) => (batch.classDays ?? []).includes(date.getDay())).length
              const active = date.toDateString() === selectedDate.toDateString()
              return (
                <button key={date.toISOString()} type="button" aria-pressed={active} className={`mentor-dashboard-day${active ? " is-selected" : ""}`} onClick={() => setSelectedDate(date)}>
                  <span className="mentor-dashboard-day-number">{date.getDate()}</span>
                  <span className="mentor-dashboard-day-name">{date.toLocaleDateString(undefined, { weekday: "short" })}</span>
                  <span className="mentor-dashboard-day-count">{count} {count === 1 ? "class" : "classes"}</span>
                </button>
              )
            })}
          </div>

          <div className="mentor-dashboard-timeline-scroll">
            <div className="mentor-dashboard-timeline" style={{ "--timeline-hours": timelineHours.length } as CSSProperties}>
              <div className="mentor-dashboard-timeline-grid" aria-hidden="true">
                {timelineHours.map((hour) => <span key={hour}>{String(hour).padStart(2, "0")}:00</span>)}
              </div>
              <div className="mentor-dashboard-timeline-track">
                {selectedClasses.map((slot, index) => {
                  const [hour, minute] = slot.time.split(":").map(Number)
                  const startMinutes = hour * 60 + minute
                  const left = Math.max(0, Math.min(100, ((startMinutes - scheduleStartHour * 60) / ((scheduleEndHour - scheduleStartHour) * 60)) * 100))
                  const width = Math.max(10, (90 / ((scheduleEndHour - scheduleStartHour) * 60)) * 100)
                  const colors = ["blue", "orange", "teal", "purple", "green"]
                  return (
                    <Link key={`${slot.batchId}-${index}`} to="/mentor/batches" className={`mentor-dashboard-timeline-class color-${colors[index % colors.length]}`} style={{ left: `${left}%`, width: `${Math.min(width, 100 - left)}%` }}>
                      <strong>{slot.batchName}</strong>
                      <span>{slot.courseTitle}</span>
                      <small>{slot.timeLabel}</small>
                    </Link>
                  )
                })}
                {selectedClasses.length === 0 ? <p className="mentor-dashboard-timeline-empty">No classes scheduled for this day.</p> : null}
              </div>
              <div className="mentor-dashboard-timeline-hours" aria-hidden="true">
                {timelineHours.map((hour) => <span key={hour} />)}
              </div>
            </div>
          </div>
        </CardContent>
      </Card>

      <Card className="mentor-dashboard-assignment-panel">
        <CardHeader className="mentor-dashboard-panel-header">
          <CardTitle className="flex items-center gap-2"><ClipboardCheck className="size-4 text-primary" />Student&apos;s Assignments</CardTitle>
          <Link to="/mentor/assignments" className="mentor-dashboard-view-all">View all</Link>
        </CardHeader>
        <CardContent>
          {assignments.length === 0 ? (
            <p className="text-sm text-muted-foreground">No upcoming assignments.</p>
          ) : (
            <ul className="mentor-dashboard-assignment-list">
              {assignments.map((assignment) => {
                const totalStudents = batches.find((batch) => batch.code === assignment.batch.code)?._count.students ?? 0
                const completed = Math.min(assignment._count.submissions, totalStudents)
                const progress = totalStudents > 0 ? Math.round((completed / totalStudents) * 100) : 0
                return (
                  <li key={assignment.id} className="mentor-dashboard-assignment">
                    <div className="mentor-dashboard-assignment-meta">
                      <span>{assignment.dueDate ? `Due ${formatDate(assignment.dueDate)}` : assignment.batch.name}</span>
                      <Badge variant={progress === 100 && totalStudents > 0 ? "secondary" : "outline"}>
                        {progress === 100 && totalStudents > 0 ? "Completed" : "In progress"}
                      </Badge>
                    </div>
                    <h3>{assignment.title}</h3>
                    <p className="mentor-dashboard-assignment-description">
                      {assignment.description?.trim() || "No description provided."}
                    </p>
                    <p className="mentor-dashboard-assignment-batch">{assignment.batch.name}</p>
                    <div className="mentor-dashboard-assignment-progress-label">
                      <span>Student progress</span>
                      <strong>{totalStudents > 0 ? `${completed}/${totalStudents}` : `${assignment._count.submissions} submitted`}</strong>
                    </div>
                    <div className="mentor-dashboard-assignment-progress" role="progressbar" aria-label={`${assignment.title} completion`} aria-valuemin={0} aria-valuemax={100} aria-valuenow={progress}>
                      <span style={{ width: `${progress}%` }} />
                    </div>
                  </li>
                )
              })}
            </ul>
          )}
        </CardContent>
      </Card>
      </div>

      <div className="stagger grid grid-cols-2 gap-3 lg:grid-cols-4">
        <StatCard title="My Batches" value={stats.batches} icon={BookOpen} tone="neutral" hint="Assigned cohorts" to="/mentor/batches" compact />
        <StatCard title="Total Students" value={stats.totalStudents} icon={Users} tone="neutral" hint="Across your batches" to="/mentor/batches" compact />
        <StatCard
          title="Attendance Today"
          value={stats.todayAttendanceMarked}
          icon={CalendarCheck}
          tone="info"
          hint={stats.todayAttendanceMarked === 0 ? "Not marked yet" : "records saved"}
          to="/mentor/attendance"
          compact
        />
        <StatCard
          title="Pending Reviews"
          value={stats.pendingReviews}
          icon={ClipboardCheck}
          tone={stats.pendingReviews > 0 ? "warning" : "success"}
          hint={stats.pendingReviews === 0 ? "All caught up" : "submissions to grade"}
          to="/mentor/assignments"
          compact
        />
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card className="mentor-dashboard-panel">
          <CardHeader className="mentor-dashboard-panel-header">
            <CardTitle>My Batches</CardTitle>
            <Link to="/mentor/batches" className="mentor-dashboard-view-all">View all</Link>
          </CardHeader>
          <CardContent>
            {batches.length === 0 ? (
              <p className="text-sm text-muted-foreground">No batches assigned yet.</p>
            ) : (
              <ul className="mentor-dashboard-batch-list">
                {batches.slice(0, 2).map((batch) => {
                  const progress =
                    progressData.find((p) => p.batch === batch.name)?.progressPercent ?? 0
                  return (
                    <li key={batch.id}>
                      <Link to="/mentor/batches" className="mentor-dashboard-batch">
                        <div
                          className="mentor-dashboard-batch-cover"
                          style={{ backgroundColor: batch.course.color ?? "var(--ef-signal)" }}
                        >
                          <span className="mentor-dashboard-batch-code">{batch.code}</span>
                          <BookOpen aria-hidden="true" />
                          <span className="mentor-dashboard-batch-cover-title">{batch.course.title}</span>
                        </div>
                        <div className="mentor-dashboard-batch-details">
                          <div className="mentor-dashboard-batch-heading">
                            <div className="min-w-0">
                              <p className="truncate text-sm font-semibold">{batch.name}</p>
                              <p className="truncate text-xs text-muted-foreground">{batch.course.title}</p>
                            </div>
                            <span className="mentor-dashboard-student-count">
                              {batch._count.students} students
                            </span>
                          </div>
                          <div className="mentor-dashboard-progress">
                            <div><span style={{ width: `${progress}%` }} /></div>
                            <span>{progress}% progress</span>
                          </div>
                        </div>
                      </Link>
                    </li>
                  )
                })}
              </ul>
            )}
          </CardContent>
        </Card>

        <Card className="mentor-dashboard-panel">
          <CardHeader className="mentor-dashboard-panel-header">
            <CardTitle>Recent Announcements</CardTitle>
            <Link to="/mentor/announcements" className="mentor-dashboard-view-all">View all</Link>
          </CardHeader>
          <CardContent>
            {announcements.length === 0 ? (
              <p className="text-sm text-muted-foreground">No announcements yet.</p>
            ) : (
              <ul className="mentor-dashboard-announcement-list">
                {announcements.slice(0, 3).map((announcement, index) => {
                  return (
                    <li
                      key={announcement.id}
                      className={`mentor-dashboard-announcement${index === 0 ? " is-featured" : ""}`}
                    >
                      <Link to="/mentor/announcements" className="mentor-dashboard-announcement-link">
                        <time className="mentor-dashboard-announcement-date">{timeAgo(announcement.publishedAt ?? announcement.createdAt)}</time>
                        <p className="mentor-dashboard-announcement-title">{announcement.title}</p>
                        <p className="mentor-dashboard-announcement-copy">{announcement.content}</p>
                      </Link>
                    </li>
                  )
                })}
              </ul>
            )}
          </CardContent>
        </Card>
      </div>

    </div>
  )
}
