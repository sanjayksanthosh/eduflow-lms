import { useEffect, useState } from "react"
import { CalendarDays, CheckCircle2, Clock3, ExternalLink, MapPin, Pencil, Plus, ShieldAlert, Trash2, UserRoundPlus, Video } from "lucide-react"
import { toast } from "sonner"
import { api, getErrorMessage } from "@/lib/api"
import { PageHeader } from "@/components/shared/PageHeader"
import { PageLoader } from "@/components/shared/PageLoader"
import { ErrorState } from "@/components/shared/ErrorState"
import { EmptyState } from "@/components/shared/EmptyState"
import { ConfirmDialog } from "@/components/shared/ConfirmDialog"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Card, CardContent } from "@/components/ui/card"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Textarea } from "@/components/ui/textarea"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Dialog, DialogContent, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog"
import { formatDateTime } from "@/lib/format"

type SlotType = "PROJECT_DISCUSSION" | "MOCK_INTERVIEW"

interface SlotBooking {
  id: string
  status: string
  createdAt: string
  student: { id: string; email: string; firstName: string; lastName: string }
}

interface MentorStudent {
  id: string
  admissionNumber: string
  userId: string
  user: { firstName: string; lastName: string; email: string }
  batch: { id: string; name: string } | null
}

interface MentorSlot {
  id: string
  type: SlotType
  title: string
  description: string | null
  startsAt: string
  endsAt: string
  mode: "ONLINE" | "OFFLINE"
  meetingLink: string | null
  location: string | null
  capacity: number
  status: string
  bookings: SlotBooking[]
}

interface SlotFormState {
  type: SlotType
  title: string
  description: string
  startsAt: string
  endsAt: string
  mode: "ONLINE" | "OFFLINE"
  meetingLink: string
  location: string
  capacity: string
  studentId: string
}

const emptyForm: SlotFormState = {
  type: "PROJECT_DISCUSSION",
  title: "",
  description: "",
  startsAt: "",
  endsAt: "",
  mode: "ONLINE",
  meetingLink: "",
  location: "",
  capacity: "1",
  studentId: "",
}

function toLocalInput(value: string) {
  const date = new Date(value)
  const local = new Date(date.getTime() - date.getTimezoneOffset() * 60000)
  return local.toISOString().slice(0, 16)
}

