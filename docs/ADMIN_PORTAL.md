# Daisies & Drills: Bloom LPT — Admin Portal Guide

A human-readable guide to operating and maintaining the **Bloom LPT Operations & Content Admin Portal** (`admin-web/`).

---

## 1. Overview & Security

The Admin Portal is a lightweight, zero-build static web app located in `admin-web/`:

| File | Purpose |
| --- | --- |
| `admin-web/index.html` | Portal layout, navigation, modals, and slide-over drawers |
| `admin-web/app.js` | Supabase queries, CMS pagination, CSV/JSON bulk import, moderation actions |
| `admin-web/config.js` | Supabase project URL and public publishable key |
| `admin-web/styles.css` | Responsive styling and light/warm admin theme |

- **Supabase Project:** `Bloom-LPT` (`zeropjxksxjpdgfddxiq.supabase.co`)
- **Access Control:** Protected strictly by **Supabase Auth + Postgres Row-Level Security (`public.is_bloom_admin()`)**. Only accounts listed in `public.admin_users` (currently `languidonathaniel187@gmail.com`) can sign in and mutate data.

---

## 2. How to Run Locally (Windows PowerShell)

```powershell
cd C:\Users\flicker\DaisiesAndDrills\admin-web
python -m http.server 8081
```

Then open **`http://localhost:8081`** in your browser and sign in with your authorized admin email and password.

*(Always run from the `&`-free folder `C:\Users\flicker\DaisiesAndDrills`.)*

---

## 3. Portal Sections

1. **Overview**
   - Live KPI cards: **Total Learners**, **Published CMS Questions**, **Open Question Reports**, and **Community Threads**.
   - **PRC Track Breakdown**, **Latest Open Question Reports**, and **Recently Active Learners** quick tables.
2. **Users & Learners**
   - Search by email, name, or major; filter by track (`Elementary` / `Secondary`) or role/status (`Admin`, `Learner`, `Banned / Suspended`, `Unverified Email`).
   - Click **`+ New User`** to create a new Learner or Administrator account directly (powered securely by the `admin-create-user` Supabase Edge Function — never exposes `service_role` in the browser), with password generator, initial track/major, and optional immediate email confirmation.
   - Export filtered users to **CSV**.
   - Click **Manage** on any learner to inspect activity, promote/demote admin role, suspend/ban, or delete accounts.
3. **Question Bank CMS (`public.lpt_questions`)**
   - **1,500-Question Target Progress Bar:** Tracks overall progress (`X / 1,500`) alongside **expert-validated** vs. **awaiting review** counts.
   - **Paginated Loading & Table:** Fetches all questions via `.range()` pagination (1,000 rows/page, zero 1,000-row cap) and displays `25 / 50 / 100` rows per page with `Prev` / `Next`.
   - **Filters:** Search by ID/prompt/topic/sub-category, plus filters for **Subject**, **Specialization** (all PRC Res. No. 2053(A), s. 2025 specializations separated cleanly), **Review Status**, and **Validation Status** (`Expert Validated` vs. `Needs Review`).
   - **Inline Status Switcher:** Change `Published` / `In Review` / `Draft` / `Archived` directly in any table row.
   - **Bulk Actions:** Select rows and run **Publish Selected**, **Archive Selected**, or **Delete Selected** (processed in 200-row chunks).
   - **Export JSON:** Download all currently filtered questions as a JSON backup.
4. **Question Reports**
   - Review learner-submitted issue reports (`open`, `resolved`, `dismissed`) and resolve, dismiss, or delete them.
5. **Community Moderation**
   - Review reported community posts/comments and moderate live threads in Bloom Community.

---

## 4. Creating & Editing Questions

Click **`+ New Question`** in the top bar:

- **Smart Conditional Fields:** **Specialization Tag** automatically hides when **Subject** is `ProfEd` or `GenEd`, and appears only when **Subject** is `Field of Specialization (Major)`.
- **PRC Res. No. 2053(A), s. 2025 Specializations:**
  - **BSEd:** English, Filipino, Mathematics, Biological Science, Physical Science, Social Studies, Values Education, MAPEH *(Old Curriculum)*
  - **BPEd / BCAEd:** Physical Education, Culture and Arts Education
  - **BTLEd:** Agriculture and Fishery Arts, Home Economics, Information and Communication Technology, Industrial Arts
  - **BTVTEd:** TVTEd *(kept separate from BTLEd)*
  - **BECEd / BSNEd / BEEd (Old):** Early Childhood Education, Special Needs Education
- **Target LET Degrees / Pathways:** Click toggle chips (`BEEd`, `BECEd`, `BSNEd`, `BSEd`, `BPEd`, `BCAEd`, `BTLEd`, `BTVTEd`) to tag `pathway_id`.
- **Blueprint Validation Tag (`blueprint_version`):** Leave blank until a qualified teacher educator / LET subject-matter reviewer verifies the item (e.g., `prc_res_2053a_2025`).
- **`Save & Add Next`:** Saves the current item and opens a fresh prompt while preserving Subject, Specialization, Sub-Category, Exam Level, Curriculum Version, and selected Pathway chips.

---

## 5. Bulk Import (CSV or JSON)

Click **`Bulk Import (CSV / JSON)`** in the top bar:

- **Supported Formats:** `.csv` (from Excel / Google Sheets) or `.json` array. Download a ready-to-use **Sample CSV** or **Sample JSON** right inside the modal.
- **Duplicate Prompt Detector:** Automatically compares normalized prompts against existing CMS questions and duplicates within the same file. Keep **`Automatically skip duplicate prompts`** checked to prevent accidental duplicates.
- **Chunked Upsert:** Imports in **200-row batches** with a live progress counter (`Importing 400 / 1500...`) so large imports complete reliably.

### CSV Column Reference

| Column | Required | Example / Allowed Values |
| --- | --- | --- |
| `subject_name` | Yes | `profEd`, `genEd`, `specialization` |
| `sub_category` | Yes | `Assessment of Learning`, `Mathematics`, etc. |
| `major_tag` | Only for `specialization` | `English`, `Home Economics`, `TVTEd`, `Physical Education`, etc. |
| `topic` | Yes | `Formative Assessment` |
| `bloom_level` | Optional *(default `apply`)* | `remember`, `understand`, `apply`, `analyze`, `evaluate`, `create` |
| `difficulty` | Optional *(default `moderate`)* | `foundational`, `moderate`, `challenging` |
| `review_status` | Optional *(default `published`)* | `published`, `in_review`, `draft`, `archived` |
| `exam_level` | Optional | `Elementary`, `Secondary`, `Shared` |
| `curriculum_version` | Optional | `current`, `old` |
| `pathway_id` | Optional | Pipe-separated degree codes, e.g., `beed\|bsed` |
| `blueprint_version` | Optional | Leave blank until expert-validated |
| `prompt` | Yes *(min 10 chars)* | Full question stem |
| `choice_a` .. `choice_d` | Yes *(all 4 non-empty)* | Four answer options |
| `correct_index` | Yes | `0`–`3` (or `A`–`D` in CSV) |
| `rationale` | Yes *(min 5 chars)* | Clear explanation of the correct answer |

---

## 6. Deployment Readiness (Future Step)

When the Admin Portal and question bank are ready for live hosting, `admin-web/` can be deployed directly as a static site (no build command needed) on **Cloudflare Pages**, **Netlify**, or **GitHub Pages** — pointing the publish directory to `admin-web`. All data remains protected by Supabase Admin RLS (`public.is_bloom_admin()`).
