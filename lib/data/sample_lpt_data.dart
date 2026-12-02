import '../models/bloom_models.dart';

abstract final class SampleLptData {
  static const List<StudyModule> modules = [
    StudyModule(
      id: 'mod_learner_centered',
      subject: LptSubject.profEd,
      moduleLabel: 'ProfEd • Module 4',
      title: 'Facilitating Learner-Centered Teaching',
      summary:
          'Covers Piaget, Vygotsky, and classroom scaffolding strategies for active learning.',
      pages: 22,
      readMinutes: 12,
      progress: 0.65,
      isSaved: true,
      iconName: 'menu_book',
      keyPoints: [
        'Piaget’s Cognitive Development Stages: Sensorimotor, Preoperational, Concrete Operational, and Formal Operational.',
        'Vygotsky’s Zone of Proximal Development (ZPD): the gap between independent performance and guided mastery.',
        'Scaffolding provides structured temporary support that gradually fades as learner competence grows.',
        'Metacognition empowers students to plan, monitor, and evaluate their own learning strategies.',
      ],
    ),
    StudyModule(
      id: 'mod_child_dev',
      subject: LptSubject.profEd,
      moduleLabel: 'ProfEd • Module 1',
      title: 'Child & Adolescent Development',
      summary:
          'Foundations of human growth, Erikson’s psychosocial stages, and Kohlberg’s moral development.',
      pages: 18,
      readMinutes: 18,
      progress: 1.0,
      isSaved: false,
      iconName: 'check_circle',
      keyPoints: [
        'Erikson’s 8 Psychosocial Stages highlight key developmental crises from Trust vs. Mistrust to Integrity vs. Despair.',
        'Kohlberg’s Moral Development progresses through Pre-conventional, Conventional, and Post-conventional levels.',
        'Bronfenbrenner’s Ecological Systems Theory explains how microsystem, mesosystem, exosystem, and macrosystem shape learners.',
      ],
    ),
    StudyModule(
      id: 'mod_assessment',
      subject: LptSubject.profEd,
      moduleLabel: 'ProfEd • Module 5',
      title: 'Assessment of Learning 1 & 2',
      summary:
          'Formative vs. summative assessment, TOS construction, validity, reliability, and rubric design.',
      pages: 24,
      readMinutes: 20,
      progress: 0.45,
      isSaved: true,
      iconName: 'fact_check',
      keyPoints: [
        'Assessment FOR learning (formative) guides instruction while learning is still happening.',
        'Assessment AS learning engages students in self-monitoring through rubric checklists and reflection.',
        'Assessment OF learning (summative) certifies mastery at the end of a unit or grading period.',
        'A Table of Specifications (TOS) ensures content validity by aligning test items with instructional objectives.',
      ],
    ),
    StudyModule(
      id: 'mod_purposive_comm',
      subject: LptSubject.genEd,
      moduleLabel: 'GenEd • Module 2',
      title: 'Purposive Communication',
      summary:
          'Multimodal communication, registers, intercultural competence, and academic discourse.',
      pages: 14,
      readMinutes: 15,
      progress: 0.0,
      isSaved: false,
      iconName: 'article',
      keyPoints: [
        'Communication models: Shannon-Weaver (linear), Schramm (interactive), and Barnlund (transactional).',
        'Language registers adapt to audience and context: frozen, formal, consultative, casual, and intimate.',
        'Effective multimodal presentations align visual clarity, spoken pacing, and audience purpose.',
      ],
    ),
    StudyModule(
      id: 'mod_ph_history',
      subject: LptSubject.genEd,
      moduleLabel: 'GenEd • Module 3',
      title: 'Readings in Philippine History',
      summary:
          'Primary vs. secondary sources, external & internal criticism, and constitutional milestones.',
      pages: 20,
      readMinutes: 22,
      progress: 0.0,
      isSaved: false,
      iconName: 'history_edu',
      keyPoints: [
        'External criticism checks the physical authenticity of a historical document; internal criticism evaluates the credibility of its content.',
        'The 1899 Malolos Constitution established the First Philippine Republic.',
        'The 1987 Constitution enshrines academic freedom, social justice, and accessible quality education.',
      ],
    ),
    StudyModule(
      id: 'mod_ethics',
      subject: LptSubject.specialization,
      moduleLabel: 'Specialization • Module 1',
      title: 'Code of Ethics for Teachers',
      summary:
          'RA 7836, PRC Resolution No. 435, teacher responsibilities to learners, community, and the profession.',
      pages: 10,
      readMinutes: 10,
      progress: 0.0,
      isSaved: true,
      iconName: 'gavel',
      keyPoints: [
        'RA 7836 (Philippine Teachers Professionalization Act of 1994) regulates the licensure and practice of professional teachers.',
        'Teachers shall maintain dignity, integrity, and fairness in evaluating every learner solely on merit.',
        'Continuing Professional Development (CPD) strengthens pedagogical competence throughout a teaching career.',
      ],
    ),
  ];

