# WEB APP PROJECT
A project to learn how to build a project
# AI Career Assistant

AI Career Assistant là một web app giúp người dùng upload CV PDF, dùng AI để trích xuất thông tin có cấu trúc như kỹ năng, kinh nghiệm, thông tin cá nhân, sau đó lưu vào database để phục vụ phân tích CV và matching với Job Description sau này.

---

## 1. Project Goal

Mục tiêu MVP:

```text
User upload CV PDF
↓
Backend đọc nội dung CV
↓
AI trích xuất dữ liệu có cấu trúc
↓
Lưu vào PostgreSQL
↓
Trả kết quả cho user
```

MVP chưa làm:

```text
Login/Register
React UI đẹp
Job matching
Dashboard
Payment
Deploy cloud
```

Các phần này sẽ làm sau khi backend MVP chạy ổn.

---

## 2. System Architecture

```text
User / Browser
      ↓
FastAPI Backend
      ↓
PDF Text Extraction
      ↓
Gemini AI API
      ↓
PostgreSQL / Supabase
      ↓
API Response
```

### Component Roles

```text
Frontend
- Sau này dùng React
- Giao diện upload CV
- Hiển thị kết quả AI parse

Backend
- Dùng FastAPI
- Nhận file PDF
- Extract text từ PDF
- Gọi Gemini API
- Validate JSON
- Insert vào database

Database
- Dùng PostgreSQL/Supabase
- Lưu user
- Lưu CV raw text
- Lưu skill
- Lưu work experience
- Lưu event hành vi user

AI Service
- Dùng Gemini API
- Nhận raw CV text
- Trả structured JSON
```

---

## 3. MVP Data Flow

```text
Step 1: User upload CV PDF

Step 2: FastAPI nhận file

Step 3: Backend dùng pdfplumber để extract raw text

Step 4: Backend gửi raw text cho Gemini

Step 5: Gemini trả về structured JSON

Step 6: Backend validate JSON

Step 7: Backend lưu dữ liệu vào PostgreSQL

Step 8: Backend trả kết quả cho user
```

---

## 4. Repository Structure

```text
ai-career-assistant/
├── backend/
│   ├── app/
│   │   ├── main.py
│   │   ├── db.py
│   │   ├── models.py
│   │   ├── schemas.py
│   │   ├── services/
│   │   │   ├── pdf_service.py
│   │   │   └── ai_service.py
│   │   └── routers/
│   │       └── cv_router.py
│   ├── requirements.txt
│   ├── .env.example
│   └── Dockerfile
│
├── frontend/
│   └── README.md
│
├── database/
│   └── schema.sql
│
├── docs/
│   └── architecture.md
│
├── .gitignore
└── README.md
```

---

## 5. Database Design - MVP

### Main Entities

```text
users
- Người dùng

cvs
- Mỗi lần upload CV là một record

skills
- Từ điển kỹ năng chuẩn

cv_skills
- Bảng nối giữa CV và Skill

work_experiences
- Kinh nghiệm làm việc trong CV

user_events
- Log hành vi người dùng
```

### Schema

```sql
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name TEXT,
    email TEXT UNIQUE,
    gender TEXT,
    date_of_birth DATE,
    location TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE cvs (
    cv_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    file_name TEXT,
    raw_text TEXT NOT NULL,
    target_role TEXT,
    target_field TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE skills (
    skill_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    skill_name TEXT UNIQUE NOT NULL,
    skill_type TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE cv_skills (
    cv_id UUID REFERENCES cvs(cv_id) ON DELETE CASCADE,
    skill_id UUID REFERENCES skills(skill_id) ON DELETE CASCADE,
    level_score NUMERIC(4,2),
    evidence_text TEXT,
    PRIMARY KEY (cv_id, skill_id)
);

CREATE TABLE work_experiences (
    experience_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cv_id UUID REFERENCES cvs(cv_id) ON DELETE CASCADE,
    company TEXT,
    role TEXT,
    description TEXT,
    start_date DATE,
    end_date DATE
);

CREATE TABLE user_events (
    event_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(user_id) ON DELETE SET NULL,
    cv_id UUID REFERENCES cvs(cv_id) ON DELETE SET NULL,
    event_name TEXT NOT NULL,
    event_time TIMESTAMPTZ DEFAULT NOW(),
    metadata JSONB
);
```

---

## 6. Environment Variables

Tạo file:

```text
backend/.env
```

Không commit file này lên GitHub.

```env
DATABASE_URL=postgresql://username:password@host:5432/database_name
GEMINI_API_KEY=your_gemini_api_key
```

Tạo file mẫu để commit:

```text
backend/.env.example
```

```env
DATABASE_URL=postgresql://username:password@host:5432/database_name
GEMINI_API_KEY=your_gemini_api_key
```

---

## 7. Backend Build Steps

### Step 1: Create backend environment

```bash
cd backend
python -m venv .venv
```

Activate virtual environment:

```bash
.venv\Scripts\activate
```

### Step 2: Install dependencies

```bash
pip install fastapi uvicorn sqlalchemy psycopg2-binary python-dotenv pdfplumber google-generativeai python-multipart
```