function SlotFormDialog({ open, onOpenChange, onSaved, slot = null }: {
  open: boolean
  onOpenChange: (open: boolean) => void
  onSaved: () => void
  slot?: MentorSlot | null
}) {
  const [form, setForm] = useState<SlotFormState>(emptyForm)
  const [saving, setSaving] = useState(false)
  const [students, setStudents] = useState<MentorStudent[]>([])
  const [loadingStudents, setLoadingStudents] = useState(false)
  const set = <K extends keyof SlotFormState>(key: K, value: SlotFormState[K]) =>
    setForm((current) => ({ ...current, [key]: value }))

  useEffect(() => {
    if (!open) return
    setForm(slot ? {
      ...emptyForm,
      type: slot.type,
      title: slot.title,
      description: slot.description ?? "",
      startsAt: toLocalInput(slot.startsAt),
      endsAt: toLocalInput(slot.endsAt),
      mode: slot.mode,
      meetingLink: slot.meetingLink ?? "",
      location: slot.location ?? "",
      capacity: String(slot.capacity),
    } : emptyForm)
    setLoadingStudents(true)
    api.get("/mentor/slot-students")
      .then(({ data }) => setStudents((data.data as MentorStudent[]) ?? []))
      .catch((error) => toast.error(getErrorMessage(error)))
      .finally(() => setLoadingStudents(false))
  }, [open])

  const submit = async () => {
    if (!form.title.trim() || !form.startsAt || !form.endsAt) {
      toast.error("Add a title, start time, and end time.")
      return
    }
    const startsAt = new Date(form.startsAt)
    const endsAt = new Date(form.endsAt)
    if (Number.isNaN(startsAt.getTime()) || Number.isNaN(endsAt.getTime()) || endsAt <= startsAt) {
      toast.error("End time must be after start time.")
      return
    }
    setSaving(true)
    try {
      const payload = {
        ...(!slot ? { type: form.type } : {}),
        title: form.title.trim(),
        description: form.description.trim() || undefined,
        startsAt: startsAt.toISOString(),
        endsAt: endsAt.toISOString(),
        mode: form.mode,
        meetingLink: form.mode === "ONLINE" ? form.meetingLink.trim() || undefined : undefined,
        location: form.mode === "OFFLINE" ? form.location.trim() || undefined : undefined,
        capacity: Math.max(1, Number(form.capacity) || 1),
        ...(!slot ? { studentId: form.studentId || undefined } : {}),
      }
      if (slot) {
        await api.patch(`/mentor/slots/${slot.id}`, payload)
        toast.success("Slot updated.")
      } else {
        await api.post("/mentor/slots", payload)
        toast.success(form.studentId ? "Slot created and sent for admin approval." : "Slot created.")
      }
      onOpenChange(false)
      onSaved()
    } catch (error) {
      toast.error(getErrorMessage(error))
    } finally {
      setSaving(false)
    }
  }

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="max-h-[92dvh] overflow-y-auto rounded-t-3xl [scrollbar-color:var(--border)_transparent] [scrollbar-width:thin] [&::-webkit-scrollbar]:w-1.5 [&::-webkit-scrollbar-thumb]:rounded-full [&::-webkit-scrollbar-thumb]:bg-border [&::-webkit-scrollbar-track]:bg-transparent sm:max-w-xl sm:rounded-3xl">
        <DialogHeader><DialogTitle>{slot ? "Edit slot" : "Create an available slot"}</DialogTitle></DialogHeader>
        <div className="grid gap-4 sm:grid-cols-2">
          <div className="space-y-2 sm:col-span-2">
            <Label>Slot type</Label>
            <Select value={form.type} onValueChange={(value) => set("type", (value ?? "PROJECT_DISCUSSION") as SlotType)}>
              <SelectTrigger className="w-full"><SelectValue /></SelectTrigger>
              <SelectContent>
                <SelectItem value="PROJECT_DISCUSSION">Project discussion</SelectItem>
                <SelectItem value="MOCK_INTERVIEW">Mock interview</SelectItem>
              </SelectContent>
            </Select>
          </div>
          <div className="space-y-2 sm:col-span-2">
            <Label htmlFor="slot-title">Title</Label>
            <Input id="slot-title" value={form.title} onChange={(event) => set("title", event.target.value)} placeholder="e.g. Project discussion / Mock interview" />
          </div>
          <div className="space-y-2">
            <Label htmlFor="slot-start">Starts</Label>
            <Input id="slot-start" type="datetime-local" value={form.startsAt} onChange={(event) => set("startsAt", event.target.value)} />
          </div>
          <div className="space-y-2">
            <Label htmlFor="slot-end">Ends</Label>
            <Input id="slot-end" type="datetime-local" value={form.endsAt} onChange={(event) => set("endsAt", event.target.value)} />
          </div>
          <div className="space-y-2">
            <Label>Meeting mode</Label>
            <Select value={form.mode} onValueChange={(value) => set("mode", (value ?? "ONLINE") as "ONLINE" | "OFFLINE")}>
              <SelectTrigger className="w-full"><SelectValue /></SelectTrigger>
              <SelectContent><SelectItem value="ONLINE">Online</SelectItem><SelectItem value="OFFLINE">In person</SelectItem></SelectContent>
            </Select>
          </div>
          <div className="space-y-2">
            <Label htmlFor="slot-capacity">Available seats</Label>
            <Input id="slot-capacity" type="number" min="1" value={form.capacity} onChange={(event) => set("capacity", event.target.value)} />
          </div>
          {form.mode === "ONLINE" ? (
            <div className="space-y-2 sm:col-span-2">
              <Label htmlFor="slot-link">Meeting link</Label>
              <Input id="slot-link" type="url" value={form.meetingLink} onChange={(event) => set("meetingLink", event.target.value)} placeholder="https://…" />
            </div>
          ) : (
            <div className="space-y-2 sm:col-span-2">
              <Label htmlFor="slot-location">Location</Label>
              <Input id="slot-location" value={form.location} onChange={(event) => set("location", event.target.value)} placeholder="Room or address" />
            </div>
          )}
          <div className="space-y-2 sm:col-span-2">
            <Label htmlFor="slot-description">Notes (optional)</Label>
            <Textarea id="slot-description" value={form.description} onChange={(event) => set("description", event.target.value)} placeholder="Add any details students should know." />
          </div>
          <div className="space-y-2 sm:col-span-2">
            <Label>Assign to student (recommended)</Label>
            <Select value={form.studentId || "UNASSIGNED"} onValueChange={(value) => set("studentId", value === "UNASSIGNED" ? "" : value ?? "")}>
              <SelectTrigger className="w-full">
                <SelectValue placeholder="No student selected">
                  {(value) => {
                    if (value === "UNASSIGNED") return "No student selected"
                    const student = students.find((item) => item.userId === value)
                    return student ? `${student.user.firstName} ${student.user.lastName} · ${student.admissionNumber}` : "No student selected"
                  }}
                </SelectValue>
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="UNASSIGNED">No student selected</SelectItem>
                {students.map((student) => <SelectItem key={student.id} value={student.userId}>
                  {student.user.firstName} {student.user.lastName} · {student.admissionNumber}{student.batch ? ` · ${student.batch.name}` : ""}
                </SelectItem>)}
              </SelectContent>
            </Select>
            <p className="text-xs text-muted-foreground">{loadingStudents ? "Loading your students…" : "Admin approval is required. After approval, the student will be notified and can confirm the slot."}</p>
          </div>
        </div>
        <DialogFooter>
          <Button variant="outline" onClick={() => onOpenChange(false)} disabled={saving}>Cancel</Button>
          <Button onClick={submit} disabled={saving}>{saving ? (slot ? "Saving…" : "Creating…") : slot ? "Save changes" : form.studentId ? "Create & notify" : "Create slot"}</Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}

