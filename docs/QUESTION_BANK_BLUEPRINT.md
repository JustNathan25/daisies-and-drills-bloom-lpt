# Daisies & Drills: Bloom LPT — 1,500-Question Blueprint (LET 2026–2027)

A structured, PRC-framework-aligned plan for authoring, validating, and importing **1,500 original LET review questions** into Supabase via the **Bloom LPT Admin Portal** (`admin-web/`).

> **Framework References:** PRC Resolution No. 2053(A), s. 2025, PRC Enhanced Table of Specifications (TOS), DepEd MATATAG Curriculum, Philippine Professional Standards for Teachers (PPST), CHED CMOs, and public-domain Philippine Education Laws.  
> **Integrity Rule:** Every item must be **100% originally authored** (never copied from commercial reviewers or claimed to be an actual PRC exam question). Leave `blueprint_version` blank (`NULL`) until verified by a qualified LPT / teacher educator.

---

## 1. Master 1,500-Item Distribution

| Component | Target Items | Share | Exam Level / Scope |
| --- | ---: | ---: | --- |
| **General Education (GenEd)** | **300** | 20.0% | Shared (`Elementary` & `Secondary`) |
| **Professional Education (ProfEd)** | **400** | 26.7% | Shared (`Elementary` & `Secondary`) |
| **Specializations (17 Pathways)** | **800** | 53.3% | Pathway-specific (strictly isolated) |
| **Total** | **1,500** | **100%** | |

---

## 2. Detailed Breakdown by Component & PRC TOS Area

### A. General Education (GenEd) — 300 Items
| Sub-Category (`sub_category`) | Target | Key 2026–2027 Focus Areas |
| --- | ---: | --- |
| `English` | 60 | Purposive communication, reading comprehension, grammar in context, Philippine & world literature |
| `Filipino` | 60 | Komunikasyon sa akademikong Filipino, pagbasa at pagsulat, panitikan, wastong gamit |
| `Mathematics` | 60 | Math in the modern world, problem-solving, statistics & probability, algebra, geometry |
| `Science` | 60 | Science, technology & society (STS), biology, earth/environmental science, physics/chemistry basics |
| `Social Sciences & Ethics` | 60 | Readings in Philippine History, Rizal, Ethics, Art Appreciation, Contemporary World, 1987 Constitution |

### B. Professional Education (ProfEd) — 400 Items
| Sub-Category (`sub_category`) | Target | Key 2026–2027 Focus Areas |
| --- | ---: | --- |
| `The Teaching Profession` | 60 | Code of Ethics, RA 7836, RA 9293, RA 4670, RA 10912 (CPD), PPST career stages |
| `Curriculum, Methods & EdTech` | 120 | DepEd MATATAG Curriculum, RA 10533, instructional design, differentiated instruction, ICT/EdTech integration |
| `Child & Adolescent Learners` | 80 | Developmental theories (Piaget, Vygotsky, Erikson, Kohlberg), inclusive & learner-centered pedagogy |
| `Assessment of Learning` | 60 | Assessment FOR/AS/OF learning, TOS construction, rubrics, item analysis, DepEd grading system |
| `Field Study & Teaching Internship` | 80 | Classroom management, action research, reflective practice, PPST domains in real school scenarios |

### C. Specializations — 800 Items *(Strictly Isolated by Pathway)*

#### BSEd Majors (8 × 50 = 400 Items)
| Specialization (`major_tag`) | Target | Pathway Tag (`pathway_id`) |
| --- | ---: | --- |
| `English` | 50 | `bsed` |
| `Filipino` | 50 | `bsed` |
| `Mathematics` | 50 | `bsed` |
| `Biological Science` | 50 | `bsed` |
| `Physical Science` | 50 | `bsed` |
| `Social Studies` | 50 | `bsed` |
| `Values Education` | 50 | `bsed` |
| `MAPEH` *(Old Curriculum only)* | 50 | `bsed` (`curriculum_version = old`) |

#### Degree-Specific Pathways (4 × 50 = 200 Items)
| Specialization (`major_tag`) | Target | Pathway Tag (`pathway_id`) |
| --- | ---: | --- |
| `Early Childhood Education` | 50 | `beced\|beed` |
| `Special Needs Education` | 50 | `bsned\|beed` |
| `Physical Education` | 50 | `bped` |
| `Culture and Arts Education` | 50 | `bcaed` |

#### BTLEd & BTVTEd Pathways (5 × 40 = 200 Items — Never Combined)
| Specialization (`major_tag`) | Target | Pathway Tag (`pathway_id`) |
| --- | ---: | --- |
| `Agriculture and Fishery Arts` | 40 | `btled` |
| `Home Economics` | 40 | `btled` |
| `Information and Communication Technology` | 40 | `btled` |
| `Industrial Arts` | 40 | `btled` |
| `TVTEd` | 40 | `btvted` |

---

## 3. Quality, Difficulty & Bloom's Taxonomy Targets

- **Difficulty Mix:** `30% Foundational` (`foundational`), `45% Moderate` (`moderate`), `25% Challenging` (`challenging`).
- **Cognitive Mix (Revised Bloom's):** At least **60%** higher-order / scenario-based (`apply`, `analyze`, `evaluate`) rather than pure memorization (`remember`).
- **Answer Key Balance:** Distribute `correct_index` roughly evenly across `0` (A), `1` (B), `2` (C), and `3` (D).
- **Rationale Standard:** Every item must explain *why* the correct choice is right and, where helpful, why the closest distractor is wrong.

---

## 4. Recommended 15-Batch Production & Validation Workflow

Work in **100-question batches** using [bloom_lpt_question_import_template.csv](./templates/bloom_lpt_question_import_template.csv):

1. **Batches 1–3 (300 items):** GenEd (60 per subject) — immediately serves **every** LET degree pathway.
2. **Batches 4–7 (400 items):** ProfEd (all 5 PRC TOS clusters) — immediately serves **every** LET degree pathway.
3. **Batches 8–11 (400 items):** BSEd Majors (8 majors × 50).
4. **Batches 12–13 (200 items):** Degree-specific pathways (`BECEd`, `BSNEd`, `BPEd`, `BCAEd`).
5. **Batches 14–15 (200 items):** `BTLEd` (4 areas × 40) + `BTVTEd` (`TVTEd` × 40).

### Admin Portal Review & Publish Loop
1. Fill a batch in Excel / Google Sheets using `docs/templates/bloom_lpt_question_import_template.csv` with `review_status = in_review` and `blueprint_version` left blank.
2. Open the Admin Portal → **Question Bank CMS → Bulk Import (CSV / JSON)** (keep **Skip duplicate prompts** checked).
3. Filter by **Validation: Needs Review** and have an LPT / teacher educator verify answer keys and rationales.
4. Stamp `blueprint_version = prc_res_2053a_2025` and switch status to **`Published`** (live in the mobile app immediately!).
