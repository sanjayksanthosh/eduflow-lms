import { useEffect, useState } from "react"
import { KeyRound, Pencil, Save, UserRound, X } from "lucide-react"
import { toast } from "sonner"
import { api, getErrorMessage } from "@/lib/api"
import { PageHeader } from "@/components/shared/PageHeader"
import { PageLoader } from "@/components/shared/PageLoader"
import { ErrorState } from "@/components/shared/ErrorState"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Textarea } from "@/components/ui/textarea"
import { Badge } from "@/components/ui/badge"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Separator } from "@/components/ui/separator"
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar"
import { useAuth } from "@/context/AuthContext"
import { fullName, getInitials } from "@/lib/format"

interface MeResponse {
  id: string
  email: string
  firstName: string
  lastName: string
  phone: string | null
  address: string | null
  role: string
  status: string
  profileImage: string | null
  createdAt: string
  mentor?: {
    department: string | null
    qualification: string | null
    experience: number | null
    subjects: string[] | null
  } | null
}

export function ProfilePage({ description }: { description?: string }) {
  const { updateUser, logout } = useAuth()
  const [me, setMe] = useState<MeResponse | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  const [firstName, setFirstName] = useState("")
  const [lastName, setLastName] = useState("")
  const [phone, setPhone] = useState("")
  const [address, setAddress] = useState("")
  const [savingProfile, setSavingProfile] = useState(false)

  const [currentPassword, setCurrentPassword] = useState("")
  const [newPassword, setNewPassword] = useState("")
  const [confirmPassword, setConfirmPassword] = useState("")
  const [changingPassword, setChangingPassword] = useState(false)

  useEffect(() => {
    api
      .get("/auth/me")
      .then(({ data }) => {
        const u = data.data as MeResponse
        setMe(u)
        setFirstName(u.firstName)
        setLastName(u.lastName)
        setPhone(u.phone ?? "")
        setAddress(u.address ?? "")
      })
      .catch((err) => setError(getErrorMessage(err)))
      .finally(() => setLoading(false))
  }, [])

  const saveProfile = async (section: "all" | "personal" | "address" = "all"): Promise<boolean> => {
    if (section !== "address" && (!firstName.trim() || !lastName.trim())) {
      toast.error("First and last name are required.")
      return false
    }
    setSavingProfile(true)
    try {
      const payload = {
        ...(section !== "address" ? {
          firstName: firstName.trim(),
          lastName: lastName.trim(),
          phone: phone.trim() || undefined,
        } : {}),
        ...(section !== "personal" ? { address: address.trim() || undefined } : {}),
      }
      await api.patch("/profile", payload)
      if (me) {
        const updatedMe: MeResponse = {
          ...me,
          ...(section !== "address" ? {
            firstName: firstName.trim(),
            lastName: lastName.trim(),
            phone: phone.trim() || null,
          } : {}),
          ...(section !== "personal" ? { address: address.trim() || null } : {}),
        }
        updateUser(updatedMe as never)
        setMe(updatedMe)
      }
      toast.success("Profile updated.")
      return true
    } catch (err) {
      toast.error(getErrorMessage(err))
      return false
    } finally {
      setSavingProfile(false)
    }
  }

  const changePassword = async () => {
    if (!currentPassword || !newPassword || !confirmPassword) {
      toast.error("All password fields are required.")
      return
    }
    if (newPassword !== confirmPassword) {
      toast.error("New passwords do not match.")
      return
    }
    if (newPassword.length < 8 || !/[A-Z]/.test(newPassword) || !/[a-z]/.test(newPassword) || !/[0-9]/.test(newPassword)) {
      toast.error("Password must be 8+ characters with upper, lower and number.")
      return
    }
    setChangingPassword(true)
    try {
      await api.post("/auth/change-password", { currentPassword, newPassword })
      toast.success("Password changed. Please log in again.")
      setTimeout(() => void logout(), 1200)
    } catch (err) {
      toast.error(getErrorMessage(err))
    } finally {
      setChangingPassword(false)
    }
  }

  if (loading) return <PageLoader />
  if (error || !me) {
    return (
      <div className="space-y-6">
        <PageHeader title="My Profile" />
        <ErrorState message={error ?? "Failed to load profile."} onRetry={() => window.location.reload()} />
      </div>
    )
  }

  if (me.role === "MENTOR") {
    return (
      <MentorProfileView
        me={me}
        firstName={firstName}
        lastName={lastName}
        phone={phone}
        address={address}
        savingProfile={savingProfile}
        onFirstNameChange={setFirstName}
        onLastNameChange={setLastName}
        onPhoneChange={setPhone}
        onAddressChange={setAddress}
        onSaveProfile={saveProfile}
        currentPassword={currentPassword}
        newPassword={newPassword}
        confirmPassword={confirmPassword}
        changingPassword={changingPassword}
        onCurrentPasswordChange={setCurrentPassword}
        onNewPasswordChange={setNewPassword}
        onConfirmPasswordChange={setConfirmPassword}
        onChangePassword={changePassword}
      />
    )
  }

  return (
    <div className="space-y-6">
      <PageHeader title="My Profile" description={description ?? "Manage your account details."} />

      <Card className="overflow-hidden">
        <div className="h-28 bg-accent-soft" />
        <CardContent className="pt-0">
          <div className="relative -mt-10 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div className="flex items-end gap-4">
              <div className="rounded-full ring-4 ring-background">
                <Avatar size="lg" className="size-20">
                  <AvatarImage src={me.profileImage ?? undefined} alt={fullName(me.firstName, me.lastName)} />
                  <AvatarFallback className="text-2xl">{getInitials(me.firstName, me.lastName)}</AvatarFallback>
                </Avatar>
              </div>
              <div className="pb-1">
                <div className="flex flex-wrap items-center gap-2">
                  <h2 className="text-2xl font-bold ">{fullName(me.firstName, me.lastName)}</h2>
                  <Badge variant="secondary">{me.role}</Badge>
                  <Badge variant={me.status === "ACTIVE" ? "outline" : "destructive"}>{me.status}</Badge>
                </div>
                <p className="mt-1 text-sm text-muted-foreground">{me.email}</p>
              </div>
            </div>
            <div className="rounded-md bg-muted/60 px-4 py-3 text-center">
              <UserRound className="mx-auto mb-1 size-4 text-primary" />
              <p className="label-micro text-muted-foreground">Member since</p>
              <p className="mt-0.5 text-sm font-semibold">
                {new Date(me.createdAt).toLocaleDateString(undefined, { month: "short", year: "numeric" })}
              </p>
            </div>
          </div>
        </CardContent>
      </Card>

      <div className="grid gap-6 lg:grid-cols-2">
        <Card>
          <CardHeader>
            <CardTitle>Personal Information</CardTitle>
          </CardHeader>
          <CardContent className="space-y-4">
            <div className="stagger grid gap-4 sm:grid-cols-2">
              <div className="grid gap-2">
                <Label htmlFor="firstName">First name</Label>
                <Input id="firstName" value={firstName} onChange={(e) => setFirstName(e.target.value)} />
              </div>
              <div className="grid gap-2">
                <Label htmlFor="lastName">Last name</Label>
                <Input id="lastName" value={lastName} onChange={(e) => setLastName(e.target.value)} />
              </div>
            </div>
            <div className="grid gap-2">
              <Label htmlFor="email">Email</Label>
              <Input id="email" value={me.email} disabled />
            </div>
            <div className="grid gap-2">
              <Label htmlFor="phone">Phone</Label>
              <Input id="phone" value={phone} onChange={(e) => setPhone(e.target.value)} placeholder="+1 555 0000" />
            </div>
            <div className="grid gap-2">
              <Label htmlFor="address">Address</Label>
              <Input id="address" value={address} onChange={(e) => setAddress(e.target.value)} placeholder="Street, City" />
            </div>
            <Button onClick={() => void saveProfile("all")} disabled={savingProfile}>
              <Save /> {savingProfile ? "Saving…" : "Save changes"}
            </Button>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <KeyRound className="size-4" /> Change Password
            </CardTitle>
          </CardHeader>
          <CardContent className="space-y-4">
            <div className="grid gap-2">
              <Label htmlFor="currentPassword">Current password</Label>
              <Input
                id="currentPassword"
                type="password"
                value={currentPassword}
                onChange={(e) => setCurrentPassword(e.target.value)}
                autoComplete="current-password"
              />
            </div>
            <Separator />
            <div className="grid gap-2">
              <Label htmlFor="newPassword">New password</Label>
              <Input
                id="newPassword"
                type="password"
                value={newPassword}
                onChange={(e) => setNewPassword(e.target.value)}
                autoComplete="new-password"
              />
              <p className="text-xs text-muted-foreground">
                Minimum 8 characters with uppercase, lowercase and a number.
              </p>
            </div>
            <div className="grid gap-2">
              <Label htmlFor="confirmPassword">Confirm new password</Label>
              <Input
                id="confirmPassword"
                type="password"
                value={confirmPassword}
                onChange={(e) => setConfirmPassword(e.target.value)}
                autoComplete="new-password"
              />
            </div>
            <Button
              variant="outline"
              onClick={() => void changePassword()}
              disabled={changingPassword}
            >
              <KeyRound /> {changingPassword ? "Updating…" : "Update password"}
            </Button>
            <p className="text-xs text-muted-foreground">
              You will be signed out and need to log in with your new password.
            </p>
          </CardContent>
        </Card>
      </div>
    </div>
  )
}