function AssignStudentDialog({ slot, onOpenChange, onAssigned }: { slot: MentorSlot | null; onOpenChange: (open: boolean) => void; onAssigned: () => void }) {
  const [students, setStudents] = useState<MentorStudent[]>([])
  const [studentId, setStudentId] = useState("")
  const [loading, setLoading] = useState(false)
  const [saving, setSaving] = useState(false)
  useEffect(() => {
    if (!slot) return
    setStudentId("")
    setLoading(true)
    api.get("/mentor/slot-students").then(({ data }) => setStudents((data.data as MentorStudent[]) ?? []))
      .catch((error) => toast.error(getErrorMessage(error))).finally(() => setLoading(false))
  }, [slot])
  const assign = async () => {
    if (!slot || !studentId) return
    setSaving(true)
    try {
      await api.post(`/mentor/slots/${slot.id}/assign`, { studentId })
      toast.success("Assignment sent for admin approval.")
      onOpenChange(false)
      onAssigned()
    } catch (error) { toast.error(getErrorMessage(error)) }
    finally { setSaving(false) }
  }
  return <Dialog open={Boolean(slot)} onOpenChange={onOpenChange}>
    <DialogContent className="sm:max-w-md">
      <DialogHeader><DialogTitle>Assign student</DialogTitle></DialogHeader>
      <p className="text-sm text-muted-foreground">{slot?.title}. Admin approval is required before the student is notified.</p>
      <Select value={studentId} onValueChange={(value) => setStudentId(value ?? "")}>
        <SelectTrigger className="w-full">
          <SelectValue placeholder={loading ? "Loading students…" : "Choose a student"}>
            {(value) => {
              const student = students.find((item) => item.userId === value)
              return student ? `${student.user.firstName} ${student.user.lastName} · ${student.admissionNumber}` : undefined
            }}
          </SelectValue>
        </SelectTrigger>
        <SelectContent>{students.map((student) => <SelectItem key={student.id} value={student.userId}>{student.user.firstName} {student.user.lastName} · {student.admissionNumber}</SelectItem>)}</SelectContent>
      </Select>
      <DialogFooter><Button variant="outline" onClick={() => onOpenChange(false)} disabled={saving}>Cancel</Button><Button onClick={assign} disabled={!studentId || loading || saving}>{saving ? "Assigning…" : "Assign & request approval"}</Button></DialogFooter>
    </DialogContent>
  </Dialog>
}

