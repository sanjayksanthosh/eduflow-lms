import { useEffect, useState } from "react"
import { CalendarDays, Clock3, ExternalLink, MapPin, Plus, Trash2, Video } from "lucide-react"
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
}

function SlotFormDialog({ open, onOpenChange, onSaved }: {
  open: boolean
  onOpenChange: (open: boolean) => void
  onSaved: () => void
}) {
  const [form, setForm] = useState<SlotFormState>(emptyForm)
  const [saving, setSaving] = useState(false)
  const set = <K extends keyof SlotFormState>(key: K, value: SlotFormState[K]) =>
    setForm((current) => ({ ...current, [key]: value }))

  useEffect(() => {
    if (open) setForm(emptyForm)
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
      await api.post("/mentor/slots", {
        type: form.type,
        title: form.title.trim(),
        description: form.description.trim() || undefined,
        startsAt: startsAt.toISOString(),
        endsAt: endsAt.toISOString(),
        mode: form.mode,
        meetingLink: form.mode === "ONLINE" ? form.meetingLink.trim() || undefined : undefined,
        location: form.mode === "OFFLINE" ? form.location.trim() || undefined : undefined,
        capacity: Math.max(1, Number(form.capacity) || 1),
      })
      toast.success("Slot created.")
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
      <DialogContent className="max-h-[92dvh] overflow-y-auto rounded-t-3xl sm:max-w-xl sm:rounded-3xl">
        <DialogHeader><DialogTitle>Create an available slot</DialogTitle></DialogHeader>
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
          <div className="space-y-2 sm:col-span-2">
            <Label htmlFor="slot-link">Meeting link (online)</Label>
            <Input id="slot-link" type="url" value={form.meetingLink} disabled={form.mode !== "ONLINE"} onChange={(event) => set("meetingLink", event.target.value)} placeholder="https://…" />
          </div>
          <div className="space-y-2 sm:col-span-2">
            <Label htmlFor="slot-location">Location (offline)</Label>
            <Input id="slot-location" value={form.location} disabled={form.mode !== "OFFLINE"} onChange={(event) => set("location", event.target.value)} placeholder="Room or address" />
          </div>
          <div className="space-y-2 sm:col-span-2">
            <Label htmlFor="slot-description">Notes (optional)</Label>
            <Textarea id="slot-description" value={form.description} onChange={(event) => set("description", event.target.value)} placeholder="Add any details students should know." />
          </div>
        </div>
        <DialogFooter>
          <Button variant="outline" onClick={() => onOpenChange(false)} disabled={saving}>Cancel</Button>
          <Button onClick={submit} disabled={saving}>{saving ? "Creating…" : "Create slot"}</Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}

export function MentorSlotsPage() {
  const [slots, setSlots] = useState<MentorSlot[] | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [formOpen, setFormOpen] = useState(false)
  const [deleting, setDeleting] = useState<MentorSlot | null>(null)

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
    return <div className="space-y-6"><PageHeader title="Interview / Project Slots" description="Publish times for project discussions and mock interviews." /><ErrorState message={error} onRetry={load} /></div>
  }

  return (
    <div className="space-y-6">
      <PageHeader
        title="Interview / Project Slots"
        description="Create and manage your available project discussion and mock interview times."
        actions={<Button onClick={() => setFormOpen(true)}><Plus /> Create</Button>}
      />

      {slots?.length === 0 ? (
        <EmptyState icon={CalendarDays} title="No slots yet" description="Create an available time so students can request a session." action={<Button onClick={() => setFormOpen(true)}><Plus /> Create a slot</Button>} />
      ) : (
        <div className="grid gap-4 xl:grid-cols-2">
          {slots?.map((slot) => {
            const activeBookings = slot.bookings.filter((booking) => booking.status === "BOOKED")
            return (
              <Card key={slot.id} className="transition-shadow hover:shadow-e2">
                <CardContent className="space-y-4">
                  <div className="flex items-start justify-between gap-4">
                    <div className="min-w-0 space-y-2">
                      <h2 className="text-base font-semibold">{slot.title}</h2>
                      <div className="flex flex-wrap items-center gap-2">
                        <Badge variant="outline">{slot.type === "PROJECT_DISCUSSION" ? "Project discussion" : "Mock interview"}</Badge>
                        <Badge variant={slot.status === "OPEN" ? "secondary" : "outline"}>{slot.status.toLowerCase()}</Badge>
                        <span className="text-xs text-muted-foreground">{slot.mode.toLowerCase()}</span>
                      </div>
                    </div>
                    <Button variant="ghost" size="icon-sm" className="shrink-0 text-muted-foreground hover:text-destructive" aria-label={`Delete ${slot.title}`} onClick={() => setDeleting(slot)}><Trash2 /></Button>
                  </div>
                  <div className="space-y-2 text-sm text-muted-foreground">
                    <p className="flex items-center gap-2"><CalendarDays className="size-4 shrink-0" />{formatDateTime(slot.startsAt)} – {new Date(slot.endsAt).toLocaleTimeString([], { hour: "numeric", minute: "2-digit" })}</p>
                    {slot.meetingLink ? <a className="flex items-center gap-2 break-all text-primary hover:underline" href={slot.meetingLink} target="_blank" rel="noreferrer"><Video className="size-4 shrink-0" />{slot.meetingLink}<ExternalLink className="size-3 shrink-0" /></a> : null}
                    {slot.location ? <p className="flex items-center gap-2"><MapPin className="size-4 shrink-0" />{slot.location}</p> : null}
                    {slot.description ? <p className="whitespace-pre-wrap">{slot.description}</p> : null}
                    <p className="flex items-center gap-2"><Clock3 className="size-4 shrink-0" />Requests / booked: {activeBookings.length}/{slot.capacity}</p>
                  </div>
                  {slot.bookings.length > 0 ? (
                    <div className="border-t pt-3">
                      <p className="mb-2 text-sm font-medium text-foreground">Student bookings</p>
                      <ul className="space-y-2">
                        {slot.bookings.map((booking) => <li key={booking.id} className="flex flex-wrap items-center justify-between gap-2 text-sm">
                          <span className="min-w-0"><span className="font-medium">{booking.student.firstName} {booking.student.lastName}</span><span className="ml-2 text-xs text-muted-foreground">{booking.student.email}</span></span>
                          <Badge variant={booking.status === "BOOKED" ? "secondary" : "outline"}>{booking.status.toLowerCase()}</Badge>
                        </li>)}
                      </ul>
                    </div>
                  ) : null}
                </CardContent>
              </Card>
            )
          })}
        </div>
      )}

      <SlotFormDialog open={formOpen} onOpenChange={setFormOpen} onSaved={load} />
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
