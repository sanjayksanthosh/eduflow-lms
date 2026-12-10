import { useEffect, useRef, useState } from "react"
import { MessageSquare, Paperclip, Send, User } from "lucide-react"
import { toast } from "sonner"
import { api, getErrorMessage } from "@/lib/api"
import { PageHeader } from "@/components/shared/PageHeader"
import { PageLoader } from "@/components/shared/PageLoader"
import { ErrorState } from "@/components/shared/ErrorState"
import { EmptyState } from "@/components/shared/EmptyState"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Card, CardContent } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { useAuth } from "@/context/AuthContext"
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select"
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar"
import { fullName, getInitials, timeAgo } from "@/lib/format"
import { cn } from "@/lib/utils"

interface MentorBatchSummary {
  id: string
  name: string
  code: string
}

interface BatchStudent {
  id: string
  userId: string
  user: { firstName: string; lastName: string; email: string; profileImage: string | null }
}

interface ChatMessage {
  id: string
  content: string
  attachmentUrl?: string | null
  createdAt: string
  recipientId: string | null
  sender: { id: string; firstName: string; lastName: string; role: string; profileImage: string | null }
}

function isImageUrl(url: string) {
  return /(\.(jpg|jpeg|png|gif|webp|bmp|svg|heic|heif)(\?|$))/i.test(url)
}

