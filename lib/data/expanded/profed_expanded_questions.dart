import '../../models/bloom_models.dart';

/// 130 original PRC Enhanced TOS Professional Education questions:
/// - 26 The Teaching Profession (`pe_tp_exp_01` .. `pe_tp_exp_26`)
/// - 26 Curriculum, Methods & EdTech (`pe_cm_exp_01` .. `pe_cm_exp_26`)
/// - 26 Child & Adolescent Learners (`pe_cd_exp_01` .. `pe_cd_exp_26`)
/// - 26 Assessment of Learning (`pe_as_exp_01` .. `pe_as_exp_26`)
/// - 26 Field Study & Teaching Internship (`pe_fs_exp_01` .. `pe_fs_exp_26`)
const List<LptQuestion> profEdExpandedQuestions = [
  // =========================================================================
  // CLUSTER 1: The Teaching Profession (26 items)
  // =========================================================================
  LptQuestion(
    id: 'pe_tp_exp_01',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'RA 9293 (Amendment to RA 7836)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Under RA 9293, which amends RA 7836, what is required of a graduate of a non-education bachelor’s degree to qualify for the secondary Licensure Examination for Teachers?',
    choices: [
      'Completion of at least 18 units in professional education',
      'Completion of a two-year master’s degree in any field',
      'Five years of private tutoring experience',
      'Endorsement from a barangay captain and school principal',
    ],
    correctIndex: 0,
    rationale:
        'RA 9293 allows non-education baccalaureate graduates to take the secondary LET upon completing at least 18 units of professional education.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_02',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'RA 4670 (Magna Carta Study Leave)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Teacher Elena has rendered seven consecutive years of public school service and applies for a one-year study leave under RA 4670. What salary benefit is she legally entitled to during the leave?',
    choices: [
      'No pay, with only tenure protection',
      'At least 60% of her monthly salary',
      'Full 100% salary plus overtime allowance',
      '30% of her monthly salary paid upon return',
    ],
    correctIndex: 1,
    rationale:
        'Section 24 of RA 4670 grants public school teachers with at least seven years of service a study leave of up to one school year with at least 60% of their monthly salary.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_03',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'RA 9155 (Governance of Basic Education)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which law renamed DECS to the Department of Education (DepEd) and empowered school heads as both instructional leaders and administrative managers through School-Based Management?',
    choices: [
      'RA 7722',
      'RA 7796',
      'RA 9155',
      'RA 10157',
    ],
    correctIndex: 2,
    rationale:
        'RA 9155 (Governance of Basic Education Act of 2001) transformed DECS into DepEd and decentralized authority to schools under School-Based Management.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_04',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'RA 10533 (Enhanced Basic Education Act)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Why does RA 10533 (Enhanced Basic Education Act of 2013) mandate two years of Senior High School?',
    choices: [
      'To delay college admission until learners turn twenty-one',
      'To replace all technical-vocational institutes under TESDA',
      'To reduce the number of subjects taught in elementary school',
      'To prepare graduates for employment, entrepreneurship, middle-level skills, or higher education',
    ],
    correctIndex: 3,
    rationale:
        'RA 10533 expanded basic education to K–12 so graduates acquire mastery and readiness for higher education, middle-level skills development, employment, or entrepreneurship.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_05',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'RA 10912 (CPD Act of 2016)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'What is the primary purpose of RA 10912 (Continuing Professional Development Act of 2016) for licensed professional teachers?',
    choices: [
      'To continuously upgrade professional competencies and maintain international standards for license renewal',
      'To require teachers to retake the LET every three years',
      'To transfer teacher licensing from PRC to DepEd',
      'To exempt graduate degree holders from all ethical regulations',
    ],
    correctIndex: 0,
    rationale:
        'RA 10912 institutionalizes Continuing Professional Development (CPD) to ensure professionals continuously update their knowledge, skills, and ethical standards.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_06',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'RA 7610 (Child Protection)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A Grade 4 teacher repeatedly humiliates a struggling learner in front of the class by calling him "worthless" and pinching his ear whenever he misreads a word. Which law is directly violated?',
    choices: [
      'RA 8980 (ECCD Act)',
      'RA 7610 (Special Protection of Children Against Abuse, Exploitation and Discrimination Act)',
      'RA 10931 (Universal Access to Quality Tertiary Education Act)',
      'RA 6713 (Code of Conduct for Public Officials)',
    ],
    correctIndex: 1,
    rationale:
        'RA 7610 strictly prohibits physical and psychological child abuse, cruelty, and acts that debase, degrade, or demean the intrinsic worth and dignity of a child.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_07',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'RA 10627 (Anti-Bullying Act of 2013)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A Grade 8 learner reports that classmates created a fake social media page posting edited, humiliating photos of her. Under RA 10627, what must the school do first?',
    choices: [
      'Ignore the complaint because the posts were made outside school hours',
      'Tell the learner to delete her own social media account and move on',
      'Document the report and refer it to the Child Protection Committee for immediate investigation and intervention',
      'Immediately expel all students in the section without due process',
    ],
    correctIndex: 2,
    rationale:
        'RA 10627 covers cyberbullying even off-campus when it creates a hostile school environment, requiring prompt documentation, investigation, and intervention through the Child Protection Committee.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_08',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'RA 11650 (Inclusive Education Act)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Under RA 11650 (Instituting a Policy of Inclusion and Services for Learners with Disabilities), what is the key role of Inclusive Learning Resource Centers (ILRCs)?',
    choices: [
      'To segregate learners with disabilities permanently from regular schools',
      'To replace regular classroom teachers with medical doctors',
      'To restrict admission only to learners who pass an IQ cutoff',
      'To provide multidisciplinary support, assistive technology, and individualized services for inclusive education',
    ],
    correctIndex: 3,
    rationale:
        'RA 11650 establishes ILRCs to provide multidisciplinary assessments, assistive devices, and support services so learners with disabilities can thrive in inclusive settings.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_09',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'Code of Ethics (Article II — Teacher and the State)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'During an election campaign, a public school teacher uses class time to urge her Grade 11 learners to convince their parents to vote for her preferred mayoral candidate. Which provision of the Code of Ethics is violated?',
    choices: [
      'Article II, Section 5 — Prohibition against using one’s position for partisan political influence',
      'Article IV, Section 1 — Pride in the nobility of teaching',
      'Article VII, Section 2 — Loyalty to school officials',
      'Article IX, Section 3 — Hearing parents’ complaints with sympathy',
    ],
    correctIndex: 0,
    rationale:
        'Article II, Section 5 states that a teacher shall not engage in the promotion of any political, religious, or other partisan interest while discharging official duties.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_10',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'Code of Ethics (Article III — Teacher and the Community)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Assigned to an indigenous community school, Teacher Marco studies the local dialect and respects elders’ rituals before proposing a weekend literacy drive. Which ethical standard does he exemplify?',
    choices: [
      'Article X — Engaging in legitimate income generation',
      'Article III — Understanding and respecting local customs and serving as an intellectual leader in the community',
      'Article VI — Seeking redress against administrative injustice',
      'Article VIII — Providing remedial tutoring for a fee',
    ],
    correctIndex: 1,
    rationale:
        'Article III of the Code of Ethics calls on teachers to study and understand local customs and traditions with a sympathetic attitude and provide leadership in community betterment.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_11',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'Code of Ethics (Article V — Teaching Community)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Teacher Carlo witnesses a colleague regularly falsifying attendance sheets. Instead of gossiping in the faculty lounge, he gathers factual documentation and submits a confidential written report to the school head. Why is his action ethically sound?',
    choices: [
      'Teachers are required to publicly expose colleagues on social media for transparency',
      'Colleagues should never be reported regardless of the gravity of the offense',
      'Article V mandates addressing valid criticisms of an associate confidentially through proper channels rather than spreading rumors',
      'Article V allows anonymous slander as long as it protects school funds',
    ],
    correctIndex: 2,
    rationale:
        'Article V, Section 5 requires a teacher who has valid evidence of unethical conduct by an associate to submit a written, confidential statement to the proper authorities rather than engaging in gossip.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_12',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'Code of Ethics (Article VIII — Teacher and Learners)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A newly hired 23-year-old Senior High School teacher develops mutual romantic feelings for an 18-year-old student in his advisory class. Under Article VIII, Section 7 of the Code of Ethics, what is the expected professional standard?',
    choices: [
      'It is completely unrestricted because the learner is already 18 years old',
      'The teacher should secretly date the learner until graduation',
      'The teacher should grant the learner higher grades to avoid suspicion',
      'The teacher must exercise utmost professional discretion to avoid scandal, gossip, and preferential treatment, and uphold child protection policies',
    ],
    correctIndex: 3,
    rationale:
        'Article VIII, Section 7 requires utmost professional discretion to avoid scandal, gossip, and preferential treatment, while DepEd Child Protection Policy strictly safeguards learners against boundary violations.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_13',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'Code of Ethics (Article IX — Teacher and Parents)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'An angry parent storms into the classroom accusing Teacher Lorna of unfairly grading her son’s project. What is the most ethical initial response under Article IX?',
    choices: [
      'Invite the parent to a private area, listen calmly with sympathy and understanding, and review the rubric evidence together',
      'Argue back in front of the class to defend her authority as a licensed teacher',
      'Refuse to speak with the parent and tell her to transfer her son to another school',
      'Immediately change the student’s grade to 95 to end the confrontation',
    ],
    correctIndex: 0,
    rationale:
        'Article IX, Section 3 directs teachers to hear parents’ complaints with sympathy and understanding and discourage unfair criticism while maintaining cordial, evidence-based communication.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_14',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'Code of Ethics (Article X — Teacher and Business)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Teacher Ben runs a small printing shop after school hours. Which scenario would violate Article X of the Code of Ethics?',
    choices: [
      'Accepting wedding invitation orders from neighbors on weekends',
      'Requiring his own students to print their projects exclusively at his shop in exchange for bonus points',
      'Hiring a relative to manage the shop while he teaches during school hours',
      'Paying all local business permits and taxes on time',
    ],
    correctIndex: 1,
    rationale:
        'Article X permits legitimate income generation provided it does not adversely affect teaching duties or create a conflict of interest involving one’s own learners.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_15',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'Code of Ethics (Article XI — Teacher as a Person)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Which behavior best reflects Article XI of the Code of Ethics, which emphasizes the teacher as a person of dignity and self-respect?',
    choices: [
      'Posting sarcastic complaints about slow learners on a public social media account',
      'Ignoring school dress codes because teaching skill is all that matters',
      'Maintaining integrity, self-discipline, and dignified conduct both inside and outside the school',
      'Borrowing money regularly from students’ parents during card-giving day',
    ],
    correctIndex: 2,
    rationale:
        'Article XI emphasizes that a teacher must live with dignity at all times, placing a premium on self-respect and self-discipline as a model in all relationships.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_16',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'PPST 7 Domains',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In the Philippine Professional Standards for Teachers (PPST), which domain focuses on adapting instruction to learners’ gender, needs, strengths, interests, experiences, and indigenous backgrounds?',
    choices: [
      'Domain 1: Content Knowledge and Pedagogy',
      'Domain 4: Curriculum and Planning',
      'Domain 5: Assessment and Reporting',
      'Domain 3: Diversity of Learners',
    ],
    correctIndex: 3,
    rationale:
        'PPST Domain 3 (Diversity of Learners) emphasizes establishing learning environments responsive to learner diversity, including cultural, linguistic, socioeconomic, and disability-related needs.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_17',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'PPST Career Stages (Distinguished Teacher)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Dr. Reyes leads regional curriculum innovations, publishes evidence-based pedagogy recognized internationally, and inspires division-wide communities of practice. Which PPST career stage does she embody?',
    choices: [
      'Career Stage 4: Distinguished Teacher',
      'Career Stage 1: Beginning Teacher',
      'Career Stage 2: Proficient Teacher',
      'Career Stage 3: Highly Proficient Teacher',
    ],
    correctIndex: 0,
    rationale:
        'Distinguished Teachers (Career Stage 4) embody the highest standard for teaching grounded in global best practices and exhibit exceptional leadership that inspires the wider education community.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_18',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'PPST Domain 6 (Community Linkages)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A Grade 6 teacher partners with local barangay health workers and fisherfolk to co-design a real-world coastal conservation unit. Which PPST domain is most directly demonstrated?',
    choices: [
      'Domain 2: Learning Environment',
      'Domain 6: Community Linkages and Professional Engagement',
      'Domain 5: Assessment and Reporting',
      'Domain 7: Personal Growth and Professional Development',
    ],
    correctIndex: 1,
    rationale:
        'PPST Domain 6 focuses on building school-community partnerships that enrich the learning environment and engage stakeholders in the educative process.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_19',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'The Global Teacher (Glocal Competence)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'What does it mean to be a "glocal" teacher in the 21st-century Philippine classroom?',
    choices: [
      'Migrating abroad permanently after passing the LET',
      'Teaching exclusively in foreign languages while discarding local heritage',
      'Integrating global standards, intercultural respect, and digital fluency while staying rooted in local realities',
      'Using only textbooks published outside Southeast Asia',
    ],
    correctIndex: 2,
    rationale:
        'A glocal teacher "thinks globally and acts locally"—combining global competencies and intercultural awareness with deep responsiveness to local community needs.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_20',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'Philosophy of Education — Essentialism',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which educational philosophy advocates a "back-to-basics" curriculum centered on mastery of core academic disciplines (reading, writing, arithmetic, science, and history) through teacher-directed instruction?',
    choices: [
      'Existentialism',
      'Social Reconstructionism',
      'Progressivism',
      'Essentialism',
    ],
    correctIndex: 3,
    rationale:
        'Essentialism, championed by William Bagley, emphasizes rigorous mastery of essential core knowledge and foundational skills transmitted systematically by the teacher.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_21',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'Philosophy of Education — Perennialism',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A literature professor insists that all learners study classical "Great Books" because human nature and universal truths remain constant across centuries. Which philosophy guides this view?',
    choices: [
      'Perennialism',
      'Behaviorism',
      'Progressivism',
      'Utilitarianism',
    ],
    correctIndex: 0,
    rationale:
        'Perennialism (Robert Hutchins, Mortimer Adler) prioritizes enduring ideas, rational intellect, and classic works that transcend time and cultural shifts.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_22',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'Philosophy of Education — Progressivism',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Instead of lecturing on nutrition, Teacher Hannah lets Grade 5 learners survey cafeteria snacks, test food labels, and propose healthier meal options. Which philosophy of education is practiced?',
    choices: [
      'Essentialism',
      'Progressivism',
      'Perennialism',
      'Idealism',
    ],
    correctIndex: 1,
    rationale:
        'John Dewey’s Progressivism emphasizes experiential "learning by doing," inquiry, and solving meaningful real-life problems rooted in learners’ interests.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_23',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'Philosophy of Education — Social Reconstructionism',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A Senior High School Araling Panlipunan teacher engages learners in examining local housing inequities and drafting a policy petition for the municipal council. Which philosophy best explains this pedagogy?',
    choices: [
      'Perennialism, because it focuses on ancient civic texts',
      'Behaviorism, because it relies on token rewards for compliance',
      'Social Reconstructionism, because it views schools as catalysts for social reform and justice',
      'Essentialism, because it drills historical dates',
    ],
    correctIndex: 2,
    rationale:
        'Social Reconstructionism (George Counts, Theodore Brameld, Paulo Freire) positions education as a force for critically examining social injustices and transforming society.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_24',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'Philosophy of Education — Existentialism',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Which classroom practice is MOST consistent with an Existentialist philosophy of education?',
    choices: [
      'Administering identical timed drills to standardize learner responses',
      'Enforcing strict uniformity in art projects using one template',
      'Assigning a fixed career track based solely on parents’ wishes',
      'Allowing learners to choose personal inquiry topics and take responsibility for the meaning they construct',
    ],
    correctIndex: 3,
    rationale:
        'Existentialism centers on individual freedom, personal authenticity, and responsibility for one’s own choices and self-definition.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_25',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'Behaviorism vs. Constructivism',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'How does a Constructivist teacher fundamentally differ from a Behaviorist teacher when designing a science lesson?',
    choices: [
      'A Constructivist facilitates active inquiry so learners build mental models, whereas a Behaviorist structures stimuli and reinforcement to shape observable responses',
      'A Constructivist avoids all assessment, whereas a Behaviorist avoids all feedback',
      'A Constructivist relies solely on rote memorization, whereas a Behaviorist relies on open-ended debate',
      'Both view learners as passive recipients of transmitted facts',
    ],
    correctIndex: 0,
    rationale:
        'Constructivism treats learners as active constructors of meaning through experience and reflection, while Behaviorism focuses on observable behavior shaped by environmental stimuli and reinforcement.',
  ),
  LptQuestion(
    id: 'pe_tp_exp_26',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'School-Level CPD & PPST Alignment',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A school head wants to design a year-long Learning Action Cell (LAC) program aligned with PPST and RA 10912. Which design best achieves sustained professional growth?',
    choices: [
      'One annual lecture by an outside speaker with no classroom follow-up',
      'Needs-based collaborative inquiry cycles tied to teachers’ PPST self-assessments, peer coaching, and documented classroom impact',
      'Mandatory attendance at unrelated weekend seminars solely to collect certificates',
      'Replacing lesson planning with weekly administrative meetings',
    ],
    correctIndex: 1,
    rationale:
        'Effective CPD and DepEd LAC sessions (DO 35, s. 2016) are job-embedded, diagnostic (anchored on PPST self-assessment), collaborative, and evaluated through improved teaching practice.',
  ),

  // =========================================================================
  // CLUSTER 2: Curriculum, Methods & EdTech (26 items)
  // =========================================================================
  LptQuestion(
    id: 'pe_cm_exp_01',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Ralph Tyler’s Rationale',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In Ralph Tyler’s classic curriculum development model, what is the FIRST fundamental question a curriculum planner must answer?',
    choices: [
      'How can learning experiences be effectively organized?',
      'What educational purposes should the school seek to attain?',
      'How can we determine whether these purposes are being attained?',
      'Which textbooks are most affordable for the district?',
    ],
    correctIndex: 1,
    rationale:
        'Tyler’s four-step rationale begins with defining educational purposes/objectives, followed by selecting experiences, organizing experiences, and evaluating outcomes.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_02',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Saylor, Alexander & Lewis Model',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In the Galen Saylor, William Alexander, and Arthur Lewis curriculum model, what are the four major domains of curriculum planning after goals and objectives are specified?',
    choices: [
      'Budgeting, hiring, scheduling, and auditing',
      'Memorization, recitation, testing, and ranking',
      'Curriculum designing, curriculum implementing, and curriculum evaluating built around goals and domains',
      'Textbook writing, grading, accreditation, and graduation',
    ],
    correctIndex: 2,
    rationale:
        'Saylor, Alexander, and Lewis organize curriculum development into four stages: Goals/Objectives/Domains, Curriculum Designing, Curriculum Implementation, and Curriculum Evaluation.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_03',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Understanding by Design (Stage 3)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Using Wiggins and McTighe’s UbD Stage 3 (WHERETO), Teacher Rosa starts her climate change unit by sharing a compelling local flood photo and outlining the final advocacy rubric. Which WHERETO elements are applied?',
    choices: [
      'Only Evaluating and Tailoring',
      'Rethinking and Organizing',
      'Drilling and Testing',
      'Where the unit is headed (W) and Hooking learners’ interest (H)',
    ],
    correctIndex: 3,
    rationale:
        'In WHERETO, "W" clarifies where the unit is going and what is expected (rubric), while "H" hooks and holds learners’ interest from the start.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_04',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'K–12 Spiral Progression',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In the Philippine K–12 curriculum, fractions are introduced concretely in Grade 2, operated on in Grade 5, and extended to rational algebraic expressions in Grade 8. Which curriculum principle is illustrated?',
    choices: [
      'Spiral progression',
      'Subject fragmentation',
      'Linear mastery without review',
      'Tracking by ability',
    ],
    correctIndex: 0,
    rationale:
        'Spiral progression revisits key concepts across grade levels with increasing depth, complexity, and abstraction.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_05',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'MATATAG Curriculum',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'What is a core reform introduced by DepEd’s MATATAG K to 10 Curriculum to address learning poverty in the early grades?',
    choices: [
      'Increasing the number of learning competencies by 50% in Grades 1 to 3',
      'Decongesting learning competencies to strengthen foundational literacy, numeracy, Makabansa, and GMRC/Values Education',
      'Eliminating reading instruction in favor of coding in Grade 1',
      'Removing formative assessment from elementary classrooms',
    ],
    correctIndex: 1,
    rationale:
        'The MATATAG Curriculum decongests overcrowded competencies by roughly 70% and focuses early grades on foundational skills (Language, Reading & Literacy, Math, Makabansa, and GMRC).',
  ),
  LptQuestion(
    id: 'pe_cm_exp_06',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Types of Curriculum (Hidden Curriculum)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Learners absorb unspoken norms about punctuality, respect for authority, and gender roles through daily school routines rather than formal syllabi. Which type of curriculum is this?',
    choices: [
      'Recommended curriculum',
      'Written curriculum',
      'Hidden curriculum',
      'Assessed curriculum',
    ],
    correctIndex: 2,
    rationale:
        'The hidden curriculum consists of unintended or implicit attitudes, values, and social norms learned through the school environment and peer/teacher interactions.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_07',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: '4As Instructional Model',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In a 4As lesson on persuasive writing, learners examine sample advertisements and answer probing questions about why certain slogans work before the teacher synthesizes the rules of rhetoric. Which phase is the learners’ guided examination?',
    choices: [
      'Activity',
      'Abstraction',
      'Application',
      'Analysis',
    ],
    correctIndex: 3,
    rationale:
        'In the 4As model (Activity, Analysis, Abstraction, Application), Analysis involves processing the initial activity through guided questions to uncover patterns before formalizing concepts in Abstraction.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_08',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: '5Es Instructional Model',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'During a 5Es science lesson on buoyancy, students design a foil boat to carry coins in a new saltwater tub after already learning Archimedes’ principle. Which phase of the 5Es model is this?',
    choices: [
      'Elaborate',
      'Engage',
      'Explore',
      'Explain',
    ],
    correctIndex: 0,
    rationale:
        'The Elaborate phase challenges learners to extend and apply newly acquired concepts and skills to novel, deeper situations.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_09',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Inquiry-Based Learning',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A Grade 7 science teacher poses the research question "How does soil type affect mongo seed germination?" but lets student teams design their own experimental procedure and data table. Which level of inquiry is used?',
    choices: [
      'Confirmation inquiry',
      'Guided inquiry',
      'Structured inquiry',
      'Direct lecture',
    ],
    correctIndex: 1,
    rationale:
        'In guided inquiry, the teacher provides the research question while students design the investigation procedures and analyze the resulting evidence.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_10',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Problem-Based vs. Project-Based Learning',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'How does Project-Based Learning (PjBL) typically differ in emphasis from Problem-Based Learning (PBL)?',
    choices: [
      'PjBL forbids collaboration, whereas PBL requires large teams',
      'PBL always takes a full semester, whereas PjBL lasts ten minutes',
      'PjBL culminates in creating a tangible public artifact or product, whereas PBL centers on diagnosing and proposing solutions to an ill-structured problem',
      'PBL excludes real-world contexts, whereas PjBL uses only textbook drills',
    ],
    correctIndex: 2,
    rationale:
        'While both are inquiry-driven and student-centered, Project-Based Learning is structured around producing an authentic public product/artifact, whereas Problem-Based Learning focuses on investigating and resolving a complex, ill-structured problem.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_11',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Differentiated Instruction',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'To demonstrate mastery of a history unit, Teacher Joy allows learners to choose between writing an editorial, recording a podcast, or creating an annotated infographic using the same core rubric. Which element of Differentiated Instruction is modified?',
    choices: [
      'Content',
      'Process',
      'Learning environment',
      'Product',
    ],
    correctIndex: 3,
    rationale:
        'Differentiating the Product gives learners varied ways to demonstrate what they have learned while holding all options to rigorous shared criteria.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_12',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Dale’s Cone of Experience',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In Edgar Dale’s Cone of Experience, which band represents the MOST concrete, hands-on learning experience at the base of the cone?',
    choices: [
      'Direct purposeful experiences',
      'Visual symbols',
      'Verbal symbols',
      'Still pictures and recordings',
    ],
    correctIndex: 0,
    rationale:
        'Direct purposeful experiences sit at the base of Dale’s Cone because learners engage multiple senses in real, first-hand activity.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_13',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Applying Dale’s Cone of Experience',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A colleague claims that Edgar Dale’s Cone of Experience proves teachers should never use lectures or reading because "students only remember 10% of what they read." How should you evaluate this claim?',
    choices: [
      'It is completely accurate because Dale conducted experiments proving exact recall percentages',
      'It is a misconception; Dale’s Cone classifies degrees of abstraction without fixed recall percentages, and effective teaching blends concrete and symbolic experiences',
      'It is accurate only for college students, not elementary learners',
      'It proves that textbooks should be banned from all K–12 classrooms',
    ],
    correctIndex: 1,
    rationale:
        'Edgar Dale never attached percentage retention numbers to his Cone; it is a visual continuum from concrete to abstract meant to help teachers combine rich experiences with symbolic learning.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_14',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'ASSURE Model',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In the ASSURE instructional technology model, what does the first letter "A" stand for?',
    choices: [
      'Assess administrative budget',
      'Assign homework early',
      'Analyze learners',
      'Approve software licenses',
    ],
    correctIndex: 2,
    rationale:
        'ASSURE begins with Analyze learners (general characteristics, prior competencies, and learning preferences) so media and methods fit the audience.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_15',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'ASSURE Model — Require Learner Participation',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'After showing a 6-minute documentary clip on Philippine biodiversity, Teacher Paulo pauses for learners to annotate a shared digital food-web diagram and give peer feedback. Which ASSURE step is highlighted?',
    choices: [
      'State standards and objectives',
      'Select strategies and technology',
      'Analyze learners',
      'Require learner participation',
    ],
    correctIndex: 3,
    rationale:
        'The "R" in ASSURE (Require learner participation) ensures learners actively practice, manipulate content, and receive feedback rather than passively watching media.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_16',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'ADDIE Instructional Design Model',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'During which phase of the ADDIE model do instructional designers actually build and produce the learning modules, videos, and interactive quizzes?',
    choices: [
      'Development',
      'Analysis',
      'Design',
      'Implementation',
    ],
    correctIndex: 0,
    rationale:
        'In ADDIE, Analysis identifies needs, Design blueprints objectives and flow, Development produces the actual instructional materials, Implementation delivers them, and Evaluation measures effectiveness.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_17',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'ADDIE Formative vs. Summative Evaluation',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'An instructional design team pilot-tests a prototype e-learning module with ten learners to fix confusing navigation before launching it division-wide. Which ADDIE process is being executed?',
    choices: [
      'Summative accreditation audit',
      'Formative evaluation between Development and full Implementation',
      'Initial needs analysis only',
      'Post-implementation retirement',
    ],
    correctIndex: 1,
    rationale:
        'Pilot testing a prototype to detect and fix usability or instructional flaws before full rollout is formative evaluation within the ADDIE cycle.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_18',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'TPACK Sub-Domains',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A teacher knows how to use digital polling apps to run think-pair-share checks for understanding across any subject area, regardless of the specific topic. Which TPACK sub-domain is primarily represented?',
    choices: [
      'Content Knowledge (CK)',
      'Technological Content Knowledge (TCK)',
      'Technological Pedagogical Knowledge (TPK)',
      'Pedagogical Content Knowledge (PCK)',
    ],
    correctIndex: 2,
    rationale:
        'TPK is understanding how teaching and learning strategies change when particular technologies are used, independent of a specific subject matter.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_19',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'SAMR Model Levels',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In Ruben Puentedura’s SAMR model, which level occurs when technology acts as a direct tool substitute with NO functional change—such as typing an essay in a word processor instead of handwriting it?',
    choices: [
      'Redefinition',
      'Modification',
      'Augmentation',
      'Substitution',
    ],
    correctIndex: 3,
    rationale:
        'Substitution replaces an analog task directly with a digital tool without adding new functional capabilities.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_20',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'SAMR Model — Redefinition',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Grade 10 learners co-author a live interactive map of local heritage sites with partner students in Japan, embedding oral history interviews and receiving public feedback from historians worldwide. Which SAMR level is achieved?',
    choices: [
      'Redefinition',
      'Substitution',
      'Augmentation',
      'Modification',
    ],
    correctIndex: 0,
    rationale:
        'Redefinition uses technology to create authentic learning tasks and global collaborations that would be inconceivable without digital tools.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_21',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Digital Citizenship & Media Literacy',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Before allowing Grade 9 learners to cite online articles in a debate, Teacher Kim teaches them to check author credentials, publication dates, corroborating sources, and funding bias. Which competency is being developed?',
    choices: [
      'Hardware troubleshooting',
      'Critical information literacy and responsible digital citizenship',
      'Rote transcription skills',
      'Algorithmic programming',
    ],
    correctIndex: 1,
    rationale:
        'Evaluating authority, currency, accuracy, and bias builds critical Media and Information Literacy (MIL) and ethical digital citizenship.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_22',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: '21st-Century New Literacies',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A Grade 6 class analyzes their barangay’s solid-waste collection data, calculates household composting savings, and designs a zero-waste campaign. Which new literacy is most central?',
    choices: [
      'Purely phonemic literacy',
      'Classical rhetoric',
      'Ecoliteracy (Environmental Literacy)',
      'Calligraphic literacy',
    ],
    correctIndex: 2,
    rationale:
        'Ecoliteracy equips learners to understand ecological interdependence and take informed, sustainable action in their communities.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_23',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Curriculum Alignment',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A curriculum guide requires Grade 8 learners to "evaluate claims in persuasive speeches," yet the teacher spends two weeks lecturing on definitions of persuasion and gives a matching-type quiz. What is the main flaw?',
    choices: [
      'The teacher used too many digital tools',
      'The written curriculum is too short',
      'Learners were given too much creative freedom',
      'There is a severe misalignment among the written, taught, and assessed curricula in cognitive demand',
    ],
    correctIndex: 3,
    rationale:
        'Constructive alignment requires teaching activities and assessments to match the cognitive level ("evaluate") specified in the written learning competency.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_24',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Cooperative Learning (Jigsaw)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'In a class of 52 learners, Teacher Mia wants to use Cooperative Learning without letting a few high achievers do all the work. Which design best prevents "social loafing"?',
    choices: [
      'Use Jigsaw expert groups paired with both positive interdependence and individual accountability quizzes',
      'Assign one group grade with no individual roles or checkpoints',
      'Place all top students in one group and struggling students in another',
      'Let students work completely alone without peer discussion',
    ],
    correctIndex: 0,
    rationale:
        'Johnson and Johnson emphasize that true cooperative learning requires positive interdependence AND individual accountability so every member contributes and learns.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_25',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Designing Interdisciplinary Performance Tasks',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A Grade 5 team wants to integrate Math, Science, and GMRC under the MATATAG Curriculum. Which culminating performance task best reflects authentic interdisciplinary integration?',
    choices: [
      'Three separate multiple-choice worksheets stapled together',
      'Learners measure school electricity usage, calculate kilowatt-hour costs, propose energy-saving habits, and model stewardship in their classrooms',
      'Copying vocabulary words from all three textbooks into one notebook',
      'Memorizing unrelated formulas and moral maxims for a spelling bee',
    ],
    correctIndex: 1,
    rationale:
        'Authentic interdisciplinary design weaves competencies from multiple subjects (measurement/computation in Math, energy conservation in Science, stewardship in GMRC) into one meaningful real-world task.',
  ),
  LptQuestion(
    id: 'pe_cm_exp_26',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Designing a Flipped Classroom Lesson',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Teacher Jude plans to flip his Grade 10 Mathematics class where half the students have limited home internet. Which design best preserves equity and active learning?',
    choices: [
      'Require nightly high-definition live video calls and penalize offline learners',
      'Post a two-hour unedited lecture video and spend class time lecturing again',
      'Provide short offline-downloadable micro-videos or printed guided notes beforehand, then dedicate class time to collaborative problem-solving and targeted coaching',
      'Eliminate homework and give unguided worksheets during class',
    ],
    correctIndex: 2,
    rationale:
        'An equitable flipped classroom delivers concise, accessible pre-class input (including offline/printed equivalents) so precious face-to-face class time focuses on higher-order practice and teacher scaffolding.',
  ),

  // =========================================================================
  // CLUSTER 3: Child & Adolescent Learners (26 items)
  // =========================================================================
  LptQuestion(
    id: 'pe_cd_exp_01',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Piaget’s Sensorimotor Stage',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'A 10-month-old infant actively lifts a blanket to search for a rattle that was just hidden underneath. Which Piagetian milestone has the infant attained?',
    choices: [
      'Hypothetico-deductive reasoning',
      'Abstract conservation',
      'Seriation',
      'Object permanence',
    ],
    correctIndex: 3,
    rationale:
        'Object permanence—the understanding that objects continue to exist even when out of sight—is the hallmark achievement of Piaget’s sensorimotor stage (0–2 years).',
  ),
  LptQuestion(
    id: 'pe_cd_exp_02',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Piaget’s Formal Operational Stage',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Grade 9 learners systematically isolate one variable at a time—length, mass, and release angle—to test what controls a pendulum’s period. Which Piagetian cognitive ability is demonstrated?',
    choices: [
      'Hypothetico-deductive reasoning in the Formal Operational stage',
      'Egocentric thinking in the Preoperational stage',
      'Animism in the Sensorimotor stage',
      'Transductive reasoning in early childhood',
    ],
    correctIndex: 0,
    rationale:
        'In Piaget’s Formal Operational stage (12+ years), adolescents formulate hypotheses and systematically isolate variables through hypothetico-deductive reasoning.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_03',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Piaget — Assimilation vs. Accommodation',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A child who calls every four-legged animal "dog" sees a horse for the first time, is corrected by her teacher, and creates a new mental category for "horse." Which Piagetian process occurred?',
    choices: [
      'Assimilation',
      'Accommodation',
      'Habituation',
      'Extinction',
    ],
    correctIndex: 1,
    rationale:
        'Accommodation occurs when a learner modifies an existing schema or forms a new schema to incorporate information that does not fit prior mental structures.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_04',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Vygotsky’s Scaffolding',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Teacher Grace initially models how to write a thesis statement, next provides sentence starters, and finally lets Grade 7 students draft independently. Which Vygotskian principle is applied?',
    choices: [
      'Punitive conditioning',
      'Unassisted discovery',
      'Scaffolding with gradual fading of support',
      'Biological maturation alone',
    ],
    correctIndex: 2,
    rationale:
        'Scaffolding provides temporary, structured support from a More Knowledgeable Other (MKO) and gradually withdraws assistance as the learner gains competence.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_05',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Erikson’s Adolescent Crisis',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In Erik Erikson’s psychosocial stages, adolescents explore personal values, career goals, and social belonging while resolving which central crisis?',
    choices: [
      'Autonomy vs. Shame and Doubt',
      'Intimacy vs. Isolation',
      'Generativity vs. Stagnation',
      'Identity vs. Role Confusion',
    ],
    correctIndex: 3,
    rationale:
        'Adolescence (roughly ages 12–18) centers on Identity vs. Role Confusion, where learners integrate personal values, roles, and future direction.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_06',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Erikson — Initiative vs. Guilt',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A Kindergarten learner eagerly invents a pretend store and asks endless "why" questions. How should the teacher respond to foster Erikson’s virtue of Purpose?',
    choices: [
      'Encourage imaginative exploration and guide her curiosity with gentle boundaries',
      'Scold her for asking too many questions so she stays quiet',
      'Assign silent copying drills for the entire morning',
      'Compare her negatively to quieter classmates',
    ],
    correctIndex: 0,
    rationale:
        'During Initiative vs. Guilt (ages 3–5), supporting purposeful play and curiosity fosters healthy initiative rather than debilitating guilt.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_07',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Kohlberg’s Pre-Conventional Morality',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'A Grade 2 learner says, "I will not cheat on the spelling test because I do not want the teacher to send me to the principal’s office." Which Kohlberg level is reflected?',
    choices: [
      'Post-conventional — Universal Ethical Principles',
      'Pre-conventional — Obedience and Punishment Orientation',
      'Conventional — Social Order Maintaining',
      'Post-conventional — Social Contract Orientation',
    ],
    correctIndex: 1,
    rationale:
        'At Kohlberg’s Pre-conventional Level (Stage 1), moral judgment is governed primarily by avoiding punishment and obeying authority.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_08',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Kohlberg’s Post-Conventional Morality',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'During a values dilemma discussion, a Grade 12 student argues that a discriminatory school rule should be peacefully challenged because human dignity supersedes unjust regulations. Which stage of Kohlberg’s theory is shown?',
    choices: [
      'Stage 2: Instrumental Relativist Orientation',
      'Stage 3: Good Boy–Nice Girl Orientation',
      'Stage 6: Universal Ethical Principles Orientation',
      'Stage 4: Law and Order Orientation',
    ],
    correctIndex: 2,
    rationale:
        'Stage 6 (Post-conventional) bases moral decisions on self-chosen universal principles of justice, equality, and human dignity even when they conflict with existing rules.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_09',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Freud’s Personality Structure',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In Sigmund Freud’s psychoanalytic theory, which component of personality operates on the reality principle to mediate between impulsive desires and internalized moral ideals?',
    choices: [
      'Id',
      'Superego',
      'Libido',
      'Ego',
    ],
    correctIndex: 3,
    rationale:
        'The Ego operates on the reality principle, balancing the pleasure-seeking Id with the moralistic Superego in socially realistic ways.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_10',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Bronfenbrenner’s Exosystem',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A learner’s mother loses her factory job due to a company downsizing, causing severe household stress that lowers the child’s focus in school. Under Bronfenbrenner’s model, the mother’s workplace belongs to which system?',
    choices: [
      'Exosystem',
      'Microsystem',
      'Macrosystem',
      'Mesosystem',
    ],
    correctIndex: 0,
    rationale:
        'The Exosystem includes external settings in which the child does not directly participate (such as a parent’s workplace) that nonetheless affect the child’s immediate environment.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_11',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Bronfenbrenner’s Chronosystem',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A researcher studies how two years of pandemic remote schooling altered the reading fluency and social confidence of Filipino Grade 3 cohorts compared with pre-pandemic cohorts. Which ecological system captures this historical shift over time?',
    choices: [
      'Microsystem',
      'Chronosystem',
      'Exosystem',
      'Mesosystem',
    ],
    correctIndex: 1,
    rationale:
        'The Chronosystem encompasses socio-historical events, life transitions, and environmental changes occurring across time.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_12',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Gardner’s Multiple Intelligences',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'A learner excels at self-reflection, accurately monitors her own emotions, and sets realistic personal study goals. Which of Howard Gardner’s intelligences is strongest?',
    choices: [
      'Interpersonal intelligence',
      'Spatial-visual intelligence',
      'Intrapersonal intelligence',
      'Naturalistic intelligence',
    ],
    correctIndex: 2,
    rationale:
        'Intrapersonal intelligence is the capacity for deep self-awareness, emotional regulation, and understanding one’s own motivations and goals.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_13',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Applying Multiple Intelligences Properly',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'How does a teacher BEST apply Howard Gardner’s Multiple Intelligences theory in teaching ecosystems?',
    choices: [
      'Permanently label each child as one fixed intelligence type and restrict them to that mode',
      'Teach only through songs because musical intelligence is easiest',
      'Eliminate written assessments completely',
      'Present key concepts through varied modalities—such as field observation, diagrams, role-play, and data tables—so all learners deepen understanding',
    ],
    correctIndex: 3,
    rationale:
        'Gardner emphasizes pluralizing instruction through multiple representations rather than pigeonholing students into a single fixed label.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_14',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Sternberg’s Triarchic Theory',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In Robert Sternberg’s Triarchic Theory of Successful Intelligence, a student who adapts classroom budgeting concepts to run a profitable school canteen stall demonstrates which intelligence?',
    choices: [
      'Practical (contextual) intelligence',
      'Analytical (componential) intelligence',
      'Musical intelligence',
      'Fluid mechanical intelligence',
    ],
    correctIndex: 0,
    rationale:
        'Sternberg’s Practical intelligence involves applying knowledge effectively to everyday real-world contexts—adapting to, shaping, or selecting environments.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_15',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Bandura’s Social Learning Theory',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'When shy Grade 6 learners watch a peer receive warm praise for attempting a challenging math problem on the board, several previously hesitant students volunteer to try next. Which Bandura concept explains this?',
    choices: [
      'Classical extinction',
      'Vicarious reinforcement',
      'Latent inhibition',
      'Negative punishment',
    ],
    correctIndex: 1,
    rationale:
        'Vicarious reinforcement occurs when observers increase a behavior after seeing a model rewarded for performing that behavior.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_16',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Thorndike’s Laws of Learning',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'According to Edward Thorndike’s Law of Effect, what happens to a learning response that is immediately followed by a satisfying state of affairs?',
    choices: [
      'It is quickly forgotten',
      'It becomes extinguished',
      'It is strengthened and more likely to recur',
      'It produces cognitive dissonance',
    ],
    correctIndex: 2,
    rationale:
        'Thorndike’s Law of Effect states that behaviors followed by satisfying consequences are stamped in (strengthened), whereas those followed by discomfort are weakened.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_17',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Pavlov’s Classical Conditioning',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'After experiencing repeated public embarrassment during timed math drills, a learner now feels his heart race simply upon seeing a math workbook. In Pavlov’s terms, the math workbook has become a:',
    choices: [
      'Unconditioned stimulus',
      'Neutral reflex',
      'Primary reinforcer',
      'Conditioned stimulus',
    ],
    correctIndex: 3,
    rationale:
        'Through repeated pairing with public embarrassment (unconditioned stimulus), the previously neutral math workbook becomes a conditioned stimulus triggering anxiety.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_18',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Skinner — Negative Reinforcement vs. Punishment',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'To encourage consistent homework completion, Teacher Noel announces that learners who submit all four weekday assignments accurately are exempted from Friday’s extra practice sheet. Which operant principle is used?',
    choices: [
      'Negative reinforcement',
      'Positive punishment',
      'Negative punishment',
      'Spontaneous recovery',
    ],
    correctIndex: 0,
    rationale:
        'Negative reinforcement strengthens a desired behavior (completing homework) by removing an aversive task (extra Friday worksheet).',
  ),
  LptQuestion(
    id: 'pe_cd_exp_19',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Skinner’s Schedules of Reinforcement',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Which schedule of reinforcement produces the HIGHEST, steadiest rate of learner effort and is most resistant to extinction?',
    choices: [
      'Fixed-interval schedule',
      'Variable-ratio schedule',
      'Continuous reinforcement only',
      'Fixed-time non-contingent reward',
    ],
    correctIndex: 1,
    rationale:
        'A variable-ratio schedule reinforces after an unpredictable number of responses, sustaining high, steady engagement with strong resistance to extinction.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_20',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Gagne’s Nine Events of Instruction',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In Robert Gagne’s Nine Events of Instruction, what should a teacher do immediately after gaining learners’ attention and informing them of the lesson objectives?',
    choices: [
      'Administer the final summative exam',
      'Dismiss the class for independent study',
      'Stimulate recall of prior learning',
      'Assign unrelated enrichment projects',
    ],
    correctIndex: 2,
    rationale:
        'Event 3 of Gagne’s Nine Events is Stimulating recall of prior learning so new information connects smoothly to existing long-term memory schemas.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_21',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Ausubel’s Advance Organizers',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Before teaching the structure of the Philippine Senate and House of Representatives, Teacher Arnel presents a high-level concept map comparing bicameralism to a school’s two-tier student council. Which strategy is used?',
    choices: [
      'Rote drill-and-practice',
      'Operant shaping',
      'Trial-and-error conditioning',
      'Comparative advance organizer (Ausubel)',
    ],
    correctIndex: 3,
    rationale:
        'David Ausubel’s comparative advance organizer links unfamiliar new material to familiar prior knowledge at a higher level of abstraction to promote meaningful subsumption.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_22',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Bruner’s Modes of Representation',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Teacher Bea teaches multiplication by first letting Grade 2 learners group real bottle caps, then drawing array boxes, and finally writing equations like 3 × 4 = 12. Which sequence from Jerome Bruner is followed?',
    choices: [
      'Enactive → Iconic → Symbolic',
      'Symbolic → Iconic → Enactive',
      'Iconic → Symbolic → Enactive',
      'Verbal → Abstract → Concrete',
    ],
    correctIndex: 0,
    rationale:
        'Bruner’s three modes progress from Enactive (action-based manipulation), to Iconic (visual/image-based representation), to Symbolic (abstract language and mathematical notation).',
  ),
  LptQuestion(
    id: 'pe_cd_exp_23',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Learners with Exceptionalities (Dyslexia)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A bright Grade 4 learner explains science experiments brilliantly aloud but struggles with phonemic decoding, reverses similar letters, and reads haltingly. Which accommodation best supports his learning without lowering standards?',
    choices: [
      'Retain him in Grade 1 indefinitely',
      'Provide audio-assisted texts, explicit multisensory phonics support, and allow oral or extended-time assessments',
      'Excuse him from learning any science content',
      'Make him copy textbook pages ten times after school',
    ],
    correctIndex: 1,
    rationale:
        'Learners with dyslexia benefit from structured multisensory phonics intervention alongside accommodations (audiobooks, extended time, oral response options) that preserve grade-level cognitive rigor.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_24',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Inclusive Education (IEP & LRE)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Under inclusive education principles, what does placing a learner with a mild hearing impairment in the "Least Restrictive Environment" (LRE) mean?',
    choices: [
      'Placing the learner automatically in a separate residential institution',
      'Placing the learner in a regular classroom with zero support or accommodations',
      'Educating the learner alongside non-disabled peers in the regular classroom to the maximum extent appropriate, with needed supports such as preferential seating and captions',
      'Allowing the learner to attend school only once a week',
    ],
    correctIndex: 2,
    rationale:
        'LRE ensures learners with disabilities learn alongside typical peers as much as appropriate while receiving necessary supplementary aids, services, and IEP accommodations.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_25',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Adolescent Neurodevelopment & Emotion',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Neuroscience shows that during early adolescence, the socio-emotional limbic system matures faster than the prefrontal cortex responsible for impulse control. How should a junior high school teacher respond?',
    choices: [
      'Assume adolescents are incapable of any responsible decision-making',
      'Use public shaming to force rapid emotional maturity',
      'Remove all collaborative peer activities from Grades 7 to 10',
      'Channel peer motivation positively while explicitly scaffolding planning, self-regulation, and calm reflection',
    ],
    correctIndex: 3,
    rationale:
        'Understanding the developmental gap between heightened peer/emotional sensitivity and still-maturing executive control guides teachers to scaffold self-regulation and structure positive peer norms.',
  ),
  LptQuestion(
    id: 'pe_cd_exp_26',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Universal Design for Learning (UDL)',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Teacher Lara is designing a Grade 6 social studies unit for a class that includes a learner with ADHD, a learner with low vision, and several multilingual learners. Which UDL-aligned plan best addresses everyone proactively?',
    choices: [
      'Build in multiple means of engagement (choice boards and chunked tasks), representation (large-print/audio texts and visuals), and expression (oral, visual, or written outputs)',
      'Create one rigid textbook-only lesson and write three separate remedial lessons afterward',
      'Lower the learning objectives for the entire class to Grade 2 level',
      'Seat the three learners in the back corner with coloring worksheets',
    ],
    correctIndex: 0,
    rationale:
        'Universal Design for Learning (UDL) proactively embeds multiple means of Engagement, Representation, and Action/Expression from the outset to remove barriers for all learners.',
  ),

  // =========================================================================
  // CLUSTER 4: Assessment of Learning (26 items)
  // =========================================================================
  LptQuestion(
    id: 'pe_as_exp_01',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Assessment FOR Learning',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'A teacher uses three-minute exit tickets after a lesson on fractions strictly to spot misconceptions and adjust tomorrow’s instruction without recording the scores for grades. Which type of assessment is this?',
    choices: [
      'Assessment OF Learning',
      'Assessment FOR Learning',
      'Norm-referenced placement',
      'High-stakes certification',
    ],
    correctIndex: 1,
    rationale:
        'Assessment FOR Learning (formative assessment) gathers ongoing diagnostic evidence during instruction so teachers can adapt teaching and give timely feedback.',
  ),
  LptQuestion(
    id: 'pe_as_exp_02',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Assessment OF Learning',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which classroom activity is the clearest example of Assessment OF Learning?',
    choices: [
      'Think-pair-share brainstorming at the start of a lesson',
      'Peer editing of a rough draft essay',
      'A graded end-of-quarter departmental examination used to certify mastery',
      'A learner’s weekly self-reflection journal',
    ],
    correctIndex: 2,
    rationale:
        'Assessment OF Learning is summative—conducted at the end of a unit, quarter, or course to measure and certify learners’ cumulative achievement.',
  ),
  LptQuestion(
    id: 'pe_as_exp_03',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Table of Specifications (Item Allocation)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In a 24-hour grading period, a teacher spent 6 hours teaching Photosynthesis. How many items on a 40-item quarterly test should be allocated to Photosynthesis in the Table of Specifications?',
    choices: [
      '6 items',
      '8 items',
      '12 items',
      '10 items',
    ],
    correctIndex: 3,
    rationale:
        'Proportion of instructional time = 6 / 24 = 25%. Multiplying 25% by 40 total items yields 10 items.',
  ),
  LptQuestion(
    id: 'pe_as_exp_04',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Types of Validity (Predictive Validity)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'A university correlates applicants’ college entrance exam scores with their first-year Grade Point Averages to verify whether the test forecasts academic success. Which type of validity is being established?',
    choices: [
      'Predictive validity',
      'Face validity',
      'Content validity',
      'Inter-rater reliability',
    ],
    correctIndex: 0,
    rationale:
        'Predictive validity (a form of criterion-related validity) measures how accurately test scores forecast future performance on a criterion measure.',
  ),
  LptQuestion(
    id: 'pe_as_exp_05',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Reliability — KR-20',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'When is the Kuder-Richardson Formula 20 (KR-20) the MOST appropriate statistic for estimating test reliability?',
    choices: [
      'When scoring open-ended essays with a 5-point rubric',
      'When measuring internal consistency of a single-administration test with dichotomously scored (right/wrong) items',
      'When correlating two teachers’ oral interview ratings',
      'When measuring physical growth over two school years',
    ],
    correctIndex: 1,
    rationale:
        'KR-20 estimates internal consistency reliability from a single test administration when items are scored dichotomously (1 for correct, 0 for incorrect).',
  ),
  LptQuestion(
    id: 'pe_as_exp_06',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Reliability Methods (Split-Half vs. Test-Retest)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Teacher Dennis gives a 60-item achievement test once, separates odd-numbered and even-numbered items to correlate the two halves, and applies the Spearman-Brown prophecy formula. Which reliability estimate is he computing?',
    choices: [
      'Test-retest stability',
      'Equivalent-forms equivalence',
      'Split-half internal consistency',
      'Inter-rater agreement',
    ],
    correctIndex: 2,
    rationale:
        'Splitting a single test into odd and even halves and adjusting with the Spearman-Brown formula estimates split-half internal consistency reliability.',
  ),
  LptQuestion(
    id: 'pe_as_exp_07',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Item Analysis — Difficulty Index',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Item 14 on a diagnostic test has a Difficulty Index (p-value) of 0.92. How should the teacher interpret this item?',
    choices: [
      'It is extremely difficult and almost nobody answered it correctly',
      'It has ideal moderate difficulty for norm-referenced discrimination',
      'It has a negative discrimination index automatically',
      'It is very easy—92% of test-takers answered it correctly',
    ],
    correctIndex: 3,
    rationale:
        'The Difficulty Index (p) is the proportion of examinees answering correctly; a higher value (0.92) means the item is very easy.',
  ),
  LptQuestion(
    id: 'pe_as_exp_08',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Item Analysis — Negative Discrimination Index',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'After item analysis, Question 27 yields a Discrimination Index (D) of −0.25. What does this result indicate, and what should the teacher do?',
    choices: [
      'More lower-performing students answered it correctly than upper-performing students; reject the item or check for a miskeyed/ambiguous question',
      'The item sharply distinguishes high achievers from low achievers; retain it permanently',
      'The item was skipped by every student in the class',
      'The test has perfect content validity',
    ],
    correctIndex: 0,
    rationale:
        'A negative discrimination index means the lower group outperformed the upper group—a major red flag caused by an incorrect answer key, misleading wording, or flawed instruction.',
  ),
  LptQuestion(
    id: 'pe_as_exp_09',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Item Analysis — Distractor Efficiency',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'On a 4-option multiple-choice item where B is the correct answer, Option D was selected by 0 students in both the upper and lower groups. How should Option D be treated?',
    choices: [
      'Keep Option D because it makes the test faster to grade',
      'Replace Option D because it is a non-functioning, implausible distractor',
      'Change the answer key from B to D',
      'Delete the entire examination',
    ],
    correctIndex: 1,
    rationale:
        'An effective distractor should attract at least some lower-group examinees; an option chosen by nobody is non-functioning and should be revised or replaced.',
  ),
  LptQuestion(
    id: 'pe_as_exp_10',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Computing Difficulty & Discrimination Index',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'In an item analysis with 20 students in the upper group and 20 in the lower group, 18 upper-group students and 8 lower-group students answered Item 9 correctly. What are its Difficulty Index (p) and Discrimination Index (D)?',
    choices: [
      'p = 0.50, D = 0.65 (Revise)',
      'p = 0.26, D = 0.10 (Reject)',
      'p = 0.65, D = 0.50 (Very good item — retain)',
      'p = 0.90, D = −0.50 (Reject)',
    ],
    correctIndex: 2,
    rationale:
        'p = (18 + 8) / 40 = 26 / 40 = 0.65 (ideal moderate difficulty). D = (18 − 8) / 20 = 10 / 20 = 0.50 (very good positive discrimination). Thus, retain the item.',
  ),
  LptQuestion(
    id: 'pe_as_exp_11',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Analytic vs. Holistic Rubrics',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which type of scoring rubric breaks a performance task into separate criteria—such as Organization, Evidence, and Mechanics—and assigns a distinct score to each dimension?',
    choices: [
      'Holistic rubric',
      'Anecdotal record',
      'Checklist without levels',
      'Analytic rubric',
    ],
    correctIndex: 3,
    rationale:
        'An analytic rubric evaluates each criterion independently, giving learners specific diagnostic feedback on their strengths and areas for improvement.',
  ),
  LptQuestion(
    id: 'pe_as_exp_12',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Choosing a Holistic Rubric',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A division writing contest judge must score 180 short essays in one afternoon to determine an overall quality rank without returning detailed trait-by-trait feedback. Which scoring tool is most practical?',
    choices: [
      'Holistic rubric',
      '12-criterion analytic rubric',
      'Weekly learning log',
      'Sociometric chart',
    ],
    correctIndex: 0,
    rationale:
        'Holistic rubrics allow efficient, consistent single-score judgments of overall quality when large volumes of summative work must be evaluated quickly.',
  ),
  LptQuestion(
    id: 'pe_as_exp_13',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Types of Portfolios',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'A Grade 10 learner compiles her first rough essay draft, peer-review notes, revised drafts, and a final reflection showing how her writing improved over the semester. Which type of portfolio is this?',
    choices: [
      'Showcase (Best-Work) portfolio',
      'Growth (Development/Working) portfolio',
      'Standardized test dossier',
      'Attendance portfolio',
    ],
    correctIndex: 1,
    rationale:
        'A Growth or Development portfolio documents a learner’s progression over time through drafts, revisions, and reflections.',
  ),
  LptQuestion(
    id: 'pe_as_exp_14',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Authentic Assessment',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Which task BEST exemplifies Authentic Assessment for a Senior High School Entrepreneurship class?',
    choices: [
      'Defining ten business terms on a matching quiz',
      'Memorizing the biographies of five CEOs',
      'Developing a viable micro-business plan with real local costings and pitching it to community entrepreneurs',
      'Labeling parts of a balance sheet from memory',
    ],
    correctIndex: 2,
    rationale:
        'Authentic assessment asks learners to perform meaningful, real-world tasks that replicate challenges faced by practitioners in the field.',
  ),
  LptQuestion(
    id: 'pe_as_exp_15',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Norm-Referenced vs. Criterion-Referenced',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A student’s report states: "Marco scored at the 88th percentile in Reading." How should this score be interpreted?',
    choices: [
      'Marco answered 88% of the test questions correctly',
      'Marco mastered 88 out of 100 reading competencies',
      'Marco failed to reach the 90% criterion cutoff',
      'Marco scored as well as or better than 88% of the norm group (norm-referenced interpretation)',
    ],
    correctIndex: 3,
    rationale:
        'Percentile ranks are norm-referenced indicators showing the percentage of examinees in the reference group who scored at or below a given score—not percentage of items correct.',
  ),
  LptQuestion(
    id: 'pe_as_exp_16',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Score Distributions — Positively Skewed',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'On a 50-item Physics exam, the class mean is 28, the median is 22, and the mode is 18. What does this distribution tell the teacher?',
    choices: [
      'The distribution is positively skewed—most learners scored low and the test was difficult or concepts were not mastered',
      'The distribution is negatively skewed—most learners mastered the lesson easily',
      'The scores follow a perfectly symmetrical normal curve',
      'All students obtained identical scores',
    ],
    correctIndex: 0,
    rationale:
        'When Mean > Median > Mode, the tail stretches to the right (positively skewed), indicating most scores clustered at the low end.',
  ),
  LptQuestion(
    id: 'pe_as_exp_17',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Score Distributions — Negatively Skewed',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'After targeted remediation, a class’s post-test scores show a strongly negatively skewed distribution. Which instructional conclusion is most accurate?',
    choices: [
      'Most learners failed to grasp the competencies',
      'Most learners achieved high scores, with only a few low outliers pulling the tail to the left',
      'The teacher made the grading rubric inconsistent',
      'Exactly half of the class scored zero',
    ],
    correctIndex: 1,
    rationale:
        'A negatively skewed distribution (tail to the left, Mean < Median < Mode) means the bulk of learners clustered at the high-scoring end, which is desirable after mastery instruction.',
  ),
  LptQuestion(
    id: 'pe_as_exp_18',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Standard Deviation & Dispersion',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Section Narra and Section Molave both achieved a mean score of 80 on a quarterly exam. Section Narra has a standard deviation (SD) of 2.4, while Section Molave has an SD of 11.2. Which interpretation is correct?',
    choices: [
      'Section Molave performed better on average than Section Narra',
      'Section Narra has a wider spread of abilities than Section Molave',
      'Section Narra’s scores are more homogeneous (clustered tightly around 80), whereas Section Molave’s scores are highly heterogeneous',
      'Both sections have identical score distributions',
    ],
    correctIndex: 2,
    rationale:
        'A smaller standard deviation (2.4) signifies closely clustered, homogeneous scores, whereas a larger SD (11.2) indicates wide variability across learners.',
  ),
  LptQuestion(
    id: 'pe_as_exp_19',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Standard Scores (Z-Scores)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Ana scored 85 in English (class mean = 75, SD = 5) and 90 in Math (class mean = 80, SD = 10). Relative to her classmates, in which subject did Ana perform better?',
    choices: [
      'Math, because 90 is a higher raw score than 85',
      'She performed equally well in both because she is 10 points above each mean',
      'Neither can be compared using standard scores',
      'English, because her z-score is +2.0 compared with +1.0 in Math',
    ],
    correctIndex: 3,
    rationale:
        'In English, z = (85 − 75) / 5 = +2.0; in Math, z = (90 − 80) / 10 = +1.0. Ana stands two standard deviations above the mean in English versus one in Math.',
  ),
  LptQuestion(
    id: 'pe_as_exp_20',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'DepEd Order No. 8, s. 2015 (Science & Math Weights)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Under DepEd Order No. 8, s. 2015, what is the official grading weight breakdown for Science and Mathematics in Grades 1 to 10?',
    choices: [
      'Written Work 40%, Performance Tasks 40%, Quarterly Assessment 20%',
      'Written Work 30%, Performance Tasks 50%, Quarterly Assessment 20%',
      'Written Work 20%, Performance Tasks 60%, Quarterly Assessment 20%',
      'Written Work 50%, Performance Tasks 30%, Quarterly Assessment 20%',
    ],
    correctIndex: 0,
    rationale:
        'For Grades 1–10 Science and Math, DepEd Order No. 8, s. 2015 sets Written Work at 40%, Performance Tasks at 40%, and Quarterly Assessment at 20%.',
  ),
  LptQuestion(
    id: 'pe_as_exp_21',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'DepEd Order No. 8, s. 2015 (Floor & Passing Grade)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Under the DepEd K–12 grading guidelines (DO 8, s. 2015), what is the minimum passing grade for any learning area and the lowest transmuted grade that can appear on a report card?',
    choices: [
      'Passing: 70; Lowest on report card: 50',
      'Passing: 75; Lowest on report card: 60',
      'Passing: 75; Lowest on report card: 65',
      'Passing: 80; Lowest on report card: 60',
    ],
    correctIndex: 1,
    rationale:
        'DepEd Order No. 8, s. 2015 sets 75 as the minimum passing grade and 60 as the lowest transmuted floor grade printed on the report card.',
  ),
  LptQuestion(
    id: 'pe_as_exp_22',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'DepEd Order No. 8, s. 2015 (Promotion & Retention)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'At the end of Grade 8, a learner receives final grades of 72 in Math and 73 in Science, while passing all other learning areas. Under DepEd Order No. 8, s. 2015, what is the learner’s promotion status?',
    choices: [
      'Automatically retained in Grade 8 without remediation',
      'Automatically promoted to Grade 9 with no further requirement',
      'Must pass remedial classes in Math and Science to be promoted to Grade 9',
      'Transferred immediately to an alternative vocational track',
    ],
    correctIndex: 2,
    rationale:
        'A Grades 4–10 learner who does not meet expectations in at most two learning areas must pass remedial classes for those subjects to be promoted; failing three or more results in retention.',
  ),
  LptQuestion(
    id: 'pe_as_exp_23',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Multiple-Choice Item Construction Rules',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Review this draft test item: "Which of the following is NOT an example of an ___? A) apple  B) banana  C) orange  D) all of the above." What are the TWO major construction flaws?',
    choices: [
      'It is too short and has too many syllables',
      'It uses fruits and has four options',
      'It lacks a graphic organizer and a rubric',
      'The article "an" gives a grammatical clue, and "all of the above" conflicts logically with a negative stem',
    ],
    correctIndex: 3,
    rationale:
        'Good multiple-choice items avoid grammatical clues ("a/an") that narrow options and avoid "all of the above" especially with negative stems.',
  ),
  LptQuestion(
    id: 'pe_as_exp_24',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Ethical Grading Practices',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A learner scores 94% on all Science exams and lab tasks, but the teacher lowers his Science quarterly grade to 82% because he forgot to wear his school ID twice. Why is this grading practice flawed?',
    choices: [
      'It contaminates academic achievement marks with unrelated non-academic conduct, violating validity and fairness in grading',
      'It is appropriate because school ID compliance is part of Science mastery',
      'It increases the test’s KR-20 reliability',
      'It aligns with criterion-referenced assessment of scientific inquiry',
    ],
    correctIndex: 0,
    rationale:
        'Academic grades must reflect mastery of learning standards; behavioral infractions should be addressed through guidance and separate deportment/core-values reporting rather than distorting academic marks.',
  ),
  LptQuestion(
    id: 'pe_as_exp_25',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Designing a Balanced Assessment System',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'You are tasked with designing a comprehensive quarterly assessment plan for Grade 9 English. Which combination best balances Assessment FOR, AS, and OF Learning?',
    choices: [
      'Four surprise pop quizzes and one unaligned final exam',
      'Diagnostic reading check, weekly formative feedback conferences, student self-assessment checklists on drafts, and a rubric-scored persuasive speech plus TOS-aligned exam',
      'One single 100-item true-or-false exam at the end of the quarter',
      'Grading only classroom attendance and notebook neatness',
    ],
    correctIndex: 1,
    rationale:
        'A balanced assessment system integrates diagnostic/formative checks (FOR), student self-monitoring (AS), and valid summative performance and written evidence (OF).',
  ),
  LptQuestion(
    id: 'pe_as_exp_26',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Constructing Effective Analytic Rubrics',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'When drafting performance descriptors for an analytic rubric on oral presentations, which wording best ensures inter-rater reliability and clear student guidance?',
    choices: [
      '4 = Amazing, 3 = Good, 2 = Okay, 1 = Bad',
      '4 = Tried very hard, 3 = Tried hard, 2 = Tried somewhat, 1 = Did not try',
      '4 = Cites at least three verified sources accurately and maintains clear eye contact throughout; 3 = Cites two verified sources with minor lapses in delivery',
      '4 = Teacher liked it, 3 = Somewhat enjoyable, 2 = Boring, 1 = Unacceptable',
    ],
    correctIndex: 2,
    rationale:
        'Effective rubric descriptors use concrete, observable, and measurable behaviors rather than subjective adjectives or unobservable effort labels.',
  ),

  // =========================================================================
  // CLUSTER 5: Field Study & Teaching Internship (26 items)
  // =========================================================================
  LptQuestion(
    id: 'pe_fs_exp_01',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Kounin’s Overlapping',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'While listening to a student read aloud, a practice teacher quietly hands a latecomer a seatwork sheet and gestures her to a desk without breaking the reading flow. Which Jacob Kounin skill is shown?',
    choices: [
      'Overdwelling',
      'Fragmentation',
      'Thrusting',
      'Overlapping',
    ],
    correctIndex: 3,
    rationale:
        'Overlapping is the ability to attend to two or more classroom events simultaneously without interrupting instructional momentum.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_02',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Kounin’s Ripple Effect',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'When a teacher calmly, clearly, and firmly corrects one student’s off-task talking without anger, nearby classmates immediately refocus on their notebooks. Which Kounin phenomenon is demonstrated?',
    choices: [
      'Ripple effect',
      'Stimulus-boundedness',
      'Dangling',
      'Satiation',
    ],
    correctIndex: 0,
    rationale:
        'The ripple effect occurs when a teacher’s calm, clear, and firm correction of one learner positively influences the behavior of surrounding classmates.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_03',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Kounin’s Momentum Pitfalls (Flip-Flopping)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'After transitioning the class from vocabulary review to a group science activity, the student teacher abruptly stops everyone to ask two more questions about the earlier vocabulary list. What management error did Kounin call this?',
    choices: [
      'With-it-ness',
      'Flip-flopping',
      'Group alerting',
      'Accountability',
    ],
    correctIndex: 1,
    rationale:
        'Flip-flopping occurs when a teacher terminates one activity, starts another, and then unexpectedly reverts to the previous activity, confusing learners and breaking momentum.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_04',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Canter’s Assertive Discipline',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which classroom management model developed by Lee and Marlene Canter emphasizes clear, explicit rules, positive recognition for compliance, and consistent, fair consequences for infractions?',
    choices: [
      'Permissive Non-Intervention',
      'Classical Psychoanalysis',
      'Assertive Discipline',
      'Unstructured Laissez-Faire',
    ],
    correctIndex: 2,
    rationale:
        'Canter’s Assertive Discipline trains teachers to communicate expectations calmly and firmly, reinforce positive conduct, and apply pre-established consequences consistently.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_05',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Dreikurs’s Four Mistaken Goals',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A Grade 6 learner repeatedly sighs, puts his head down, and says "I’m too stupid to ever get this right" so the teacher will leave him alone. Under Rudolf Dreikurs’s model, which mistaken goal is displayed?',
    choices: [
      'Attention-seeking',
      'Power-seeking',
      'Revenge-seeking',
      'Display of inadequacy (helplessness)',
    ],
    correctIndex: 3,
    rationale:
        'Dreikurs identified four mistaken goals of misbehavior: attention, power, revenge, and display of inadequacy—the last marked by giving up to avoid perceived failure, best countered with small achievable wins and encouragement.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_06',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Glasser’s Choice Theory',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'According to William Glasser’s Choice Theory, why do learners become chronically disengaged in overly controlling classrooms?',
    choices: [
      'Their basic psychological needs for belonging, power/competence, freedom, and fun are not being met through meaningful learning',
      'They lack sufficient corporal punishment',
      'They cannot understand written rules without weekly detentions',
      'Their intelligence is fixed at birth',
    ],
    correctIndex: 0,
    rationale:
        'Glasser’s Choice Theory posits that all behavior is purposeful to satisfy five basic needs (survival, love/belonging, power, freedom, and fun); quality schools design engaging, non-coercive environments that meet these needs.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_07',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Action Research Cycle',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In Kemmis and McTaggart’s classic spiral of Classroom Action Research, what is the correct sequence of the four recurring stages?',
    choices: [
      'Reflect → Punish → Test → Grade',
      'Plan → Act → Observe → Reflect',
      'Observe → Grade → Publish → Dismiss',
      'Act → Plan → Ignore → Repeat',
    ],
    correctIndex: 1,
    rationale:
        'Action research follows an iterative spiral: Plan an intervention, Act to implement it, Observe and gather data on its effects, and Reflect to refine the next cycle.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_08',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Formulating an Action Research Question',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'During teaching internship, you notice that 60% of your Grade 8 students leave word-problem items blank. Which is the BEST Classroom Action Research question?',
    choices: [
      'Why is the entire Philippine education system failing in Mathematics?',
      'Which students in Grade 8 are lazy?',
      'How does using the CUBES annotation strategy improve word-problem solving accuracy among my Grade 8-Rizal learners?',
      'Do adults in Metro Manila enjoy algebra?',
    ],
    correctIndex: 2,
    rationale:
        'A strong action research question is localized to one’s own classroom, specific, actionable, and tests a concrete pedagogical intervention.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_09',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Ethics in Classroom Action Research',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A student teacher wants to include photos of Grade 4 learners’ worksheets and audio clips of reading sessions in her action research report. Which ethical safeguard is MANDATORY?',
    choices: [
      'Post the learners’ full names and photos online for public verification',
      'Collect data secretly without informing the cooperating teacher or parents',
      'Exclude low-scoring students from the dataset to make the intervention look successful',
      'Obtain school approval, parental informed consent and learner assent, and anonymize all learner identities',
    ],
    correctIndex: 3,
    rationale:
        'Ethical classroom research with minors requires institutional permission, parental consent, learner assent, strict confidentiality/anonymity, and honest reporting of all data.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_10',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Reflective Practice (Donald Schön)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Midway through a lesson, Teacher Rica notices confused faces during a fractions demonstration and immediately switches to folding paper strips to clarify the concept. Which form of Donald Schön’s reflective practice is this?',
    choices: [
      'Reflection-in-action',
      'Reflection-on-action',
      'Post-semester auditing',
      'Mechanical routine',
    ],
    correctIndex: 0,
    rationale:
        'Reflection-in-action is thinking on one’s feet to adapt instruction in real time during teaching; reflection-on-action occurs afterward when reviewing the lesson.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_11',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'DepEd Order No. 42, s. 2016 (DLP vs. DLL)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Under DepEd Order No. 42, s. 2016 (Policy Guidelines on Daily Lesson Preparation), which group of teachers is required to prepare a Detailed Lesson Plan (DLP) rather than a Daily Lesson Log (DLL)?',
    choices: [
      'Master Teachers with over 15 years of service',
      'Newly hired teachers with less than one year of teaching experience and teacher applicants',
      'School principals and district supervisors',
      'Only Senior High School ICT teachers',
    ],
    correctIndex: 1,
    rationale:
        'DO 42, s. 2016 requires newly hired teachers with less than one year of teaching experience to prepare DLPs, while teachers with at least one year of experience may use the weekly DLL template.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_12',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Writing SMART Lesson Objectives',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Which lesson objective is written in the clearest, most measurable behavioral form for a Grade 7 Science DLP?',
    choices: [
      'To understand everything about plant cells',
      'To appreciate the beauty of microscopes',
      'Given a labeled diagram, learners will compare at least three structural differences between plant and animal cells with 90% accuracy',
      'To know how cells work in nature',
    ],
    correctIndex: 2,
    rationale:
        'Observable, measurable objectives specify the condition ("Given a labeled diagram"), observable verb ("compare"), content, and criterion of mastery ("at least three... with 90% accuracy").',
  ),
  LptQuestion(
    id: 'pe_fs_exp_13',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'DepEd School Forms (SF9 vs. SF10)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'When a Grade 6 graduate transfers to a Junior High School, which official DepEd document serves as the learner’s permanent cumulative academic record (formerly Form 137)?',
    choices: [
      'SF2 (Daily Attendance Report)',
      'SF3 (Books Issued and Returned)',
      'SF9 (Learner’s Progress Report Card)',
      'SF10 (Learner’s Permanent Academic Record)',
    ],
    correctIndex: 3,
    rationale:
        'SF10 (formerly Form 137) is the official permanent academic record transferred between schools, whereas SF9 (formerly Form 138) is the quarterly report card.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_14',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Physical Learning Environment',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Teacher Anton plans a whole-class Socratic seminar where Grade 10 learners must listen, respond directly to peers, and maintain eye contact across the room. Which seating arrangement best supports this objective?',
    choices: [
      'U-shape (horseshoe) or circular seating',
      'Strict individual exam rows facing only the chalkboard',
      'Pairs facing the back wall',
      'Random scattered desks blocking classroom aisles',
    ],
    correctIndex: 0,
    rationale:
        'A U-shape or circle maximizes face-to-face visibility and equitable dialogue among all participants during whole-group discussions.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_15',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Positive & Psychologically Safe Climate',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'During an oral recitation, a shy learner gives an incorrect answer and two classmates giggle. What is the BEST immediate action to preserve a psychologically safe learning environment?',
    choices: [
      'Laugh along briefly to lighten the mood',
      'Calmly signal the class to uphold the "mistakes help us grow" norm, thank the learner for trying, and scaffold with a gentle hint',
      'Tell the learner to sit down and call on the smartest student immediately',
      'Give the giggling students a failing grade for the quarter',
    ],
    correctIndex: 1,
    rationale:
        'Protecting learner dignity, normalizing errors as part of learning, and scaffolding toward success sustain psychological safety and participation.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_16',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'School–Community Partnerships (Brigada Eskwela)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'What is the overarching spirit and purpose of DepEd’s annual Brigada Eskwela program?',
    choices: [
      'Ranking teachers based on personal financial donations',
      'Replacing regular classroom instruction with construction work',
      'Mobilizing parents, alumni, LGUs, and community volunteers in bayanihan to prepare safe, functional schools for opening',
      'Collecting mandatory tuition fees from public school families',
    ],
    correctIndex: 2,
    rationale:
        'Brigada Eskwela (National Schools Maintenance Week) harnesses voluntary community bayanihan—time, labor, and resources—to ensure clean, safe, and ready learning environments.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_17',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Conducting Parent–Teacher Conferences',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'During a homeroom conference with the mother of a struggling reader, which approach is MOST likely to build a productive home–school partnership?',
    choices: [
      'Begin immediately with a long list of the child’s academic failures and attitude problems',
      'Compare the child unfavorably to his older sibling',
      'Use heavy technical jargon to sound authoritative',
      'Start with the child’s specific strengths, share concrete reading samples, listen to the parent’s insights, and co-create a simple home reading routine',
    ],
    correctIndex: 3,
    rationale:
        'Strength-based, evidence-backed, two-way communication invites parents as equal partners rather than putting them on the defensive.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_18',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Mentorship Roles in Teaching Internship',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'During off-campus Teaching Internship, who provides daily on-site coaching, reviews the student teacher’s lesson plans prior to delivery, and models effective classroom practice in the host school?',
    choices: [
      'Cooperating Teacher (Resource Teacher)',
      'Barangay Secretary',
      'PRC Board Examiner',
      'Division Accountant',
    ],
    correctIndex: 0,
    rationale:
        'The Cooperating Teacher mentors the pre-service teacher daily on site—checking lesson plans, observing teaching demonstrations, and giving formative feedback.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_19',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Practice Teaching Professional Ethics',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A teaching intern notices a confidential guidance note about a learner’s family trauma on the faculty table. What is the ethically appropriate action?',
    choices: [
      'Take a photo of it to include in her Field Study reflection portfolio',
      'Leave it untouched, discreetly alert the cooperating teacher or guidance counselor so it is secured, and never disclose its contents',
      'Share the story with co-interns over lunch to ask for advice',
      'Ask the learner about it in front of classmates',
    ],
    correctIndex: 1,
    rationale:
        'Pre-service teachers are bound by strict confidentiality regarding learner records and personal information under the Code of Ethics and Data Privacy principles.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_20',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Responding to Post-Observation Feedback',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'After a demonstration lesson, the Cooperating Teacher points out that the intern talked for 35 minutes straight and left almost no time for student practice. What response shows mature professional growth?',
    choices: [
      'Blame the students for being too slow and unresponsive',
      'Defensively insist that college professors prefer long lectures',
      'Thank the mentor, reflect on pacing evidence, and redesign the next lesson plan with timed student-centered checkpoints',
      'Avoid inviting the mentor to future observations',
    ],
    correctIndex: 2,
    rationale:
        'Openness to constructive feedback and translating mentor observations into concrete instructional revisions are hallmarks of reflective pre-service professionalism.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_21',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Least-Invasive Behavior De-Escalation',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A Grade 9 student quietly taps his pen loudly and glances at friends to see if the student teacher will lose her temper. What is the MOST effective initial intervention?',
    choices: [
      'Shout at him from across the room and confiscate his bag',
      'Stop teaching for ten minutes to lecture the whole class on respect',
      'Send him straight to the principal’s office on the first tap',
      'Maintain calm instructional flow while using proximity control (walking smoothly near his desk) and subtle eye contact',
    ],
    correctIndex: 3,
    rationale:
        'Low-profile, least-invasive strategies—such as proximity control and calm nonverbal cues—halt minor disruptions without fueling power struggles or wasting instructional time.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_22',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Managing Classroom Transitions',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Field Study observations reveal that a class loses 12 minutes every period to chaotic transitions between arrival, group work, and dismissal. Which strategy will BEST reclaim instructional time?',
    choices: [
      'Teach and rehearse crisp routines—bell-ringer warm-ups on the board, visual countdown timers, and clear verbal/nonverbal transition cues',
      'Eliminate all group activities permanently',
      'Ring a loud whistle repeatedly without explaining expectations',
      'Shorten every lesson by skipping the generalization and assessment',
    ],
    correctIndex: 0,
    rationale:
        'Explicitly taught, rehearsed routines paired with bell-ringers and clear timing cues eliminate "dead time" where off-task behavior typically erupts.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_23',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Evaluating a Teaching Internship Portfolio',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Which criterion BEST distinguishes an exemplary Teaching Internship Portfolio from a mere scrapbook of classroom documents?',
    choices: [
      'Thick glossy binding and expensive decorative stickers',
      'Curated artifacts (lesson plans, student work, observation notes) explicitly linked to PPST Beginning Teacher indicators with critical reflections on learner impact',
      'Hundreds of unannotated selfies taken with students',
      'Copied educational quotes from the internet without personal context',
    ],
    correctIndex: 1,
    rationale:
        'A professional teaching portfolio demonstrates growth and readiness by connecting authentic classroom artifacts to PPST standards through analytical self-reflection.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_24',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Child Protection Reporting Protocol',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'During dismissal, a Grade 3 learner quietly shows a teaching intern fresh bruises on her arm and whispers that her uncle hits her when she makes mistakes. What MUST the intern do?',
    choices: [
      'Promise to keep it a complete secret so the child trusts her',
      'Confront the uncle personally at the school gate',
      'Listen calmly without leading questions, document objective facts, and immediately report to the Cooperating Teacher, Principal, and School Child Protection Committee',
      'Wait two weeks to see if the bruises heal on their own',
    ],
    correctIndex: 2,
    rationale:
        'Under DepEd Child Protection Policy (DO 40, s. 2012) and RA 7610, suspected child abuse must be documented objectively and reported immediately through school protection channels—never ignored or investigated solo.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_25',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Designing an Action Research Intervention',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Your Grade 7 diagnostic reading inventory shows that 18 learners decode words fluently but struggle with inferential comprehension. Which Classroom Action Research plan is BEST designed to solve this?',
    choices: [
      'Give ten timed oral speed-reading drills with no discussion',
      'Replace all reading passages with multiple-choice grammar worksheets',
      'Assign longer novels for silent home reading without guidance',
      'Implement a 4-week Reciprocal Teaching cycle (predicting, questioning, clarifying, summarizing), tracking progress via pre-/post-comprehension rubrics and weekly reflection logs',
    ],
    correctIndex: 3,
    rationale:
        'Matching an evidence-based comprehension strategy (Reciprocal Teaching) directly to the diagnosed skill gap (inferential comprehension) with triangulated pre/post and observational data creates rigorous action research.',
  ),
  LptQuestion(
    id: 'pe_fs_exp_26',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Designing a First-Week Classroom Management Plan',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'As a newly licensed teacher preparing for the first week of classes with a Grade 8 advisory section, which plan BEST establishes a positive, well-managed learning community?',
    choices: [
      'Co-construct a concise set of positively stated classroom norms with learners, explicitly practice daily routines, build rapport through get-to-know-you activities, and share expectations with parents',
      'Wait until the second month to introduce rules after seeing who misbehaves',
      'Post 40 punitive prohibitions on the wall and avoid smiling until December',
      'Skip routines completely and jump straight into a 50-item graded quiz on Day 1',
    ],
    correctIndex: 0,
    rationale:
        'Research-backed classroom management starts on Day 1 by co-creating clear, positive norms, rehearsing procedures, building warm teacher-learner relationships, and engaging parents proactively.',
  ),
];
