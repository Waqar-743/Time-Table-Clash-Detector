-- SQL Schema for Supabase

-- Create subjects table
CREATE TABLE public.subjects (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_email TEXT NOT NULL, -- Simplified for now, or use auth.uid() if using Supabase Auth
  title TEXT NOT NULL,
  day TEXT NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  room TEXT,
  subject_type TEXT,
  instructor TEXT,
  color TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable Row Level Security (RLS)
ALTER TABLE public.subjects ENABLE ROW LEVEL SECURITY;

-- Anyone holding the public anon key could previously read, change and
-- delete every row ("FOR ALL USING (true)"). Only signed-in users get access
-- now. They can read all subjects, because clash detection compares
-- timetables across users, but can only write rows tagged with their own email.
DROP POLICY IF EXISTS "Allow public access for demo" ON public.subjects;

CREATE POLICY "Signed-in users can read subjects" ON public.subjects
  FOR SELECT TO authenticated
  USING (true);

CREATE POLICY "Users can add their own subjects" ON public.subjects
  FOR INSERT TO authenticated
  WITH CHECK (lower(user_email) = lower(auth.jwt() ->> 'email'));

CREATE POLICY "Users can update their own subjects" ON public.subjects
  FOR UPDATE TO authenticated
  USING (lower(user_email) = lower(auth.jwt() ->> 'email'))
  WITH CHECK (lower(user_email) = lower(auth.jwt() ->> 'email'));

CREATE POLICY "Users can delete their own subjects" ON public.subjects
  FOR DELETE TO authenticated
  USING (lower(user_email) = lower(auth.jwt() ->> 'email'));