Save dependencies:

```bash
pip freeze > requirements.txt
```

### Step 3: Create FastAPI entry point

File:

```text
backend/app/main.py
```

Mục tiêu:

```text
- Tạo FastAPI app
- Include router upload CV
- Test endpoint /health
```

### Step 4: Create database connection

File:

```text
backend/app/db.py
```

Mục tiêu:

```text
- Đọc DATABASE_URL từ .env
- Tạo SQLAlchemy engine
- Test SELECT NOW()
```

### Step 5: Create PDF service

File:

```text
backend/app/services/pdf_service.py
```

Mục tiêu:

```text
- Nhận file PDF
- Extract text bằng pdfplumber
- Trả raw_text
```

### Step 6: Create AI service

File:

```text
backend/app/services/ai_service.py
```

Mục tiêu:

```text
- Nhận raw_text
- Gọi Gemini API
- Yêu cầu Gemini trả JSON
- Parse JSON thành Python dict
```

### Step 7: Create CV upload API

File:

```text
backend/app/routers/cv_router.py
```

Endpoint MVP:

```http
POST /api/cv/upload
```

Input:

```text
PDF file
```

Output:

```json
{
  "cv_id": "...",
  "file_name": "...",
  "extracted_data": {
    "full_name": "...",
    "email": "...",
    "skills": [],
    "work_experiences": []
  }
}
```

### Step 8: Insert data into database

Backend cần insert:

```text
users
cvs
skills
cv_skills
work_experiences
user_events
```

### Step 9: Run backend locally

```bash
uvicorn app.main:app --reload
```

Open Swagger:

```text
http://127.0.0.1:8000/docs
```

Test upload PDF tại Swagger.

---

## 8. Git Workflow

### First commit

```bash
git init
git add .
git commit -m "Initial project structure"
```

### Create feature branch

```bash
git checkout -b feature/setup-backend
```

### Commit changes

```bash
git add .
git commit -m "Setup FastAPI backend"
```

### Push to GitHub

```bash
git push origin feature/setup-backend
```

### Pull Request

Tạo Pull Request từ:

```text
feature/setup-backend
```

vào:

```text
main
```

---

## 9. Build Roadmap

### Phase 1: Backend MVP

```text
1. Setup repo
2. Setup database schema
3. Setup FastAPI
4. Connect PostgreSQL
5. Upload PDF
6. Extract raw text
7. Call Gemini
8. Save structured data
9. Test bằng Swagger
```

### Phase 2: Add React Frontend

```text
1. Setup React Vite
2. Create upload page
3. Call FastAPI upload endpoint
4. Show extracted result
5. Handle loading/error state
```

### Phase 3: Add Job Description Matching

```text
1. Create job_descriptions table
2. Create jd_skills table
3. Create match_results table
4. User nhập JD
5. AI extract skill từ JD
6. Compare CV skills vs JD skills
7. Show match score and skill gap
```

### Phase 4: Product Analytics

```text
1. Track user_events
2. Build funnel:
   - Upload CV
   - Parse CV success
   - Upload JD
   - Analyze match
3. Create summary tables
4. Build Power BI dashboard
```

### Phase 5: Deployment

```text
1. Dockerize backend
2. Deploy backend to Azure App Service
3. Deploy frontend to Azure Static Web Apps
4. Store secrets in Azure App Settings
5. Add GitHub Actions CI/CD
```

---

## 10. Future Tables

Sau MVP có thể bổ sung:

```sql
CREATE TABLE job_descriptions (
    jd_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    job_title TEXT,
    company TEXT,
    raw_text TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE jd_skills (
    jd_id UUID REFERENCES job_descriptions(jd_id) ON DELETE CASCADE,
    skill_id UUID REFERENCES skills(skill_id) ON DELETE CASCADE,
    required_level NUMERIC(4,2),
    priority TEXT,
    PRIMARY KEY (jd_id, skill_id)
);

CREATE TABLE match_results (
    match_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cv_id UUID REFERENCES cvs(cv_id) ON DELETE CASCADE,
    jd_id UUID REFERENCES job_descriptions(jd_id) ON DELETE CASCADE,
    match_score NUMERIC(5,2),
    missing_skills JSONB,
    recommendation TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

## 11. Key Concepts

```text
Repo
- Nơi lưu code và tài liệu project

Database
- Nơi lưu sự thật của hệ thống

Backend
- Nơi xử lý logic

Frontend
- Nơi người dùng tương tác

API
- Cầu nối giữa frontend và backend

AI Service
- Dịch vụ hỗ trợ phân tích nội dung

Event Tracking
- Lưu hành vi người dùng để phân tích sản phẩm

OLTP
- Database phục vụ app chạy hằng ngày

OLAP
- Database/bảng summary phục vụ báo cáo và insight
```

---

## 12. Current MVP Definition

MVP được xem là hoàn thành khi:

```text
1. Upload được 1 file CV PDF
2. Extract được raw text
3. Gọi Gemini và nhận structured JSON
4. Lưu được dữ liệu vào PostgreSQL
5. Log được event Upload_CV
6. Test thành công trên Swagger
```
