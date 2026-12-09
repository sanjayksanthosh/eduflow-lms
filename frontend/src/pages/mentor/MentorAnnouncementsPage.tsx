import { useEffect, useMemo, useState } from "react"
import { Clock, Pencil, Plus, Trash2 } from "lucide-react"
import { toast } from "sonner"
import { api, getErrorMessage } from "@/lib/api"
import { useListData } from "@/hooks/useListData"
import { PageHeader } from "@/components/shared/PageHeader"
import { DataTable, type Column } from "@/components/shared/DataTable"
import { Pagination } from "@/components/shared/Pagination"
import { ErrorState } from "@/components/shared/ErrorState"
import { ConfirmDialog } from "@/components/shared/ConfirmDialog"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Textarea } from "@/components/ui/textarea"
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select"
import {
  Dialog,
  DialogContent,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog"
import { formatDateTime, fullName } from "@/lib/format"
import type { Announcement } from "@/lib/types"

interface MentorBatchSummary {
  id: string
  name: string
  code: string
}

interface AnnouncementListItem extends Announcement {
  batch: { id: string; name: string } | null
}

const TARGETS = [
  { value: "ALL", label: "Everyone" },
  { value: "BATCH", label: "Specific batch" },
]

const AUDIENCES = [...TARGETS, { value: "STUDENT", label: "Specific student" }]

const PAGE_SIZE = 10

export function MentorAnnouncementsPage() {
  const [page, setPage] = useState(1)
  const [target, setTarget] = useState("")

  const [formOpen, setFormOpen] = useState(false)
  const [editing, setEditing] = useState<AnnouncementListItem | null>(null)
  const [deleting, setDeleting] = useState<AnnouncementListItem | null>(null)

  const query = useMemo(() => {
    const params = new URLSearchParams({ page: String(page), limit: String(PAGE_SIZE) })
    if (target) params.set("target", target)
    return `/mentor/announcements?${params.toString()}`
  }, [page, target])
  const { data: announcements, meta, loading, error, refetch } =
    useListData<AnnouncementListItem>(query)

  const deleteAnnouncement = async () => {
    if (!deleting) return
    try {
      await api.delete(`/mentor/announcements/${deleting.id}`)
      toast.success("Announcement deleted.")
      refetch()
    } catch (err) {
      toast.error(getErrorMessage(err))
    } finally {
      setDeleting(null)
    }
  }

  const targetLabel = (value: string) => AUDIENCES.find((item) => item.value === value)?.label ?? value

  const columns: Column<AnnouncementListItem>[] = [
    {
      key: "announcement",
      header: "Announcement",
      cell: (announcement) => (
        <div className="min-w-0">
          <p className="truncate text-sm font-medium">{announcement.title}</p>
          <p className="line-clamp-1 text-xs text-muted-foreground">{announcement.content}</p>
        </div>
      ),
    },
    {
      key: "audience",
      header: "Audience",
      cell: (announcement) => (
        <div className="flex flex-wrap gap-1">
          <Badge variant="outline">{targetLabel(announcement.target)}</Badge>
          {announcement.batch ? <Badge variant="secondary">{announcement.batch.name}</Badge> : null}
        </div>
      ),
    },
    {
      key: "author",
      header: "Author",
      cell: (announcement) => (
        <span className="text-sm">
          {announcement.author
            ? fullName(announcement.author.firstName, announcement.author.lastName)
            : "Unknown author"}
        </span>
      ),
    },
    {
      key: "status",
      header: "Status",
      cell: (announcement) => {
        if (announcement.scheduledAt && !announcement.publishedAt) {
          return (
            <Badge variant="outline" className="border-caution bg-caution-soft text-caution dark:text-caution">
              <Clock /> Scheduled
            </Badge>
          )
        }
        if (!announcement.isActive) return <Badge variant="outline">Inactive</Badge>
        return (
          <Badge variant="outline" className="border-positive bg-positive-soft text-positive dark:text-positive">
            Published
          </Badge>
        )
      },
    },
    {
      key: "published",
      header: "Published",
      cell: (announcement) => (
        <span className="text-sm">
          {announcement.publishedAt ? formatDateTime(announcement.publishedAt) : "Not set"}
        </span>
      ),
    },
    {
      key: "actions",
      header: "",
      className: "w-20 text-right",
      cell: (announcement) => (
        <div className="flex justify-end gap-1">
          <Button
            variant="ghost"
            size="icon-sm"
            aria-label={`Edit announcement ${announcement.title}`}
            title="Edit"
            onClick={() => { setEditing(announcement); setFormOpen(true) }}
          >
            <Pencil />
          </Button>
          <Button
            variant="ghost"
            size="icon-sm"
            aria-label={`Delete announcement ${announcement.title}`}
            title="Delete"
            className="text-destructive hover:text-destructive"
            onClick={() => setDeleting(announcement)}
          >
            <Trash2 />
          </Button>
        </div>
      ),
    },
  ]

  if (error && announcements.length === 0) {
    return (
      <div className="space-y-6">
        <PageHeader
          title="Announcements"
          description="Broadcast updates to students."
          actions={<Button onClick={() => { setEditing(null); setFormOpen(true) }}><Plus /> New announcement</Button>}
        />
        <ErrorState message={error} onRetry={refetch} />
      </div>
    )
  }

  return (
    <div className="space-y-6">
      <PageHeader
        title="Announcements"
        description="Broadcast updates to students."
        actions={
          <Button onClick={() => { setEditing(null); setFormOpen(true) }}>
            <Plus /> New announcement
          </Button>
        }
      />

      <div className="flex flex-wrap items-center gap-2">
        <Select value={target} onValueChange={(value) => { setTarget(value ?? ""); setPage(1) }}>
          <SelectTrigger className="text-sm">
            <SelectValue placeholder="Audience" />
          </SelectTrigger>
          <SelectContent>
            <SelectItem value="">All audiences</SelectItem>
            {AUDIENCES.map((item) => <SelectItem key={item.value} value={item.value}>{item.label}</SelectItem>)}
          </SelectContent>
        </Select>
      </div>

      <DataTable
        columns={columns}
        data={announcements}
        keyExtractor={(announcement) => announcement.id}
        loading={loading}
        emptyMessage="No announcements found."
        emptyAction={
          <Button variant="outline" onClick={() => { setEditing(null); setFormOpen(true) }}>
            <Plus /> Create your first announcement
          </Button>
        }
      />

      <Pagination meta={meta} onPageChange={setPage} />

      <AnnouncementFormDialog
        open={formOpen}
        onOpenChange={setFormOpen}
        announcement={editing}
        onSaved={refetch}
      />

      <ConfirmDialog
        open={Boolean(deleting)}
        onOpenChange={(open) => { if (!open) setDeleting(null) }}
        title="Delete announcement"
        description={
          deleting ? `Delete "${deleting.title}"? This action cannot be undone.` : undefined
        }
        confirmLabel="Delete"
        destructive
        onConfirm={deleteAnnouncement}
      />
    </div>
  )
}

interface AnnouncementFormDialogProps {
  open: boolean
  onOpenChange: (open: boolean) => void
  announcement: AnnouncementListItem | null
  onSaved: () => void
}

function AnnouncementFormDialog({
  open,
  onOpenChange,
  announcement,
  onSaved,
}: AnnouncementFormDialogProps) {
  const isEdit = Boolean(announcement)
  const [batches, setBatches] = useState<MentorBatchSummary[]>([])
  const [title, setTitle] = useState("")
  const [content, setContent] = useState("")
  const [target, setTarget] = useState("ALL")
  const [batchId, setBatchId] = useState("")
  const [scheduledAt, setScheduledAt] = useState("")
  const [submitting, setSubmitting] = useState(false)

  useEffect(() => {
    api
      .get("/mentor/batches")
      .then(({ data }) => setBatches((data.data as MentorBatchSummary[]) ?? []))
      .catch(() => setBatches([]))
  }, [])

  useEffect(() => {
    if (!open) return
    setTitle(announcement?.title ?? "")
    setContent(announcement?.content ?? "")
    setTarget(announcement?.target ?? "ALL")
    setBatchId(announcement?.batchId ?? "")
    setScheduledAt(announcement?.scheduledAt ? announcement.scheduledAt.slice(0, 16) : "")
  }, [open, announcement])

  const handleSubmit = async () => {
    if (!title.trim() || !content.trim()) {
      toast.error("Title and content are required.")
      return
    }
    if (target === "BATCH" && !batchId) {
      toast.error("Select a batch.")
      return
    }
    setSubmitting(true)
    try {
      const payload = {
        title,
        content,
        target,
        ...(target === "BATCH" ? { batchId } : {}),
        ...(scheduledAt ? { scheduledAt } : {}),
      }
      if (isEdit) {
        await api.patch(`/mentor/announcements/${announcement!.id}`, payload)
        toast.success("Announcement updated.")
      } else {
        await api.post("/mentor/announcements", payload)
        toast.success("Announcement created.")
      }
      onOpenChange(false)
      onSaved()
    } catch (error) {
      toast.error(getErrorMessage(error))
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="max-h-[90vh] overflow-y-auto sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>{isEdit ? "Edit Announcement" : "New Announcement"}</DialogTitle>
        </DialogHeader>
        <div className="grid gap-4">
          <div className="space-y-2">
            <Label htmlFor="title">Title</Label>
            <Input id="title" value={title} onChange={(e) => setTitle(e.target.value)} />
          </div>
          <div className="space-y-2">
            <Label>Audience</Label>
            <Select value={target} onValueChange={(v) => setTarget(v ?? "ALL")}>
              <SelectTrigger className="w-full text-sm">
                <SelectValue className="text-sm" />
              </SelectTrigger>
              <SelectContent>
                {TARGETS.map((t) => (
                  <SelectItem key={t.value} value={t.value}>
                    {t.label}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>
          {target === "BATCH" ? (
            <div className="space-y-2">
              <Label>Batch</Label>
              <Select value={batchId} onValueChange={(v) => setBatchId(v ?? "")}>
                <SelectTrigger className="w-full text-sm">
                  <SelectValue className="text-sm" placeholder="Select batch">
                    {(value) => batches.find((batch) => batch.id === value)?.name ?? "Select batch"}
                  </SelectValue>
                </SelectTrigger>
                <SelectContent>
                  {batches.map((batch) => (
                    <SelectItem key={batch.id} value={batch.id}>
                      {batch.name} ({batch.code})
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
          ) : null}
          <div className="space-y-2">
            <Label htmlFor="scheduled">Schedule (optional)</Label>
            <Input
              id="scheduled"
              type="datetime-local"
              value={scheduledAt}
              onChange={(e) => setScheduledAt(e.target.value)}
            />
          </div>
          <div className="space-y-2">
            <Label htmlFor="content">Content</Label>
            <Textarea
              id="content"
              rows={5}
              value={content}
              onChange={(e) => setContent(e.target.value)}
            />
          </div>
        </div>
        <DialogFooter>
          <Button variant="outline" onClick={() => onOpenChange(false)} disabled={submitting}>
            Cancel
          </Button>
          <Button onClick={handleSubmit} disabled={submitting}>
            {submitting ? "Saving…" : isEdit ? "Save changes" : "Publish announcement"}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}
