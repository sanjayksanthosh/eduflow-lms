import { useEffect, useState } from "react"
import { CalendarDays, Check, Clock3, ExternalLink, MapPin, Video, X } from "lucide-react"
import { toast } from "sonner"
import { api, getErrorMessage } from "@/lib/api"
import { PageHeader } from "@/components/shared/PageHeader"
import { PageLoader } from "@/components/shared/PageLoader"
import { ErrorState } from "@/components/shared/ErrorState"
import { EmptyState } from "@/components/shared/EmptyState"
import { ConfirmDialog } from "@/components/shared/ConfirmDialog"
import { Button } from "@/components/ui/button"
import { Card, CardContent } from "@/components/ui/card"
import { Dialog, DialogContent, DialogHeader, DialogTitle } from "@/components/ui/dialog"
import { formatDateTime } from "@/lib/format"

interface Approval {
  id: string
  createdAt: string
  student: { id: string; firstName: string; lastName: string; email: string }
  slot: {
    id: string; type: string; title: string; description: string | null; startsAt: string; endsAt: string
    mode: "ONLINE" | "OFFLINE"; meetingLink: string | null; location: string | null; capacity: number
    mentor: { firstName: string; lastName: string; email: string }
  }
}

export function AdminSlotApprovalsPage() {
  const [items, setItems] = useState<Approval[] | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [busyId, setBusyId] = useState<string | null>(null)
  const [rejecting, setRejecting] = useState<Approval | null>(null)
  const [selected, setSelected] = useState<Approval | null>(null)

  const load = async () => {
    setLoading(true)
    setError(null)
    try {
      const { data } = await api.get("/admin/slot-approvals")
      setItems((data.data as Approval[]) ?? [])
    } catch (err) { setError(getErrorMessage(err)) }
    finally { setLoading(false) }
  }

  useEffect(() => { void load() }, [])

  const approve = async (item: Approval) => {
    setBusyId(item.id)
    try {
      await api.patch(`/admin/slot-approvals/${item.id}/approve`)
      toast.success("Slot assignment approved. The student has been notified.")
      await load()
    } catch (err) { toast.error(getErrorMessage(err)) }
    finally { setBusyId(null) }
  }

  const reject = async () => {
    if (!rejecting) return
    setBusyId(rejecting.id)
    try {
      await api.patch(`/admin/slot-approvals/${rejecting.id}/reject`)
      toast.success("Slot assignment rejected.")
      setRejecting(null)
      await load()
    } catch (err) { toast.error(getErrorMessage(err)) }
    finally { setBusyId(null) }
  }

  if (loading && !items) return <PageLoader />
  return <div className="space-y-6">
    <PageHeader title="Slots" description="Review mentor slot assignments awaiting admin approval." />
    {error && !items ? <ErrorState message={error} onRetry={load} /> : null}
    {!error && items?.length === 0 ? <EmptyState icon={CalendarDays} title="No pending slot approvals" description="New mentor assignments will appear here for review." /> : null}
    {items && items.length > 0 ? <div className="grid gap-5 xl:grid-cols-2">
      {items.map((item) => <Card
        key={item.id}
        role="group"
        tabIndex={0}
        aria-label={`View details for ${item.slot.title}`}
        className="cursor-pointer transition-shadow hover:shadow-md focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
        onClick={() => setSelected(item)}
        onKeyDown={(event) => {
          if (event.target !== event.currentTarget) return
          if (event.key === "Enter" || event.key === " ") {
            event.preventDefault()
            setSelected(item)
          }
        }}
      >
        <CardContent className="space-y-5 p-5 sm:p-6">
          <div className="flex items-start justify-between gap-4">
            <h2 className="text-lg font-semibold leading-snug">{item.slot.title}</h2>
            <span className="shrink-0 text-right text-xs text-muted-foreground">Requested<br />{formatDateTime(item.createdAt)}</span>
          </div>
          <div className="space-y-3 text-sm">
            <p><span className="font-medium text-foreground">Mentor</span><span className="ml-2 text-muted-foreground">{item.slot.mentor.firstName} {item.slot.mentor.lastName}</span></p>
            <p><span className="font-medium text-foreground">Student</span><span className="ml-2 text-muted-foreground">{item.student.firstName} {item.student.lastName}</span></p>
            <p className="flex items-center gap-2 text-muted-foreground"><CalendarDays className="size-4 shrink-0" />{formatDateTime(item.slot.startsAt)}</p>
            <p className="flex items-center gap-2 text-muted-foreground"><Clock3 className="size-4 shrink-0" />{item.slot.mode === "ONLINE" ? "Online" : "Offline"}</p>
          </div>
          <div className="flex flex-wrap justify-end gap-2 border-t pt-4">
            <Button variant="outline" onClick={(event) => { event.stopPropagation(); setRejecting(item) }} disabled={busyId === item.id}><X /> Reject</Button>
            <Button onClick={(event) => { event.stopPropagation(); void approve(item) }} disabled={busyId === item.id}><Check />{busyId === item.id ? "Processing…" : "Approve"}</Button>
          </div>
        </CardContent>
      </Card>)}
    </div> : null}
    <Dialog open={Boolean(selected)} onOpenChange={(open) => { if (!open) setSelected(null) }}>
      <DialogContent className="max-h-[85dvh] overflow-y-auto sm:max-w-xl">
        <DialogHeader><DialogTitle>{selected?.slot.title ?? "Slot details"}</DialogTitle></DialogHeader>
        {selected ? <div className="space-y-5 text-sm">
          <div className="grid gap-4 rounded-xl bg-muted/30 p-4 sm:grid-cols-2">
            <div><p className="text-xs text-muted-foreground">Type</p><p className="mt-1 font-medium">{selected.slot.type === "MOCK_INTERVIEW" ? "Mock interview" : "Project discussion"}</p></div>
            <div><p className="text-xs text-muted-foreground">Requested</p><p className="mt-1 font-medium">{formatDateTime(selected.createdAt)}</p></div>
            <div><p className="text-xs text-muted-foreground">Mentor</p><p className="mt-1 font-medium">{selected.slot.mentor.firstName} {selected.slot.mentor.lastName}</p><p className="text-muted-foreground">{selected.slot.mentor.email}</p></div>
            <div><p className="text-xs text-muted-foreground">Student</p><p className="mt-1 font-medium">{selected.student.firstName} {selected.student.lastName}</p><p className="text-muted-foreground">{selected.student.email}</p></div>
          </div>
          <div className="space-y-4">
            <p className="flex items-center gap-2"><CalendarDays className="size-4 text-muted-foreground" />{formatDateTime(selected.slot.startsAt)} – {new Date(selected.slot.endsAt).toLocaleTimeString([], { hour: "numeric", minute: "2-digit" })}</p>
            <p className="flex items-center gap-2"><Clock3 className="size-4 text-muted-foreground" />{selected.slot.mode === "ONLINE" ? "Online" : "Offline"} · capacity {selected.slot.capacity}</p>
            {selected.slot.meetingLink ? <a className="flex items-center gap-2 break-all text-primary hover:underline" href={selected.slot.meetingLink} target="_blank" rel="noreferrer"><Video className="size-4 shrink-0" />{selected.slot.meetingLink}<ExternalLink className="size-3 shrink-0" /></a> : null}
            {selected.slot.location ? <p className="flex items-center gap-2"><MapPin className="size-4 text-muted-foreground" />{selected.slot.location}</p> : null}
            {selected.slot.description ? <p className="whitespace-pre-wrap border-t pt-3 text-muted-foreground">{selected.slot.description}</p> : null}
          </div>
        </div> : null}
      </DialogContent>
    </Dialog>
    <ConfirmDialog open={Boolean(rejecting)} onOpenChange={(open) => { if (!open) setRejecting(null) }} title="Reject slot assignment" description={rejecting ? `Reject ${rejecting.student.firstName} ${rejecting.student.lastName}'s assignment for “${rejecting.slot.title}”?` : undefined} confirmLabel="Reject assignment" destructive onConfirm={reject} />
  </div>
}