export function MentorMessagesPage() {
  const { user } = useAuth()
  const [batches, setBatches] = useState<MentorBatchSummary[]>([])
  const [batchId, setBatchId] = useState("")
  const [students, setStudents] = useState<BatchStudent[]>([])
  const [recipientId, setRecipientId] = useState("all")
  const [messages, setMessages] = useState<ChatMessage[]>([])
  const [loading, setLoading] = useState(false)
  const [sending, setSending] = useState(false)
  const [content, setContent] = useState("")
  const [file, setFile] = useState<File | null>(null)
  const [error, setError] = useState<string | null>(null)
  const endRef = useRef<HTMLDivElement>(null)
  const fileRef = useRef<HTMLInputElement>(null)

  useEffect(() => {
    api
      .get("/mentor/batches")
      .then(({ data }) => setBatches((data.data as MentorBatchSummary[]) ?? []))
      .catch(() => setBatches([]))
  }, [])

  useEffect(() => {
    endRef.current?.scrollIntoView({ behavior: "smooth" })
  }, [messages])

  const loadMessages = async (id: string) => {
    if (!id) return
    setLoading(true)
    setError(null)
    try {
      const { data } = await api.get(`/mentor/batches/${id}/messages`)
      setMessages((data.data as ChatMessage[]) ?? [])
    } catch (err) {
      setError(getErrorMessage(err))
    } finally {
      setLoading(false)
    }
  }

  const loadStudents = async (id: string) => {
    if (!id) return
    try {
      const { data } = await api.get(`/mentor/batches/${id}`)
      setStudents((data.data as { students: BatchStudent[] })?.students ?? [])
    } catch (err) {
      setStudents([])
      toast.error(getErrorMessage(err))
    }
  }

  const handleBatchChange = (value: string) => {
    setBatchId(value)
    setRecipientId("all")
    setMessages([])
    void loadMessages(value)
    void loadStudents(value)
  }

  const sendMessage = async () => {
    if (!batchId || (!content.trim() && !file)) return
    setSending(true)
    try {
      let attachmentUrl: string | undefined
      if (file) {
        const form = new FormData()
        form.append("file", file)
        const up = await api.post("/mentor/chat/attachment", form)
        attachmentUrl = (up.data.data as { url: string }).url
      }
      await api.post(`/mentor/batches/${batchId}/messages`, {
        content: content.trim(),
        attachmentUrl,
        recipientId: recipientId === "all" ? undefined : recipientId,
      })
      setContent("")
      setFile(null)
      if (fileRef.current) fileRef.current.value = ""
      void loadMessages(batchId)
    } catch (err) {
      toast.error(getErrorMessage(err))
    } finally {
      setSending(false)
    }
  }

  const selectedStudent = students.find((student) => student.userId === recipientId)

  return (
    <div className="space-y-6">
      <PageHeader title="Messages" description="Chat with your batch students." />

      <div className="flex flex-col gap-3 sm:flex-row sm:items-end">
        <div className="grid gap-2">
          <Label htmlFor="batch">Batch</Label>
          <Select value={batchId} onValueChange={(v) => handleBatchChange(v ?? "")}>
            <SelectTrigger id="batch" className="w-full sm:w-64">
              <SelectValue placeholder="Select batch" />
            </SelectTrigger>
            <SelectContent>
              {batches.map((b) => (
                <SelectItem key={b.id} value={b.id}>
                  {b.name} ({b.code})
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </div>
        {batchId && students.length > 0 ? (
          <div className="grid gap-2">
            <Label>Send to</Label>
            <Select value={recipientId} onValueChange={(value) => setRecipientId(value ?? "all")}>
              <SelectTrigger className="w-full sm:w-56">
                <SelectValue placeholder="Everyone" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">
                  <div className="flex items-center gap-2">
                    <MessageSquare className="size-3.5" />
                    Everyone in batch
                  </div>
                </SelectItem>
                {students.map((student) => (
                  <SelectItem key={student.userId} value={student.userId}>
                    <div className="flex items-center gap-2">
                      <User className="size-3.5" />
                      {fullName(student.user.firstName, student.user.lastName)}
                    </div>
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>
        ) : null}
      </div>

      {!batchId ? (
        <EmptyState
          icon={MessageSquare}
          title="Select a batch"
          description="Choose a batch to start a conversation."
        />
      ) : !loading && messages.length === 0 && !error ? (
        <EmptyState
          icon={MessageSquare}
          title="No messages"
          description="Start the conversation with your students."
        />
      ) : (
        <Card>
          <CardContent className="p-4">
            <div className="max-h-[60dvh] space-y-3 overflow-y-auto pr-1 lg:max-h-[55dvh]">
              {messages.map((message) => {
                const isMine = message.sender.id === user?.id
                const isPrivate = message.recipientId !== null
                return (
                  <div key={message.id} className={cn("flex", isMine ? "justify-end" : "justify-start")}>
                    <div
                      className={cn(
                        "max-w-[85%] rounded-lg border p-3 sm:max-w-[75%]",
                        isMine ? "bg-primary text-primary-foreground" : "bg-muted"
                      )}
                    >
                      {!isMine ? (
                        <div className="mb-1 flex items-center gap-2">
                          <Avatar size="sm">
                            <AvatarImage src={message.sender.profileImage ?? undefined} />
                            <AvatarFallback>{getInitials(message.sender.firstName, message.sender.lastName)}</AvatarFallback>
                          </Avatar>
                          <span className="text-xs font-medium opacity-80">
                            {fullName(message.sender.firstName, message.sender.lastName)}
                          </span>
                        </div>
                      ) : null}
                      {message.content ? <p className="text-sm whitespace-pre-wrap">{message.content}</p> : null}
                      {message.attachmentUrl ? (
                        isImageUrl(message.attachmentUrl) ? (
                          <a href={message.attachmentUrl} target="_blank" rel="noreferrer" className="mt-2 block">
                            <img src={message.attachmentUrl} alt="Attachment" className="max-h-56 rounded-md border object-contain" />
                          </a>
                        ) : (
                          <a href={message.attachmentUrl} target="_blank" rel="noreferrer" className={cn("mt-2 inline-flex items-center gap-1 text-xs underline", isMine ? "text-primary-foreground/90" : "text-primary")}>
                            <Paperclip className="size-3" /> Open attachment
                          </a>
                        )
                      ) : null}
                      <div className="mt-1 flex items-center gap-2">
                        <p className={cn("text-xs", isMine ? "opacity-70" : "text-muted-foreground")}>
                          {timeAgo(message.createdAt)}
                        </p>
                        {isPrivate ? <Badge variant="outline" className="text-[10px]">Private</Badge> : null}
                      </div>
                    </div>
                  </div>
                )
              })}
              <div ref={endRef} />
            </div>
          </CardContent>
        </Card>
      )}

      {error && messages.length === 0 ? (
        <ErrorState message={error} onRetry={() => batchId && loadMessages(batchId)} />
      ) : null}

      {loading && messages.length === 0 ? <PageLoader /> : null}

      {batchId ? (
        <div className="space-y-2">
          {file ? (
            <div className="flex items-center gap-2 text-xs text-muted-foreground">
              <Paperclip className="size-3" />
              <span className="truncate">{file.name}</span>
              <button
                className="underline"
                onClick={() => {
                  setFile(null)
                  if (fileRef.current) fileRef.current.value = ""
                }}
              >
                Remove
              </button>
            </div>
          ) : null}
          <div className="flex items-center gap-2">
            <input
              ref={fileRef}
              type="file"
              className="hidden"
              accept="image/*,video/*,audio/*,.pdf,.doc,.docx,.xls,.xlsx,.ppt,.pptx,.txt,.csv,.zip,.rar,.7z,.json,.xml"
              onChange={(event) => setFile(event.target.files?.[0] ?? null)}
            />
            <Button
              type="button"
              variant="outline"
              size="icon"
              onClick={() => fileRef.current?.click()}
              title="Attach file/photo/doc"
            >
              <Paperclip className="size-4" />
            </Button>
            <Input
              value={content}
              placeholder={
                selectedStudent
                  ? `Message ${fullName(selectedStudent.user.firstName, selectedStudent.user.lastName)}…`
                  : `Message ${batches.find((b) => b.id === batchId)?.name ?? "batch"}…`
              }
              onChange={(e) => setContent(e.target.value)}
              onKeyDown={(e) => {
                if (e.key === "Enter" && !e.shiftKey) {
                  e.preventDefault()
                  void sendMessage()
                }
              }}
            />
            <Button onClick={sendMessage} disabled={sending || (!content.trim() && !file)}>
              <Send /> Send
            </Button>
          </div>
        </div>
      ) : null}
    </div>
  )
}
