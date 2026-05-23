-- 1. employees
CREATE TABLE employees (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  job_title TEXT DEFAULT 'عامل',
  skill_level TEXT DEFAULT 'عامل',
  is_active BOOLEAN DEFAULT true,
  is_driver BOOLEAN DEFAULT false,
  image_url TEXT,
  phone TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- 2. sites
CREATE TABLE sites (
  id SERIAL PRIMARY KEY,
  site_name TEXT NOT NULL,
  location TEXT,
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  workers_count INTEGER DEFAULT 4,
  image_url TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP DEFAULT NOW()
);

-- 3. daily_distribution
CREATE TABLE daily_distribution (
  id SERIAL PRIMARY KEY,
  employee_id INTEGER REFERENCES employees(id) ON DELETE CASCADE,
  site_id INTEGER REFERENCES sites(id) ON DELETE CASCADE,
  date DATE NOT NULL,
  shift_type TEXT NOT NULL,
  status TEXT DEFAULT 'Working',
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(employee_id, date, shift_type)
);

-- 4. vacations
CREATE TABLE vacations (
  id SERIAL PRIMARY KEY,
  employee_id INTEGER REFERENCES employees(id) ON DELETE CASCADE,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  type TEXT DEFAULT 'إجازة',
  created_at TIMESTAMP DEFAULT NOW()
);

-- 5. equipment
CREATE TABLE equipment (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  is_working BOOLEAN DEFAULT true,
  site_id INTEGER REFERENCES sites(id),
  created_at TIMESTAMP DEFAULT NOW()
);

-- 6. services
CREATE TABLE services (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  category TEXT,
  unit_price DOUBLE PRECISION DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW()
);

-- 7. services_skills
CREATE TABLE services_skills (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  skill_level_required TEXT DEFAULT 'عامل',
  description TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- 8. employee_skills (junction table)
CREATE TABLE employee_skills (
  id SERIAL PRIMARY KEY,
  employee_id INTEGER REFERENCES employees(id) ON DELETE CASCADE,
  skill_id INTEGER REFERENCES services_skills(id) ON DELETE CASCADE,
  UNIQUE(employee_id, skill_id)
);

-- Enable RLS and policies for all tables
ALTER TABLE employees ENABLE ROW LEVEL SECURITY;
ALTER TABLE sites ENABLE ROW LEVEL SECURITY;
ALTER TABLE daily_distribution ENABLE ROW LEVEL SECURITY;
ALTER TABLE vacations ENABLE ROW LEVEL SECURITY;
ALTER TABLE equipment ENABLE ROW LEVEL SECURITY;
ALTER TABLE services ENABLE ROW LEVEL SECURITY;
ALTER TABLE services_skills ENABLE ROW LEVEL SECURITY;
ALTER TABLE employee_skills ENABLE ROW LEVEL SECURITY;

-- Allow all for authenticated users
CREATE POLICY "Allow all" ON employees FOR ALL USING (true);
CREATE POLICY "Allow all" ON sites FOR ALL USING (true);
CREATE POLICY "Allow all" ON daily_distribution FOR ALL USING (true);
CREATE POLICY "Allow all" ON vacations FOR ALL USING (true);
CREATE POLICY "Allow all" ON equipment FOR ALL USING (true);
CREATE POLICY "Allow all" ON services FOR ALL USING (true);
CREATE POLICY "Allow all" ON services_skills FOR ALL USING (true);
CREATE POLICY "Allow all" ON employee_skills FOR ALL USING (true);

-- Storage buckets
-- Note: Requires storage extension enabled
INSERT INTO storage.buckets (id, name, public)
VALUES ('employee_images', 'employee_images', true)
ON CONFLICT (id) DO NOTHING;

INSERT INTO storage.buckets (id, name, public)
VALUES ('site-images', 'site-images', true)
ON CONFLICT (id) DO NOTHING;