export function MentorSlotsPage() {
  const [slots, setSlots] = useState<MentorSlot[] | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [formOpen, setFormOpen] = useState(false)
  const [deleting, setDeleting] = useState<MentorSlot | null>(null)
  const [editing, setEditing] = useState<MentorSlot | null>(null)
  const [assigning, setAssigning] = useState<MentorSlot | null>(null)
  const [selectedSlotType, setSelectedSlotType] = useState<SlotType>("PROJECT_DISCUSSION")

  const load = async () => {
    setLoading(true)
    setError(null)
    try {
      const { data } = await api.get("/mentor/slots")
      setSlots((data.data as MentorSlot[]) ?? [])
    } catch (err) {
      setError(getErrorMessage(err))
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => { void load() }, [])

  const slotSections = [
    { type: "PROJECT_DISCUSSION" as const, title: "Project" },
    { type: "MOCK_INTERVIEW" as const, title: "Interview" },
  ]
  const selectedSection = slotSections.find((section) => section.type === selectedSlotType)!

  const deleteSlot = async () => {
    if (!deleting) return
    try {
      await api.delete(`/mentor/slots/${deleting.id}`)
      toast.success("Slot deleted.")
      void load()
    } catch (err) {
      toast.error(getErrorMessage(err))
    } finally {
      setDeleting(null)
    }
  }

  if (loading && !slots) return <PageLoader />
  if (error && !slots) {
    return (
      <div className="space-y-6">
        <PageHeader
          title={`${selectedSection.title} overview`}
          description="Create and manage your available project discussion and mock interview times."
          actions={<Button size="icon" aria-label="Create slot" title="Create slot" onClick={() => setFormOpen(true)}><Plus /></Button>}
        />
        <ErrorState message={error} onRetry={load} />
        <SlotFormDialog open={formOpen} onOpenChange={setFormOpen} onSaved={load} />
      </div>
    )
  }

  return (
    <div className="space-y-6">
      <PageHeader
        title={`${selectedSection.title} overview`}
        description="Create and manage your available project discussion and mock interview times."
        actions={<Button size="icon" aria-label="Create slot" title="Create slot" onClick={() => setFormOpen(true)}><Plus /></Button>}
      />

      <div className="grid w-full max-w-md grid-cols-2 rounded-full bg-muted p-1" role="tablist" aria-label="Slot type">
        {slotSections.map((section) => {
          const selected = selectedSlotType === section.type
          return (
            <button
              key={section.type}
              type="button"
              role="tab"
              aria-selected={selected}
              className={`rounded-full px-5 py-2.5 text-sm font-medium transition-all ${selected ? "bg-card text-foreground shadow-sm" : "text-muted-foreground hover:text-foreground"}`}
              onClick={() => setSelectedSlotType(section.type)}
            >
              {section.title}
            </button>
          )
        })}
      </div>

      {[selectedSection].map((section) => {
        const sectionSlots = (slots ?? []).filter((slot) => slot.type === section.type)
        const bookings = sectionSlots.flatMap((slot) => slot.bookings)
        const pending = bookings.filter((booking) => ["BOOKED", "PENDING_STUDENT_CONFIRMATION"].includes(booking.status)).length
        const completed = bookings.filter((booking) => booking.status === "COMPLETED").length
        const underReview = bookings.filter((booking) => booking.status === "PENDING_ADMIN_APPROVAL").length

        return (
          <section key={section.type} className="space-y-4">
            <Card className="border-primary/10 shadow-sm">
                <CardContent className="space-y-4 p-5">
                <div className="grid gap-3 sm:grid-cols-3">
                  <div className="flex items-center gap-3 rounded-xl border bg-muted/20 p-4">
                    <Clock3 className="size-5 text-primary" />
                    <div><p className="text-2xl font-semibold">{pending}</p><p className="text-xs text-muted-foreground">{section.type === "MOCK_INTERVIEW" ? "Pending interviews" : "Pending project discussions"}</p></div>
                  </div>
                  <div className="flex items-center gap-3 rounded-xl border bg-muted/20 p-4">
                    <CheckCircle2 className="size-5 text-emerald-600" />
                    <div><p className="text-2xl font-semibold">{completed}</p><p className="text-xs text-muted-foreground">Completed</p></div>
                  </div>
                  <div className="flex items-center gap-3 rounded-xl border bg-muted/20 p-4">
                    <ShieldAlert className="size-5 text-amber-600" />
                    <div><p className="text-2xl font-semibold">{underReview}</p><p className="text-xs text-muted-foreground">Under admin review</p></div>
                  </div>
                </div>
              </CardContent>
            </Card>

            {sectionSlots.length === 0 ? (
              <EmptyState icon={CalendarDays} title={`No ${section.title.toLowerCase()} slots yet`} description={`Create an available ${section.title.toLowerCase()} slot so students can request a session.`} action={<Button size="icon" aria-label="Create slot" title="Create slot" onClick={() => { setFormOpen(true) }}><Plus /></Button>} />
            ) : (
              <div className="grid gap-4 xl:grid-cols-2">
                {sectionSlots.map((slot) => {
            const activeBookings = slot.bookings.filter((booking) => ["BOOKED", "PENDING_ADMIN_APPROVAL", "PENDING_STUDENT_CONFIRMATION"].includes(booking.status))
            return (
              <Card key={slot.id} className="border-primary/10 bg-card shadow-sm transition-all hover:-translate-y-0.5 hover:border-primary/25 hover:shadow-e2">
                <CardContent className="space-y-4">
                  <div className="flex min-w-0 items-start justify-between gap-3">
                    <div className="min-w-0">
                      <div className="mb-2 flex flex-wrap items-center gap-2">
                        <Badge className={slot.status === "OPEN" ? "border-emerald-200 bg-emerald-50 text-emerald-700" : "border-border bg-muted text-muted-foreground"}>{slot.status.toLowerCase()}</Badge>
                      </div>
                      <h2 className="text-base font-semibold leading-snug">{slot.title}</h2>
                    </div>
                  </div>
                  {slot.meetingLink ? <a className="flex items-center gap-2 break-all text-sm text-primary hover:underline" href={slot.meetingLink} target="_blank" rel="noreferrer"><Video className="size-4 shrink-0" />{slot.meetingLink}<ExternalLink className="size-3 shrink-0" /></a> : null}
                  <div className="grid grid-cols-2 gap-2 rounded-2xl bg-primary/[0.045] p-3">
                    <div className="rounded-xl bg-background/80 p-3">
                      <p className="mb-1 flex items-center gap-1.5 text-xs font-medium text-muted-foreground"><CalendarDays className="size-3.5 text-primary" /> Date & time</p>
                      <p className="text-sm font-medium text-foreground">{formatDateTime(slot.startsAt)}</p>
                      <p className="mt-0.5 text-xs text-muted-foreground">until {new Date(slot.endsAt).toLocaleTimeString([], { hour: "numeric", minute: "2-digit" })}</p>
                    </div>
                    <div className="rounded-xl bg-background/80 p-3">
                      <p className="mb-1 flex items-center gap-1.5 text-xs font-medium text-muted-foreground"><Clock3 className="size-3.5 text-primary" /> Requests / seats</p>
                      <p className="text-sm font-medium text-foreground">{activeBookings.length} / {slot.capacity}</p>
                      <p className="mt-0.5 text-xs capitalize text-muted-foreground">{slot.mode.toLowerCase()}</p>
                    </div>
                  </div>
                  <div className="space-y-2 text-sm text-muted-foreground">
                    {slot.location ? <p className="flex items-center gap-2"><MapPin className="size-4 shrink-0 text-primary" />{slot.location}</p> : null}
                    {slot.description ? <p className="line-clamp-2 whitespace-pre-wrap">{slot.description}</p> : null}
                  </div>
                  {slot.bookings.length > 0 ? (
                    <div className="border-t pt-3">
                      <p className="mb-2 text-sm font-medium text-foreground">Student bookings</p>
                      <ul className="space-y-2">
                        {slot.bookings.map((booking) => <li key={booking.id} className="flex flex-wrap items-center justify-between gap-2 text-sm">
                          <span className="min-w-0"><span className="font-medium">{booking.student.firstName} {booking.student.lastName}</span><span className="ml-2 text-xs text-muted-foreground">{booking.student.email}</span></span>
                          <Badge variant={booking.status === "BOOKED" ? "secondary" : "outline"}>
                            {booking.status === "PENDING_ADMIN_APPROVAL" ? "Pending admin approval" : booking.status === "PENDING_STUDENT_CONFIRMATION" ? "Awaiting student confirmation" : booking.status.toLowerCase()}
                          </Badge>
                        </li>)}
                      </ul>
                    </div>
                  ) : null}
                  <div className="flex justify-center border-t pt-3">
                    <div className="flex items-center gap-2 rounded-full bg-muted/50 p-1">
                      <Button variant="ghost" size="icon-sm" className="text-muted-foreground hover:bg-muted hover:text-foreground" aria-label={`Edit ${slot.title}`} title="Edit slot" onClick={() => setEditing(slot)}><Pencil /></Button>
                      {slot.status === "OPEN" && <Button variant="ghost" size="icon-sm" className="text-muted-foreground hover:bg-muted hover:text-foreground" aria-label={`Assign student to ${slot.title}`} title="Assign student" onClick={() => setAssigning(slot)}><UserRoundPlus /></Button>}
                      <Button variant="ghost" size="icon-sm" className="text-muted-foreground hover:bg-destructive/10 hover:text-destructive" aria-label={`Delete ${slot.title}`} title="Delete slot" onClick={() => setDeleting(slot)}><Trash2 /></Button>
                    </div>
                  </div>
                </CardContent>
              </Card>
            )
                })}
              </div>
            )}
          </section>
        )
      })}

      <SlotFormDialog open={formOpen} onOpenChange={setFormOpen} onSaved={load} />
      <SlotFormDialog open={Boolean(editing)} onOpenChange={(open) => { if (!open) setEditing(null) }} onSaved={load} slot={editing} />
      <AssignStudentDialog slot={assigning} onOpenChange={(open) => { if (!open) setAssigning(null) }} onAssigned={load} />
      <ConfirmDialog
        open={Boolean(deleting)}
        onOpenChange={(open) => { if (!open) setDeleting(null) }}
        title="Delete slot"
        description={deleting ? `Delete “${deleting.title}”? Any associated bookings will also be removed.` : undefined}
        confirmLabel="Delete slot"
        destructive
        onConfirm={deleteSlot}
      />
    </div>
  )
}
