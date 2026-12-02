import '../models/bloom_models.dart';

/// 27 authentic Secondary Area of Specialization (Majorship) questions —
/// 3 major-specific board items for EACH of the 9 official PRC Secondary Majors.
const List<LptQuestion> majorQuestions = [
  // 1. ENGLISH MAJOR
  LptQuestion(
    id: 'mj_en_1',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Communicative Language Teaching',
    bloomLevel: BloomLevel.analyze,
    prompt:
        'In Communicative Language Teaching (CLT), what is the primary focus when designing speaking tasks for secondary learners?',
    choices: [
      'Isolated pronunciation drills without communicative context',
      'Authentic meaning-making and functional communication in real-life scenarios',
      'Word-for-word translation of classical Latin texts',
      'Silent copying of dictionary definitions',
    ],
    correctIndex: 1,
    rationale:
        'CLT prioritizes communicative competence—using language meaningfully for authentic purposes rather than isolated mechanical drills.',
  ),
  LptQuestion(
    id: 'mj_en_2',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Linguistics & Morphology',
    bloomLevel: BloomLevel.understand,
    prompt:
        'In the word "unhappiness", how many morphemes are present?',
    choices: [
      'Three ("un-", "happy", "-ness")',
      'One',
      'Two',
      'Four',
    ],
    correctIndex: 0,
    rationale:
        'A morpheme is the smallest meaningful unit of language: prefix "un-" + root "happy" + suffix "-ness" = 3 morphemes.',
  ),
  LptQuestion(
    id: 'mj_en_3',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Literary Criticism',
    bloomLevel: BloomLevel.evaluate,
    prompt:
        'Which literary criticism approach focuses strictly on the text’s internal structure, imagery, irony, and paradox without relying on the author’s biography?',
    choices: [
      'Biographical Criticism',
      'Marxist Criticism',
      'Formalism / New Criticism',
      'Reader-Response Criticism',
    ],
    correctIndex: 2,
    rationale:
        'Formalism / New Criticism treats the literary text as a self-contained work analyzed through close reading of its formal elements.',
  ),

  // 2. FILIPINO MAJOR
  LptQuestion(
    id: 'mj_fi_1',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Panimulang Linggwistika',
    bloomLevel: BloomLevel.remember,
    prompt:
        'Ano ang tawag sa pinakamaliit na yunit ng tunog na may kakayahang makapagpabago ng kahulugan ng salita (hal. bala vs. pala)?',
    choices: [
      'Morpema',
      'Ponema',
      'Sintaks',
      'Semantika',
    ],
    correctIndex: 1,
    rationale:
        'Ang ponema ang pinakamaliit na yunit ng makabuluhang tunog; ang pares minimal na bala/pala ay nagpapakita ng pagkakaiba ng /b/ at /p/.',
  ),
  LptQuestion(
    id: 'mj_fi_2',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Pagbabagong Morpoponemiko',
    bloomLevel: BloomLevel.analyze,
    prompt:
        'Anong pagbabagong morpoponemiko ang naganap sa salitang "pambansa" mula sa "pang- + bansa"?',
    choices: [
      'Asimilasyong parsyal',
      'Metatesis',
      'Pagkakaltas ng ponema',
      'Reduplikasyon',
    ],
    correctIndex: 0,
    rationale:
        'Sa asimilasyong parsyal (di-ganap), nagbabago ang /ng/ tungo sa /m/ dahil sinusundan ito ng panlabing katinig na /b/ o /p/.',
  ),
  LptQuestion(
    id: 'mj_fi_3',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Pagsasaling-Wika',
    bloomLevel: BloomLevel.apply,
    prompt:
        'Alin ang pinakaangkop na salin sa idyomang Ingles na "Break a leg!" bago magtanghal ang mag-aaral?',
    choices: [
      'Baliin mo ang iyong binti!',
      'Huwag kang maglakad nang mabilis!',
      'Galingan mo at pagpalain ka!',
      'Umalis ka na sa entablado!',
    ],
    correctIndex: 2,
    rationale:
        'Sa pagsasaling idyomatiko, isinasalin ang diwa at kultural na kahulugan (pagbati ng suwerte/tagumpay) at hindi ang literal na salita.',
  ),

  // 3. MATHEMATICS MAJOR
  LptQuestion(
    id: 'mj_ma_1',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Analytic Geometry',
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
    id: 'mj_ma_2',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Differential Calculus',
    bloomLevel: BloomLevel.apply,
    prompt:
        'What is the first derivative f′(x) of the polynomial function f(x) = 3x³ − 4x² + 7x − 5?',
    choices: [
      '9x² − 8x + 7',
      '9x³ − 8x + 7',
      '6x² − 4x + 7',
      '3x² − 8x − 5',
    ],
    correctIndex: 0,
    rationale:
        'Applying the power rule term-by-term: d/dx(3x³) = 9x², d/dx(−4x²) = −8x, d/dx(7x) = 7, d/dx(−5) = 0.',
  ),
  LptQuestion(
    id: 'mj_ma_3',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Trigonometry',
    bloomLevel: BloomLevel.remember,
    prompt:
        'In a right triangle, what is the exact value of sin²(θ) + cos²(θ) for any angle θ?',
    choices: [
      '0',
      'tan(θ)',
      '1',
      '2',
    ],
    correctIndex: 2,
    rationale:
        'The Pythagorean trigonometric identity states that sin²(θ) + cos²(θ) = 1 for all real angles θ.',
  ),

  // 4. BIOLOGICAL SCIENCE MAJOR
  LptQuestion(
    id: 'mj_bs_1',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: '5E Science Inquiry',
    bloomLevel: BloomLevel.apply,
    prompt:
        'In the 5E Instructional Model for Biology, during which phase do students conduct hands-on microscope observations before formal terminology is introduced?',
    choices: [
      'Evaluate',
      'Explore',
      'Elaborate',
      'Explain',
    ],
    correctIndex: 1,
    rationale:
        'During Explore, learners actively investigate specimens and collect evidence before formalizing concepts in the Explain phase.',
  ),
  LptQuestion(
    id: 'mj_bs_2',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Mendelian Genetics',
    bloomLevel: BloomLevel.apply,
    prompt:
        'In a monohybrid cross between two heterozygous tall pea plants (Tt × Tt), what is the expected phenotypic ratio of tall to short offspring?',
    choices: [
      '3 tall : 1 short',
      '1 tall : 1 short',
      '1 tall : 3 short',
      'All tall',
    ],
    correctIndex: 0,
    rationale:
        'Tt × Tt produces genotypes TT, Tt, Tt, tt — giving 3 dominant (tall) phenotypes to 1 recessive (short) phenotype.',
  ),
  LptQuestion(
    id: 'mj_bs_3',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Cell Division',
    bloomLevel: BloomLevel.understand,
    prompt:
        'How does meiosis differ from mitosis in sexually reproducing organisms?',
    choices: [
      'Meiosis produces two identical diploid body cells.',
      'Meiosis occurs only in prokaryotic bacteria.',
      'Meiosis produces four genetically varied haploid gametes.',
      'Meiosis skips DNA replication before cell division.',
    ],
    correctIndex: 2,
    rationale:
        'Meiosis involves two divisions (Meiosis I & II) with crossing-over, halving chromosome number to produce 4 genetically unique haploid gametes.',
  ),

  // 5. PHYSICAL SCIENCE MAJOR
  LptQuestion(
    id: 'mj_ps_1',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Newtonian Mechanics',
    bloomLevel: BloomLevel.apply,
    prompt:
        'A net horizontal force of 24 N acts on a 6 kg cart on a frictionless track. What is the cart’s acceleration?',
    choices: [
      '2 m/s²',
      '4 m/s²',
      '18 m/s²',
      '144 m/s²',
    ],
    correctIndex: 1,
    rationale:
        'By Newton’s Second Law (F = ma), a = F / m = 24 N / 6 kg = 4 m/s².',
  ),
  LptQuestion(
    id: 'mj_ps_2',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Chemical Bonding',
    bloomLevel: BloomLevel.understand,
    prompt:
        'Which type of chemical bond is formed when electrons are shared between two nonmetal atoms, such as in H₂O?',
    choices: [
      'Covalent bond',
      'Ionic bond',
      'Metallic bond',
      'Nuclear bond',
    ],
    correctIndex: 0,
    rationale:
        'Covalent bonds form through the sharing of electron pairs between nonmetal atoms, whereas ionic bonds involve electron transfer.',
  ),
  LptQuestion(
    id: 'mj_ps_3',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Electricity (Ohm’s Law)',
    bloomLevel: BloomLevel.apply,
    prompt:
        'A 12-volt battery is connected across a 4-ohm resistor. What is the electric current flowing through the circuit?',
    choices: [
      '0.33 A',
      '8 A',
      '3 A',
      '48 A',
    ],
    correctIndex: 2,
    rationale:
        'By Ohm’s Law (V = IR), I = V / R = 12 V / 4 Ω = 3 A.',
  ),

  // 6. SOCIAL STUDIES MAJOR
  LptQuestion(
    id: 'mj_ss_1',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Economics',
    bloomLevel: BloomLevel.analyze,
    prompt:
        'Which economic concept explains the value of the next best alternative foregone when a government allocates funds to build schools instead of highways?',
    choices: [
      'Law of Diminishing Returns',
      'Opportunity Cost',
      'Inflationary Gap',
      'Comparative Surplus',
    ],
    correctIndex: 1,
    rationale:
        'Opportunity cost measures the benefit of the next best alternative sacrificed whenever scarce resources are allocated.',
  ),
  LptQuestion(
    id: 'mj_ss_2',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Philippine Constitutional History',
    bloomLevel: BloomLevel.remember,
    prompt:
        'Which constitution established the First Philippine Republic in January 1899 with Emilio Aguinaldo as President?',
    choices: [
      '1899 Malolos Constitution',
      '1935 Commonwealth Constitution',
      '1973 Constitution',
      '1987 Constitution',
    ],
    correctIndex: 0,
    rationale:
        'The Malolos Constitution, promulgated on January 21, 1899, founded Asia’s first constitutional republic.',
  ),
  LptQuestion(
    id: 'mj_ss_3',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Sociology & Culture',
    bloomLevel: BloomLevel.understand,
    prompt:
        'Evaluating another community’s traditions solely through the standards of one’s own culture—and viewing one’s own as superior—is called:',
    choices: [
      'Cultural relativism',
      'Acculturation',
      'Ethnocentrism',
      'Assimilation',
    ],
    correctIndex: 2,
    rationale:
        'Ethnocentrism judges other cultures by one’s own cultural norms, whereas cultural relativism seeks to understand practices within their own context.',
  ),

  // 7. VALUES EDUCATION MAJOR
  LptQuestion(
    id: 'mj_ve_1',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Kohlberg’s Moral Reasoning',
    bloomLevel: BloomLevel.evaluate,
    prompt:
        'Which classroom approach best cultivates moral reasoning at Kohlberg’s post-conventional level among high school learners?',
    choices: [
      'Threatening immediate detention for any rule question',
      'Facilitating structured ethical dilemma discussions grounded in human dignity and justice',
      'Requiring memorization of school fines without discussion',
      'Offering prizes strictly for silent compliance',
    ],
    correctIndex: 1,
    rationale:
        'Structured ethical dilemmas challenge adolescents to weigh universal principles of justice, empathy, and human rights.',
  ),
  LptQuestion(
    id: 'mj_ve_2',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Values Clarification',
    bloomLevel: BloomLevel.understand,
    prompt:
        'In Raths, Harmin, and Simon’s Values Clarification model, what are the three main processes of valuing?',
    choices: [
      'Choosing, Prizing, and Acting',
      'Memorizing, Reciting, and Testing',
      'Punishing, Rewarding, and Ranking',
      'Observing, Copying, and Competing',
    ],
    correctIndex: 0,
    rationale:
        'Authentic values are freely Chosen, publicly Prized/cherished, and consistently Acted upon in daily life.',
  ),
  LptQuestion(
    id: 'mj_ve_3',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Affective Domain (Krathwohl)',
    bloomLevel: BloomLevel.analyze,
    prompt:
        'At the highest level of Krathwohl’s Affective Domain ("Characterization by a Value"), how does a learner demonstrate honesty?',
    choices: [
      'Only when a teacher is watching during exams',
      'By defining honesty on a worksheet',
      'Consistently as an internalized lifestyle even without supervision',
      'Only after being reminded of school rules',
    ],
    correctIndex: 2,
    rationale:
        'Characterization means the value is deeply internalized and consistently governs the person’s behavior across all situations.',
  ),

  // 8. MAPEH MAJOR
  LptQuestion(
    id: 'mj_mp_1',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Physical Education (FITT Principle)',
    bloomLevel: BloomLevel.remember,
    prompt:
        'In designing a safe personal fitness program, what does the acronym F.I.T.T. stand for?',
    choices: [
      'Force, Interval, Tempo, Training',
      'Frequency, Intensity, Time, Type',
      'Flexibility, Endurance, Tone, Technique',
      'Form, Impact, Target, Timing',
    ],
    correctIndex: 1,
    rationale:
        'The FITT principle guides exercise prescription through Frequency, Intensity, Time (duration), and Type of activity.',
  ),
  LptQuestion(
    id: 'mj_mp_2',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Philippine Music & Arts',
    bloomLevel: BloomLevel.remember,
    prompt:
        'Which traditional Maguindanao and Maranao ensemble features a horizontal row of graduated knobbed bronze gongs?',
    choices: [
      'Kulintang',
      'Rondalla',
      'Musikong Bumbong',
      'Pangkat Kawayan',
    ],
    correctIndex: 0,
    rationale:
        'The Kulintang is a classic Southern Philippine gong-chime ensemble central to Maguindanao, Maranao, and Tausug musical traditions.',
  ),
  LptQuestion(
    id: 'mj_mp_3',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Health & First Aid',
    bloomLevel: BloomLevel.apply,
    prompt:
        'What is the standard initial first-aid protocol (R.I.C.E.) for a mild ankle sprain during a PE basketball match?',
    choices: [
      'Run, Ice, Compress, Exercise',
      'Rest, Incline, Cool, Stretch',
      'Rest, Ice, Compression, Elevation',
      'Rub, Heat, Compress, Elevate',
    ],
    correctIndex: 2,
    rationale:
        'R.I.C.E. (Rest, Ice, Compression, Elevation) reduces swelling, pain, and further soft-tissue injury immediately after a sprain.',
  ),

  // 9. TLE / TVTEd MAJOR
  LptQuestion(
    id: 'mj_tl_1',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Authentic Technical Assessment',
    bloomLevel: BloomLevel.apply,
    prompt:
        'Which assessment method is most valid for evaluating a learner’s competency in basic electrical wiring or culinary preparation in TLE?',
    choices: [
      'True-or-false paper quiz only',
      'Performance-based practical demonstration rated with an analytic rubric',
      'Essay about the history of tools',
      'Oral spelling test of equipment names',
    ],
    correctIndex: 1,
    rationale:
        'Psychomotor and technical-vocational skills require authentic performance demonstrations evaluated against safety and quality rubrics.',
  ),
  LptQuestion(
    id: 'mj_tl_2',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Workplace Safety (5S)',
    bloomLevel: BloomLevel.understand,
    prompt:
        'In Japanese 5S shop management practiced in TLE laboratories, what does "Seiri" (Sort) require first?',
    choices: [
      'Separating necessary tools from unnecessary items and removing clutter',
      'Painting all laboratory walls white',
      'Buying brand-new power tools every quarter',
      'Locking the tool room during class hours',
    ],
    correctIndex: 0,
    rationale:
        '5S begins with Seiri (Sort)—removing unneeded items from the workspace to improve safety, organization, and efficiency.',
  ),
  LptQuestion(
    id: 'mj_tl_3',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Entrepreneurship & Costing',
    bloomLevel: BloomLevel.apply,
    prompt:
        'A student baker spends ₱400 on ingredients and packaging to make 20 cupcakes and wants a 50% markup on cost. What should the selling price per cupcake be?',
    choices: [
      '₱20',
      '₱25',
      '₱30',
      '₱40',
    ],
    correctIndex: 2,
    rationale:
        'Cost per cupcake = ₱400 / 20 = ₱20. With a 50% markup (₱10), the selling price is ₱20 + ₱10 = ₱30 per cupcake.',
  ),
];
