-- Elite Exam Prep database schema + seed data (PostgreSQL)
CREATE TABLE IF NOT EXISTS subjects (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  level VARCHAR(50) NOT NULL,
  code VARCHAR(20),
  UNIQUE(name, level)
);

CREATE TABLE IF NOT EXISTS papers (
  id SERIAL PRIMARY KEY,
  subject_id INT REFERENCES subjects(id) ON DELETE CASCADE,
  year INT NOT NULL,
  session VARCHAR(50),
  paper_type VARCHAR(50) NOT NULL,
  variant VARCHAR(10),
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100),
  email VARCHAR(150) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL
);

INSERT INTO subjects (name, level, code) VALUES
  ('Mathematics','A Level','9709'),
  ('Physics','A Level','9702'),
  ('Chemistry','A Level','9701'),
  ('Biology','IGCSE','0610'),
  ('Computer Science','IGCSE','0478'),
  ('Mathematics','IB','MAA-HL')
ON CONFLICT (name, level) DO NOTHING;

INSERT INTO papers (subject_id, year, session, paper_type, variant)
SELECT id, 2025, 'May/June', 'Question Paper', 'P1' FROM subjects WHERE name='Mathematics' AND level='A Level';
INSERT INTO papers (subject_id, year, session, paper_type, variant)
SELECT id, 2025, 'May/June', 'Mark Scheme', 'P1' FROM subjects WHERE name='Mathematics' AND level='A Level';
INSERT INTO papers (subject_id, year, session, paper_type, variant)
SELECT id, 2024, 'Oct/Nov', 'Question Paper', 'P2' FROM subjects WHERE name='Physics';
INSERT INTO papers (subject_id, year, session, paper_type, variant)
SELECT id, 2024, 'May/June', 'Question Paper', 'P1' FROM subjects WHERE name='Chemistry';
INSERT INTO papers (subject_id, year, session, paper_type, variant)
SELECT id, 2025, 'Feb/March', 'Question Paper', 'P1' FROM subjects WHERE name='Computer Science';
INSERT INTO papers (subject_id, year, session, paper_type, variant)
SELECT id, 2023, 'Oct/Nov', 'Mark Scheme', 'P2' FROM subjects WHERE name='Biology';
INSERT INTO papers (subject_id, year, session, paper_type, variant)
SELECT id, 2025, 'May', 'Question Paper', 'P1' FROM subjects WHERE name='Mathematics' AND level='IB';
INSERT INTO papers (subject_id, year, session, paper_type, variant)
SELECT id, 2023, 'May/June', 'Mark Scheme', 'P4' FROM subjects WHERE name='Physics';

INSERT INTO users (name, email, password)
VALUES ('Demo Student','student@elite.edu','exam123')
ON CONFLICT (email) DO NOTHING;
