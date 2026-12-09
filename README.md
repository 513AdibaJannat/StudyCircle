# StudyCircle — Peer-to-Peer Learning Platform

**Learn Together. Teach Together. Grow Together.**

StudyCircle is a full-stack university project: students register, ask and answer questions, find study partners, join study groups, exchange learning credits, send messages, and rate each other.

| Layer | Technology |
|-------|-----------|
| Frontend | React 18 + Vite (`http://localhost:5173`) |
| Backend | Node.js + Express (`http://localhost:5000`) |
| Database | MySQL 8 (MariaDB also works) |
| Security | bcrypt password hashing, JWT login tokens, protected API routes |

---

## Features

- **Authentication** — register, login, logout, bcrypt hashing, JWT, protected pages and API routes, clear error messages
- **Dashboard** — summary cards (credits, questions, groups, alerts), latest questions and notifications, links to every feature
- **My Profile** — view/edit name, bio, subjects, skills, learning goals; see received feedback and rating
- **Problem Wall** — post questions, search, filter by subject/status, view and post answers, mark solved (accepting an answer gives that helper 10 credits)
- **Study Partners** — student directory, search, view a student's profile, message, rate
- **Group Study** — create groups, join/leave, view members
- **Knowledge Exchange** — credit balance, earn credits, spend/transfer credits, full transaction history (all balance changes run in database transactions)
- **Messages** — conversation list, message history, send messages
- **Notifications** — new answers, messages, group joins, ratings, credits; mark one or all as read; unread badge
- **Feedback** — 1–5 star rating with comment, shown on the student's profile
- **Admin** — summary statistics plus user / question / group tables (admin role only, checked against the database)

> Academic prototype. Credits are virtual (no money). Before real-world use you would add email verification, rate limiting, HTTPS and moderation.

---

## Quick start on Windows (recommended for beginners)

