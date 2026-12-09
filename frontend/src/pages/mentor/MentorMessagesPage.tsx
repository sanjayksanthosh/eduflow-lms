import { useEffect, useRef, useState } from "react"
import { MessageSquare, Send } from "lucide-react"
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

interface ChatMessage {
  id: string
  content: string
  createdAt: string
  recipientId: string | null
  sender: { id: string; firstName: string; lastName: string; role: string; profileImage: string | null }
}

export function MentorMessagesPage() {
  const { user } = useAuth()
  const [batches, setBatches] = useState<MentorBatchSummary[]>([])
  const [batchId, setBatchId] = useState("")
  const [messages, setMessages] = useState<ChatMessage[]>([])
  const [loading, setLoading] = useState(false)
  const [sending, setSending] = useState(false)
  const [content, setContent] = useState("")
  const [error, setError] = useState<string | null>(null)
  const endRef = useRef<HTMLDivElement>(null)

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

  const handleBatchChange = (value: string) => {
    setBatchId(value)
    setMessages([])
    void loadMessages(value)
  }

  const sendMessage = async () => {
    if (!batchId || !content.trim()) return
    setSending(true)
    try {
      await api.post(`/mentor/batches/${batchId}/messages`, {
        content: content.trim(),
      })
      setContent("")
      void loadMessages(batchId)
    } catch (err) {
      toast.error(getErrorMessage(err))
    } finally {
      setSending(false)
    }
  }

  return (
    <div className="space-y-6">
      <PageHeader title="Messages" description="Chat with your batch students." />

      <div className="flex flex-col gap-3 sm:flex-row sm:items-end">
        <div className="grid gap-2">
          <Label htmlFor="batch">Batch</Label>
          <Select value={batchId} onValueChange={(v) => handleBatchChange(v ?? "")}>
            <SelectTrigger id="batch" className="w-full text-sm sm:w-64">
              <SelectValue className="text-sm" placeholder="Select batch">
                {(value) => batches.find((batch) => batch.id === value)?.name ?? "Select batch"}
              </SelectValue>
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
      </div>

      {!batchId ? (
        <EmptyState
          icon={MessageSquare}
          title="Select a batch"
          description="Choose a batch to start a conversation."
        />
      ) : messages.length === 0 ? (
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
                      <p className="text-sm whitespace-pre-wrap">{message.content}</p>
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
        <div className="flex items-center gap-2">
          <Input
            value={content}
            placeholder={`Message ${batches.find((batch) => batch.id === batchId)?.name ?? "batch"}…`}
            onChange={(event) => setContent(event.target.value)}
            onKeyDown={(event) => {
              if (event.key === "Enter" && !event.shiftKey) {
                event.preventDefault()
                void sendMessage()
              }
            }}
          />
          <Button onClick={sendMessage} disabled={sending || !content.trim()}>
            <Send /> Send
          </Button>
        </div>
      ) : null}
    </div>
  )
}
