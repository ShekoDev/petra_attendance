-- 1. Create junction table for site services
CREATE TABLE IF NOT EXISTS site_services (
    id SERIAL PRIMARY KEY,
    site_id INT REFERENCES sites(id) ON DELETE CASCADE,
    service_id INT REFERENCES services(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Create table for employee skill ratings
CREATE TABLE IF NOT EXISTS employee_skills (
    id SERIAL PRIMARY KEY,
    employee_id INT REFERENCES employees(id) ON DELETE CASCADE,
    skill_name TEXT NOT NULL, -- CORE, SCAN, REPAIR, CUTTING, REBARING
    rating INT CHECK (rating BETWEEN 0 AND 10),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(employee_id, skill_name)
);

-- 3. Update existing sites table (ensure id is present)
-- ALTER TABLE sites ADD COLUMN IF NOT EXISTS id SERIAL PRIMARY KEY; -- Run only if sites lacks PK

-- 4. Enable Row Level Security (RLS) if needed
ALTER TABLE site_services ENABLE ROW LEVEL SECURITY;
ALTER TABLE employee_skills ENABLE ROW LEVEL SECURITY;

-- 5. Create default policies (Access for all authenticated users)
CREATE POLICY "Public Access" ON site_services FOR ALL USING (true);
CREATE POLICY "Public Access" ON employee_skills FOR ALL USING (true);
