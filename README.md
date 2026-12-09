<div align="right">

**English** · [Bahasa Indonesia](README.id.md)

</div>

# Belajarmain: adaptive learning games for primary school students

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)](#tech-stack)
[![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat-square&logo=sqlite&logoColor=white)](#tech-stack)
[![FastAPI](https://img.shields.io/badge/FastAPI-009688?style=flat-square&logo=fastapi&logoColor=white)](#tech-stack)
[![Python](https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white)](#tech-stack)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=flat-square&logo=postgresql&logoColor=white)](#tech-stack)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=flat-square&logo=firebase&logoColor=white)](#tech-stack)

Belajarmain turns maths and language practice for grades 1 to 6 into a level-based adventure on an Android phone. An **adaptive engine** estimates the child's ability per topic and picks the next question accordingly. The app works **offline-first**: questions live on the device and answers queue until the signal returns. Teachers and parents see which topics each child has mastered and which still need help. It is built as an undergraduate thesis project with a controlled experiment (adaptive order against fixed order).

**Product form:** an Android app for students (Flutter), a FastAPI service with a PostgreSQL database, and a small server-rendered panel for teachers and parents.

## Table of contents

- [Background](#background)
- [Roles and permissions](#roles-and-permissions)
- [Features](#features)
- [Benefits](#benefits)
- [Design reference](#design-reference)
- [Architecture](#architecture)
- [Tech stack](#tech-stack)
- [Data model](#data-model)
- [Key flows](#key-flows)
- [Security and reliability](#security-and-reliability)
- [Testing](#testing)
- [Development phases](#development-phases)
- [Customization](#customization)
- [Status](#status)
- [Getting started](#getting-started)
- [Author](#author)

## Background

One practice sheet for the whole class bores the quick child and discourages the slow one. Teachers and parents rarely know which topics are really not yet mastered: a good test mark can hide a weak sub-topic. Many children study where the signal is poor or the data plan is empty, so an app that needs the internet for every question is out of reach for them.

Adaptive learning and gamification have a strong, measurable theoretical basis, which suits a thesis with a control-group experiment. An offline-first app reaches children without a stable connection, and the same data (answers, timestamps, topic estimates) feeds the statistical analysis.

## Roles and permissions

One client per installation, not multi-tenant: one school, one tutoring centre or one family owns an installation. Roles are access control inside that one client and are enforced on the server. Hiding a screen in the app is never the control.

| Role | Who | Can | Cannot |
| --- | --- | --- | --- |
| **Student** | A child in grades 1 to 6 | Play levels, earn points and badges, see their own progress and streak, use the app offline | See another student's data, change the curriculum, change their own play limit, see the answer key before answering |
| **Parent** | A guardian linked to one or more students | Give or withdraw consent, set the daily play limit and quiet hours, see their child's mastery map and history, export or delete their child's data | See children they are not linked to, edit questions, change a score |
| **Teacher** | A teacher assigned to one or more classes | See mastery per child and topic for their classes, assign topics, export class reports, flag a question as wrong | See classes they are not assigned to, change a student's recorded answers, edit the question bank |
| **Content admin** | The person who manages the question bank (often the school's curriculum lead or the thesis author) | Create, edit, retire and review questions, topics, prerequisites and badges, manage users and classes, run the experiment groups, view the audit log | Edit or delete a recorded answer, delete the audit log |

Actions that change data about a child (consent, deletion request, group assignment, topic assignment, question retirement) are written to the audit log with who, what and when.

## Features

**Learning games**
- A level map per subject and topic. A new level opens only after the prerequisite topic reaches a minimum mastery (default 0.6, configurable); the locked level shows which prerequisite is missing instead of a bare padlock.
- Question types: multiple choice, numeric input, ordering and matching. Each type has a fixed, documented scoring rule: numeric input accepts the configured decimal separator and trims spaces; ordering and matching give partial credit only if the content admin enabled it for that question.
- A level is a short session of 8 to 12 questions. Finishing with at least the pass score gives stars (one to three) and unlocks the next level. Failing keeps the level open and the retry draws different questions from the same topic and difficulty band; the same question is not shown twice in a row.
- Hints: a question may carry up to two hints. Using a hint lowers the points for that question and is recorded, and the adaptive engine treats a hinted correct answer as weaker evidence than an unaided one.
- Points, badges and a daily streak. A missed day breaks the streak, but one "rest day" per week keeps it alive so the streak does not punish illness or travel. Badges are awarded by rules (first level, ten correct in a row, a topic mastered) and can only be earned once.
- A daily play limit set by the parent. When the time runs out the app offers to stop after the current question; it never cuts a question in half and never deletes unfinished progress. Quiet hours (for example during school or after bedtime) block starting a new level.
- Read-aloud for questions on devices that have a text-to-speech voice, for children who are still learning to read; it is an option, and the app works without it.

**Adaptive engine**
- A per-topic ability estimate using a simple Elo or one-parameter IRT (1PL) model. Question difficulty is first set by the content admin and then updated from real answers once a question has enough attempts (the minimum is configurable). Until then it keeps its authored difficulty.
- The next question is drawn from the topic at the difficulty band closest to the child's estimate, so that the expected chance of a correct answer is around 70 per cent.
- Safeguards: three wrong answers in a row lower the difficulty for the next question; a topic never repeats more than five questions in a row without a change of format; a very fast wrong answer is treated as a guess and counts for less; questions the child saw in the last seven days are avoided when the bank is large enough.
- A cold start for a new student with a short placement set per subject, so the first levels are not too easy or too hard.
- Fallback without the model: while data is insufficient, or when the engine is switched off by configuration, the app follows a fixed curriculum order. This is also the control condition of the experiment.
- The engine runs on the server and a lightweight version of the selection rule runs on the device, so a level can be played completely offline using the last downloaded estimate.

**Offline and sync**
- All active questions of the child's grade are stored on the device in a local SQLite database; the content version is checked at each sync and only changed questions are downloaded.
- Every answer is written locally first, with a unique id made on the device, then queued and uploaded when connected. A repeated upload is ignored by its id, so nothing is counted twice.
- Conflicts follow a fixed rule: the answer with the earlier device timestamp is the one recorded, and nothing is overwritten. A device clock that is far from the server clock is detected and the answer is stamped with the server's receive time plus a flag.
- A failed upload is retried with exponential backoff; the queue survives a force-quit and a phone restart. If local storage is nearly full, the app tells the parent and stops downloading new content instead of failing silently.

**Teacher and parent panel**
- A mastery map per child and topic (not started, learning, nearly there, mastered) and a list of weak topics with the questions most often missed.
- Study history: time played, levels finished, streak, and how long a child stays on a topic.
- Topic assignment: a teacher assigns a topic to a class or a child with a due date; the app shows the assignment on the home screen and the teacher sees completion.
- Report export per class and per child (CSV and PDF). Class-level views show only counts and averages when fewer than three children would be identifiable in a group.

**Consent and child data**
- A student account becomes active only after a parent gives consent. The consent text and the time it was given are stored; withdrawing consent stops syncing and starts the deletion period.
- A parent can export all of their child's data or ask for deletion; the deletion is carried out and recorded, and anonymised aggregates used by the experiment keep no link to the child.

**Content management**
- Question bank with topic, grade, type, difficulty, hints, explanation and an image or audio file where needed. A question goes through draft, reviewed and published; a published question can be retired but not deleted, because answers refer to it.
- Import questions from CSV with a preview, per-row validation and a failed-rows report; re-importing the same file does not create duplicates.
- A question flagged as wrong by a teacher or by a high wrong-answer rate is queued for review and can be taken out of rotation at once.

**Experiment and thesis documentation pack**
- Students are assigned to the adaptive group or the fixed-order group by a recorded, reproducible random split, balanced by class; the assignment cannot be changed after the pre-test.
- Pre-test and post-test sets use fixed question forms of equal difficulty and are separate from the practice bank.
- Export of anonymised results for analysis (pandas and SciPy), with the test (for example an independent t-test or Mann-Whitney U, depending on the distribution check) and the effect size described in the thesis document.
- Experiment design, instruments and analysis plan are documents of the thesis, not features that decide anything inside the app.

## Benefits

**For the student (thesis author):** a complete learning application with an adaptive engine that can be tested and compared in a measurable way, with the data needed for a controlled experiment collected as a by-product of normal use.

**For end users:** a child studies at their own level and can still play without internet; the parent controls time and consent; teachers and parents know which topics need help.

## Design reference

Follows `../../refrensi-design/mobile/mobile-padelisto-tournament.png`. What the image shows: a welcome screen with a full illustration on top and a rounded white card below with a bold title (one word accented in blue) and a black pill button ("Continue"); a login screen with two side-by-side buttons (Sign up as text, Login in black); a "Discover" home with a large title, a "live matches" row of small cards with a bookmark button, tournament cards with a banner image, a round badge and a row of number chips (Category, Team, Match); a floating black add button; and a four-tab bottom bar (Discover, Tournaments, Prize, Profile). What is borrowed here: an illustrated welcome screen with one black pill button; a home with a "today's challenge" card and topic cards with banners and number chips (questions, badges, score); bottom tabs for Explore, Levels, Rewards and Profile; a white base with a single blue accent. A style reference, not a copy.

## Architecture

```mermaid
flowchart LR
    A["Flutter app<br/>Drift/SQLite: questions, answer queue"] -- "sync when online" --> B["FastAPI"]
    B --> C[("PostgreSQL")]
    B --> D["Adaptive engine<br/>per-topic ability"]
    B --> E["Teacher and parent panel<br/>Jinja2 + HTMX"]
    B -. "optional adapter" .-> F["FCM reminders"]
    C --> G["Analysis export<br/>pandas, SciPy"]
```

## Tech stack

The users are children on lower-end Android phones with unstable signal, so the app must be light, smooth and fully usable offline. The thesis needs one language for the engine and the statistics.

| Layer | Technology | Why |
| --- | --- | --- |
| Student app | Flutter (Android) | Smooth game animation on cheap devices and one codebase. |
| Local storage | SQLite through Drift | Questions and the answer queue live on the device, with typed queries and migrations. |
| Backend | Python, FastAPI | The adaptive engine and the data analysis share one language; typed request models validate every payload. |
| Database | PostgreSQL, one database per client | Relational data for students, questions and answers, with transactions for the sync endpoint. Not multi-tenant. |
| Teacher panel | Jinja2 and HTMX | Simple report pages without building a single-page app. |
| Analysis | pandas and SciPy | Statistical tests for the thesis results chapter. |
| Notifications | Firebase Cloud Messaging through an adapter | Study reminders with no child data in the message; can be switched off by configuration. |
| Quality | pytest, ruff, flutter analyze, flutter test | One command per part, run in CI. |

## Data model

User, Student, ParentLink, Consent, Class, ClassTeacher, Subject, Topic, TopicPrerequisite, Question, QuestionVersion, Level, Attempt, Answer, TopicAbility, PlayLimit, Badge, BadgeAward, Streak, Assignment, ExperimentGroup, TestSet, ContentVersion, SyncOperation, DeletionRequest, AuditLog.

## Key flows

- **Play a level:** pick a level, the engine picks a question (adaptive or fixed order), the student answers, the score and feedback appear, the topic ability is updated, then the answer is queued for sync. A level is `locked`, `open`, `in progress`, `done`, with a `failed` branch (retry with different questions).
- **Adaptive selection:** estimate the ability, choose the difficulty band, filter out recent questions and a repeated format, draw one, and fall back to the fixed order if data is insufficient.
- **Sync:** `queued`, `sent`, `confirmed`; a failed send goes to `retry` with backoff; a duplicate id is acknowledged without a second write; changed content is downloaded after the answers are accepted.
- **Consent:** a student account is `pending`, then `active` after parental consent, `suspended` if consent is withdrawn, and `deleted` after the deletion period.
- **Daily limit:** the app checks the remaining time before starting a level, warns near the end, and finishes the current question before stopping.
- **Streak:** evaluated at the day boundary in the child's time zone; one rest day per week is spent automatically before the streak breaks.
- **Question review:** `draft`, `reviewed`, `published`, `retired`; a flagged published question returns to review.

## Security and reliability

- Minimum child data: nickname, grade and learning results. No photo, location or child contact details are collected.
- Parent consent before a student account is active; parents can export or request deletion of their child's data.
- Student data access is checked on the server per role and per link (parent to child, teacher to class). Another student's data is never returned, even by a guessed id.
- Authentication tokens are short-lived; a student device uses a token bound to that student, and a parent or teacher signs in with a password stored as a strong hash.
- Messages to outside services (reminders) never contain a child's name or results, and no child data goes to a free-tier AI service.
- Answers are append-only; a correction is a new record. The audit log is append-only.
- Sync is idempotent per answer id, and the offline queue survives a force-quit and a restart.
- Daily encrypted database backup with retention and a restore that is actually tested.

## Testing

- Simulated students (high, low and random ability) run through the adaptive engine so that difficulty converges and the estimate approaches the true ability; a regression test fixes the random seed.
- Unit tests for scoring rules per question type, level pass and star rules, badge rules, and the streak with a rest day at day and time-zone boundaries.
- Offline sync tests: the network drops mid-upload, a duplicate upload, two devices for one student, and a clock far from the server's.
- The play-limit rule: stopping after the current question, quiet hours, and a limit changed while a level is in progress.
- Permission tests for every role against every endpoint that returns child data.
- Experiment tests: the random split is reproducible and balanced, and a group cannot change after the pre-test.
- Performance on a low-end Android device: start-up time, frame rate in a level and local database size.
- Restore test of the database backup.

## Development phases

1. One subject with fixed questions and local storage.
2. Points, badges and the level map.
3. Offline sync, consent and the teacher and parent panel.
4. Adaptive engine and the comparison experiment, with the analysis export.

## Customization

App name, logo and accent colour; the question bank and topics through content upload; the daily time limit and quiet hours defaults; the level-unlock mastery threshold and pass score; the number of questions per level; whether hints and read-aloud are on; whether the adaptive engine is on or off; and the languages of the interface, all through configuration and content upload.

## Status

The project skeleton is installed: a Flutter app (`app/`) and a FastAPI backend (`backend/`) with passing starter tests, linting and CI. Features are not implemented yet. The Android build (APK) has not been built or run on a device or emulator in this repository so far.

## Getting started

### Requirements

- Flutter 3.44+ (Dart 3.12+)
- Python 3.12+ and [uv](https://docs.astral.sh/uv/)
- PostgreSQL is not needed yet; the skeleton has no database code

### 1. Backend (API)

```bash
cd backend
uv venv .venv
VIRTUAL_ENV=.venv uv sync --active
cp .env.example .env
.venv/bin/uvicorn belajarmain_api.main:app --reload     # http://127.0.0.1:8000  (health check: /health)
```

### 2. App

```bash
cd app
flutter pub get
flutter run                                              # needs an Android emulator or device
```

### Tests

```bash
cd backend && .venv/bin/ruff check . && .venv/bin/pytest
cd app && flutter analyze && flutter test
```

### Deployment

Run the API behind a reverse proxy with a PostgreSQL database and build the Android release with `flutter build apk`. Containerisation is done by hand on the VPS and is not part of this repository.

## Author

**Rizky Eka Haryadi**  
[GitHub](https://github.com/Rizky28eka) · [LinkedIn](https://www.linkedin.com/in/rizky28eka/) · [Portfolio](https://heyeka.io)
