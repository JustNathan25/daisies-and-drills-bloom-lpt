import '../models/bloom_models.dart';

/// Authentic PRC BLEPT / LET (LPT) study reviewers and board-style question bank
/// aligned with the PRC Enhanced Table of Specifications (TOS), CHED CMO 74/75,
/// and the Philippine Professional Standards for Teachers (PPST).
abstract final class LptContentBank {
  static const List<String> secondaryMajors = [
    'English',
    'Filipino',
    'Mathematics',
    'Biological Science',
    'Physical Science',
    'Social Studies',
    'Values Education',
    'MAPEH',
    'TLE / TVTEd',
  ];

  /// All modules start at 0% progress and unsaved so every learner starts fresh.
  static const List<StudyModule> modules = [
    StudyModule(
      id: 'mod_child_dev',
      subject: LptSubject.profEd,
      moduleLabel: 'ProfEd • Module 1',
      title: 'Child & Adolescent Development',
      summary:
          'Piaget, Erikson, Kohlberg, Bronfenbrenner, and developmental milestones across school stages.',
      pages: 18,
      readMinutes: 15,
      iconName: 'child_care',
      keyPoints: [
        'Piaget’s 4 Cognitive Stages: Sensorimotor (0–2), Preoperational (2–7), Concrete Operational (7–11), Formal Operational (12+).',
        'Erikson’s Psychosocial Crises: Elementary learners face Industry vs. Inferiority; adolescents navigate Identity vs. Role Confusion.',
        'Kohlberg’s Moral Development: Pre-conventional (punishment/reward), Conventional (social approval/law), Post-conventional (universal ethical principles).',
        'Bronfenbrenner’s Ecological Systems: Microsystem (family/school), Mesosystem (home–school link), Exosystem, Macrosystem, Chronosystem.',
      ],
    ),
    StudyModule(
      id: 'mod_learner_centered',
      subject: LptSubject.profEd,
      moduleLabel: 'ProfEd • Module 2',
      title: 'Facilitating Learner-Centered Teaching',
      summary:
          'Vygotsky’s ZPD, scaffolding, constructivism, metacognition, and differentiated instruction.',
      pages: 22,
      readMinutes: 18,
      iconName: 'menu_book',
      keyPoints: [
        'Vygotsky’s Zone of Proximal Development (ZPD): Tasks a learner can accomplish with a More Knowledgeable Other (MKO) via scaffolding.',
        'Bandura’s Social Learning Theory: Attention, Retention, Motor Reproduction, and Motivation drive observational learning.',
        'Ausubel’s Meaningful Verbal Learning: Advance organizers bridge prior knowledge (subsumers) with new concepts.',
        'Metacognition: Teaching learners to plan, monitor, and evaluate their own comprehension and study strategies.',
      ],
    ),
    StudyModule(
      id: 'mod_teaching_profession',
      subject: LptSubject.profEd,
      moduleLabel: 'ProfEd • Module 3',
      title: 'The Teaching Profession, Ethics & PPST',
      summary:
          'RA 7836, RA 4670 (Magna Carta), Code of Ethics (PRC Res. 435), and the 7 PPST Domains.',
      pages: 16,
      readMinutes: 14,
      iconName: 'gavel',
      keyPoints: [
        'RA 7836 (Philippine Teachers Professionalization Act of 1994) institutionalizes the LET under PRC.',
        'RA 4670 (Magna Carta for Public School Teachers) safeguards tenure, academic freedom, study leave, and maximum 6 hours of actual classroom teaching.',
        'Code of Ethics (Article VIII): Evaluation of learners must be based strictly on merit and quality of academic work.',
        'PPST (DepEd Order No. 42, s. 2017) defines 7 Domains and 4 Career Stages: Beginning, Proficient, Highly Proficient, and Distinguished.',
      ],
    ),
    StudyModule(
      id: 'mod_assessment',
      subject: LptSubject.profEd,
      moduleLabel: 'ProfEd • Module 4',
      title: 'Assessment of Learning 1 & 2',
      summary:
          'Assessment FOR/AS/OF learning, Table of Specifications (TOS), validity, reliability, and rubrics.',
      pages: 24,
      readMinutes: 20,
      iconName: 'fact_check',
      keyPoints: [
        'Assessment FOR learning (formative) informs instruction; Assessment AS learning builds self-reflection; Assessment OF learning (summative) certifies achievement.',
        'A Table of Specifications (TOS) guarantees content validity by aligning test items with instructional objectives and cognitive levels.',
        'Validity = measures what it intends to measure; Reliability = consistency of scores. A test can be reliable without being valid, but cannot be valid without being reliable.',
        'Analytic rubrics score criteria separately for detailed feedback; holistic rubrics give one overall judgment.',
      ],
    ),
    StudyModule(
      id: 'mod_curriculum_edtech',
      subject: LptSubject.profEd,
      moduleLabel: 'ProfEd • Module 5',
      title: 'Curriculum Development & Educational Technology',
      summary:
          'Tyler & Taba models, Understanding by Design (UbD), Dale’s Cone of Experience, and TPACK.',
      pages: 20,
      readMinutes: 16,
      iconName: 'devices',
      keyPoints: [
        'Ralph Tyler’s Linear Model starts with objectives; Hilda Taba’s Grassroots Model begins by diagnosing learner needs.',
        'Backward Design (UbD): 1) Identify desired results, 2) Determine acceptable evidence, 3) Plan learning experiences.',
        'TPACK integrates Technological, Pedagogical, and Content Knowledge for meaningful digital instruction.',
        'Edgar Dale’s Cone of Experience highlights moving from concrete, direct purposeful experiences to abstract verbal symbols.',
      ],
    ),
    StudyModule(
      id: 'mod_purposive_comm',
      subject: LptSubject.genEd,
      moduleLabel: 'GenEd • Module 1',
      title: 'Purposive Communication & Literature',
      summary:
          'Communication models, language registers, grammar mechanics, and Philippine/World literature.',
      pages: 14,
      readMinutes: 15,
      iconName: 'article',
      keyPoints: [
        'Shannon-Weaver (linear with noise), Schramm (interactive with field of experience), Barnlund (transactional simultaneous exchange).',
        'Language Registers: Frozen, Formal, Consultative, Casual, and Intimate.',
        'Figures of Speech: Metaphor (direct comparison), Metonymy (associated substitute), Synecdoche (part for whole), Irony (contrast).',
        'Subject–Verb Agreement: Intervening phrases like "as well as" or "together with" do not change the number of the subject.',
      ],
    ),
    StudyModule(
      id: 'mod_filipino',
      subject: LptSubject.genEd,
      moduleLabel: 'GenEd • Module 2',
      title: 'Malayuning Komunikasyon (Filipino)',
      summary:
          'Wastong gamit ng salita (nang/ng, rin/din), ponolohiya, morpolohiya, at panitikang Pilipino.',
      pages: 16,
      readMinutes: 14,
      iconName: 'translate',
      keyPoints: [
        'Gamit ng "nang": sumasagot sa paano/kailan, inuulit na pandiwa (takbo nang takbo), at kapalit ng "upang" o "noong".',
        'Gamit ng "ng": sinusundan ng pangngalan o panghalip na sumasagot sa "ano" o nagpapakita ng pagmamay-ari.',
        'Pagpapalit ng "din/rin" at "daw/raw": gumamit ng R kapag ang sinusundang salita ay nagtatapos sa patinig o malapatinig (w, y).',
        'Mga Panitikang Klasiko: Noli Me Tangere at El Filibusterismo (Rizal), Florante at Laura (Balagtas), Urbana at Feliza (Modesto de Castro).',
      ],
    ),
    StudyModule(
      id: 'mod_math_science',
      subject: LptSubject.genEd,
      moduleLabel: 'GenEd • Module 3',
      title: 'Mathematics, Statistics & General Science',
      summary:
          'Algebra, plane geometry, central tendency, cell biology, ecosystems, and earth/physical science.',
      pages: 22,
      readMinutes: 20,
      iconName: 'science',
      keyPoints: [
        'Measures of Central Tendency: Mean (arithmetic average, sensitive to outliers), Median (middle value, best for skewed distributions), Mode (most frequent).',
        'Biology Basics: Mitochondria produce ATP; Chloroplasts run photosynthesis; Ribosomes synthesize proteins; Mitosis yields 2 identical diploid cells.',
        'Physics & Chemistry: Newton’s 2nd Law (F = ma); pH < 7 is acidic, pH = 7 is neutral, pH > 7 is basic/alkaline.',
        'Earth Science: Troposphere is where weather occurs; Stratosphere contains the ozone layer protecting against UV radiation.',
      ],
    ),
    StudyModule(
      id: 'mod_ph_history',
      subject: LptSubject.genEd,
      moduleLabel: 'GenEd • Module 4',
      title: 'Philippine History, Rizal & 1987 Constitution',
      summary:
          'Historical criticism, national heroes, Bill of Rights, branches of government, and civic ethics.',
      pages: 20,
      readMinutes: 18,
      iconName: 'history_edu',
      keyPoints: [
        'External criticism verifies physical authenticity of a source; Internal criticism evaluates truthfulness and credibility of content.',
        '1987 Philippine Constitution: Three co-equal branches (Executive, Legislative, Judicial) with checks and balances; Article XIV covers Education.',
        'RA 1425 (Rizal Law) mandates the study of Jose Rizal’s life, works, and writings in all public and private schools.',
        'The 1899 Malolos Constitution established the First Philippine Republic with Emilio Aguinaldo as President.',
      ],
    ),
    StudyModule(
      id: 'mod_specialization',
      subject: LptSubject.specialization,
      moduleLabel: 'Specialization • Module 1',
      title: 'Pedagogical Content Knowledge (Secondary Major)',
      summary:
          'High-yield subject-specific methodologies, K–12 / MATATAG alignment, and classroom applications.',
      pages: 18,
      readMinutes: 16,
      iconName: 'school',
      keyPoints: [
        'PCK (Shulman) blends deep subject mastery with knowing which examples, analogies, and misconceptions matter most to learners.',
        'Inquiry-Based Learning (5E Model: Engage, Explore, Explain, Elaborate, Evaluate) drives Science and Social Studies mastery.',
        'Communicative Language Teaching (CLT) prioritizes authentic meaning-making over isolated grammar drills in English & Filipino.',
        'Performance-based tasks and authentic rubrics are essential for MAPEH, TLE, and Values Education competencies.',
      ],
    ),
  ];

