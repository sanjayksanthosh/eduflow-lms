import { useEffect, useState } from 'react';
import { api } from '@/lib/api';

type Slot = { id: string; type: string; title: string; description?: string | null; startsAt: string; endsAt: string; mode: string; meetingLink?: string | null; location?: string | null; capacity: number; status: string; mentor?: { firstName: string; lastName: string; email: string }; bookings?: { id: string }[]; };
type Booking = { id: string; status: string; slot: Slot };
type Submission = { id: string; title: string; description?: string | null; projectUrl?: string | null; fileUrl?: string | null; fileName?: string | null; status: string; submittedAt: string; feedback?: string | null };

export default function StudentProjectsPage() {
  const [slots, setSlots] = useState<Slot[]>([]);
  const [bookings, setBookings] = useState<Booking[]>([]);
  const [subs, setSubs] = useState<Submission[]>([]);
  const [title, setTitle] = useState('');
  const [description, setDescription] = useState('');
  const [projectUrl, setProjectUrl] = useState('');
  const [file, setFile] = useState<File | null>(null);
  const [msg, setMsg] = useState('');
  const [err, setErr] = useState('');

  const load = async () => {
    const [s, b, p] = await Promise.all([api.get('/student/slots'), api.get('/student/slot-bookings'), api.get('/student/projects')]);
    setSlots(s.data.data || []); setBookings(b.data.data || []); setSubs(p.data.data || []);
  };
  useEffect(() => { load().catch(() => {}); }, []);

  const book = async (id: string) => { setErr(''); setMsg(''); try { await api.post(`/student/slots/${id}/book`, {}); setMsg('Slot booked'); await load(); } catch (e: any) { setErr(e?.response?.data?.message || 'Booking failed'); } };
  const cancel = async (id: string) => { await api.patch(`/student/slot-bookings/${id}/cancel`); await load(); };

  const submit = async (e: React.FormEvent) => {
    e.preventDefault(); setErr(''); setMsg('');
    try {
      const fd = new FormData();
      fd.append('title', title); fd.append('description', description); fd.append('projectUrl', projectUrl);
      if (file) fd.append('file', file);
      await api.post('/student/projects', fd, { headers: { 'Content-Type': 'multipart/form-data' } });
      setTitle(''); setDescription(''); setProjectUrl(''); setFile(null);
      setMsg('Project submitted'); await load();
    } catch (e: any) { setErr(e?.response?.data?.message || 'Submit failed'); }
  };

  return (
    <div style={{ padding: 24, display: 'grid', gap: 24 }}>
      <div>
        <h1 style={{ fontSize: 24, fontWeight: 700 }}>Projects & Interviews</h1>
        <p style={{ color: '#555' }}>Upload your completed project and book a project discussion / mock interview slot.</p>
      </div>

      {msg && <div style={{ color: 'green' }}>{msg}</div>}
      {err && <div style={{ color: 'crimson' }}>{err}</div>}

      <section style={{ border: '1px solid #e5e7eb', borderRadius: 8, padding: 16 }}>
        <h2 style={{ fontSize: 18, fontWeight: 600, marginBottom: 10 }}>Upload completed project</h2>
        <form onSubmit={submit} style={{ display: 'grid', gap: 10, maxWidth: 720 }}>
          <input placeholder="Project title" value={title} onChange={e => setTitle(e.target.value)} required />
          <textarea placeholder="Description (optional)" value={description} onChange={e => setDescription(e.target.value)} />
          <input placeholder="Project link (GitHub / Drive / deployed URL / any link)" value={projectUrl} onChange={e => setProjectUrl(e.target.value)} />
          <label>File (any file/image/zip/pdf etc, optional if link provided)
            <input type="file" onChange={e => setFile(e.target.files?.[0] || null)} />
          </label>
          <button type="submit">Submit project</button>
        </form>

        <h3 style={{ marginTop: 16, fontWeight: 600 }}>My submissions</h3>
        <div style={{ display: 'grid', gap: 8, marginTop: 8 }}>
          {subs.map(s => (
            <div key={s.id} style={{ border: '1px solid #eee', borderRadius: 6, padding: 10 }}>
              <div><strong>{s.title}</strong> <span style={{ fontSize: 12, color: '#666' }}>({s.status})</span></div>
              {s.projectUrl && <div><a href={s.projectUrl} target="_blank" rel="noreferrer">{s.projectUrl}</a></div>}
              {s.fileUrl && <div><a href={s.fileUrl} target="_blank" rel="noreferrer">{s.fileName || 'File'}</a></div>}
              {s.feedback && <div style={{ fontSize: 13, color: '#444' }}>Feedback: {s.feedback}</div>}
              <div style={{ fontSize: 12, color: '#666' }}>{new Date(s.submittedAt).toLocaleString()}</div>
            </div>
          ))}
          {subs.length === 0 && <div>No submissions yet.</div>}
        </div>
      </section>

      <section style={{ border: '1px solid #e5e7eb', borderRadius: 8, padding: 16 }}>
        <h2 style={{ fontSize: 18, fontWeight: 600, marginBottom: 10 }}>Available mentor slots</h2>
        <div style={{ display: 'grid', gap: 8 }}>
          {slots.map(slot => (
            <div key={slot.id} style={{ border: '1px solid #eee', borderRadius: 6, padding: 10, display: 'flex', justifyContent: 'space-between', gap: 12 }}>
              <div>
                <strong>{slot.title}</strong> <span style={{ fontSize: 12, color: '#666' }}>({slot.type})</span>
                <div style={{ fontSize: 13 }}>{new Date(slot.startsAt).toLocaleString()} — {new Date(slot.endsAt).toLocaleString()}</div>
                <div style={{ fontSize: 13 }}>{slot.mode} {slot.meetingLink ? `· ${slot.meetingLink}` : ''}{slot.location ? `· ${slot.location}` : ''}</div>
                <div style={{ fontSize: 12, color: '#666' }}>Mentor: {slot.mentor ? `${slot.mentor.firstName} ${slot.mentor.lastName}` : ''} · {slot.bookings?.length || 0}/{slot.capacity} booked</div>
              </div>
              <button onClick={() => book(slot.id)}>Book</button>
            </div>
          ))}
          {slots.length === 0 && <div>No open slots right now.</div>}
        </div>

        <h3 style={{ marginTop: 16, fontWeight: 600 }}>My bookings</h3>
        <div style={{ display: 'grid', gap: 8, marginTop: 8 }}>
          {bookings.map(b => (
            <div key={b.id} style={{ border: '1px solid #eee', borderRadius: 6, padding: 10, display: 'flex', justifyContent: 'space-between' }}>
              <div>
                <strong>{b.slot?.title}</strong> <span style={{ fontSize: 12 }}>({b.status})</span>
                <div style={{ fontSize: 13 }}>{b.slot ? new Date(b.slot.startsAt).toLocaleString() : ''}</div>
              </div>
              {b.status === 'BOOKED' && <button onClick={() => cancel(b.id)}>Cancel</button>}
            </div>
          ))}
          {bookings.length === 0 && <div>No bookings yet.</div>}
        </div>
      </section>
    </div>
  );
}