**Install once:** [Node.js LTS](https://nodejs.org) and [MySQL Community Server](https://dev.mysql.com/downloads/mysql/) (remember the root password you choose). Make sure the MySQL service is running.

1. Unzip the project.
2. Double-click **`SETUP_FIRST_TIME.bat`**. It installs the packages, asks for your MySQL details (and creates `server\.env` with a random JWT secret for you), and creates the database.
3. Double-click **`START_STUDYCIRCLE.bat`**. It opens the backend and frontend windows and then the website at <http://localhost:5173>.
4. Click **Register**, create an account — you land on the **Dashboard**.

Keep both black windows open while using the project. Close them to stop it.

---

## Manual setup (Windows / macOS / Linux)

Run all commands from the project folder (the one containing `package.json`).

### 1. Install packages
```bash
npm install
npm --prefix server install
```

### 2. Create `server/.env`
Either use the helper (asks questions and generates the secret):
```bash
npm --prefix server run setup-env
```
or copy the template yourself and edit it:
```bash
# Windows
copy server\.env.example server\.env
# macOS / Linux
cp server/.env.example server/.env
```
Then set `DB_PASSWORD` and a long random `JWT_SECRET` (generate one with
`node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"`).

`server/.env.example` explains every setting. **Never upload `.env` to GitHub** — `.gitignore` already excludes it.

### 3. Create the database
```bash
npm --prefix server run db:init
```
This runs `database/schema.sql` using the details in `server/.env`. (You can also open `database/schema.sql` in MySQL Workbench and run the whole script.) It is safe to run again; it also upgrades an older database (renames `answers.post_id` to `answers.question_id`, adds `questions.accepted_answer_id`) without deleting data.

### 4. Run the project
Option A — one terminal:
```bash
npm run dev:all
```
Option B — two terminals (both from the project folder):
```bash
npm run server      # terminal 1: backend  -> http://localhost:5000
npm run dev         # terminal 2: frontend -> http://localhost:5173
```

Check the backend and database: <http://localhost:5000/api/health> should show
`{"message":"StudyCircle API and database are connected."}`

Open <http://localhost:5173>.

---

## Admin account

New accounts are students. To make an account an admin, register it first, then run:
```bash
npm --prefix server run make-admin -- your-email@example.com
```
The **Admin** menu item appears after refreshing the page (no hard-coded admin password exists anywhere).

---

## Running the automated tests

With the backend running and the database created:
```bash
npm --prefix server test
```
This registers two temporary users and exercises every API route (80 checks: auth, protected routes, profile, questions/answers, students, groups, credits, messages, notifications, feedback, admin). It leaves a few test rows (users named "Alice Test"/"Bob Test") in the database.

---

## Project structure

```text
StudyCircle_Full_Project/
├─ database/schema.sql        tables + safe migrations
├─ server/
│  ├─ index.js                Express app, CORS, central error handler
│  ├─ config.js  db.js  utils.js
│  ├─ middleware/auth.js      JWT checks (requireAuth / optionalAuth / requireAdmin)
│  ├─ routes/                 auth, profile, questions, students, groups,
│  │                          exchange, messages, notifications, feedback, admin
│  ├─ scripts/                init-db.js, setup-env.js, make-admin.js
│  ├─ tests/api.test.mjs      API integration test
│  └─ .env.example            safe template (no real secrets)
├─ src/
│  ├─ App.jsx                 layout, navigation, route protection
│  ├─ api.js                  every request to the backend
│  ├─ components/             AuthModal, Toast
│  └─ pages/                  Home, Dashboard, ProblemWall, StudyPartners, GroupStudy,
│                             KnowledgeExchange, Messages, Notifications, Profile, Admin
├─ SETUP_FIRST_TIME.bat  START_STUDYCIRCLE.bat
├─ docs/FIX_REPORT.md         what was fixed and what was tested
└─ README.md
```

### API overview
All routes start with `/api`. 🔒 = needs `Authorization: Bearer <token>`.

| Area | Routes |
|------|--------|
| Auth | `POST /auth/register`, `POST /auth/login` |
| Profile | 🔒 `GET/PUT /profile` |
| Questions | `GET /questions?search=&subject=&status=`, 🔒 `POST /questions`, `GET/🔒POST /questions/:id/answers`, 🔒 `PATCH /questions/:id/solved` |
| Students | 🔒 `GET /students?search=`, 🔒 `GET /students/:id` |
| Groups | `GET /groups`, 🔒 `POST /groups`, 🔒 `GET /groups/:id/members`, 🔒 `POST /groups/:id/join`, 🔒 `DELETE /groups/:id/leave` |
| Exchange | 🔒 `GET /exchange/balance`, `GET /exchange/history`, `POST /exchange/teach`, `POST /exchange/request-help` |
| Messages | 🔒 `GET /messages/conversations/list`, `GET /messages/:userId`, `POST /messages` |
| Notifications | 🔒 `GET /notifications`, `PATCH /notifications/:id/read`, `PATCH /notifications/read-all` |
| Feedback | 🔒 `POST /feedback`, `GET /feedback/received` |
| Admin | 🔒 (admin only) `GET /admin/summary`, `/admin/users`, `/admin/questions`, `/admin/groups` |

---

## For the teacher: running this on another computer

1. Install **Node.js LTS** and **MySQL Server** (start the MySQL service).
2. Unzip / clone the project and open a terminal in its folder.
3. `npm install` and `npm --prefix server install`
4. `npm --prefix server run setup-env` (enter your own MySQL user/password) — creates `server/.env`
5. `npm --prefix server run db:init`
6. `npm run dev:all`, then open <http://localhost:5173> and register.

No real passwords or secrets are included in the submission; each computer creates its own `server/.env`.

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Server prints "Server cannot start. Fix server/.env first" | You have no `server/.env`, or `JWT_SECRET` / `DB_PASSWORD` are still placeholders. Run `npm --prefix server run setup-env`. |
| "Cannot reach the server" in the browser | The backend is not running. Start it (`npm run server`) and check <http://localhost:5000/api/health>. |
| "The server cannot reach the database" / `ER_ACCESS_DENIED_ERROR` | MySQL is not running, or `DB_USER`/`DB_PASSWORD` in `server/.env` is wrong. |
| "The database tables are out of date" / `Unknown column` | Run `npm --prefix server run db:init` (upgrades old databases safely). |
| `EADDRINUSE` / port 5000 already in use | An old backend is still running. Close its window (or end the `node` process) and start again. |
| Logged in but pages show "session expired" | You changed `JWT_SECRET` or the database. Log in again. |
| Port 5173 busy | Vite will pick another port; use the URL it prints. Add that origin to `CORS_ORIGIN` in `server/.env` only if you call the API directly (the dev proxy does not need it). |
| Fonts look different offline | The Google Fonts stylesheet needs internet; the site falls back to system fonts. |

---

## Production build (optional)
```bash
npm run build      # creates dist/
```
`dist/` is static frontend output; it must be served together with a reverse proxy that forwards `/api` to the backend (or set `VITE_API_URL` before building).