  /// 30 authentic PRC LET / LPT board-style questions across ProfEd, GenEd, and Specialization.
  static const List<LptQuestion> questions = [
    // ================= PROFED (12 items) =================
    LptQuestion(
      id: 'pe_1',
      subject: LptSubject.profEd,
      topic: 'Assessment of Learning',
      bloomLevel: BloomLevel.apply,
      prompt:
          'Which classroom assessment strategy best exemplifies Assessment AS Learning by helping students monitor and reflect on their own progress?',
      choices: [
        'End-of-quarter summative departmental exam',
        'Formative self-assessment using rubric checklists',
        'Unannounced pop quiz graded for class ranking',
        'Norm-referenced standardized placement test',
      ],
      correctIndex: 1,
      rationale:
          'Assessment AS Learning actively involves learners in monitoring their own understanding through self-assessment, goal-setting, and rubric checklists.',
    ),
    LptQuestion(
      id: 'pe_2',
      subject: LptSubject.profEd,
      topic: 'Facilitating Learning',
      bloomLevel: BloomLevel.understand,
      prompt:
          'According to Lev Vygotsky, what is the range of tasks a learner can perform with teacher guidance but cannot yet do independently?',
      choices: [
        'Concrete Operational Stage',
        'Zone of Proximal Development',
        'Schema Assimilation Phase',
        'Operant Conditioning Window',
      ],
      correctIndex: 1,
      rationale:
          'The Zone of Proximal Development (ZPD) is the space between independent mastery and potential development achievable with scaffolding from a More Knowledgeable Other.',
    ),
    LptQuestion(
      id: 'pe_3',
      subject: LptSubject.profEd,
      topic: 'Assessment of Learning',
      bloomLevel: BloomLevel.analyze,
      prompt:
          'Why must a teacher construct a Table of Specifications (TOS) before writing a quarterly achievement test?',
      choices: [
        'To guarantee that all learners pass the examination',
        'To ensure content validity by aligning items with objectives and time spent',
        'To eliminate the need to compute test reliability',
        'To convert raw scores automatically into transmuted grades',
      ],
      correctIndex: 1,
      rationale:
          'A TOS maps instructional objectives, cognitive levels, and teaching hours to test items, ensuring strong content validity.',
    ),
    LptQuestion(
      id: 'pe_4',
      subject: LptSubject.profEd,
      topic: 'Child & Adolescent Development',
      bloomLevel: BloomLevel.remember,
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
          'Elementary students build competence through academic and social tasks; encouragement fosters Industry while repeated failure risks Inferiority.',
    ),
    LptQuestion(
      id: 'pe_5',
      subject: LptSubject.profEd,
      topic: 'Curriculum Development',
      bloomLevel: BloomLevel.evaluate,
      prompt:
          'Which learning objective targets the highest cognitive level of the Revised Bloom’s Taxonomy?',
      choices: [
        'List the four stages of the water cycle.',
        'Compare formative and summative assessment.',
        'Design an original community literacy intervention plan.',
        'Calculate the mean and median of class test scores.',
      ],
      correctIndex: 2,
      rationale:
          '"Design an original plan" requires Creating—the highest cognitive process in Anderson and Krathwohl’s Revised Bloom’s Taxonomy.',
    ),
    LptQuestion(
      id: 'pe_6',
      subject: LptSubject.profEd,
      topic: 'The Teaching Profession',
      bloomLevel: BloomLevel.remember,
      prompt:
          'Which Republic Act is known as the Philippine Teachers Professionalization Act of 1994 that institutionalized the LET?',
      choices: [
        'RA 9155',
        'RA 7836',
        'RA 10533',
        'RA 4670',
      ],
      correctIndex: 1,
      rationale:
          'RA 7836 created the Board for Professional Teachers under the PRC and mandated the Licensure Examination for Teachers (LET).',
    ),
    LptQuestion(
      id: 'pe_7',
      subject: LptSubject.profEd,
      topic: 'The Teaching Profession',
      bloomLevel: BloomLevel.apply,
      prompt:
          'Under the Code of Ethics for Professional Teachers, on what sole basis should a teacher determine a learner’s academic marks?',
      choices: [
        'Family background and community standing',
        'Merit and quality of academic performance',
        'Popularity among classmates',
        'Gifts offered during parent–teacher conferences',
      ],
      correctIndex: 1,
      rationale:
          'Article VIII, Section 6 of the Code of Ethics states that a teacher shall base the evaluation of the learner’s work only in merit and quality of academic performance.',
    ),
    LptQuestion(
      id: 'pe_8',
      subject: LptSubject.profEd,
      topic: 'Curriculum Development',
      bloomLevel: BloomLevel.understand,
      prompt:
          'In Wiggins and McTighe’s Backward Design (Understanding by Design), what should a teacher determine immediately after identifying desired learning results?',
      choices: [
        'Daily seatwork and icebreaker activities',
        'Acceptable assessment evidence of understanding',
        'Classroom seating arrangement',
        'Textbook page assignments',
      ],
      correctIndex: 1,
      rationale:
          'UbD follows three stages: 1) Identify desired results, 2) Determine acceptable evidence (assessment), and 3) Plan learning experiences and instruction.',
    ),
    LptQuestion(
      id: 'pe_9',
      subject: LptSubject.profEd,
      topic: 'Educational Technology',
      bloomLevel: BloomLevel.analyze,
      prompt:
          'A teacher selects a free interactive graphing app specifically because it helps Grade 9 learners visualize quadratic transformations better than a chalkboard. Which framework is best demonstrated?',
      choices: [
        'TPACK (Technological Pedagogical Content Knowledge)',
        'Behaviorist Drill-and-Practice',
        'Rote Memorization Model',
        'Unstructured Discovery',
      ],
      correctIndex: 0,
      rationale:
          'TPACK occurs at the intersection of content, pedagogy, and purposeful technology selection to deepen conceptual understanding.',
    ),
    LptQuestion(
      id: 'pe_10',
      subject: LptSubject.profEd,
      topic: 'Assessment of Learning',
      bloomLevel: BloomLevel.analyze,
      prompt:
          'A teacher’s 50-item test produces almost identical scores when re-administered, yet half the items cover topics never taught in class. How is the test best described?',
      choices: [
        'Valid and reliable',
        'Reliable but not valid',
        'Valid but not reliable',
        'Neither reliable nor objective',
      ],
      correctIndex: 1,
      rationale:
          'Consistent scores indicate reliability, but testing untaught topics violates content validity. A test can be reliable without being valid.',
    ),
    LptQuestion(
      id: 'pe_11',
      subject: LptSubject.profEd,
      topic: 'Classroom Management',
      bloomLevel: BloomLevel.apply,
      prompt:
          'Which proactive classroom management strategy best prevents off-task behavior during collaborative group work?',
      choices: [
        'Wait for noise to escalate before announcing rules',
        'Establish clear routines, shared group roles, and time cues beforehand',
        'Give extra homework to the whole class after any disruption',
        'Eliminate group activities from all future lessons',
      ],
      correctIndex: 1,
      rationale:
          'Proactive management clarifies expectations, roles, and transitions up front so learners stay engaged and accountable.',
    ),
    LptQuestion(
      id: 'pe_12',
      subject: LptSubject.profEd,
      topic: 'The Teaching Profession',
      bloomLevel: BloomLevel.remember,
      prompt:
          'Under RA 4670 (Magna Carta for Public School Teachers), what is the maximum number of hours of actual classroom teaching per day for a public school teacher?',
      choices: [
        '4 hours',
        '6 hours',
        '8 hours',
        '10 hours',
      ],
      correctIndex: 1,
      rationale:
          'Section 13 of RA 4670 limits actual classroom teaching to not more than six (6) hours a day, with the remaining hours allotted for preparation and related duties.',
    ),

    // ================= GENED (10 items) =================
    LptQuestion(
      id: 'ge_1',
      subject: LptSubject.genEd,
      topic: 'Purposive Communication',
      bloomLevel: BloomLevel.understand,
      prompt:
          'Which communication model emphasizes that participants simultaneously send and receive verbal and nonverbal messages within shared fields of experience?',
      choices: [
        'Aristotle’s Linear Model',
        'Shannon-Weaver Model',
        'Barnlund’s Transactional Model',
        'Lasswell’s Broadcast Model',
      ],
      correctIndex: 2,
      rationale:
          'Barnlund’s Transactional Model views communicators as simultaneous encoders and decoders continuously shaping meaning together.',
    ),
    LptQuestion(
      id: 'ge_2',
      subject: LptSubject.genEd,
      topic: 'English Grammar',
      bloomLevel: BloomLevel.apply,
      prompt:
          'Choose the grammatically correct sentence: "The principal, along with the department heads, ___ attending the regional seminar."',
      choices: [
        'are',
        'were',
        'is',
        'have been',
      ],
      correctIndex: 2,
      rationale:
          'Intervening phrases like "along with the department heads" do not alter the singular subject "The principal," which takes the singular verb "is."',
    ),
    LptQuestion(
      id: 'ge_3',
      subject: LptSubject.genEd,
      topic: 'Filipino',
      bloomLevel: BloomLevel.apply,
      prompt:
          'Alin sa mga sumusunod ang may WASTONG gamit ng "nang" at "ng"?',
      choices: [
        'Tumakbo ng mabilis ang bata.',
        'Bumili siya nang bagong aklat.',
        'Nag-aral siya nang mabuti upang makapasa sa LET.',
        'Kumain siya nang mangga kahapon.',
      ],
      correctIndex: 2,
      rationale:
          'Ginagamit ang "nang" bilang pang-abay na sumasagot sa tanong na "paano" (nag-aral nang mabuti), samantalang "ng" ang gamit bago ang pangngalan (ng aklat/mangga).',
    ),
    LptQuestion(
      id: 'ge_4',
      subject: LptSubject.genEd,
      topic: 'Filipino',
      bloomLevel: BloomLevel.apply,
      prompt:
          'Piliin ang tamang pang-abay: "Magbabasa ___ ako ng reviewer mamayang gabi."',
      choices: [
        'din',
        'rin',
        'daw',
        'dito',
      ],
      correctIndex: 1,
      rationale:
          'Ginagamit ang "rin" kapag ang sinusundang salita ("magbabasa") ay nagtatapos sa patinig (a, e, i, o, u) o malapatinig (w, y).',
    ),
    LptQuestion(
      id: 'ge_5',
      subject: LptSubject.genEd,
      topic: 'Mathematics & Statistics',
      bloomLevel: BloomLevel.apply,
      prompt:
          'A reviewee scored 72, 78, 84, 86, and 90 on five practice drills. What is the arithmetic mean?',
      choices: [
        '80',
        '82',
        '84',
        '85',
      ],
      correctIndex: 1,
      rationale:
          'Sum = 72 + 78 + 84 + 86 + 90 = 410. Dividing 410 by 5 gives a mean score of 82.',
    ),
    LptQuestion(
      id: 'ge_6',
      subject: LptSubject.genEd,
      topic: 'Mathematics & Statistics',
      bloomLevel: BloomLevel.analyze,
      prompt:
          'If a class score distribution has a few extremely low outlier scores, which measure of central tendency best represents the typical learner’s score?',
      choices: [
        'Mean',
        'Median',
        'Range',
        'Variance',
      ],
      correctIndex: 1,
      rationale:
          'The median is resistant to extreme outliers and skewed distributions, whereas the mean gets pulled toward the extreme scores.',
    ),
    LptQuestion(
      id: 'ge_7',
      subject: LptSubject.genEd,
      topic: 'Biological Science',
      bloomLevel: BloomLevel.remember,
      prompt:
          'Which cell organelle is primarily responsible for generating ATP through aerobic cellular respiration?',
      choices: [
        'Golgi apparatus',
        'Ribosome',
        'Mitochondrion',
        'Lysosome',
      ],
      correctIndex: 2,
      rationale:
          'Mitochondria convert chemical energy from glucose into adenosine triphosphate (ATP), the energy currency of eukaryotic cells.',
    ),
    LptQuestion(
      id: 'ge_8',
      subject: LptSubject.genEd,
      topic: 'Earth & Physical Science',
      bloomLevel: BloomLevel.understand,
      prompt:
          'In which layer of Earth’s atmosphere is the protective ozone layer primarily concentrated?',
      choices: [
        'Troposphere',
        'Stratosphere',
        'Mesosphere',
        'Thermosphere',
      ],
      correctIndex: 1,
      rationale:
          'The stratosphere houses the ozone layer, which absorbs most of the Sun’s harmful ultraviolet (UV) radiation.',
    ),
    LptQuestion(
      id: 'ge_9',
      subject: LptSubject.genEd,
      topic: 'Philippine History',
      bloomLevel: BloomLevel.understand,
      prompt:
          'When a historian examines the paper, ink, and handwriting date of an old manuscript to check if it is genuine, which method is being applied?',
      choices: [
        'Internal criticism',
        'External criticism',
        'Oral historiography',
        'Secondary synthesis',
      ],
      correctIndex: 1,
      rationale:
          'External criticism tests the physical authenticity of a document, whereas internal criticism evaluates the credibility and accuracy of its content.',
    ),
    LptQuestion(
      id: 'ge_10',
      subject: LptSubject.genEd,
      topic: 'Rizal & 1987 Constitution',
      bloomLevel: BloomLevel.remember,
      prompt:
          'Which Philippine law mandates the inclusion of courses on the life, works, and writings of Jose Rizal in all public and private schools?',
      choices: [
        'RA 1425',
        'RA 7836',
        'RA 9003',
        'RA 10533',
      ],
      correctIndex: 0,
      rationale:
          'RA 1425, the Rizal Law of 1956, requires the study of Rizal’s life and works, particularly Noli Me Tangere and El Filibusterismo.',
    ),

    // ================= SPECIALIZATION / MAJOR (8 items) =================
    LptQuestion(
      id: 'sp_1',
      subject: LptSubject.specialization,
      topic: 'Pedagogical Content Knowledge',
      bloomLevel: BloomLevel.understand,
      prompt:
          'In Lee Shulman’s framework, what distinguishes Pedagogical Content Knowledge (PCK) from pure subject-matter mastery?',
      choices: [
        'Memorizing textbook definitions word for word',
        'Knowing how to transform subject concepts into analogies, representations, and strategies learners grasp',
        'Using identical lecture slides for every grade level',
        'Grading papers faster using automated answer keys',
      ],
      correctIndex: 1,
      rationale:
          'PCK combines deep content expertise with knowing how to represent concepts clearly and address common student misconceptions.',
    ),
    LptQuestion(
      id: 'sp_2',
      subject: LptSubject.specialization,
      topic: 'English Major',
      bloomLevel: BloomLevel.analyze,
      prompt:
          'In Communicative Language Teaching (CLT), what is the primary focus when designing speaking tasks for secondary learners?',
      choices: [
        'Isolated repetition of pronunciation drills without context',
        'Authentic meaning-making and functional communication in real-life scenarios',
        'Translating classical Latin passages verbatim',
        'Silent copying of dictionary definitions',
      ],
      correctIndex: 1,
      rationale:
          'CLT prioritizes communicative competence—using language meaningfully for real purposes rather than isolated mechanical drills.',
    ),
    LptQuestion(
      id: 'sp_3',
      subject: LptSubject.specialization,
      topic: 'Science Major (5E Inquiry)',
      bloomLevel: BloomLevel.apply,
      prompt:
          'In the 5E Instructional Model for Science, during which phase do students conduct hands-on investigations to test predictions before formal terminology is introduced?',
      choices: [
        'Evaluate',
        'Explore',
        'Elaborate',
        'Explain',
      ],
      correctIndex: 1,
      rationale:
          'During the Explore phase, learners actively manipulate materials, collect observations, and notice patterns before formalizing concepts in Explain.',
    ),
    LptQuestion(
      id: 'sp_4',
      subject: LptSubject.specialization,
      topic: 'Mathematics Major',
      bloomLevel: BloomLevel.apply,
      prompt:
          'What is the slope of the line passing through the points (2, 5) and (6, 13)?',
      choices: [
        '1',
        '2',
        '3',
        '4',
      ],
      correctIndex: 1,
      rationale:
          'Using m = (y₂ − y₁) / (x₂ − x₁) = (13 − 5) / (6 − 2) = 8 / 4 = 2.',
    ),
    LptQuestion(
      id: 'sp_5',
      subject: LptSubject.specialization,
      topic: 'Social Studies Major',
      bloomLevel: BloomLevel.analyze,
      prompt:
          'Which economic concept explains the value of the next best alternative foregone when a government allocates budget to build schools instead of highways?',
      choices: [
        'Law of Diminishing Returns',
        'Opportunity Cost',
        'Inflationary Gap',
        'Comparative Surplus',
      ],
      correctIndex: 1,
      rationale:
          'Opportunity cost represents the benefit of the next best alternative sacrificed whenever a scarce resource is allocated.',
    ),
    LptQuestion(
      id: 'sp_6',
      subject: LptSubject.specialization,
      topic: 'Values Education Major',
      bloomLevel: BloomLevel.evaluate,
      prompt:
          'Which classroom approach best cultivates moral reasoning at Kohlberg’s post-conventional level among high school learners?',
      choices: [
        'Threatening immediate detention for any rule question',
        'Facilitating structured ethical dilemma discussions grounded in human dignity and justice',
        'Requiring memorization of school fines without discussion',
        'Offering candy only for silent compliance',
      ],
      correctIndex: 1,
      rationale:
          'Structured moral dilemmas challenge adolescents to weigh universal ethical principles, fairness, and human rights beyond mere fear of punishment.',
    ),
    LptQuestion(
      id: 'sp_7',
      subject: LptSubject.specialization,
      topic: 'TLE / TVTEd Major',
      bloomLevel: BloomLevel.apply,
      prompt:
          'Which assessment method is most valid for evaluating a learner’s competency in basic electrical wiring or food preparation in TLE?',
      choices: [
        'True-or-false paper quiz only',
        'Performance-based practical demonstration rated with an analytic rubric',
        'Essay about the history of tools',
        'Oral spelling test of equipment names',
      ],
      correctIndex: 1,
      rationale:
          'Psychomotor and technical competencies require authentic performance-based assessment evaluated against clear safety and quality criteria.',
    ),
    LptQuestion(
      id: 'sp_8',
      subject: LptSubject.specialization,
      topic: 'PRC LET Passing Policy',
      bloomLevel: BloomLevel.evaluate,
      prompt:
          'A Secondary LET examinee scores 88% in GenEd, 90% in ProfEd, and 48% in Specialization (weighted average = 72.8% or higher). Under PRC rules, what is the result?',
      choices: [
        'Passed because GenEd and ProfEd are above 85%',
        'Failed because any component below the 50% floor disqualifies passing',
        'Conditional pass pending oral interview',
        'Automatic pass if total raw items exceed 200',
      ],
      correctIndex: 1,
      rationale:
          'PRC LET requires BOTH a weighted general average of at least 75% AND no rating lower than 50% in any individual subject area.',
    ),
  ];
}
