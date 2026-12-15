import { useEffect, useState } from 'react';
import { api } from '@/lib/api';

type Slot = {
  id: string; type: string; title: string; description?: string | null; startsAt: string; endsAt: string;
  mode: string; meetingLink?: string | null; location?: string | null; capacity: number; status: string;
  bookings?: Array<{ id: string; status: string; student: { firstName: string; lastName: string; email: string } }>;
};

export default function MentorSlotsPage() {
  const [slots, setSlots] = useState<Slot[]>([]);
  const [form, setForm] = useState({ type: 'PROJECT_DISCUSSION', title: '', description: '', startsAt: '', endsAt: '', mode: 'ONLINE', meetingLink: '', location: '', capacity: 1 });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const load = async () => {
    const res = await api.get('/mentor/slots');
    setSlots(res.data.data || []);
  };
  useEffect(() => { load().catch(() => {}); }, []);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault(); setError(''); setLoading(true);
    try {
      await api.post('/mentor/slots', { ...form, capacity: Number(form.capacity) });
      setForm({ type: 'PROJECT_DISCUSSION', title: '', description: '', startsAt: '', endsAt: '', mode: 'ONLINE', meetingLink: '', location: '', capacity: 1 });
      await load();
    } catch (err: any) { setError(err?.response?.data?.message || 'Failed to create slot'); }
    finally { setLoading(false); }
  };

  const remove = async (id: string) => { await api.delete(`/mentor/slots/${id}`); await load(); };

  return (
    <div style={{ padding: 24 }}>
      <h1 style={{ fontSize: 24, fontWeight: 700, marginBottom: 16 }}>Project Discussion / Mock Interview Slots</h1>
      <form onSubmit={submit} style={{ display: 'grid', gap: 10, maxWidth: 720, marginBottom: 24, padding: 16, border: '1px solid #e5e7eb', borderRadius: 8 }}>
        <select value={form.type} onChange={e => setForm({ ...form, type: e.target.value })}>
          <option value="PROJECT_DISCUSSION">Project Discussion</option>
          <option value="MOCK_INTERVIEW">Mock Interview</option>
        </select>
        <input placeholder="Title" value={form.title} onChange={e => setForm({ ...form, title: e.target.value })} required />
        <textarea placeholder="Description (optional)" value={form.description} onChange={e => setForm({ ...form, description: e.target.value })} />
        <label>Starts at <input type="datetime-local" value={form.startsAt} onChange={e => setForm({ ...form, startsAt: e.target.value })} required /></label>
        <label>Ends at <input type="datetime-local" value={form.endsAt} onChange={e => setForm({ ...form, endsAt: e.target.value })} required /></label>
        <select value={form.mode} onChange={e => setForm({ ...form, mode: e.target.value })}>
          <option value="ONLINE">Online</option>
          <option value="OFFLINE">Offline</option>
        </select>
        <input placeholder="Meeting link (optional)" value={form.meetingLink} onChange={e => setForm({ ...form, meetingLink: e.target.value })} />
        <input placeholder="Location (optional)" value={form.location} onChange={e => setForm({ ...form, location: e.target.value })} />
        <label>Capacity <input type="number" min={1} value={form.capacity} onChange={e => setForm({ ...form, capacity: Number(e.target.value) })} /></label>
        {error && <div style={{ color: 'crimson' }}>{error}</div>}
        <button disabled={loading} type="submit">{loading ? 'Creating...' : 'Create Slot'}</button>
      </form>

      <h2 style={{ fontSize: 18, fontWeight: 600, marginBottom: 8 }}>Your slots</h2>
      <div style={{ display: 'grid', gap: 12 }}>
        {slots.map(slot => (
          <div key={slot.id} style={{ border: '1px solid #e5e7eb', borderRadius: 8, padding: 12 }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', gap: 12 }}>
              <div>
                <strong>{slot.title}</strong> <span style={{ fontSize: 12, color: '#666' }}>({slot.type})</span>
                <div style={{ fontSize: 13, color: '#444' }}>{new Date(slot.startsAt).toLocaleString()} — {new Date(slot.endsAt).toLocaleString()}</div>
                <div style={{ fontSize: 13 }}>{slot.mode} {slot.meetingLink ? `· ${slot.meetingLink}` : ''} {slot.location ? `· ${slot.location}` : ''}</div>
                <div style={{ fontSize: 13 }}>Capacity: {slot.capacity} · Booked: {slot.bookings?.filter(b=>b.status==='BOOKED').length || 0} · Status: {slot.status}</div>
                {slot.bookings && slot.bookings.length > 0 && <div style={{ fontSize: 12, marginTop: 6 }}>Bookings: {slot.bookings.map(b => `${b.student.firstName} ${b.student.lastName} (${b.student.email})`).join(', ')}</div>}
              </div>
              <button onClick={() => remove(slot.id)} style={{ height: 32 }}>Delete</button>
            </div>
          </div>
        ))}
        {slots.length === 0 && <div>No slots yet.</div>}
      </div>
    </div>
  );
}