  static const List<LptQuestion> questions = [
    LptQuestion(
      id: 'q1',
      subject: LptSubject.profEd,
      topic: 'Assessment',
      prompt:
          'Which classroom assessment strategy best helps students monitor and reflect on their own learning progress throughout a unit?',
      choices: [
        'End-of-quarter summative departmental exam',
        'Formative self-assessment with rubric checklists',
        'Unannounced pop quiz graded for ranking',
        'Norm-referenced standardized placement test',
      ],
      correctIndex: 1,
      rationale:
          'Formative self-assessment with rubric checklists exemplifies Assessment AS Learning, empowering learners to monitor progress and adjust strategies mid-unit.',
    ),
    LptQuestion(
      id: 'q2',
      subject: LptSubject.profEd,
      topic: 'Learner-Centered Teaching',
      prompt:
          'According to Vygotsky, what is the range of tasks a learner can perform with teacher guidance but not yet independently?',
      choices: [
        'Concrete Operational Stage',
        'Zone of Proximal Development',
        'Schema Assimilation Phase',
        'Operant Conditioning Window',
      ],
      correctIndex: 1,
      rationale:
          'Vygotsky defined the Zone of Proximal Development (ZPD) as the distance between independent problem-solving and potential development under guided scaffolding.',
    ),
    LptQuestion(
      id: 'q3',
      subject: LptSubject.profEd,
      topic: 'Assessment',
      prompt:
          'Why is preparing a Table of Specifications (TOS) essential before writing a quarterly achievement test?',
      choices: [
        'It guarantees every student will pass the exam.',
        'It ensures content validity by matching items to learning objectives.',
        'It eliminates the need to check item reliability.',
        'It automatically curves raw scores into grades.',
      ],
      correctIndex: 1,
      rationale:
          'A Table of Specifications maps instructional time and cognitive levels to test items, directly strengthening content validity.',
    ),
    LptQuestion(
      id: 'q4',
      subject: LptSubject.profEd,
      topic: 'Child Development',
      prompt:
          'In Erik Erikson’s psychosocial theory, which developmental crisis is central during the elementary school years (ages 6–12)?',
      choices: [
        'Trust vs. Mistrust',
        'Initiative vs. Guilt',
        'Industry vs. Inferiority',
        'Identity vs. Role Confusion',
      ],
      correctIndex: 2,
      rationale:
          'Elementary learners focus on mastering academic and social skills; supportive feedback builds a sense of Industry rather than Inferiority.',
    ),
    LptQuestion(
      id: 'q5',
      subject: LptSubject.profEd,
      topic: 'Curriculum & Instruction',
      prompt:
          'Which objective is written at the highest cognitive level of the Revised Bloom’s Taxonomy?',
      choices: [
        'List the five stages of the water cycle.',
        'Compare formative and summative assessment.',
        'Design an original community literacy campaign plan.',
        'Calculate the mean and median of test scores.',
      ],
      correctIndex: 2,
      rationale:
          'Designing an original plan requires "Creating," the pinnacle cognitive process in the Revised Bloom’s Taxonomy.',
    ),
    LptQuestion(
      id: 'q6',
      subject: LptSubject.genEd,
      topic: 'Purposive Communication',
      prompt:
          'Which communication model emphasizes simultaneous sending and receiving of messages shaped by shared fields of experience?',
      choices: [
        'Aristotle’s Linear Model',
        'Shannon-Weaver Model',
        'Barnlund’s Transactional Model',
        'Lasswell’s Broadcast Model',
      ],
      correctIndex: 2,
      rationale:
          'Barnlund’s Transactional Model views communicators as simultaneously encoding and decoding verbal and nonverbal cues in real time.',
    ),
    LptQuestion(
      id: 'q7',
      subject: LptSubject.genEd,
      topic: 'Philippine History',
      prompt:
          'When a historian verifies the paper, ink, and handwriting date of an old manuscript, which method is being applied?',
      choices: [
        'Internal criticism',
        'External criticism',
        'Oral historiography',
        'Secondary synthesis',
      ],
      correctIndex: 1,
      rationale:
          'External criticism examines the physical authenticity and provenance of a source, whereas internal criticism evaluates the truth of its content.',
    ),
    LptQuestion(
      id: 'q8',
      subject: LptSubject.genEd,
      topic: 'Science & Society',
      prompt:
          'Which organelle is primarily responsible for producing ATP through cellular respiration in eukaryotic cells?',
      choices: [
        'Golgi apparatus',
        'Ribosome',
        'Mitochondrion',
        'Lysosome',
      ],
      correctIndex: 2,
      rationale:
          'Mitochondria convert biochemical energy from nutrients into adenosine triphosphate (ATP) during aerobic cellular respiration.',
    ),
    LptQuestion(
      id: 'q9',
      subject: LptSubject.genEd,
      topic: 'Mathematics',
      prompt:
          'A reviewee scored 72, 78, 84, 86, and 90 on five practice drills. What is the mean score?',
      choices: [
        '80',
        '82',
        '84',
        '85',
      ],
      correctIndex: 1,
      rationale:
          'The sum is 72 + 78 + 84 + 86 + 90 = 410. Dividing 410 by 5 gives a mean score of 82.',
    ),
    LptQuestion(
      id: 'q10',
      subject: LptSubject.specialization,
      topic: 'Professional Ethics',
      prompt:
          'Under the Code of Ethics for Professional Teachers, on what sole basis should a teacher determine a learner’s academic marks?',
      choices: [
        'Family background and community standing',
        'Merit and quality of academic performance',
        'Extracurricular popularity among peers',
        'Gifts or favors offered during parent conferences',
      ],
      correctIndex: 1,
      rationale:
          'Article VIII of the Code of Ethics mandates that teachers base evaluation strictly on the merit and quality of the learner’s academic work.',
    ),
    LptQuestion(
      id: 'q11',
      subject: LptSubject.specialization,
      topic: 'Education Law',
      prompt:
          'Which Republic Act institutionalized the Licensure Examination for Teachers (LET) and professionalized teaching in the Philippines?',
      choices: [
        'RA 9155',
        'RA 7836',
        'RA 10533',
        'RA 4670',
      ],
      correctIndex: 1,
      rationale:
          'RA 7836, the Philippine Teachers Professionalization Act of 1994, mandates the LET under the Professional Regulation Commission (PRC).',
    ),
    LptQuestion(
      id: 'q12',
      subject: LptSubject.specialization,
      topic: 'Classroom Management',
      prompt:
          'What is the most proactive approach for a teacher to prevent disruptive off-task behavior during group activities?',
      choices: [
        'Wait for disruptions before announcing expectations',
        'Establish clear routines, roles, and time cues beforehand',
        'Assign extra homework to the entire class after noise occurs',
        'Remove all collaborative work from the lesson plan',
      ],
      correctIndex: 1,
      rationale:
          'Proactive classroom management sets explicit routines, shared group roles, and clear transitions before problems arise.',
    ),
  ];

  static const List<QuizSessionRecord> initialSessions = [
    QuizSessionRecord(
      id: 'sess_1',
      title: 'ProfEd Timed Drill',
      dateLabel: 'Yesterday • 50 items',
      totalItems: 50,
      scorePercent: 84,
      subject: LptSubject.profEd,
    ),
    QuizSessionRecord(
      id: 'sess_2',
      title: 'GenEd Mixed Review',
      dateLabel: '3 days ago • 30 items',
      totalItems: 30,
      scorePercent: 77,
      subject: LptSubject.genEd,
    ),
    QuizSessionRecord(
      id: 'sess_3',
      title: 'Full LPT Mock Exam #2',
      dateLabel: 'Nov 28 • 150 items',
      totalItems: 150,
      scorePercent: 79,
      subject: null,
    ),
  ];
}
