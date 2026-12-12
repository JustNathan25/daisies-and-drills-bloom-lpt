import '../models/bloom_models.dart';

/// Rich, active-learning LET 2026–2027 study lessons designed for genuine
/// comprehension and retention:
/// - 6 high-yield Core Concepts per lesson
/// - Side-by-Side "Don't Confuse These!" Comparison Table
/// - High-recall Mnemonic Anchor
/// - "Watch Out: Common LET Trap" exam distractor warning
/// - 3 Interactive Tap-to-Flip Active Recall Flashcards
/// - 2 Inline "Check Your Understanding" mini-quiz items with instant rationale
const List<StudyModule> richStudyModules = [
  // ================= PROFED (5 PRC Enhanced TOS Clusters) =================
  StudyModule(
    id: 'mod_teaching_profession',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    moduleLabel: 'ProfEd • 15% TOS',
    title: 'The Teaching Profession, Ethics & PPST',
    summary:
        'RA 7836, RA 4670 (Magna Carta), Code of Ethics (PRC Res. 435), RA 10533, and the 7 PPST Domains.',
    pages: 6,
    readMinutes: 5,
    iconName: 'gavel',
    classroomScenario:
        'Imagine your first year at a public high school in Quezon City: your school head asks you to take 8 hours of daily teaching while a parent offers a gift basket before quarterly grading. Knowing RA 4670 and the Code of Ethics protects both your rights and your integrity.',
    keyPoints: [
      'RA 7836 (Philippine Teachers Professionalization Act of 1994) created the Board for Professional Teachers under PRC and institutionalized the LET.',
      'RA 9293 amended RA 7836: allows para-teachers (score 70–74%) a special permit in shortage areas and requires refresher courses for inactive teachers.',
      'RA 4670 (Magna Carta for Public School Teachers) guarantees tenure, academic freedom, study leave (60% salary after 7 years), and a maximum of 6 hours of actual classroom teaching per day.',
      'Code of Ethics for Professional Teachers (PRC Res. 435, s. 1997): Article VIII mandates that learner evaluation must be based strictly on merit and quality of academic work—never gifts, personal bias, or tutoring fees.',
      'PPST (DepEd Order No. 42, s. 2017) defines 7 Domains and 4 Career Stages: Beginning (newly licensed LPT), Proficient, Highly Proficient, and Distinguished.',
      'RA 10533 (Enhanced Basic Education Act of 2013) institutionalized K to 12, Kindergarten as mandatory entry, Mother Tongue-Based learning in early grades, and spiral progression.',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'RA 7836 (1994)',
        rightLabel: 'RA 4670 (1966)',
        keyDifference:
            'RA 7836 governs LET licensure & PRC regulation; RA 4670 is the Magna Carta protecting public school teachers’ rights, 6-hour teaching load, and welfare.',
      ),
      StudyComparisonRow(
        leftLabel: 'Beginning (Stage 1)',
        rightLabel: 'Proficient (Stage 2)',
        keyDifference:
            'Beginning teachers have qualifications & seek guidance; Proficient teachers independently apply skills vital to the teaching-learning process.',
      ),
    ],
    mnemonicTitle: 'Remember the 4 PPST Career Stages',
    mnemonicBody:
        'B-P-H-D → "Blooming Professionals Help Dreamers": Beginning → Proficient → Highly Proficient → Distinguished.',
    examTrap:
        'Watch out! LET items frequently swap RA 4670 (Magna Carta for Public School Teachers) with RA 7836 (Teachers Professionalization Act / LET). If the scenario mentions 6-hour teaching load, study leave, or hardship allowance, the answer is always RA 4670.',
    flashcards: [
      StudyFlashcard(
        front: 'Maximum daily actual classroom teaching hours under RA 4670?',
        back: '6 hours per day (extra hours up to 2 more require at least 25% additional compensation).',
      ),
      StudyFlashcard(
        front: 'Which DepEd Order adopted the Philippine Professional Standards for Teachers (PPST)?',
        back: 'DepEd Order No. 42, s. 2017 (7 Domains, 37 Strands, 4 Career Stages).',
      ),
      StudyFlashcard(
        front: 'Under Code of Ethics Art. VIII, can a teacher accept gifts from parents in exchange for higher grades?',
        back: 'Strictly prohibited. Evaluation must rest solely on academic merit and performance.',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt:
            'A public school teacher is asked to teach 8 actual classroom hours daily without overtime pay. Which law is violated?',
        options: ['RA 7836', 'RA 4670', 'RA 10533', 'RA 9155'],
        correctIndex: 1,
        rationale:
            'RA 4670 (Magna Carta for Public School Teachers) caps actual classroom teaching at 6 hours per day unless additional compensation is paid.',
      ),
      StudyQuickCheck(
        prompt:
            'A newly licensed LPT who independently manages lessons and needs minimal supervision is transitioning into which PPST Career Stage?',
        options: [
          'Career Stage 1: Beginning',
          'Career Stage 2: Proficient',
          'Career Stage 3: Highly Proficient',
          'Career Stage 4: Distinguished',
        ],
        correctIndex: 1,
        rationale:
            'Proficient (Career Stage 2) teachers independently apply pedagogical skills and manage learning programs effectively.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_curriculum_edtech',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    moduleLabel: 'ProfEd • 30% TOS',
    title: 'Curriculum, Teaching Methods & EdTech',
    summary:
        'Tyler & Taba models, Understanding by Design (UbD), Revised Bloom’s Taxonomy, TPACK, SAMR, and Dale’s Cone.',
    pages: 6,
    readMinutes: 6,
    iconName: 'devices',
    classroomScenario:
        'Teacher Mia wants her Grade 7 class to stop memorizing science terms and actually design a water filter. Choosing Backward Design (UbD), Revised Bloom’s Taxonomy, and TPACK turns a passive lecture into purposeful learning.',
    keyPoints: [
      'Ralph Tyler’s Linear/Deductive Model begins top-down with 4 fundamental questions starting from Objectives (Purposes → Experiences → Organization → Evaluation).',
      'Hilda Taba’s Grassroots/Inductive Model empowers teachers to start bottom-up by Diagnosing Learners’ Needs first before formulating objectives.',
      'Backward Design (UbD by Wiggins & McTighe) follows 3 stages: (1) Identify Desired Results, (2) Determine Acceptable Evidence (Assessment), (3) Plan Learning Experiences.',
      'Revised Bloom’s Taxonomy (Anderson & Krathwohl) uses active verbs: Remember → Understand → Apply → Analyze → Evaluate → Create (highest order).',
      'TPACK integrates Technological, Pedagogical, and Content Knowledge so technology purposefully deepens learning rather than being a gimmick.',
      'SAMR Model classifies EdTech use: Substitution (direct swap), Augmentation (functional improvement), Modification (significant task redesign), Redefinition (previously inconceivable task).',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Tyler Model',
        rightLabel: 'Taba Model',
        keyDifference:
            'Tyler = Deductive / Top-down (starts with Objectives); Taba = Inductive / Grassroots (starts with Diagnosing Learner Needs).',
      ),
      StudyComparisonRow(
        leftLabel: 'Substitution (SAMR)',
        rightLabel: 'Augmentation (SAMR)',
        keyDifference:
            'Substitution adds zero functional change (typing notes instead of handwriting); Augmentation adds a useful feature (auto-graded quiz with instant explanations).',
      ),
    ],
    mnemonicTitle: 'Revised Bloom’s Taxonomy (Low → High)',
    mnemonicBody:
        'R-U-A-A-E-C → "Really Useful Apples Are Always Crisp": Remember → Understand → Apply → Analyze → Evaluate → Create.',
    examTrap:
        'Watch out! In Backward Design (UbD), Assessment (Stage 2) comes BEFORE planning daily activities (Stage 3). Also, in Dale’s Cone of Experience, NEVER trust fake "10% read / 90% do" percentages—focus on moving from Concrete (Direct Purposeful) to Abstract (Verbal Symbols).',
    flashcards: [
      StudyFlashcard(
        front: 'What is Stage 2 of Understanding by Design (UbD)?',
        back: 'Determine Acceptable Evidence (designing assessments before planning daily lessons).',
      ),
      StudyFlashcard(
        front: 'Which curriculum model is called the "Grassroots Approach" because teachers diagnose learner needs first?',
        back: 'Hilda Taba’s Inductive / Grassroots Model.',
      ),
      StudyFlashcard(
        front: 'Students co-author an interactive documentary with peers in Japan via cloud video—which SAMR level?',
        back: 'Redefinition (creates a collaborative task previously inconceivable without technology).',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt:
            'A teacher replaces a printed worksheet with an online quiz that immediately displays automated explanations for each wrong answer. Which SAMR level is this?',
        options: [
          'Substitution',
          'Augmentation',
          'Modification',
          'Redefinition',
        ],
        correctIndex: 1,
        rationale:
            'Augmentation is a direct tech substitute that adds a clear functional improvement (instant automated feedback).',
      ),
      StudyQuickCheck(
        prompt:
            'In Revised Bloom’s Taxonomy, asking learners to design an original eco-friendly water filter targets which cognitive level?',
        options: ['Apply', 'Analyze', 'Evaluate', 'Create'],
        correctIndex: 3,
        rationale:
            'Designing or producing a brand-new original product sits at the highest cognitive level: Create.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_child_dev',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    moduleLabel: 'ProfEd • 20% TOS',
    title: 'Child & Adolescent Learners & Principles',
    summary:
        'Piaget, Vygotsky (ZPD), Erikson, Kohlberg, Bandura, Bronfenbrenner, and Inclusive Education (RA 11650).',
    pages: 6,
    readMinutes: 5,
    iconName: 'child_care',
    classroomScenario:
        'A Grade 1 pupil insists a tall thin cup has "more juice" than a wide cup, while a Grade 9 student worries about fitting in with friends. Piaget, Vygotsky, and Erikson explain why each learner thinks and feels differently.',
    keyPoints: [
      'Piaget’s Cognitive Stages: Sensorimotor (0–2, object permanence), Preoperational (2–7, egocentrism & animism), Concrete Operational (7–11, conservation & reversibility), Formal Operational (12+, abstract/hypothetical reasoning).',
      'Vygotsky’s Sociocultural Theory centers on the Zone of Proximal Development (ZPD)—what a learner can do with Scaffolding from a More Knowledgeable Other (MKO).',
      'Erikson’s Key School-Age Crises: Preschool (3–5) = Initiative vs. Guilt; Elementary (6–12) = Industry vs. Inferiority; Adolescence (12–18) = Identity vs. Role Confusion.',
      'Kohlberg’s Moral Development: Pre-conventional (avoid punishment / self-interest), Conventional (social approval / law & order), Post-conventional (social contract / universal ethical principles).',
      'Bronfenbrenner’s Ecological Systems: Microsystem (direct family/school), Mesosystem (interaction between family & school, e.g., PTA), Exosystem (parent’s workplace), Macrosystem (culture/laws), Chronosystem (time/life transitions).',
      'Bandura’s Social Learning Theory highlights observational learning (modeling) through 4 steps: Attention → Retention → Reproduction → Motivation.',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Piaget',
        rightLabel: 'Vygotsky',
        keyDifference:
            'Piaget = Development precedes learning (universal biological stages); Vygotsky = Social interaction & language drive cognitive development (ZPD + Scaffolding).',
      ),
      StudyComparisonRow(
        leftLabel: 'Microsystem',
        rightLabel: 'Mesosystem',
        keyDifference:
            'Microsystem is a single immediate setting (home OR classroom); Mesosystem is the bridge connecting two microsystems (parent–teacher conference).',
      ),
    ],
    mnemonicTitle: 'Piaget’s 4 Cognitive Stages',
    mnemonicBody:
        'S-P-C-F → "Some People Can Fly": Sensorimotor (0–2) → Preoperational (2–7) → Concrete Operational (7–11) → Formal Operational (12+).',
    examTrap:
        'Watch out! When a parent loses their job and it indirectly affects the child’s mood at school, that is the EXOSYSTEM (the child is not directly in the workplace)—NOT Microsystem or Mesosystem.',
    flashcards: [
      StudyFlashcard(
        front: 'A 5-year-old thinks a tall narrow glass holds more juice than a wide glass poured from the same pitcher. Which Piaget stage?',
        back: 'Preoperational stage (centration / lack of conservation).',
      ),
      StudyFlashcard(
        front: 'What is the difference between Scaffolding and doing the task for the learner?',
        back: 'Scaffolding provides temporary, graduated support that is gradually faded as the learner gains independence.',
      ),
      StudyFlashcard(
        front: 'Which Erikson psychosocial crisis defines Grades 1–6 elementary learners?',
        back: 'Industry vs. Inferiority (building competence and pride in school tasks).',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt:
            'A mother attends a PTA conference to coordinate reading routines with her child’s Grade 3 teacher. Under Bronfenbrenner, this illustrates the:',
        options: ['Microsystem', 'Mesosystem', 'Exosystem', 'Macrosystem'],
        correctIndex: 1,
        rationale:
            'The Mesosystem consists of linkages and interactions between two or more of the child’s microsystems (home and school).',
      ),
      StudyQuickCheck(
        prompt:
            'A student follows classroom rules solely because "the teacher will scold me if I get caught." Which Kohlberg level is shown?',
        options: [
          'Pre-conventional (Obedience & Punishment)',
          'Conventional (Good Boy / Nice Girl)',
          'Conventional (Law & Order)',
          'Post-conventional (Universal Ethics)',
        ],
        correctIndex: 0,
        rationale:
            'Avoiding punishment is Stage 1 of Kohlberg’s Pre-conventional morality.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_assessment',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    moduleLabel: 'ProfEd • 15% TOS',
    title: 'Assessment of Learning 1 & 2',
    summary:
        'Assessment FOR/AS/OF learning, Table of Specifications (TOS), validity vs. reliability, item analysis, and DepEd Order No. 8.',
    pages: 6,
    readMinutes: 5,
    iconName: 'fact_check',
    classroomScenario:
        'After a 3-minute exit ticket reveals half the class missed fractions, Teacher Leo adjusts tomorrow’s lesson instead of grading it. Understanding Assessment FOR, AS, and OF Learning turns tests into tools for growth.',
    keyPoints: [
      'Assessment FOR Learning (Formative) guides ongoing teaching; Assessment AS Learning develops metacognitive self-monitoring; Assessment OF Learning (Summative) certifies achievement.',
      'A Table of Specifications (TOS) guarantees Content Validity by aligning test items proportionally with learning objectives and instructional time.',
      'Validity = does the test measure what it intends to measure? Reliability = consistency of scores. A test can be reliable without being valid, but CANNOT be valid without being reliable.',
      'Item Analysis: Difficulty Index (p) = proportion who got it right (ideal 0.20–0.80); Discrimination Index (D) = Upper Group − Lower Group (positive D means high scorers did better; negative D = revise/discard!).',
      'DepEd Order No. 8, s. 2015 (Grades 1–10): Performance Tasks weigh 60% in MAPEH & EPP/TLE, 50% in Languages/AP/EsP, and 40% in Science & Math.',
      'Analytic Rubrics score each criterion separately (best for formative feedback); Holistic Rubrics give one overall score (best for quick summative grading).',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Assessment FOR',
        rightLabel: 'Assessment AS',
        keyDifference:
            'FOR Learning = teacher uses exit tickets to adjust tomorrow’s lesson; AS Learning = student uses a checklist/journal to reflect on their own learning.',
      ),
      StudyComparisonRow(
        leftLabel: 'Analytic Rubric',
        rightLabel: 'Holistic Rubric',
        keyDifference:
            'Analytic breaks down separate scores per criterion (rich diagnostic feedback); Holistic assigns one single overall rating (faster scoring).',
      ),
    ],
    mnemonicTitle: 'Validity vs. Reliability Rule',
    mnemonicBody:
        'Think of a dartboard: Tight cluster off-center = Reliable but NOT Valid. Tight cluster on bullseye = Both Reliable AND Valid.',
    examTrap:
        'Watch out! A NEGATIVE Discrimination Index (e.g., D = −0.15) means MORE low-performing students got the item right than high-performing students—always REJECT/DISCARD that item, never keep it!',
    flashcards: [
      StudyFlashcard(
        front: 'What is the main purpose of preparing a Table of Specifications (TOS) before writing an exam?',
        back: 'To ensure Content Validity (proportional alignment with objectives and time taught).',
      ),
      StudyFlashcard(
        front: 'Under DepEd Order No. 8, s. 2015, which component has the highest weight (60%) in MAPEH and EPP/TLE?',
        back: 'Performance Tasks (60%), with Written Work (20%) and Quarterly Assessment (20%).',
      ),
      StudyFlashcard(
        front: 'When should a teacher choose an Analytic Rubric over a Holistic Rubric?',
        back: 'When learners need specific, criterion-by-criterion feedback to improve weak areas.',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt:
            'After checking an essay draft, a student uses a self-assessment checklist to spot missing transitions and revise her own work. This is:',
        options: [
          'Assessment OF Learning',
          'Assessment FOR Learning',
          'Assessment AS Learning',
          'Diagnostic Placement',
        ],
        correctIndex: 2,
        rationale:
            'When learners actively monitor and regulate their own learning using criteria, it is Assessment AS Learning.',
      ),
      StudyQuickCheck(
        prompt:
            'An exam item has a Difficulty Index of 0.55 and a Discrimination Index of −0.20. What should the teacher do?',
        options: [
          'Retain the item as is',
          'Make it the bonus item',
          'Discard or heavily revise the item',
          'Increase its point value',
        ],
        correctIndex: 2,
        rationale:
            'A negative Discrimination Index means lower-group students outperformed upper-group students—signaling a flawed stem or wrong answer key.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_field_study',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    moduleLabel: 'ProfEd • 20% TOS',
    title: 'Field Study, Internship & Action Research',
    summary:
        'Kounin classroom management, DepEd DO 40 Positive Discipline, Action Research, SLAC, and School Forms (SF1–SF10).',
    pages: 6,
    readMinutes: 5,
    iconName: 'menu_book',
    classroomScenario:
        'During Teaching Internship, two students start whispering at the back while you explain a formula—and a parent asks for their child’s SF9 report card after class. Kounin’s techniques and DepEd School Forms keep you calm and prepared.',
    keyPoints: [
      'CHED-DepEd JMO No. 1, s. 2021 separates Field Study 1 (systematic observation) from Field Study 2 (participation & teaching assistantship) before Teaching Internship.',
      'Jacob Kounin’s Classroom Management: "With-it-ness" (eyes in the back of your head), Overlapping (handling two events smoothly), Ripple Effect (correcting one learner influences others), and Smoothness (no abrupt flip-flops).',
      'DepEd Order No. 40, s. 2012 (Child Protection Policy) strictly bans corporal punishment and promotes Positive Discipline—respectful, non-violent guidance.',
      'Classroom Action Research (Kemmis & McTaggart) follows the iterative spiral: Plan → Act → Observe → Reflect to solve immediate local classroom problems.',
      'Essential DepEd School Forms: SF1 (School Register), SF2 (Daily Attendance Report), SF3 (Books Issued/Returned), SF5 (Promotion & Level of Proficiency), SF9 (Learner’s Progress Report Card), SF10 (Permanent Academic Record / Form 137).',
      'DepEd Order No. 35, s. 2016 establishes School Learning Action Cells (SLAC)—collaborative school-based professional learning communities for teachers.',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'SF9 (Form 138)',
        rightLabel: 'SF10 (Form 137)',
        keyDifference:
            'SF9 is the quarterly Progress Report Card shown to parents; SF10 is the Permanent Academic Record transferred school-to-school.',
      ),
      StudyComparisonRow(
        leftLabel: 'With-it-ness',
        rightLabel: 'Overlapping',
        keyDifference:
            'With-it-ness = noticing off-task behavior early before it escalates; Overlapping = managing two classroom events at the same time without stopping the lesson.',
      ),
    ],
    mnemonicTitle: 'Action Research Cycle (Kemmis & McTaggart)',
    mnemonicBody:
        'P-A-O-R → "Practice Always Opens Results": Plan → Act → Observe → Reflect.',
    examTrap:
        'Watch out! Never confuse SF2 (Daily Attendance) with SF1 (Master School Register/Enrollment) or SF9 (Report Card) with SF10 (Permanent Record).',
    flashcards: [
      StudyFlashcard(
        front: 'Which DepEd School Form does a class adviser update every day to track attendance and tardiness?',
        back: 'SF2 (Daily Attendance Report of Learners).',
      ),
      StudyFlashcard(
        front: 'A teacher keeps explaining fractions while quietly signaling a chatting student to focus—which Kounin skill?',
        back: 'Overlapping (attending to two simultaneous events without breaking lesson momentum).',
      ),
      StudyFlashcard(
        front: 'What is the goal of a School Learning Action Cell (SLAC) under DepEd DO 35, s. 2016?',
        back: 'Collaborative, school-based continuing professional development among teachers to solve shared instructional challenges.',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt:
            'A transferring Grade 6 learner’s receiving junior high school requests her official permanent academic record. Which DepEd form should be sent?',
        options: ['SF1', 'SF2', 'SF9', 'SF10'],
        correctIndex: 3,
        rationale:
            'SF10 (formerly Form 137) is the learner’s Permanent Academic Record transferred directly between schools.',
      ),
      StudyQuickCheck(
        prompt:
            'Which characteristic best distinguishes Classroom Action Research from traditional academic research?',
        options: [
          'It requires nationwide random sampling',
          'It is practitioner-led to solve an immediate local classroom issue',
          'It forbids qualitative observation notes',
          'It can only be run by university professors',
        ],
        correctIndex: 1,
        rationale:
            'Action Research is conducted by teachers inside their own classrooms to directly improve teaching and student learning.',
      ),
    ],
  ),

  // ================= GENED (5 PRC Subject Areas) =================
  StudyModule(
    id: 'mod_gened_english',
    subject: LptSubject.genEd,
    subCategory: 'English',
    moduleLabel: 'GenEd • English',
    title: 'Purposive Communication & Literature',
    summary:
        'Communication models, grammar & SVA, figures of speech, reading comprehension, and Philippine/World literature.',
    pages: 6,
    readMinutes: 5,
    iconName: 'article',
    classroomScenario:
        'When drafting a school memorandum or teaching a Grade 8 literature class, tiny grammar traps like "along with" or "affect vs. effect" change clarity fast—and they are favorite GenEd LET distractors.',
    keyPoints: [
      'Communication Models: Shannon-Weaver (linear sender → receiver with noise), Schramm (interactive with feedback), Barnlund (transactional simultaneous exchange).',
      'Martin Joos’ 5 Speech Registers: Frozen (pledges/laws), Formal (lectures), Consultative (teacher–student), Casual (friends), Intimate (family/partners).',
      'Subject–Verb Agreement (SVA): Intervening phrases ("along with", "as well as", "together with") NEVER change the number of the subject. "The number of" = singular; "A number of" = plural.',
      'Figures of Speech: Metonymy (associated substitute: "Malacañang announced"), Synecdoche (part for whole: "all hands on deck"), Oxymoron (deafening silence), Irony (opposite of expected).',
      'Paz Marquez Benitez’s "Dead Stars" (1925) is the landmark first modern Philippine short story in English; Manuel Arguilla wrote "How My Brother Leon Brought Home a Wife".',
      'Affect vs. Effect: "Affect" is usually a verb (to influence); "Effect" is usually a noun (the result). "Fewer" is for countable nouns; "Less" is for uncountable nouns.',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Metonymy',
        rightLabel: 'Synecdoche',
        keyDifference:
            'Metonymy uses a closely associated concept ("The White House" = US President); Synecdoche uses a literal physical part for the whole ("wheels" = car).',
      ),
      StudyComparisonRow(
        leftLabel: 'The number of',
        rightLabel: 'A number of',
        keyDifference:
            '"The number of LET takers IS rising" (singular); "A number of LET takers ARE reviewing" (plural).',
      ),
    ],
    mnemonicTitle: 'Affect vs. Effect (RAVEN)',
    mnemonicBody:
        'R-A-V-E-N → Remember: Affect = Verb, Effect = Noun ("Good study habits affect your score; the effect is confidence").',
    examTrap:
        'Watch out! In sentences like "The principal, along with the teachers, ___ attending," ignore "along with the teachers"—the singular subject "principal" takes IS, not ARE!',
    flashcards: [
      StudyFlashcard(
        front: '"The number of applicants ___ increased this year." Is the verb HAS or HAVE?',
        back: 'HAS ("The number of" is always singular; "A number of" is plural).',
      ),
      StudyFlashcard(
        front: 'Who authored "Dead Stars" (1925), the first modern Philippine short story in English?',
        back: 'Paz Marquez Benitez.',
      ),
      StudyFlashcard(
        front: 'Which communication model shows sender and receiver exchanging messages simultaneously?',
        back: 'Barnlund’s Transactional Model.',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt:
            'Choose the grammatically correct sentence:',
        options: [
          'The teacher, together with her students, are joining the parade.',
          'The teacher, together with her students, is joining the parade.',
          'A number of examinees is waiting outside.',
          'There is less books on the shelf today.',
        ],
        correctIndex: 1,
        rationale:
            'Intervening phrases like "together with her students" do not make the singular subject "teacher" plural.',
      ),
      StudyQuickCheck(
        prompt:
            '"The pen is mightier than the sword" uses which figure of speech?',
        options: ['Simile', 'Metonymy', 'Hyperbole', 'Onomatopoeia'],
        correctIndex: 1,
        rationale:
            'Pen (writing/ideas) and sword (military force) are closely associated substitutes—classic Metonymy.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_gened_filipino',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    moduleLabel: 'GenEd • Filipino',
    title: 'Malayuning Komunikasyon at Panitikan',
    summary:
        'Wastong gamit (nang/ng, rin/din, may/mayroon), antas ng wika, tayutay, at mga klasikong akdang Pilipino.',
    pages: 6,
    readMinutes: 5,
    iconName: 'translate',
    classroomScenario:
        'Sa pagsulat ng anunsyo sa paaralan o pagtuturo ng Florante at Laura, madalas mapagpalit ang "nang" at "ng" o ang "rin" at "din". Ang mastery sa wastong gamit ay malaking tulong sa GenEd Filipino.',
    keyPoints: [
      'Wastong Gamit ng "nang" vs. "ng": Gamitin ang "nang" sa pang-abay na pamaraan (nag-aral nang mabuti), inuulit na pandiwa (takbo nang takbo), at kapalit ng "upang/noong"; gamitin ang "ng" bago ang pangngalan (bumili ng libro).',
      'Gamit ng "rin/raw" vs. "din/daw": Gumamit ng "rin/raw" kung ang sinusundang salita ay nagtatapos sa patinig (a, e, i, o, u) o malapatinig (w, y); "din/daw" kung katinig.',
      'Gamit ng "may" vs. "mayroon": "May" bago ang pangngalan/pandiwa/pang-uri (may libro); "Mayroon" kung may katagang nakasingit (mayroon bang libro?) o tumatayo nang mag-isa bilang sagot.',
      'Antas ng Wika: Pormal (Pambansa, Pampanitikan) at Impormal (Lalawiganin, Kolokyal, Balbal).',
      'Awit vs. Korido: Ang Awit (Florante at Laura ni Balagtas) ay may 12 pantig bawat taludtod at mabagal (andante); ang Korido (Ibong Adarna) ay may 8 pantig at mabilis (allegro).',
      '1987 Konstitusyon Art. XIV, Sek. 6: Ang wikang pambansa ng Pilipinas ay Filipino; KWF (RA 7104) ang ahensiyang nangangalaga sa pagpapaunlad nito.',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Awit (Florante at Laura)',
        rightLabel: 'Korido (Ibong Adarna)',
        keyDifference:
            'Awit = 12 pantig, mabagal (andante), makatotohanan; Korido = 8 pantig, mabilis (allegro), may kababalaghan.',
      ),
      StudyComparisonRow(
        leftLabel: 'Pinto vs. Pintuan',
        rightLabel: 'Walisin vs. Walisan',
        keyDifference:
            'Pinto = isinasara (door); Pintuan = daanan (doorway). Walisin = ang dumi; Walisan = ang lugar (sahig).',
      ),
    ],
    mnemonicTitle: 'Tandaan ang 5 Gamit ng "NANG"',
    mnemonicBody:
        'P-U-N-U-I → Pamaraan (nang mabilis), Upang, Noong, Ulit-pandiwa (lakad nang lakad), at Iba pang sukat/oras.',
    examTrap:
        'Mag-ingat sa "subukin" vs. "subukan"! Ang SUBUKIN ay pagsusuri ng bisa (subukin ang bagong sabon); ang SUBUKAN ay pagmamanman nang palihim (subukan ang kilos ng suspek).',
    flashcards: [
      StudyFlashcard(
        front: 'Piliin ang tama: "Nag-aral siya ___ mabuti." (ng / nang)',
        back: 'nang — dahil ito ay pang-abay na pamaraan (paano nag-aral?).',
      ),
      StudyFlashcard(
        front: 'Ilang pantig sa bawat taludtod mayroon ang Awit at ang Korido?',
        back: '12 pantig ang Awit (Florante at Laura); 8 pantig ang Korido (Ibong Adarna).',
      ),
      StudyFlashcard(
        front: 'Ano ang tamang salita: "___ mo ang kalat sa sahig." (Walisin / Walisan)',
        back: 'Walisin — ang bagay na aalisin (kalat) ay ginagamitan ng "-in"; ang lugar (sahig) ay "-an".',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt: 'Alin sa mga pangungusap ang may WASTONG gamit ng salita?',
        options: [
          'Kailangan nating walisan ang mga tuyong dahon.',
          'Naglakad siya ng mabilis patungong paaralan.',
          'Pupunta rin kami sa silid-aklatan mamaya.',
          'Mayroon bagong aklat si Ana.',
        ],
        correctIndex: 2,
        rationale:
            'Nagtatapos sa patinig na "a" ang "pupunta" kaya wastong gamitin ang "rin".',
      ),
      StudyQuickCheck(
        prompt: 'Sino ang tinaguriang "Ama ng Balarilang Tagalog" at may-akda ng "Banaag at Sikat"?',
        options: [
          'Francisco Balagtas',
          'Lope K. Santos',
          'Severino Reyes',
          'Jose Corazon de Jesus',
        ],
        correctIndex: 1,
        rationale:
            'Si Lope K. Santos ang Ama ng Balarilang Tagalog at sumulat ng nobelang Banaag at Sikat.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_gened_math',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    moduleLabel: 'GenEd • Math',
    title: 'Mathematics, Algebra & Statistics',
    summary:
        'Successive discounts, central tendency, ratios/work problems, plane geometry, and probability strategies.',
    pages: 6,
    readMinutes: 5,
    iconName: 'calculate',
    classroomScenario:
        'A bookstore advertises "20% off plus an extra 10% off" on LET reviewers, and your advisory class has one outlier score of 99 pulling up the average. Practical GenEd Math helps you spot the real numbers fast.',
    keyPoints: [
      'Successive Discounts NEVER add directly: a 20% off then 10% off means Final Price = Original × 0.80 × 0.90 = 0.72 (28% total discount, NOT 30%!).',
      'Mean vs. Median vs. Mode: Mean is pulled by extreme outliers; Median is the best measure for skewed salaries/scores; Mode is for categorical/most frequent data.',
      'Combined Work Rate: 1/T_total = 1/A + 1/B (if Ana finishes in 3h and Ben in 6h, together: 1/3 + 1/6 = 1/2 → 2 hours).',
      'Polygon Interior Angles: Sum = (n − 2) × 180° (Triangle = 180°, Quadrilateral = 360°, Pentagon = 540°, Hexagon = 720°).',
      'Simple Interest: I = P × r × t (always convert months to years: 6 months = 0.5 yr).',
      'Permutation vs. Combination: Permutation = ORDER matters (passwords, 1st/2nd/3rd); Combination = ORDER does NOT matter (committees, lottery).',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Permutation (nPr)',
        rightLabel: 'Combination (nCr)',
        keyDifference:
            'Permutation cares about order (President/VP/Secretary); Combination ignores order (choosing 3 members for a team).',
      ),
      StudyComparisonRow(
        leftLabel: 'Mean',
        rightLabel: 'Median',
        keyDifference:
            'Mean uses every score (distorted by outliers); Median is the exact middle value (best when one extreme score skews the set).',
      ),
    ],
    mnemonicTitle: 'Order of Operations + Discount Shortcut',
    mnemonicBody:
        'Multiply the complements! 20% off & 10% off → 0.8 × 0.9 = 0.72 → 1 − 0.72 = 28% effective discount.',
    examTrap:
        'Watch out! When solving inequalities like −3x > 12, dividing by a NEGATIVE number ALWAYS flips the inequality sign: x < −4!',
    flashcards: [
      StudyFlashcard(
        front: 'A ₱1,000 review book has 20% off, then an extra 10% off. Final price?',
        back: '₱720 (₱1,000 × 0.80 × 0.90 = ₱720 — 28% effective discount, not 30%).',
      ),
      StudyFlashcard(
        front: 'What is the sum of the interior angles of a regular pentagon (5 sides)?',
        back: '(5 − 2) × 180° = 540°.',
      ),
      StudyFlashcard(
        front: 'Pipe A fills a tank in 4 hours; Pipe B in 4 hours. Together, how many hours?',
        back: '2 hours (1/4 + 1/4 = 2/4 = 1/2 → 2 hours).',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt:
            'Five quiz scores are 70, 72, 74, 75, and 99. Which measure of central tendency best represents the typical learner without being skewed by 99?',
        options: ['Mean', 'Median', 'Range', 'Variance'],
        correctIndex: 1,
        rationale:
            'The Median (74) resists extreme outliers like 99, whereas the Mean gets pulled upward.',
      ),
      StudyQuickCheck(
        prompt: 'Solve for x: −2x + 4 ≤ 10',
        options: ['x ≤ −3', 'x ≥ −3', 'x ≤ 3', 'x ≥ 7'],
        correctIndex: 1,
        rationale:
            'Subtract 4 → −2x ≤ 6. Divide by −2 and FLIP the inequality → x ≥ −3.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_gened_science',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    moduleLabel: 'GenEd • Science',
    title: 'Biological, Physical & Earth Science',
    summary:
        'Cell organelles, photosynthesis/respiration, Amihan/Habagat, atmosphere, pH scale, and Newton’s Laws.',
    pages: 6,
    readMinutes: 5,
    iconName: 'science',
    classroomScenario:
        'Why do December mornings feel crisp and breezy (Amihan) while July afternoons bring monsoon rains (Habagat), and why does ice float in a glass of water? Everyday Philippine phenomena unlock GenEd Science.',
    keyPoints: [
      'Cell Organelles: Mitochondria (ATP via cellular respiration), Chloroplasts (photosynthesis in plants), Ribosomes (protein synthesis), Lysosomes (waste digestion).',
      'Ecological 10% Rule: Only ~10% of energy transfers from one trophic level to the next; ~90% is lost mostly as heat.',
      'Philippine Monsoons: Amihan (Northeast Monsoon, Nov–Feb, cool & relatively dry) vs. Habagat (Southwest Monsoon, Jun–Oct, warm & heavy rain).',
      'Atmosphere Layers (bottom to top): Troposphere (weather), Stratosphere (Ozone layer blocking UV), Mesosphere (meteors burn up), Thermosphere (auroras/ISS), Exosphere.',
      'pH Scale: pH < 7 is acidic (turns blue litmus red); pH = 7 is neutral (pure water); pH > 7 is basic/alkaline (turns red litmus blue).',
      'Ice floats on liquid water because hydrogen bonds lock frozen water into an open crystal lattice that is less dense (~0.92 g/cm³) than liquid water (1.0 g/cm³).',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Amihan (NE Monsoon)',
        rightLabel: 'Habagat (SW Monsoon)',
        keyDifference:
            'Amihan = Nov–Feb cool, dry northeast wind; Habagat = Jun–Oct warm, humid southwest rains.',
      ),
      StudyComparisonRow(
        leftLabel: 'Mitosis',
        rightLabel: 'Meiosis',
        keyDifference:
            'Mitosis = 2 identical diploid (2n) body cells for growth/repair; Meiosis = 4 unique haploid (n) gametes for reproduction.',
      ),
    ],
    mnemonicTitle: 'Layers of the Atmosphere (Bottom → Top)',
    mnemonicBody:
        'T-S-M-T-E → "The Smart Monkey Takes Eggs": Troposphere → Stratosphere → Mesosphere → Thermosphere → Exosphere.',
    examTrap:
        'Watch out! Do not confuse MASS (amount of matter in kg—same on Earth and Moon) with WEIGHT (gravitational force in Newtons—smaller on the Moon).',
    flashcards: [
      StudyFlashcard(
        front: 'Which atmospheric layer holds the Ozone Layer that absorbs harmful UV radiation?',
        back: 'Stratosphere.',
      ),
      StudyFlashcard(
        front: 'What color does blue litmus paper turn when dipped into lemon juice (acidic, pH ~2)?',
        back: 'Red (Acid = Red; Base = Blue).',
      ),
      StudyFlashcard(
        front: 'Which Filipino National Scientist invented the bamboo incubator and founded the first pediatric hospital in the PH?',
        back: 'Dr. Fe del Mundo.',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt:
            'If producers in a grassland capture 10,000 kcal of solar energy, roughly how much energy reaches secondary consumers?',
        options: ['10,000 kcal', '1,000 kcal', '100 kcal', '10 kcal'],
        correctIndex: 2,
        rationale:
            'By the 10% rule: Producers (10,000) → Primary consumers (1,000) → Secondary consumers (100 kcal).',
      ),
      StudyQuickCheck(
        prompt:
            'Which wind system brings cool, breezy northeast air to the Philippines during December?',
        options: ['Habagat', 'Amihan', 'Trade Winds', 'Doldrums'],
        correctIndex: 1,
        rationale:
            'Amihan (Northeast Monsoon) prevails from November to February with cool, relatively dry air.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_gened_socsci',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    moduleLabel: 'GenEd • SocSci & Ethics',
    title: 'Philippine History, Rizal, Constitution & Ethics',
    summary:
        'Historical criticism, RA 1425 (Rizal Law), 1987 Constitution, Bill of Rights, Economics, and Ethical Frameworks.',
    pages: 6,
    readMinutes: 5,
    iconName: 'history_edu',
    classroomScenario:
        'When students share a viral historical quote online without checking the original source, teaching External vs. Internal Criticism—alongside Rizal’s works and the 1987 Constitution—builds critical Filipino citizens.',
    keyPoints: [
      'Historical Criticism: External Criticism tests physical authenticity (paper, ink, date); Internal Criticism evaluates credibility and bias of the content.',
      'RA 1425 (Rizal Law, authored by Claro M. Recto) mandates teaching Rizal’s life and unabridged Noli Me Tángere & El Filibusterismo in colleges.',
      'Rizal’s Publishers: Maximo Viola funded Noli Me Tángere (Berlin, 1887); Valentin Ventura funded El Filibusterismo (Ghent, 1891).',
      '1987 Philippine Constitution establishes 3 co-equal branches (Executive, Legislative, Judicial) with separation of powers and checks & balances.',
      'Bill of Rights Writs: Writ of Habeas Corpus (unlawful detention), Writ of Amparo (threat to life/liberty/security), Writ of Habeas Data (informational privacy).',
      'Ethical Theories: Utilitarianism (greatest good for greatest number), Kantian Deontology (universal moral duty), Aristotle’s Virtue Ethics (Golden Mean character).',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'External Criticism',
        rightLabel: 'Internal Criticism',
        keyDifference:
            'External checks the outside physical artifact (is it genuine or forged?); Internal checks the inside message (is the author truthful or biased?).',
      ),
      StudyComparisonRow(
        leftLabel: 'Habeas Corpus',
        rightLabel: 'Writ of Amparo',
        keyDifference:
            'Habeas Corpus remedies illegal detention ("produce the body"); Amparo protects against extralegal threats to life, liberty, and security.',
      ),
    ],
    mnemonicTitle: 'Who Funded Noli & El Fili?',
    mnemonicBody:
        'Noli → Maximo Viola ("Vio-Noli" in Berlin 1887); El Fili → Valentin Ventura ("Valentin-Fili" in Ghent 1891).',
    examTrap:
        'Watch out! Jose Rizal did NOT advocate immediate bloody revolution in La Liga Filipina—he pushed for peaceful civic reform and education, whereas Bonifacio’s Katipunan pursued armed independence.',
    flashcards: [
      StudyFlashcard(
        front: 'Which Republic Act mandates the study of Jose Rizal’s life and works in all Philippine schools?',
        back: 'RA 1425 (Rizal Law of 1956).',
      ),
      StudyFlashcard(
        front: 'Which writ protects a citizen’s right to informational privacy against unlawful data gathering?',
        back: 'Writ of Habeas Data.',
      ),
      StudyFlashcard(
        front: 'In economics, what is the value of the next best alternative forgone when making a choice?',
        back: 'Opportunity Cost.',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt:
            'A historian carbon-dates a 19th-century parchment and verifies the watermark before reading it. This is an example of:',
        options: [
          'Internal criticism',
          'External criticism',
          'Oral historiography',
          'Secondary synthesis',
        ],
        correctIndex: 1,
        rationale:
            'Verifying physical authenticity (age, ink, paper, watermark) is External Criticism.',
      ),
      StudyQuickCheck(
        prompt:
            'Deciding a policy solely because it produces the greatest happiness for the greatest number of citizens reflects:',
        options: [
          'Kantian Deontology',
          'Utilitarianism',
          'Virtue Ethics',
          'Natural Law',
        ],
        correctIndex: 1,
        rationale:
            'Utilitarianism (Bentham & Mill) judges morality by maximizing overall well-being for the greatest number.',
      ),
    ],
  ),

  // ================= SPECIALIZATION / MAJORSHIP REVIEWERS =================
  StudyModule(
    id: 'mod_major_english',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    moduleLabel: 'Major • English (40% LET)',
    title: 'English Majorship: Linguistics, Literature & CLT',
    summary:
        'Phonetics/morphology, Krashen i+1, Communicative Language Teaching (CLT), literary criticism, and Afro-Asian/World Lit.',
    pages: 6,
    readMinutes: 6,
    iconName: 'school',
    keyPoints: [
      'Phoneme vs. Morpheme: Phoneme = smallest sound unit distinguishing meaning (/p/ vs /b/); Morpheme = smallest meaningful unit ("un-" + "happy" + "-ness" = 3 morphemes).',
      'Krashen’s Input Hypothesis (i+1): Learners acquire language best through comprehensible input slightly above their current level, aided by a low Affective Filter.',
      'Canale & Swain’s Communicative Competence: Grammatical, Sociolinguistic, Discourse, and Strategic competence—foundation of CLT & Task-Based Language Teaching (TBLT).',
      'Grice’s Cooperative Principle Maxims: Quantity (right amount), Quality (truthful), Relation (relevant), Manner (clear). Flouting creates conversational implicature.',
      'Literary Criticism: New Criticism/Formalism (text itself), Reader-Response (Rosenblatt’s transaction), Marxism (class power), Post-Colonialism (Said’s Orientalism).',
      'Positive Washback occurs when an authentic communicative test inspires better classroom speaking and writing instruction.',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Inflectional Morpheme',
        rightLabel: 'Derivational Morpheme',
        keyDifference:
            'Inflectional (-s, -ed, -ing) keeps the same word class; Derivational (un-, -ness, -ly) often creates a new word class or meaning.',
      ),
      StudyComparisonRow(
        leftLabel: 'Formalism',
        rightLabel: 'Reader-Response',
        keyDifference:
            'Formalism locates meaning strictly inside the text’s structure/devices; Reader-Response holds that meaning is co-created by the reader.',
      ),
    ],
    mnemonicTitle: 'Grice’s 4 Maxims (Q-Q-R-M)',
    mnemonicBody:
        '"Quiet Queens Read Mindfully" → Quantity, Quality, Relation, Manner.',
    examTrap:
        'Watch out! "Interlanguage" (Selinker) is a natural evolving learner system—not laziness. When an error stops improving permanently, that is FOSSILIZATION.',
    flashcards: [
      StudyFlashcard(
        front: 'How many morphemes are in the word "unhappiness"?',
        back: '3 morphemes: "un-" (prefix) + "happy" (root) + "-ness" (suffix).',
      ),
      StudyFlashcard(
        front: 'What does Krashen’s "i+1" represent?',
        back: 'Comprehensible input one step beyond the learner’s current competence level.',
      ),
      StudyFlashcard(
        front: 'Which critical lens focuses on binary East/West stereotypes coined by Edward Said?',
        back: 'Post-Colonial Criticism (Orientalism).',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt:
            'A student pairs with a classmate to plan a weekend trip using real train schedules. Which ELT approach is exemplified?',
        options: [
          'Grammar-Translation Method',
          'Audiolingual Method',
          'Task-Based Language Teaching (TBLT)',
          'Silent Way',
        ],
        correctIndex: 2,
        rationale:
            'TBLT centers on authentic real-world communicative tasks where meaning takes priority over isolated drills.',
      ),
      StudyQuickCheck(
        prompt: 'Which suffix is INFLECTIONAL rather than derivational?',
        options: ['-ness (kindness)', '-er (teacher)', '-ed (walked)', '-ful (hopeful)'],
        correctIndex: 2,
        rationale:
            '-ed marks past tense without changing "walk" from a verb into another part of speech.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_major_filipino',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    moduleLabel: 'Major • Filipino (40% LET)',
    title: 'Filipino Majorship: Lingguwistika at Pagsasalin',
    summary:
        'Ponolohiya, pagbabagong morpoponemiko, teoryang pampanitikan, at Nida/Newmark na pagsasaling-wika.',
    pages: 6,
    readMinutes: 5,
    iconName: 'translate',
    keyPoints: [
      'Ponema ang pinakamaliit na makabuluhang tunog (pares minimal: bala/pala); Morpema ang pinakamaliit na yunit ng kahulugan.',
      'Pagbabagong Morpoponemiko: Asimilasyong parsyal (pang- + bansa → pambansa), Asimilasyong ganap (pang- + tali → panali), Metatesis (in- + lipad → nilipad), Pagkakaltas (takip + -an → takpan).',
      'Ponemang Suprasegmental: Diin (BUhay vs. buHAY), Tono/Intonasyon, at Antala/Hinto (Hindi ako ang kumuha vs. Hindi, ako ang kumuha).',
      'Pagsasaling-Wika: Dynamic Equivalence (Eugene Nida) ay nakatuon sa natural na epekto sa target na mambabasa; Komunikatibo (Peter Newmark) ay nagpapanatili ng kontekstwal na diwa.',
      'Mga Teoryang Pampanitikan: Formalismo (anyo), Feminismo (kapangyarihan ng kababaihan), Marxismo (tunggalian ng uri), Eksistensyalismo (malayang pagpili).',
      'Kasaysayan ng Alpabeto: 28 titik ang modernong Alpabetong Filipino (may 8 dagdag na titik: C, F, J, Ñ, Q, V, X, Z).',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Asimilasyong Parsyal',
        rightLabel: 'Asimilasyong Ganap',
        keyDifference:
            'Parsyal = nagbabago lang ang huling ponema ng panlapi (pambansa); Ganap = nawawala pa ang unang ponema ng salitang-ugat (panali).',
      ),
      StudyComparisonRow(
        leftLabel: 'Sarsuwela',
        rightLabel: 'Moro-moro (Komedya)',
        keyDifference:
            'Sarsuwela = dulang musikal tungkol sa buhay Pilipino (Severino Reyes); Moro-moro = labanan ng Kristiyano at Muslim.',
      ),
    ],
    mnemonicTitle: '8 Dagdag na Titik sa Alpabetong Filipino',
    mnemonicBody:
        'C-F-J-Ñ-Q-V-X-Z → ginagamit sa pangngalang pantangi, salitang katutubo (vakul, ifun), at terminong teknikal.',
    examTrap:
        'Mag-ingat! Sa pares minimal, kailangang magkaiba ang kahulugan at iisang tunog lang ang nagkakaiba sa parehong posisyon (hal. mesa/misa). Hindi pares minimal ang "babae/babai" dahil malayang nagpapalitan lang ito!',
    flashcards: [
      StudyFlashcard(
        front: 'Anong pagbabagong morpoponemiko ang makikita sa "takip + -an → takpan"?',
        back: 'Pagkakaltas ng ponema (nawala ang patinig na "i").',
      ),
      StudyFlashcard(
        front: 'Sino ang nagpakilala ng Dynamic Equivalence sa teorya ng pagsasaling-wika?',
        back: 'Eugene Nida.',
      ),
      StudyFlashcard(
        front: 'Ano ang pinakatanyag na epiko ng Panay na binubuo ng libo-libong taludtod?',
        back: 'Hinilawod.',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt: 'Alin ang halimbawa ng ASIMILASYONG GANAP?',
        options: ['pambansa', 'panali', 'nilipad', 'takpan'],
        correctIndex: 1,
        rationale:
            'Sa pang- + tali → panali, nagbago ang "ng" tungo sa "n" at nawala rin ang "t" ng salitang-ugat.',
      ),
      StudyQuickCheck(
        prompt: 'Anong dulog pampanitikan ang sumusuri sa agwat ng mayayaman at manggagawa sa nobela?',
        options: ['Formalismo', 'Romantisismo', 'Marxismo', 'Arketipal'],
        correctIndex: 2,
        rationale:
            'Ang Marxismo ay nakatuon sa tunggalian ng mga uri at kapangyarihang pang-ekonomiya.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_major_math',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    moduleLabel: 'Major • Math (40% LET)',
    title: 'Mathematics Majorship: Algebra, Trig & Calculus',
    summary:
        'Conic sections, trigonometric identities, derivatives & integrals, matrices, number theory, and Van Hiele model.',
    pages: 6,
    readMinutes: 6,
    iconName: 'calculate',
    keyPoints: [
      'Remainder Theorem: When polynomial P(x) is divided by (x − c), the remainder equals P(c). If P(c) = 0, then (x − c) is a factor.',
      'Conic Discriminant (Ax² + Bxy + Cy²): B² − 4AC < 0 → Ellipse/Circle; = 0 → Parabola; > 0 → Hyperbola.',
      'Core Trig Identities: sin²θ + cos²θ = 1; 1 + tan²θ = sec²θ; sin(2θ) = 2 sinθ cosθ; Law of Cosines: c² = a² + b² − 2ab cosC.',
      'Calculus Essentials: Power Rule d/dx(xⁿ) = n·xⁿ⁻¹; Chain Rule d/dx[f(g(x))] = f′(g(x))·g′(x); Definite Integral ∫ₐᵇ f(x)dx gives signed area under the curve.',
      'Linear Algebra: A 2×2 matrix [[a,b],[c,d]] is invertible if and only if its determinant ad − bc ≠ 0.',
      'Van Hiele Levels of Geometric Thought: 0 Visualization → 1 Analysis → 2 Informal Deduction → 3 Deduction → 4 Rigor.',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Type I Error (α)',
        rightLabel: 'Type II Error (β)',
        keyDifference:
            'Type I = False Positive (rejecting a TRUE null hypothesis); Type II = False Negative (failing to reject a FALSE null hypothesis).',
      ),
      StudyComparisonRow(
        leftLabel: 'Continuity',
        rightLabel: 'Differentiability',
        keyDifference:
            'Every differentiable function is continuous, but a continuous function with a sharp corner (|x| at 0) is NOT differentiable.',
      ),
    ],
    mnemonicTitle: 'Van Hiele Geometry Levels (0 → 4)',
    mnemonicBody:
        'V-A-I-D-R → "Very Active Ideas Drive Reasoning": Visualization → Analysis → Informal Deduction → Deduction → Rigor.',
    examTrap:
        'Watch out! In logarithmic equations like log(x − 3) + log(x) = 1, ALWAYS substitute roots back to reject extraneous negative values that violate the domain (argument > 0)!',
    flashcards: [
      StudyFlashcard(
        front: 'What is the derivative of f(x) = sin(3x)?',
        back: 'f′(x) = 3 cos(3x) (by the Chain Rule).',
      ),
      StudyFlashcard(
        front: 'For quadratic ax² + bx + c = 0, what are the sum and product of the roots (Vieta’s formulas)?',
        back: 'Sum = −b/a; Product = c/a.',
      ),
      StudyFlashcard(
        front: 'When is a 2×2 matrix singular (non-invertible)?',
        back: 'When its determinant ad − bc = 0.',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt: 'Find the remainder when P(x) = x³ − 2x² + 4 is divided by (x − 2).',
        options: ['0', '2', '4', '8'],
        correctIndex: 2,
        rationale: 'By the Remainder Theorem, P(2) = 8 − 8 + 4 = 4.',
      ),
      StudyQuickCheck(
        prompt: 'Rejecting a true null hypothesis H₀ in hypothesis testing is a:',
        options: ['Type I Error', 'Type II Error', 'Sampling Bias', 'Standard Error'],
        correctIndex: 0,
        rationale:
            'Type I Error (α) is a false positive—rejecting H₀ when H₀ is actually true.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_major_biosci',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    moduleLabel: 'Major • BioSci (40% LET)',
    title: 'Biological Science: Cell, Genetics & Ecology',
    summary:
        'Cellular respiration, Mendelian & non-Mendelian genetics, PCR/biotech, human physiology, and Hardy-Weinberg.',
    pages: 6,
    readMinutes: 5,
    iconName: 'science',
    keyPoints: [
      'Aerobic Respiration: Glycolysis (cytoplasm) → Krebs Cycle (mitochondrial matrix) → Electron Transport Chain (inner membrane, where O₂ is the final electron acceptor).',
      'Photosynthesis: Light reactions (thylakoid) split H₂O (photolysis) to release O₂; Calvin Cycle (stroma) fixes CO₂ into glucose.',
      'Mendelian Dihybrid Cross (AaBb × AaBb) yields a 9:3:3:1 phenotypic ratio; Blood type AB exemplifies Codominance.',
      'Central Dogma: DNA → (Transcription in nucleus) → mRNA → (Translation at ribosome) → Protein. PCR amplifies specific DNA segments rapidly.',
      'Human Physiology: SA node is the heart’s natural pacemaker; ADH increases water reabsorption in kidney collecting ducts; Na⁺ influx triggers nerve depolarization.',
      'Hardy-Weinberg Equilibrium (p² + 2pq + q² = 1): 2pq represents heterozygote carrier frequency when no evolution occurs.',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Xylem',
        rightLabel: 'Phloem',
        keyDifference:
            'Xylem transports water & minerals upward (one-way, dead cells); Phloem transports sugars bi-directionally (living sieve tubes).',
      ),
      StudyComparisonRow(
        leftLabel: 'Homologous',
        rightLabel: 'Analogous',
        keyDifference:
            'Homologous = shared ancestor, different function (bat wing & human arm); Analogous = convergent evolution, same function (bird wing & insect wing).',
      ),
    ],
    mnemonicTitle: 'Heart Pacemaker & DNA Base Pairing',
    mnemonicBody:
        'A-T ("Apple Tree") and C-G ("Car Garage"); in RNA, Uracil replaces Thymine (A-U).',
    examTrap:
        'Watch out! Oxygen released during photosynthesis comes from splitting WATER (H₂O) in the light reactions—NOT from CO₂!',
    flashcards: [
      StudyFlashcard(
        front: 'What is the final electron acceptor in the mitochondrial Electron Transport Chain?',
        back: 'Oxygen (O₂), combining with electrons and H⁺ to form H₂O.',
      ),
      StudyFlashcard(
        front: 'Which plant hormone ripens fruits?',
        back: 'Ethylene (gaseous hormone).',
      ),
      StudyFlashcard(
        front: 'Which biotechnology technique amplifies tiny DNA samples into millions of copies?',
        back: 'PCR (Polymerase Chain Reaction).',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt: 'In an AB blood type individual, both A and B antigens are fully expressed on red blood cells. This is:',
        options: ['Incomplete dominance', 'Codominance', 'Epistasis', 'Polygenic inheritance'],
        correctIndex: 1,
        rationale: 'Codominance expresses both alleles equally and simultaneously.',
      ),
      StudyQuickCheck(
        prompt: 'Which structure initiates each normal heartbeat as the natural pacemaker?',
        options: ['AV node', 'SA node', 'Purkinje fibers', 'Mitral valve'],
        correctIndex: 1,
        rationale: 'The Sinoatrial (SA) node in the right atrium sets the heart’s rhythm.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_major_physci',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    moduleLabel: 'Major • PhysSci (40% LET)',
    title: 'Physical Science: Physics, Chemistry & Earth',
    summary:
        'Mechanics, optics & circuits, stoichiometry, Le Chatelier, thermodynamics, and astronomy/geology.',
    pages: 6,
    readMinutes: 5,
    iconName: 'science',
    keyPoints: [
      'Projectile Motion: Horizontal velocity is constant (neglecting air drag); maximum horizontal range on level ground occurs at 45°.',
      'Ohm’s Law & Circuits: V = IR, P = IV. In parallel circuits, voltage is equal across branches and total resistance DECREASES as you add branches.',
      'Stoichiometry & Dilution: M₁V₁ = M₂V₂; Limiting reactant runs out first and determines the maximum theoretical product yield.',
      'Le Chatelier’s Principle: A system at equilibrium shifts to counteract an imposed stress (concentration, pressure, or temperature).',
      'Redox & Electrochemistry: Oxidation = Loss of electrons (at Anode); Reduction = Gain of electrons (at Cathode).',
      'Earth & Astronomy: S-waves cannot pass through Earth’s liquid outer core (proving it is liquid); Cosmic redshift & CMB support the Big Bang.',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Series Circuit',
        rightLabel: 'Parallel Circuit',
        keyDifference:
            'Series = same current, R_total = R₁ + R₂ (one bulb out kills all); Parallel = same voltage, 1/R_total = 1/R₁ + 1/R₂.',
      ),
      StudyComparisonRow(
        leftLabel: 'Anode',
        rightLabel: 'Cathode',
        keyDifference:
            'AN OX = Oxidation at the Anode; RED CAT = Reduction at the Cathode (always true in both galvanic & electrolytic cells!).',
      ),
    ],
    mnemonicTitle: 'Redox & Electrodes',
    mnemonicBody:
        'OIL RIG (Oxidation Is Loss, Reduction Is Gain) + AN OX / RED CAT (Anode = Oxidation, Cathode = Reduction).',
    examTrap:
        'Watch out! When diluting concentrated acid in the lab, ALWAYS add ACID to WATER ("Do as you oughta, add acid to water")—never water to concentrated acid!',
    flashcards: [
      StudyFlashcard(
        front: 'Two 6 Ω resistors are wired in parallel. What is their equivalent resistance?',
        back: '3 Ω (1/R = 1/6 + 1/6 = 2/6 → R = 3 Ω).',
      ),
      StudyFlashcard(
        front: 'What proves Earth’s outer core is liquid?',
        back: 'Seismic S-waves (shear waves) cannot travel through liquids, creating an S-wave shadow zone.',
      ),
      StudyFlashcard(
        front: 'At what launch angle does a projectile achieve maximum horizontal range on flat ground?',
        back: '45°.',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt: 'In any electrochemical cell, oxidation ALWAYS occurs at the:',
        options: ['Cathode', 'Anode', 'Salt bridge', 'Voltmeter'],
        correctIndex: 1,
        rationale: 'AN OX: Oxidation always takes place at the Anode.',
      ),
      StudyQuickCheck(
        prompt: 'How many mL of 4.0 M HCl are needed to prepare 200 mL of 1.0 M HCl?',
        options: ['25 mL', '50 mL', '100 mL', '800 mL'],
        correctIndex: 1,
        rationale: 'M₁V₁ = M₂V₂ → (4.0)(V₁) = (1.0)(200) → V₁ = 50 mL.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_major_socstud',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    moduleLabel: 'Major • SocStud (40% LET)',
    title: 'Social Studies: History, Economics & Politics',
    summary:
        'World & Philippine historiography, Geography & GIS, Macroeconomics, Political Science, and Sociology.',
    pages: 6,
    readMinutes: 5,
    iconName: 'history_edu',
    keyPoints: [
      'Pantayong Pananaw (Zeus Salazar) writes Philippine history in Filipino from Filipinos’ own internal perspective, countering colonial historiography.',
      'Economics: Law of Demand (price ↑ → quantity demanded ↓); Comparative Advantage (Ricardo) explains mutually beneficial trade; BSP handles Monetary Policy while Congress handles Fiscal Policy.',
      'Inequality & Welfare: Gini Coefficient measures income inequality (0 = perfect equality, 1 = total inequality); HDI combines health, education, and income.',
      'Political Science: 4 Elements of a State = People, Territory, Government, Sovereignty; Constitutional Commissions = CSC, COMELEC, COA.',
      'Geography: Mercator maps preserve angles/navigation but wildly distort polar land sizes; Archipelagic Doctrine treats waters connecting Philippine islands as internal waters.',
      'Sociology & Rights: Ogburn’s Cultural Lag (material tech outpaces laws/norms); IPRA (RA 8371) mandates Free, Prior, and Informed Consent (FPIC) for indigenous lands.',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Monetary Policy',
        rightLabel: 'Fiscal Policy',
        keyDifference:
            'Monetary = Central Bank (BSP) adjusts interest rates & money supply; Fiscal = Government adjusts taxes and public spending.',
      ),
      StudyComparisonRow(
        leftLabel: 'GDP',
        rightLabel: 'GNI (GNP)',
        keyDifference:
            'GDP = goods/services produced INSIDE the country’s borders; GNI = produced by CITIZENS anywhere (includes OFW remittances).',
      ),
    ],
    mnemonicTitle: '3 Independent Constitutional Commissions',
    mnemonicBody:
        'C-C-C → CSC (Civil Service), COMELEC (Elections), COA (Audit).',
    examTrap:
        'Watch out! OFW remittances are counted in Philippine GNI (Gross National Income), NOT GDP (Gross Domestic Product), because the work happens outside Philippine territory.',
    flashcards: [
      StudyFlashcard(
        front: 'What does a Gini Coefficient closer to 1.0 indicate?',
        back: 'Extreme income inequality (0 = perfect equality).',
      ),
      StudyFlashcard(
        front: 'Which Philippine law mandates Free, Prior, and Informed Consent (FPIC) for Indigenous Peoples?',
        back: 'RA 8371 (Indigenous Peoples’ Rights Act / IPRA).',
      ),
      StudyFlashcard(
        front: 'Who pioneered the Filipino historiographical framework "Pantayong Pananaw"?',
        back: 'Dr. Zeus Salazar.',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt: 'When the Bangko Sentral ng Pilipinas (BSP) raises policy interest rates to cool inflation, it is using:',
        options: ['Fiscal policy', 'Monetary policy', 'Trade protectionism', 'Price ceiling'],
        correctIndex: 1,
        rationale: 'Central bank control of interest rates and money supply is Monetary Policy.',
      ),
      StudyQuickCheck(
        prompt: 'Rapid AI adoption outpacing privacy legislation is an example of William Ogburn’s:',
        options: ['Cultural relativism', 'Cultural lag', 'Ethnocentrism', 'Assimilation'],
        correctIndex: 1,
        rationale: 'Cultural lag occurs when non-material culture (laws/ethics) trails behind fast material technology.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_major_values',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    moduleLabel: 'Major • Values Ed (40% LET)',
    title: 'Values Education: Ethics, Filipino Values & RA 11476',
    summary:
        'Max Scheler’s hierarchy, RA 11476 (GMRC), Moral Development, Bioethics, and Values Pedagogy (ACES/4As).',
    pages: 6,
    readMinutes: 5,
    iconName: 'favorite_outline',
    keyPoints: [
      'RA 11476 (GMRC and Values Education Act of 2020) institutionalizes GMRC in Grades 1–6 and Values Education in Grades 7–10 as core subjects.',
      'Max Scheler’s Hierarchy of Values (lowest → highest): Sensory/Pleasure → Vital → Spiritual (truth/beauty/justice) → Holy/Sacred.',
      'Human Acts (deliberate, free, knowing—morally accountable) vs. Acts of Man (involuntary biological reflexes—not morally accountable).',
      'Bipolarity of Filipino Values: Every value has a positive & negative pole (e.g., Bahala Na = courageous determination vs. passive fatalism; Utang na Loob = gratitude vs. blind patronage).',
      'Four Bioethics Principles: Autonomy, Beneficence, Non-Maleficence ("do no harm"), and Justice.',
      'Values Pedagogy: ACES (Activity → Analysis → Abstraction → Application), Kohlberg Moral Dilemma Discussions, and Service-Learning.',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Human Acts',
        rightLabel: 'Acts of Man',
        keyDifference:
            'Human Acts involve knowledge, freedom, and voluntariness (morally accountable); Acts of Man are involuntary (blinking, sleepwalking).',
      ),
      StudyComparisonRow(
        leftLabel: 'Beneficence',
        rightLabel: 'Non-Maleficence',
        keyDifference:
            'Beneficence = actively doing good for others; Non-Maleficence = refraining from inflicting harm.',
      ),
    ],
    mnemonicTitle: 'DepEd 4 Core Values (RA 8491)',
    mnemonicBody:
        'Maka-Diyos, Maka-Tao, Makakalikasan, Makabansa.',
    examTrap:
        'Watch out! Values Clarification alone is NOT enough for moral dilemmas involving universal human rights—teachers must still uphold core ethical standards like honesty and respect for life.',
    flashcards: [
      StudyFlashcard(
        front: 'What is the highest level in Max Scheler’s Hierarchy of Values?',
        back: 'Values of the Holy / Sacred (above Spiritual, Vital, and Sensory values).',
      ),
      StudyFlashcard(
        front: 'Which 2020 law restored GMRC & Values Education as core K–10 subjects?',
        back: 'RA 11476 (GMRC and Values Education Act).',
      ),
      StudyFlashcard(
        front: 'What does Martin Buber’s "I–Thou" relationship emphasize?',
        back: 'Treating another person as a whole, dignified human subject rather than an object ("I–It").',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt: 'Which act carries full moral accountability because it is done with knowledge and free will?',
        options: ['Blinking at bright light', 'Digesting lunch', 'Human Act', 'Act of Man'],
        correctIndex: 2,
        rationale: 'Human Acts are conscious, voluntary, and free—making the person morally responsible.',
      ),
      StudyQuickCheck(
        prompt: 'Which law institutionalized GMRC in Elementary and Values Education in Junior High School?',
        options: ['RA 11476', 'RA 7836', 'RA 11650', 'RA 9003'],
        correctIndex: 0,
        rationale: 'RA 11476 is the GMRC and Values Education Act of 2020.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_major_mapeh',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    moduleLabel: 'Major • MAPEH (Old Curriculum)',
    title: 'MAPEH: Music, Arts, PE & Health Essentials',
    summary:
        'Music theory & Rondalla, Philippine art & principles, FITT & folk dances, and First Aid / CPR / RA 9003.',
    pages: 6,
    readMinutes: 5,
    iconName: 'music_note',
    keyPoints: [
      'Music: Hornbostel-Sachs classifies instruments into Idiophones, Membranophones, Chordophones, Aerophones, Electrophones. Rondalla instruments include Bandurria, Octavina, Laud, Guitar, Bajo de Arco.',
      'Arts: Analogous colors sit side-by-side on the color wheel; Complementary colors sit directly opposite. Victorio Edades is the "Father of Modern Philippine Painting".',
      'PE: FITT Principle = Frequency, Intensity, Time, Type; ATP-PC system powers maximal 1–10s sprints; Francisca Reyes-Aquino is the "Mother of Philippine Folk Dance".',
      'Philippine National Martial Art & Sport: Arnis (RA 9850).',
      'Health & First Aid: Adult CPR compression-to-breath ratio is 30:2; Minor burns = cool running water (NEVER ice or toothpaste!); Sprains = RICE/PRICE.',
      'Public Health Laws: RA 9003 (Ecological Solid Waste Management), RA 11036 (Mental Health Act), RA 10354 (RPRH Law).',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Analogous Colors',
        rightLabel: 'Complementary Colors',
        keyDifference:
            'Analogous = adjacent on wheel (harmonious); Complementary = opposite on wheel (high contrast, e.g., blue & orange).',
      ),
      StudyComparisonRow(
        leftLabel: 'Health-Related Fitness',
        rightLabel: 'Skill-Related Fitness',
        keyDifference:
            'Health = Cardiorespiratory, Strength, Endurance, Flexibility, Body Comp; Skill = Agility, Balance, Coordination, Power, Reaction Time, Speed.',
      ),
    ],
    mnemonicTitle: 'First Aid for Minor Burns & Fire Extinguisher',
    mnemonicBody:
        'Fire = P-A-S-S (Pull, Aim, Squeeze, Sweep). Burns = Cool running water only—never ice or butter!',
    examTrap:
        'Watch out! Under PRC Res. No. 2053(A), old-curriculum BSEd MAPEH is strictly separate from the standalone BPEd (Physical Education) and BCAEd (Culture & Arts) degree exams.',
    flashcards: [
      StudyFlashcard(
        front: 'What is the standard adult CPR compression-to-rescue-breath ratio?',
        back: '30 compressions to 2 breaths (30:2).',
      ),
      StudyFlashcard(
        front: 'Who is recognized as the "Mother of Philippine Folk Dance"?',
        back: 'National Artist Francisca Reyes-Aquino.',
      ),
      StudyFlashcard(
        front: 'Which Republic Act declared Arnis as the Philippine National Martial Art and Sport?',
        back: 'RA 9850.',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt: 'What is the safest immediate first aid for a minor first-degree kitchen scald?',
        options: [
          'Apply toothpaste or butter',
          'Press ice cubes directly on the skin',
          'Run cool (not ice-cold) water over the burn for 10–20 minutes',
          'Pop any blisters immediately',
        ],
        correctIndex: 2,
        rationale:
            'Cool running water safely lowers skin temperature without causing frostbite or trapping heat.',
      ),
      StudyQuickCheck(
        prompt: 'Which component belongs to SKILL-related (not health-related) physical fitness?',
        options: ['Flexibility', 'Muscular endurance', 'Agility', 'Body composition'],
        correctIndex: 2,
        rationale: 'Agility is a skill-related fitness component alongside balance, speed, power, coordination, and reaction time.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_major_tle',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    moduleLabel: 'Major • TLE / TVTEd (40% LET)',
    title: 'TLE & TVTEd: Home Ec, Agri, ICT, IA & TESDA CBT',
    summary:
        'Food safety (TDZ 5–60°C), Crop/Aquaculture, CSS Networking, EIM/OSH, and TESDA CBT & VACS Assessment.',
    pages: 6,
    readMinutes: 6,
    iconName: 'build',
    keyPoints: [
      'Home Economics Food Safety: Temperature Danger Zone (TDZ) is 5°C–60°C (41°F–140°F); cook poultry to 74°C; follow FIFO (First-In, First-Out) and mise en place.',
      'Agriculture & Fishery: N-P-K (Nitrogen = leaves, Phosphorus = roots/flowers, Potassium = vigor); watch for dawn Dissolved Oxygen crashes in fishponds; RA 8550 reserves 15-km municipal waters.',
      'ICT & Networking: T568B straight-through ethernet wiring; CIA Triad (Confidentiality, Integrity, Availability); RA 10173 (Data Privacy Act) & RA 10175 (Cybercrime Prevention).',
      'Industrial Arts & OSH: Lockout/Tagout (LOTO) isolates electrical hazards; GFCI protects wet outlets; Hierarchy of Controls starts with Elimination (most effective) down to PPE (last resort).',
      'TESDA CBT & RA 7796: Competency-Based Training uses CBLMs (Information, Operation, Task, Job Sheets) and self-paced mastery.',
      'TESDA Assessment Rules of Evidence (VACS): Evidence must be Valid, Authentic, Current, and Sufficient.',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Elimination (OSH)',
        rightLabel: 'PPE (OSH)',
        keyDifference:
            'Elimination physically removes the hazard (most effective); PPE only shields the worker (least effective last line of defense).',
      ),
      StudyComparisonRow(
        leftLabel: 'Raster Image',
        rightLabel: 'Vector Image',
        keyDifference:
            'Raster (JPG/PNG) uses pixels and blurs when scaled up; Vector (SVG/AI) uses math paths and scales infinitely crisp.',
      ),
    ],
    mnemonicTitle: 'TESDA 4 Rules of Evidence (VACS)',
    mnemonicBody:
        'V-A-C-S → Valid, Authentic, Current, Sufficient.',
    examTrap:
        'Watch out! NEVER throw water on a kitchen grease fire—turn off the heat and smother it with a metal lid or baking soda!',
    flashcards: [
      StudyFlashcard(
        front: 'What is the Food Safety Temperature Danger Zone (TDZ) where bacteria multiply rapidly?',
        back: '5°C to 60°C (41°F to 140°F).',
      ),
      StudyFlashcard(
        front: 'What do the 4 letters of VACS stand for in TESDA Competency Assessment?',
        back: 'Valid, Authentic, Current, and Sufficient.',
      ),
      StudyFlashcard(
        front: 'In the OSHA Hierarchy of Controls, which measure is the MOST effective and which is the LAST resort?',
        back: 'Elimination is most effective; PPE is the last resort.',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt: 'In food storage, placing older stock in front so it gets used before newly delivered stock is called:',
        options: ['HACCP', 'FIFO', 'Mise en place', '5S'],
        correctIndex: 1,
        rationale: 'FIFO (First-In, First-Out) prevents spoilage and waste.',
      ),
      StudyQuickCheck(
        prompt: 'Which electrical safety procedure prevents equipment from being accidentally energized during maintenance?',
        options: ['GFCI', 'LOTO (Lockout/Tagout)', 'T568B', 'APIPA'],
        correctIndex: 1,
        rationale: 'Lockout/Tagout (LOTO) physically locks and tags power sources off during servicing.',
      ),
    ],
  ),

  // ================= DEDICATED PRC RES. NO. 2053(A) PATHWAY MODULES =================
  StudyModule(
    id: 'mod_major_beced',
    subject: LptSubject.specialization,
    subCategory: 'Early Childhood Education',
    majorTag: 'Early Childhood Education',
    moduleLabel: 'BECEd • PRC Res. 2053(A)',
    title: 'Early Childhood Education: DAP, Play & ECCD',
    summary:
        'Froebel, Montessori, Reggio Emilia, RA 10157 & RA 10410, Parten’s Play Stages, and 7-Domain Philippine ECCD Checklist.',
    pages: 6,
    readMinutes: 5,
    iconName: 'child_care',
    keyPoints: [
      'ECE Pioneers: Froebel (Kindergarten & Gifts), Montessori (prepared environment & control of error), Reggio Emilia (environment as the "Third Teacher"), HighScope (Plan-Do-Review).',
      'Philippine ECE Laws: RA 10157 (Kindergarten Education Act—mandatory entry to Grade 1), RA 10410 (Early Years Act for ages 0–8), RA 11148 (First 1,000 Days).',
      'NAEYC Developmentally Appropriate Practice (DAP) balances 3 core considerations: Commonality (age), Individuality (unique child), and Context (culture/family).',
      'Parten’s Social Play Progression: Unoccupied → Solitary → Onlooker → Parallel → Associative → Cooperative play.',
      'Emergent Literacy & Numeracy: Phonemic awareness (sounds only—no print needed), one-to-one correspondence, cardinality, and subitizing.',
      'Authentic ECE Assessment: 7-Domain Philippine ECCD Checklist, running/anecdotal records, and work-sampling portfolios—never high-stakes timed paper exams for preschoolers.',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Parallel Play',
        rightLabel: 'Cooperative Play',
        keyDifference:
            'Parallel = children play side-by-side with similar toys without interacting; Cooperative = shared goal and organized roles.',
      ),
      StudyComparisonRow(
        leftLabel: 'Process Art',
        rightLabel: 'Product Art',
        keyDifference:
            'Process Art is open-ended exploration (DAP); Product Art forces identical cookie-cutter templates.',
      ),
    ],
    mnemonicTitle: 'HighScope Daily Cycle',
    mnemonicBody:
        'Plan → Do → Review (children choose their center, explore actively, then reflect on what they built).',
    examTrap:
        'Watch out! Phonemic Awareness is purely AUDITORY (hearing/blending sounds); once you connect sounds to written letters, it becomes PHONICS.',
    flashcards: [
      StudyFlashcard(
        front: 'Which ECE philosophy calls the physical classroom environment the "Third Teacher"?',
        back: 'Reggio Emilia.',
      ),
      StudyFlashcard(
        front: 'Which law covers holistic early childhood care and development for ages 0 to 8?',
        back: 'RA 10410 (Early Years Act of 2013).',
      ),
      StudyFlashcard(
        front: 'What is "subitizing" in early numeracy?',
        back: 'Instantly recognizing small quantities (e.g., 4 dots on a die) without counting one by one.',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt: 'Two 3-year-olds sit side by side building separate block towers without sharing materials. Under Parten’s stages, this is:',
        options: ['Solitary play', 'Parallel play', 'Associative play', 'Cooperative play'],
        correctIndex: 1,
        rationale: 'Playing side-by-side with similar toys but independently is Parallel Play.',
      ),
      StudyQuickCheck(
        prompt: 'Which law institutionalized universal Kindergarten as mandatory entry to Grade 1?',
        options: ['RA 10157', 'RA 11650', 'RA 7836', 'RA 11476'],
        correctIndex: 0,
        rationale: 'RA 10157 is the Kindergarten Education Act of 2012.',
      ),
    ],
  ),

  StudyModule(
    id: 'mod_major_bsned',
    subject: LptSubject.specialization,
    subCategory: 'Special Needs Education',
    majorTag: 'Special Needs Education',
    moduleLabel: 'BSNEd • PRC Res. 2053(A)',
    title: 'Special Needs Education: RA 11650, IEP & Inclusive Support',
    summary:
        'RA 11650 (Inclusive Ed Act), RA 11106 (FSL), Accommodations vs. Modifications, FBA/BIP, VAKT, and AAC/TEACCH.',
    pages: 6,
    readMinutes: 5,
    iconName: 'favorite_outline',
    keyPoints: [
      'RA 11650 (Instituting a Policy of Inclusion and Services for Learners with Disabilities, 2022) mandates Zero Reject, Child Find, IEPs, and Inclusive Learning Resource Centers (ILRCs).',
      'RA 11106 declares Filipino Sign Language (FSL) as the national sign language and official medium of instruction for Deaf learners.',
      'Accommodation vs. Modification: Accommodation changes HOW a learner accesses or demonstrates the SAME grade-level standard (extended time, Braille); Modification changes WHAT standard is expected.',
      'FBA & BIP: Functional Behavioral Assessment tracks Antecedent–Behavior–Consequence (ABC) data to identify the function of behavior and teach a Functionally Equivalent Replacement Behavior (FERB).',
      'Evidence-Based Interventions: Orton-Gillingham multisensory VAKT for dyslexia, TEACCH visual schedules & First-Then boards for ASD, and AAC/PECS (proven NOT to delay speech!).',
      'Seizure First Aid: Cushion the head, turn the learner gently on their side, clear hazards, time the seizure—NEVER put anything in their mouth or restrain them.',
    ],
    comparisons: [
      StudyComparisonRow(
        leftLabel: 'Accommodation',
        rightLabel: 'Modification',
        keyDifference:
            'Accommodation keeps the same grade-level curriculum standard (e.g., audio text, extra time); Modification alters/reduces the learning standard itself.',
      ),
      StudyComparisonRow(
        leftLabel: 'Medical Model',
        rightLabel: 'Social Model',
        keyDifference:
            'Medical views disability as an individual defect to fix; Social views disabling barriers in the environment/attitudes as what must be removed.',
      ),
    ],
    mnemonicTitle: 'FBA Behavior Tracking (A-B-C)',
    mnemonicBody:
        'A = Antecedent (what happened right before), B = Behavior (observable action), C = Consequence (what happened right after).',
    examTrap:
        'Watch out! Using AAC (Augmentative & Alternative Communication) or PECS does NOT stop a child from learning to speak—research consistently shows it supports and often accelerates speech!',
    flashcards: [
      StudyFlashcard(
        front: 'What does RA 11650 (2022) establish in every city/municipality to support learners with disabilities?',
        back: 'Inclusive Learning Resource Centers (ILRCs) alongside Zero Reject and Child Find.',
      ),
      StudyFlashcard(
        front: 'Giving a learner with dyslexia an audiobook version of the same Grade 6 novel is an Accommodation or Modification?',
        back: 'Accommodation (changes access format while keeping the exact Grade 6 standard).',
      ),
      StudyFlashcard(
        front: 'What is the #1 rule you must NEVER do during a learner’s tonic-clonic seizure?',
        back: 'NEVER put spoons, fingers, or objects inside the mouth, and never hold them down.',
      ),
    ],
    quickChecks: [
      StudyQuickCheck(
        prompt: 'Allowing a learner with dysgraphia to dictate an essay orally while being graded on the exact same Grade 8 rubric is a(n):',
        options: ['Modification', 'Accommodation', 'Exclusion', 'Retention'],
        correctIndex: 1,
        rationale: 'It changes the response format without lowering the Grade 8 learning standard.',
      ),
      StudyQuickCheck(
        prompt: 'Which law declares Filipino Sign Language (FSL) the official sign language for Deaf education in the Philippines?',
        options: ['RA 11106', 'RA 10157', 'RA 11476', 'RA 9850'],
        correctIndex: 0,
        rationale: 'RA 11106 is the Filipino Sign Language Act of 2018.',
      ),
    ],
  ),
];
