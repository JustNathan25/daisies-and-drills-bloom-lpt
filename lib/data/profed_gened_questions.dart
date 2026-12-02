import '../models/bloom_models.dart';

/// 40 authentic PRC Enhanced TOS questions:
/// - 20 Professional Education (5 official PRC TOS clusters × 4 items)
/// - 20 General Education (5 official PRC GenEd subjects × 4 items)
const List<LptQuestion> profEdGenEdQuestions = [
  // =========================================================================
  // PROFED CLUSTER 1: The Teaching Profession (15% TOS)
  // =========================================================================
  LptQuestion(
    id: 'pe_tp_1',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'RA 7836 (Teachers Professionalization)',
    bloomLevel: BloomLevel.remember,
    prompt:
        'Which Republic Act institutionalized the Licensure Examination for Teachers (LET) under the Professional Regulation Commission?',
    choices: [
      'RA 9155',
      'RA 7836',
      'RA 10533',
      'RA 4670',
    ],
    correctIndex: 1,
    rationale:
        'RA 7836 (Philippine Teachers Professionalization Act of 1994) created the Board for Professional Teachers and mandated the LET.',
  ),
  LptQuestion(
    id: 'pe_tp_2',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'Code of Ethics (Article VIII)',
    bloomLevel: BloomLevel.apply,
    prompt:
        'Under the Code of Ethics for Professional Teachers, on what sole basis must a teacher determine a learner’s academic marks?',
    choices: [
      'Merit and quality of academic performance',
      'Family background and community standing',
      'Popularity among classmates',
      'Gifts offered during parent–teacher conferences',
    ],
    correctIndex: 0,
    rationale:
        'Article VIII, Section 6 mandates that evaluation of learner work be based strictly on merit and quality of academic performance.',
  ),
  LptQuestion(
    id: 'pe_tp_3',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'RA 4670 (Magna Carta)',
    bloomLevel: BloomLevel.remember,
    prompt:
        'Under RA 4670 (Magna Carta for Public School Teachers), what is the maximum number of hours of actual classroom teaching per day?',
    choices: [
      '4 hours',
      '5 hours',
      '6 hours',
      '8 hours',
    ],
    correctIndex: 2,
    rationale:
        'Section 13 of RA 4670 limits actual classroom teaching to not more than 6 hours a day, reserving remaining work hours for lesson preparation and related duties.',
  ),
  LptQuestion(
    id: 'pe_tp_4',
    subject: LptSubject.profEd,
    subCategory: 'The Teaching Profession',
    topic: 'PPST Career Stages',
    bloomLevel: BloomLevel.understand,
    prompt:
        'In the Philippine Professional Standards for Teachers (DepEd Order No. 42, s. 2017), which career stage describes teachers who consistently display high performance and mentor colleagues?',
    choices: [
      'Beginning Teacher',
      'Proficient Teacher',
      'Distinguished Teacher',
      'Highly Proficient Teacher',
    ],
    correctIndex: 3,
    rationale:
        'Highly Proficient Teachers (Career Stage 3) consistently demonstrate high-level teaching practice and actively support and mentor colleagues.',
  ),

  // =========================================================================
  // PROFED CLUSTER 2: Curriculum, Methods & EdTech (30% TOS)
  // =========================================================================
  LptQuestion(
    id: 'pe_cm_1',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Revised Bloom’s Taxonomy',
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
        '"Design an original plan" requires Creating—the pinnacle cognitive process in Anderson and Krathwohl’s Revised Bloom’s Taxonomy.',
  ),
  LptQuestion(
    id: 'pe_cm_2',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Understanding by Design (UbD)',
    bloomLevel: BloomLevel.understand,
    prompt:
        'In Wiggins and McTighe’s Backward Design (UbD), what is determined immediately after identifying desired learning results?',
    choices: [
      'Acceptable assessment evidence of understanding',
      'Daily icebreaker activities',
      'Classroom seating arrangement',
      'Textbook page assignments',
    ],
    correctIndex: 0,
    rationale:
        'Backward Design sequences: 1) Identify desired results, 2) Determine acceptable evidence, 3) Plan learning experiences and instruction.',
  ),
  LptQuestion(
    id: 'pe_cm_3',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'TPACK Framework',
    bloomLevel: BloomLevel.analyze,
    prompt:
        'A teacher selects an interactive graphing simulation specifically to help Grade 9 learners visualize quadratic shifts better than a static board diagram. Which framework is best demonstrated?',
    choices: [
      'Behaviorist Drill-and-Practice',
      'TPACK (Technological Pedagogical Content Knowledge)',
      'Rote Memorization Model',
      'Unstructured Discovery',
    ],
    correctIndex: 1,
    rationale:
        'TPACK sits at the intersection of content, pedagogy, and purposeful technology selection to deepen conceptual understanding.',
  ),
  LptQuestion(
    id: 'pe_cm_4',
    subject: LptSubject.profEd,
    subCategory: 'Curriculum, Methods & EdTech',
    topic: 'Hilda Taba Grassroots Model',
    bloomLevel: BloomLevel.understand,
    prompt:
        'How does Hilda Taba’s curriculum development model differ from Ralph Tyler’s linear rationale?',
    choices: [
      'Taba excludes teachers from curriculum planning.',
      'Taba begins with national standardized testing.',
      'Taba skips evaluation of learning outcomes.',
      'Taba starts inductively by diagnosing learners’ needs at the classroom level.',
    ],
    correctIndex: 3,
    rationale:
        'Taba’s Grassroots Approach is inductive—teachers begin by diagnosing students’ needs before formulating objectives and selecting content.',
  ),

  // =========================================================================
  // PROFED CLUSTER 3: Child & Adolescent Learners (20% TOS)
  // =========================================================================
  LptQuestion(
    id: 'pe_ca_1',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Vygotsky’s ZPD',
    bloomLevel: BloomLevel.understand,
    prompt:
        'According to Lev Vygotsky, what is the range of tasks a learner can perform with teacher guidance but cannot yet accomplish independently?',
    choices: [
      'Concrete Operational Stage',
      'Zone of Proximal Development',
      'Schema Assimilation Phase',
      'Operant Conditioning Window',
    ],
    correctIndex: 1,
    rationale:
        'The Zone of Proximal Development (ZPD) is the gap between independent mastery and potential development achievable via scaffolding.',
  ),
  LptQuestion(
    id: 'pe_ca_2',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Erikson’s Psychosocial Stages',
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
        'Elementary learners focus on mastering academic and social skills; encouragement builds Industry whereas chronic failure risks Inferiority.',
  ),
  LptQuestion(
    id: 'pe_ca_3',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Piaget’s Cognitive Development',
    bloomLevel: BloomLevel.apply,
    prompt:
        'A 5-year-old insists that a tall, narrow glass holds more juice than a wide glass even after watching the exact same juice poured between them. Which Piagetian limitation is shown?',
    choices: [
      'Lack of conservation (centration)',
      'Abstract hypothetico-deductive reasoning',
      'Object permanence mastery',
      'Reversible mental operations',
    ],
    correctIndex: 0,
    rationale:
        'Preoperational children (ages 2–7) focus on one visual dimension (height) and have not yet mastered conservation of liquid volume.',
  ),
  LptQuestion(
    id: 'pe_ca_4',
    subject: LptSubject.profEd,
    subCategory: 'Child & Adolescent Learners',
    topic: 'Bronfenbrenner’s Ecological Systems',
    bloomLevel: BloomLevel.analyze,
    prompt:
        'In Bronfenbrenner’s Ecological Systems Theory, regular communication between a child’s parents and homeroom teacher belongs to which system?',
    choices: [
      'Exosystem',
      'Macrosystem',
      'Chronosystem',
      'Mesosystem',
    ],
    correctIndex: 3,
    rationale:
        'The Mesosystem consists of interactions and linkages between two or more microsystems, such as home and school.',
  ),

  // =========================================================================
  // PROFED CLUSTER 4: Assessment of Learning (15% TOS)
  // =========================================================================
  LptQuestion(
    id: 'pe_as_1',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Assessment AS Learning',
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
        'Assessment AS Learning engages students in metacognitive self-monitoring using clear rubric criteria and reflection.',
  ),
  LptQuestion(
    id: 'pe_as_2',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Table of Specifications (TOS)',
    bloomLevel: BloomLevel.analyze,
    prompt:
        'Why must a teacher construct a Table of Specifications (TOS) before writing a quarterly achievement test?',
    choices: [
      'To ensure content validity by aligning items with objectives and instructional time',
      'To guarantee that all learners pass the examination',
      'To eliminate the need to compute test reliability',
      'To transmute raw scores automatically into grades',
    ],
    correctIndex: 0,
    rationale:
        'A TOS maps learning competencies, cognitive levels, and teaching hours to test items, ensuring strong content validity.',
  ),
  LptQuestion(
    id: 'pe_as_3',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'Validity vs. Reliability',
    bloomLevel: BloomLevel.analyze,
    prompt:
        'A 50-item test produces nearly identical scores when re-administered, yet half the items cover topics never taught in class. How is the test best described?',
    choices: [
      'Valid and reliable',
      'Valid but not reliable',
      'Reliable but not valid',
      'Neither reliable nor objective',
    ],
    correctIndex: 2,
    rationale:
        'Consistent scores show reliability, but testing untaught content destroys content validity. A test can be reliable without being valid.',
  ),
  LptQuestion(
    id: 'pe_as_4',
    subject: LptSubject.profEd,
    subCategory: 'Assessment of Learning',
    topic: 'DepEd Order No. 8, s. 2015',
    bloomLevel: BloomLevel.remember,
    prompt:
        'Under DepEd Order No. 8, s. 2015 (K–12 Grading System), which component carries the HIGHEST weight in MAPEH and EPP/TLE?',
    choices: [
      'Written Work',
      'Quarterly Assessment',
      'Attendance Record',
      'Performance Tasks',
    ],
    correctIndex: 3,
    rationale:
        'In skills-heavy subjects like MAPEH and EPP/TLE, Performance Tasks carry 60% of the quarterly grade, compared to 20% Written Work and 20% Quarterly Assessment.',
  ),

  // =========================================================================
  // PROFED CLUSTER 5: Field Study & Teaching Internship (20% TOS)
  // =========================================================================
  LptQuestion(
    id: 'pe_fs_1',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Proactive Classroom Management',
    bloomLevel: BloomLevel.apply,
    prompt:
        'Which proactive classroom management strategy best prevents off-task behavior during collaborative group work?',
    choices: [
      'Wait for noise to escalate before announcing expectations',
      'Establish clear routines, shared group roles, and time cues beforehand',
      'Give extra homework to the whole class after any disruption',
      'Eliminate collaborative activities from all future lessons',
    ],
    correctIndex: 1,
    rationale:
        'Proactive management sets explicit routines, roles, and transitions before activities begin so learners stay focused.',
  ),
  LptQuestion(
    id: 'pe_fs_2',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Classroom Action Research',
    bloomLevel: BloomLevel.understand,
    prompt:
        'What is the primary purpose of conducting Classroom Action Research during a teaching internship?',
    choices: [
      'To solve an immediate, localized instructional problem and improve one’s own practice',
      'To publish abstract theories unrelated to daily teaching',
      'To rank schools nationwide for funding',
      'To replace lesson planning requirements',
    ],
    correctIndex: 0,
    rationale:
        'Action research is practitioner-led, cyclical inquiry aimed at improving concrete teaching and learning challenges in one’s own classroom.',
  ),
  LptQuestion(
    id: 'pe_fs_3',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'DepEd School Forms',
    bloomLevel: BloomLevel.remember,
    prompt:
        'Which official DepEd School Form is used daily by class advisers to record learner attendance and tardiness?',
    choices: [
      'SF1 (School Register)',
      'SF10 (Learner’s Permanent Academic Record)',
      'SF2 (Daily Attendance Report of Learners)',
      'SF9 (Learner’s Progress Report Card)',
    ],
    correctIndex: 2,
    rationale:
        'School Form 2 (SF2) tracks learners’ daily attendance, absences, and tardiness each month.',
  ),
  LptQuestion(
    id: 'pe_fs_4',
    subject: LptSubject.profEd,
    subCategory: 'Field Study & Teaching Internship',
    topic: 'Kounin’s With-it-ness',
    bloomLevel: BloomLevel.apply,
    prompt:
        'While writing on the board, a student teacher calmly names two learners whispering in the back without interrupting the lesson flow. Which Jacob Kounin concept is shown?',
    choices: [
      'Dangling',
      'Flip-flopping',
      'Overdwelling',
      'With-it-ness',
    ],
    correctIndex: 3,
    rationale:
        'With-it-ness is the teacher’s continuous awareness of what is happening in all parts of the classroom ("eyes in the back of the head").',
  ),

  // =========================================================================
  // GENED SUBJECT 1: English
  // =========================================================================
  LptQuestion(
    id: 'ge_en_1',
    subject: LptSubject.genEd,
    subCategory: 'English',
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
    id: 'ge_en_2',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Subject–Verb Agreement',
    bloomLevel: BloomLevel.apply,
    prompt:
        'Choose the grammatically correct verb: "The principal, along with the department heads, ___ attending the regional seminar."',
    choices: [
      'is',
      'are',
      'were',
      'have been',
    ],
    correctIndex: 0,
    rationale:
        'Intervening phrases like "along with the department heads" do not change the singular subject "The principal," which takes "is."',
  ),
  LptQuestion(
    id: 'ge_en_3',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Figures of Speech',
    bloomLevel: BloomLevel.analyze,
    prompt:
        'Identify the figure of speech in the sentence: "Malacañang issued an official statement regarding the education budget."',
    choices: [
      'Simile',
      'Metonymy',
      'Oxymoron',
      'Onomatopoeia',
    ],
    correctIndex: 1,
    rationale:
        'Metonymy substitutes the name of a closely associated place or attribute ("Malacañang") for the Office of the President.',
  ),
  LptQuestion(
    id: 'ge_en_4',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Philippine Literature in English',
    bloomLevel: BloomLevel.remember,
    prompt:
        'Who wrote "Dead Stars" (1925), widely recognized as the first modern Philippine short story in English?',
    choices: [
      'Nick Joaquin',
      'Jose Garcia Villa',
      'F. Sionil Jose',
      'Paz Marquez Benitez',
    ],
    correctIndex: 3,
    rationale:
        'Paz Marquez Benitez authored "Dead Stars" in 1925, marking the birth of modern Philippine short fiction in English.',
  ),

  // =========================================================================
  // GENED SUBJECT 2: Filipino
  // =========================================================================
  LptQuestion(
    id: 'ge_fi_1',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Wastong Gamit ng Nang at Ng',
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
        'Ginagamit ang "nang" bilang pang-abay na sumasagot sa "paano" (nag-aral nang mabuti), samantalang "ng" bago ang pangngalan.',
  ),
  LptQuestion(
    id: 'ge_fi_2',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Gamit ng Din at Rin',
    bloomLevel: BloomLevel.apply,
    prompt:
        'Piliin ang tamang pang-abay: "Magbabasa ___ ako ng reviewer mamayang gabi."',
    choices: [
      'rin',
      'din',
      'daw',
      'dito',
    ],
    correctIndex: 0,
    rationale:
        'Gumagamit ng "rin" kapag ang sinusundang salita ("magbabasa") ay nagtatapos sa patinig (a, e, i, o, u) o malapatinig (w, y).',
  ),
  LptQuestion(
    id: 'ge_fi_3',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Panitikang Pilipino',
    bloomLevel: BloomLevel.remember,
    prompt:
        'Sino ang tinaguriang "Ama ng Balarilang Tagalog" at may-akda ng nobelang "Banaag at Sikat"?',
    choices: [
      'Francisco Balagtas',
      'Lope K. Santos',
      'Severino Reyes',
      'Amado V. Hernandez',
    ],
    correctIndex: 1,
    rationale:
        'Si Lope K. Santos ang "Ama ng Balarilang Tagalog" at sumulat ng klasikong nobelang panlipunang "Banaag at Sikat" (1906).',
  ),
  LptQuestion(
    id: 'ge_fi_4',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Antas ng Wika',
    bloomLevel: BloomLevel.understand,
    prompt:
        'Sa anong antas ng wika kabilang ang mga salitang "lodi", "petmalu", at "erpat"?',
    choices: [
      'Pambansa',
      'Pampanitikan',
      'Lalawiganin',
      'Balbal',
    ],
    correctIndex: 3,
    rationale:
        'Ang Balbal (slang) ang pinakamababang antas ng wikang impormal na karaniwang nabubuo sa lansangan o makabagong pangkat.',
  ),

  // =========================================================================
  // GENED SUBJECT 3: Mathematics
  // =========================================================================
  LptQuestion(
    id: 'ge_ma_1',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Measures of Central Tendency',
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
    id: 'ge_ma_2',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Statistics & Skewed Data',
    bloomLevel: BloomLevel.analyze,
    prompt:
        'If a class score distribution has a few extremely low outlier scores, which measure of central tendency best represents the typical learner’s performance?',
    choices: [
      'Median',
      'Mean',
      'Range',
      'Variance',
    ],
    correctIndex: 0,
    rationale:
        'The median is resistant to extreme outliers, whereas the mean gets pulled downward by unusually low scores.',
  ),
  LptQuestion(
    id: 'ge_ma_3',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Percentage & Discount',
    bloomLevel: BloomLevel.apply,
    prompt:
        'A review book originally costs ₱600 and is sold at a 25% discount. How much is the discounted price?',
    choices: [
      '₱400',
      '₱425',
      '₱450',
      '₱475',
    ],
    correctIndex: 2,
    rationale:
        '25% of ₱600 is ₱150. Subtracting ₱150 from ₱600 gives ₱450.',
  ),
  LptQuestion(
    id: 'ge_ma_4',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Plane Geometry',
    bloomLevel: BloomLevel.apply,
    prompt:
        'Two angles of a triangle measure 48° and 67°. What is the measure of the third angle?',
    choices: [
      '55°',
      '60°',
      '75°',
      '65°',
    ],
    correctIndex: 3,
    rationale:
        'The interior angles of a triangle sum to 180°. 180° − (48° + 67°) = 180° − 115° = 65°.',
  ),

  // =========================================================================
  // GENED SUBJECT 4: Science
  // =========================================================================
  LptQuestion(
    id: 'ge_sc_1',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Cell Biology',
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
        'Mitochondria convert chemical energy from glucose into ATP, the primary energy currency of eukaryotic cells.',
  ),
  LptQuestion(
    id: 'ge_sc_2',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Earth’s Atmosphere',
    bloomLevel: BloomLevel.understand,
    prompt:
        'In which layer of Earth’s atmosphere is the protective ozone layer primarily concentrated?',
    choices: [
      'Stratosphere',
      'Troposphere',
      'Mesosphere',
      'Thermosphere',
    ],
    correctIndex: 0,
    rationale:
        'The stratosphere houses the ozone layer, which absorbs most of the Sun’s harmful ultraviolet (UV) radiation.',
  ),
  LptQuestion(
    id: 'ge_sc_3',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Chemistry (Acids & Bases)',
    bloomLevel: BloomLevel.understand,
    prompt:
        'A solution turns blue litmus paper red and has a pH of 3. How is this solution classified?',
    choices: [
      'Strongly basic',
      'Acidic',
      'Neutral',
      'Alkaline buffer',
    ],
    correctIndex: 1,
    rationale:
        'Solutions with pH < 7 are acidic and turn blue litmus paper red.',
  ),
  LptQuestion(
    id: 'ge_sc_4',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Ecology & Food Webs',
    bloomLevel: BloomLevel.analyze,
    prompt:
        'In a tropical forest ecosystem, which organisms break down dead organic matter and recycle nutrients back into the soil?',
    choices: [
      'Primary producers',
      'Apex predators',
      'Herbivores',
      'Decomposers',
    ],
    correctIndex: 3,
    rationale:
        'Decomposers (fungi and bacteria) break down dead organisms and return essential nutrients to producers.',
  ),

  // =========================================================================
  // GENED SUBJECT 5: Social Sciences & Ethics
  // =========================================================================
  LptQuestion(
    id: 'ge_ss_1',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Historical Criticism',
    bloomLevel: BloomLevel.understand,
    prompt:
        'When a historian verifies the paper, ink, and handwriting date of an old manuscript to check its physical authenticity, which method is used?',
    choices: [
      'Internal criticism',
      'External criticism',
      'Oral historiography',
      'Secondary synthesis',
    ],
    correctIndex: 1,
    rationale:
        'External criticism evaluates the physical authenticity of a source, while internal criticism evaluates the credibility of its content.',
  ),
  LptQuestion(
    id: 'ge_ss_2',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Rizal Law (RA 1425)',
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
        'RA 1425 (Rizal Law of 1956) mandates teaching Jose Rizal’s life and works, especially Noli Me Tangere and El Filibusterismo.',
  ),
  LptQuestion(
    id: 'ge_ss_3',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: '1987 Philippine Constitution',
    bloomLevel: BloomLevel.understand,
    prompt:
        'Under the 1987 Philippine Constitution, which principle ensures that the Executive, Legislative, and Judicial branches prevent any single branch from abusing power?',
    choices: [
      'Unitary centralization',
      'Parliamentary supremacy',
      'Checks and balances',
      'Judicial activism',
    ],
    correctIndex: 2,
    rationale:
        'Separation of powers with checks and balances keeps the three co-equal branches accountable to one another.',
  ),
  LptQuestion(
    id: 'ge_ss_4',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Ethics & Moral Philosophy',
    bloomLevel: BloomLevel.analyze,
    prompt:
        'Which ethical framework judges an action as morally right if it produces the greatest happiness or well-being for the greatest number of people?',
    choices: [
      'Deontology (Kant)',
      'Virtue Ethics (Aristotle)',
      'Moral Relativism',
      'Utilitarianism (Mill/Bentham)',
    ],
    correctIndex: 3,
    rationale:
        'Utilitarianism is a consequentialist framework centered on maximizing overall happiness ("the greatest good for the greatest number").',
  ),
];