interface MentorProfileViewProps {
  me: MeResponse
  firstName: string
  lastName: string
  phone: string
  address: string
  savingProfile: boolean
  onFirstNameChange: (value: string) => void
  onLastNameChange: (value: string) => void
  onPhoneChange: (value: string) => void
  onAddressChange: (value: string) => void
  onSaveProfile: (section: "personal" | "address") => Promise<boolean>
  currentPassword: string
  newPassword: string
  confirmPassword: string
  changingPassword: boolean
  onCurrentPasswordChange: (value: string) => void
  onNewPasswordChange: (value: string) => void
  onConfirmPasswordChange: (value: string) => void
  onChangePassword: () => Promise<void>
}

function MentorProfileView({
  me,
  firstName,
  lastName,
  phone,
  address,
  savingProfile,
  onFirstNameChange,
  onLastNameChange,
  onPhoneChange,
  onAddressChange,
  onSaveProfile,
  currentPassword,
  newPassword,
  confirmPassword,
  changingPassword,
  onCurrentPasswordChange,
  onNewPasswordChange,
  onConfirmPasswordChange,
  onChangePassword,
}: MentorProfileViewProps) {
  const [editingSection, setEditingSection] = useState<"personal" | "address" | null>(null)
  const mentorRole = me.mentor?.department || me.mentor?.qualification || "Mentor"

  const cancelEdit = () => {
    onFirstNameChange(me.firstName)
    onLastNameChange(me.lastName)
    onPhoneChange(me.phone ?? "")
    onAddressChange(me.address ?? "")
    setEditingSection(null)
  }

  const saveSection = async (section: "personal" | "address") => {
    if (await onSaveProfile(section)) setEditingSection(null)
  }

  return (
    <div className="mx-auto max-w-4xl space-y-4">
      <PageHeader title="My Profile" />

      <Card>
        <CardContent className="flex flex-col gap-4 p-5 sm:flex-row sm:items-center">
          <Avatar size="lg" className="size-14 shrink-0">
            <AvatarImage src={me.profileImage ?? undefined} alt={fullName(me.firstName, me.lastName)} />
            <AvatarFallback>{getInitials(me.firstName, me.lastName)}</AvatarFallback>
          </Avatar>
          <div className="min-w-0">
            <h2 className="text-base font-semibold">{fullName(me.firstName, me.lastName)}</h2>
            <p className="mt-0.5 text-xs font-medium text-foreground/80">{mentorRole}</p>
            <p className="mt-0.5 truncate text-xs text-muted-foreground">
              {me.address || "Add your address to complete your profile."}
            </p>
          </div>
        </CardContent>
      </Card>

      <Card>
        <CardHeader className="flex-row items-center justify-between gap-3">
          <CardTitle className="text-sm">Personal information</CardTitle>
          {editingSection === "personal" ? (
            <Button variant="ghost" size="sm" onClick={cancelEdit}><X /> Cancel</Button>
          ) : (
            <Button variant="outline" size="sm" className="rounded-full" onClick={() => setEditingSection("personal")}>
              Edit <Pencil />
            </Button>
          )}
        </CardHeader>
        <CardContent>
          {editingSection === "personal" ? (
            <div className="space-y-4">
              <div className="grid gap-4 sm:grid-cols-2">
                <div className="grid gap-1.5">
                  <Label htmlFor="mentorFirstName" className="text-xs text-muted-foreground">First name</Label>
                  <Input id="mentorFirstName" value={firstName} onChange={(event) => onFirstNameChange(event.target.value)} />
                </div>
                <div className="grid gap-1.5">
                  <Label htmlFor="mentorLastName" className="text-xs text-muted-foreground">Last name</Label>
                  <Input id="mentorLastName" value={lastName} onChange={(event) => onLastNameChange(event.target.value)} />
                </div>
                <div className="grid gap-1.5">
                  <Label htmlFor="mentorEmail" className="text-xs text-muted-foreground">Email address</Label>
                  <Input id="mentorEmail" value={me.email} disabled />
                </div>
                <div className="grid gap-1.5">
                  <Label htmlFor="mentorPhone" className="text-xs text-muted-foreground">Phone</Label>
                  <Input id="mentorPhone" value={phone} onChange={(event) => onPhoneChange(event.target.value)} />
                </div>
              </div>
              <div className="flex justify-end">
                <Button onClick={() => void saveSection("personal")} disabled={savingProfile}>
                  <Save /> {savingProfile ? "Saving…" : "Save changes"}
                </Button>
              </div>
            </div>
          ) : (
            <div className="grid gap-x-8 gap-y-4 sm:grid-cols-2">
              <ProfileValue label="First name" value={me.firstName} />
              <ProfileValue label="Last name" value={me.lastName} />
              <ProfileValue label="Email address" value={me.email} />
              <ProfileValue label="Phone" value={me.phone} />
              <ProfileValue label="Department" value={me.mentor?.department} />
              <ProfileValue label="Qualification" value={me.mentor?.qualification} />
            </div>
          )}
        </CardContent>
      </Card>

      <Card>
        <CardHeader className="flex-row items-center justify-between gap-3">
          <CardTitle className="text-sm">Address</CardTitle>
          {editingSection === "address" ? (
            <Button variant="ghost" size="sm" onClick={cancelEdit}><X /> Cancel</Button>
          ) : (
            <Button variant="outline" size="sm" className="rounded-full" onClick={() => setEditingSection("address")}>
              Edit <Pencil />
            </Button>
          )}
        </CardHeader>
        <CardContent>
          {editingSection === "address" ? (
            <div className="space-y-4">
              <div className="grid gap-1.5">
                <Label htmlFor="mentorAddress" className="text-xs text-muted-foreground">Address</Label>
                <Textarea id="mentorAddress" rows={3} value={address} onChange={(event) => onAddressChange(event.target.value)} placeholder="Street, city, state, postal code" />
              </div>
              <div className="flex justify-end">
                <Button onClick={() => void saveSection("address")} disabled={savingProfile}>
                  <Save /> {savingProfile ? "Saving…" : "Save changes"}
                </Button>
              </div>
            </div>
          ) : (
            <ProfileValue label="Address" value={me.address} />
          )}
        </CardContent>
      </Card>

      <details className="rounded-3xl border border-border bg-card p-5 shadow-card">
        <summary className="flex cursor-pointer list-none items-center gap-2 text-sm font-semibold">
          <KeyRound className="size-4 text-primary" /> Change password
        </summary>
        <div className="mt-4 grid gap-4 border-t border-border pt-4 sm:grid-cols-3">
          <div className="grid gap-1.5">
            <Label htmlFor="mentorCurrentPassword" className="text-xs text-muted-foreground">Current password</Label>
            <Input id="mentorCurrentPassword" type="password" value={currentPassword} onChange={(event) => onCurrentPasswordChange(event.target.value)} autoComplete="current-password" />
          </div>
          <div className="grid gap-1.5">
            <Label htmlFor="mentorNewPassword" className="text-xs text-muted-foreground">New password</Label>
            <Input id="mentorNewPassword" type="password" value={newPassword} onChange={(event) => onNewPasswordChange(event.target.value)} autoComplete="new-password" />
          </div>
          <div className="grid gap-1.5">
            <Label htmlFor="mentorConfirmPassword" className="text-xs text-muted-foreground">Confirm new password</Label>
            <Input id="mentorConfirmPassword" type="password" value={confirmPassword} onChange={(event) => onConfirmPasswordChange(event.target.value)} autoComplete="new-password" />
          </div>
          <div className="sm:col-span-3 sm:flex sm:justify-end">
            <Button variant="outline" onClick={() => void onChangePassword()} disabled={changingPassword}>
              <KeyRound /> {changingPassword ? "Updating…" : "Update password"}
            </Button>
          </div>
        </div>
      </details>
    </div>
  )
}

function ProfileValue({ label, value }: { label: string; value: string | number | null | undefined }) {
  return (
    <div className="min-w-0 space-y-1">
      <p className="text-xs text-muted-foreground">{label}</p>
      <p className="break-words text-sm font-medium">{value || "Not provided"}</p>
    </div>
  )
}
