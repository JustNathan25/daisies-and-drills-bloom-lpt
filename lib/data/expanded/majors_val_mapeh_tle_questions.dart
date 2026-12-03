import '../../models/bloom_models.dart';

/// 75 expanded PRC LET Secondary Area of Specialization questions:
/// - 25 Values Education (`mj_ve_exp_01` .. `mj_ve_exp_25`)
/// - 25 MAPEH (`mj_mp_exp_01` .. `mj_mp_exp_25`)
/// - 25 TLE / TVTEd (`mj_tl_exp_01` .. `mj_tl_exp_25`)
const List<LptQuestion> majorsValMapehTleQuestions = [
  // =========================================================================
  // VALUES EDUCATION MAJOR (25 items: mj_ve_exp_01 .. mj_ve_exp_25)
  // =========================================================================
  LptQuestion(
    id: 'mj_ve_exp_01',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Scheler’s Hierarchy of Values',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In Max Scheler’s Hierarchy of Values, which level sits at the apex and pertains to reverence for the sacred, divine, and absolute?',
    choices: [
      'Sensory values',
      'Vital values',
      'Spiritual values',
      'Values of the Holy',
    ],
    correctIndex: 3,
    rationale:
        'Scheler’s four-tier hierarchy ascends from Sensory (pleasure/pain) to Vital (health/well-being), Spiritual (truth, beauty, justice), and finally Values of the Holy at the highest level.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_02',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Scheler’s Hierarchy of Values',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A student chooses to share her study notes with classmates without losing her own knowledge, unlike sharing a piece of cake that diminishes when divided. Which of Scheler’s criteria for higher values does this illustrate?',
    choices: [
      'Relativity to sensory satisfaction',
      'Dependence on biological urges',
      'Short-term endurance',
      'Indivisibility (higher values are not diminished when shared)',
    ],
    correctIndex: 3,
    rationale:
        'According to Scheler, higher values are less divisible: material goods shrink when divided, whereas spiritual values like knowledge, love, and justice remain whole or even grow when shared.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_03',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Kohlberg’s Moral Development',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'A Grade 7 learner agrees to help a seatmate clean the desk only because the seatmate promised to lend him a colored pen afterward. Which stage of Kohlberg’s moral development is reflected?',
    choices: [
      'Stage 2: Instrumental-Relativist (Mutual Exchange) Orientation',
      'Stage 4: Law and Order Orientation',
      'Stage 5: Social Contract Orientation',
      'Stage 6: Universal Ethical Principles',
    ],
    correctIndex: 0,
    rationale:
        'Stage 2 (pre-conventional) is characterized by self-interest and quid-pro-quo reciprocity ("you scratch my back, I’ll scratch yours").',
  ),
  LptQuestion(
    id: 'mj_ve_exp_04',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Kohlberg’s Moral Development',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'When asked why students should not cheat, Ana says, "Because my parents and teachers will be disappointed in me," while Ben says, "Because if everyone broke exam rules, the whole grading system would collapse." How do their stages differ?',
    choices: [
      'Ana is at Stage 1; Ben is at Stage 2.',
      'Ana is at Stage 5; Ben is at Stage 6.',
      'Ana is at Stage 3 (Interpersonal Accord); Ben is at Stage 4 (Law and Order).',
      'Both are operating at the pre-conventional level.',
    ],
    correctIndex: 2,
    rationale:
        'Ana’s reasoning focuses on social approval and maintaining good relationships (Stage 3), whereas Ben emphasizes upholding rules to preserve social order (Stage 4)—both within the Conventional level.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_05',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Virtue Ethics (Aristotle)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In Aristotle’s Nicomachean Ethics, the virtue of courage is described as the Golden Mean between which two extremes?',
    choices: [
      'Stinginess and extravagance',
      'Humility and vanity',
      'Cowardice (deficiency) and rashness (excess)',
      'Apathy and anger',
    ],
    correctIndex: 2,
    rationale:
        'Aristotle defines moral virtue as a mean between a vice of deficiency and a vice of excess; courage lies between cowardice and reckless rashness.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_06',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Virtue Ethics (Thomas Aquinas)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In St. Thomas Aquinas’s Natural Law ethics, which cardinal virtue is called the "charioteer of the virtues" because it directs right reason in choosing the proper means to a good end?',
    choices: [
      'Prudence',
      'Temperance',
      'Fortitude',
      'Magnanimity',
    ],
    correctIndex: 0,
    rationale:
        'Aquinas identifies prudence (practical wisdom) as the guiding cardinal virtue that determines what is right in concrete situations, directing justice, fortitude, and temperance.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_07',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Kantian Deontology',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A student befriends a classmate solely to copy her homework and cuts off contact once the semester ends. Under Kant’s Humanity Formulation of the Categorical Imperative, why is this act morally wrong?',
    choices: [
      'It fails to maximize pleasure for the majority of the class.',
      'It violates local school customs rather than universal reason.',
      'It lacks emotional warmth and sympathy.',
      'It treats another rational person merely as a means to an end rather than as an end in herself.',
    ],
    correctIndex: 3,
    rationale:
        'Kant’s second formulation commands us never to treat humanity—whether in ourselves or others—merely as a means, but always at the same time as an end with intrinsic dignity.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_08',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Kantian Deontology',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Two shopkeepers charge fair prices: Shopkeeper A does so to protect his business reputation, while Shopkeeper B does so strictly out of respect for moral duty even when no one checks. From a Kantian perspective, whose action has true moral worth?',
    choices: [
      'Shopkeeper A, because prudent self-interest sustains the economy',
      'Both equally, since the observable outcomes are identical',
      'Shopkeeper B, because the action is done from duty (Good Will) rather than mere inclination',
      'Neither, because commercial transactions cannot be moral',
    ],
    correctIndex: 2,
    rationale:
        'For Kant, an act possesses genuine moral worth only when performed from duty (aus Pflicht) guided by a Good Will, not merely in accordance with duty for selfish advantage.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_09',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Utilitarianism',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A school administrator decides to allocate a limited scholarship fund to ten financially struggling students rather than giving the entire sum to one student for an overseas tour. Which ethical framework best justifies this decision?',
    choices: [
      'Utilitarianism (Greatest Happiness Principle)',
      'Ethical Egoism',
      'Moral Relativism',
      'Existential Nihilism',
    ],
    correctIndex: 0,
    rationale:
        'Utilitarianism (Bentham and Mill) evaluates actions by their consequences, favoring choices that produce the greatest overall good for the greatest number of people.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_10',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Sikolohiyang Pilipino',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In Virgilio Enriquez’s Sikolohiyang Pilipino value structure, what is identified as the core value representing "shared identity" or "shared inner self" between self and others?',
    choices: [
      'Hiya',
      'Pakikisama',
      'Kapwa',
      'Ningas-kugon',
    ],
    correctIndex: 2,
    rationale:
        'Enriquez placed Kapwa (shared identity—seeing the other not as separate from oneself) at the core of Filipino interpersonal values.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_11',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Filipino Values (Pakikipagkapwa)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A student refuses to join his barkada in bullying a transferee, yet kindly invites the transferee to join their study group. How does Sikolohiyang Pilipino interpret his refusal to conform?',
    choices: [
      'He rejected superficial pakikisama to uphold authentic pakikipagkapwa.',
      'He displayed colonial mentality by ignoring peer loyalty.',
      'He demonstrated lack of utang na loob toward his friends.',
      'He practiced amor propio at the expense of community harmony.',
    ],
    correctIndex: 0,
    rationale:
        'Enriquez distinguished pakikisama (surface-level conformity) from pakikipagkapwa (deep moral commitment to the dignity of every person). Standing against bullying affirms true kapwa.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_12',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Filipino Values (Loob & Hiya)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'How does indigenous Filipino psychology reinterpret "hiya" (as in "may hiya" or "walang hiya") compared to the narrow Western translation of "shame"?',
    choices: [
      'As chronic social anxiety that prevents public speaking',
      'As blind obedience to authority figures',
      'As passive avoidance of responsibility',
      'As a sense of propriety, dignity, and moral sensitivity toward others',
    ],
    correctIndex: 3,
    rationale:
        'In Sikolohiyang Pilipino, hiya reflects propriety and moral sensitivity (kagandahang-loob in action)—knowing how to act with respect for oneself and one’s kapwa.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_13',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Filipino Values (Bahala Na)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'After preparing thoroughly for the board exam, a graduate says "Bahala na" with calm resolve as she enters the testing room. Which interpretation best aligns with Filipino values scholarship?',
    choices: [
      'Reckless fatalism and refusal to plan',
      'Religious superstition that replaces effort',
      'Courageous determination and trust in the face of uncertainty after doing one’s part',
      'Indifference to the outcome of the examination',
    ],
    correctIndex: 2,
    rationale:
        'Scholars like Enriquez and Lagmay showed that "Bahala na" often functions as psychological resilience and determination to face risk rather than passive fatalism.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_14',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Human Dignity & Human Rights',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which characteristic of human rights states that they cannot be rightfully taken away, surrendered, or transferred because they are inherent to every human being?',
    choices: [
      'Inalienable',
      'Conditional',
      'Revocable',
      'Selective',
    ],
    correctIndex: 0,
    rationale:
        'Human rights are universal, indivisible, interdependent, and inalienable—rooted in inherent human dignity rather than granted as revocable privileges.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_15',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Human Rights in Education',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A public high school ensures that a learner with a mobility impairment is assigned to a ground-floor classroom with ramp access so she can attend classes equally. Which human rights principle is directly applied?',
    choices: [
      'Meritocratic exclusion',
      'Paternalistic segregation',
      'Cultural assimilation',
      'Reasonable accommodation and non-discrimination',
    ],
    correctIndex: 3,
    rationale:
        'Providing accessible facilities operationalizes the right to inclusive education through reasonable accommodation and equal dignity without discrimination.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_16',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Values Clarification',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'During a Values Clarification activity, a learner says she values environmental protection, yet she throws plastic wrappers on the school grounds whenever no one is looking. Which criterion of valuing is still missing?',
    choices: [
      'Choosing from alternatives',
      'Publicly affirming the belief in class',
      'Acting consistently and repeatedly on the chosen value',
      'Memorizing ecological laws',
    ],
    correctIndex: 2,
    rationale:
        'In Raths, Harmin, and Simon’s seven sub-processes, a genuine value must move beyond verbal affirmation into consistent, repeated action in daily life.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_17',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Moral Dilemma Pedagogy',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'You are designing an original moral dilemma case for Grade 10 Values Education to foster higher-order ethical reasoning. Which design feature is MOST essential?',
    choices: [
      'A realistic conflict between two competing moral values with open-ended probing questions',
      'An obvious right answer clearly labeled in the story’s title',
      'A list of school penalties attached to the wrong choice',
      'A fictional scenario completely detached from adolescent experience',
    ],
    correctIndex: 0,
    rationale:
        'Effective moral dilemmas present authentic tensions between legitimate values (e.g., loyalty vs. truth) and use Socratic probing rather than pre-packaged answers.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_18',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'GMRC and Values Education Act (RA 11476)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Under Republic Act No. 11476 (GMRC and Values Education Act), how is the subject institutionalized in the Philippine K to 12 Basic Education Curriculum?',
    choices: [
      'As an optional after-school club for elementary pupils only',
      'Replaced entirely by Araling Panlipunan across all grade levels',
      'Taught only in private sectarian schools',
      'As Good Manners and Right Conduct (GMRC) in Grades 1–6 and Values Education in Grades 7–10, integrated in Grades 11–12',
    ],
    correctIndex: 3,
    rationale:
        'RA 11476 institutionalized GMRC as a core subject in Grades 1–6 and Values Education in Grades 7–10, with values integration continuing in Senior High School.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_19',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'EsP / Values Education Pedagogy',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In teaching Edukasyon sa Pagpapakatao (EsP), a teacher guides learners through Understanding (Pag-unawa), Reflection (Pagninilay), Consultation (Pagsangguni), Decision-making (Pagpapasiya), and Action (Pagkilos). What is the ultimate pedagogical goal of this sequence?',
    choices: [
      'Rote recall of philosophical definitions for quarterly exams',
      'Holistic formation of moral judgment translated into responsible life action',
      'Uniform compliance without questioning',
      'Competition among students for the highest conduct grade',
    ],
    correctIndex: 1,
    rationale:
        'The EsP macro-skills sequence moves learners from cognitive understanding and personal reflection to prudent moral decision-making and concrete virtuous action.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_20',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Family Ethics',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which parenting style combines high warmth, open communication, and clear, reasonable expectations—consistently linked to strong moral internalization in adolescents?',
    choices: [
      'Authoritarian',
      'Permissive-indulgent',
      'Uninvolved / neglectful',
      'Authoritative',
    ],
    correctIndex: 3,
    rationale:
        'Baumrind’s authoritative parenting balances responsiveness (warmth and dialogue) with demandingness (clear, reasoned boundaries), nurturing self-discipline and empathy.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_21',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Community Ethics & Social Justice',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A Values Education teacher wants Grade 9 learners to propose a barangay project grounded in the principle of subsidiarity. Which student proposal best embodies this principle?',
    choices: [
      'Waiting passively for national agencies to clean a local creek',
      'Asking a foreign NGO to take over all barangay decisions permanently',
      'Writing an individual essay without consulting community members',
      'Empowering youth volunteers and barangay residents to co-lead a weekly creek cleanup with LGU tool support',
    ],
    correctIndex: 3,
    rationale:
        'Subsidiarity holds that social problems should be addressed at the most local, competent level possible, with higher institutions supporting rather than replacing local initiative.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_22',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Bioethics',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Before a surgical procedure, a physician clearly explains the diagnosis, risks, benefits, and alternatives so an adult patient can freely decide whether to consent. Which bioethical principle is primarily upheld?',
    choices: [
      'Autonomy',
      'Paternalism',
      'Retributive justice',
      'Utilitarian triage',
    ],
    correctIndex: 0,
    rationale:
        'Respect for autonomy recognizes a competent patient’s right to self-determination through free and informed consent.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_23',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Bioethics (Principle of Double Effect)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'In palliative care, administering pain-relieving morphine to a terminally ill patient may foreseeably hasten death as an unintended side effect. Under the Principle of Double Effect, when is this act considered ethically permissible?',
    choices: [
      'Whenever the physician intends death as the quickest way to stop pain',
      'When the act itself is morally good/neutral, only pain relief is intended, the bad effect is not the means to the good, and a proportionate reason exists',
      'Only if the patient’s family signs away all legal rights',
      'Never, because any foreseeable negative side effect makes an act immoral',
    ],
    correctIndex: 1,
    rationale:
        'The Principle of Double Effect permits an action with two effects when the act is good/indifferent, the good effect is intended (not the bad), the bad is not the means to the good, and there is a proportionately grave reason.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_24',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Environmental Ethics',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'An environmental advocate argues that a mangrove forest should be protected not merely for human fisheries, but because the entire ecosystem has intrinsic value and interdependence. Which environmental ethic is expressed?',
    choices: [
      'Strict anthropocentrism',
      'Consumer materialism',
      'Technological determinism',
      'Ecocentrism',
    ],
    correctIndex: 3,
    rationale:
        'Ecocentrism assigns intrinsic moral value to whole ecosystems—both living organisms and their abiotic habitats—beyond their utilitarian value to humans.',
  ),
  LptQuestion(
    id: 'mj_ve_exp_25',
    subject: LptSubject.specialization,
    subCategory: 'Values Education Major',
    majorTag: 'Values Education',
    topic: 'Values Integration & Service-Learning',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'To evaluate whether a semester-long school-community ecological service-learning project genuinely deepened learners’ stewardship values, which culminating assessment design is MOST authentic?',
    choices: [
      'A 50-item multiple-choice test on waste segregation laws alone',
      'Counting only the total weight of plastic bottles collected per section',
      'A reflective portfolio combining field logs, community partner feedback, ethical reflection essays, and a sustained home-action plan',
      'Awarding bonus grades to students who donate money instead of participating',
    ],
    correctIndex: 2,
    rationale:
        'Authentic values assessment triangulates action, community impact, and deep personal reflection to verify internalization rather than superficial compliance.',
  ),

  // =========================================================================
  // MAPEH MAJOR (25 items: mj_mp_exp_01 .. mj_mp_exp_25)
  // =========================================================================
  LptQuestion(
    id: 'mj_mp_exp_01',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Music Theory (Tempo)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which Italian tempo marking instructs musicians to perform a piece at a moderate "walking pace"?',
    choices: [
      'Presto',
      'Largo',
      'Andante',
      'Vivace',
    ],
    correctIndex: 2,
    rationale:
        'Andante literally means "going" or at a walking pace (roughly 76–108 BPM), whereas Largo is very slow and Presto/Vivace are fast.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_02',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Music Theory (Dynamics)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In a choral score, what does the dynamic marking "crescendo" (or a hairpin opening to the right) tell the singers to do?',
    choices: [
      'Gradually increase in loudness',
      'Gradually slow down the tempo',
      'Sing abruptly very soft',
      'Hold the note longer than its written value',
    ],
    correctIndex: 0,
    rationale:
        'Crescendo directs performers to gradually grow louder; its opposite is decrescendo or diminuendo (gradually softer).',
  ),
  LptQuestion(
    id: 'mj_mp_exp_03',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Music Theory (Time Signatures)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'How does a 6/8 time signature differ metrically from a 3/4 time signature even though both contain six eighth notes per measure?',
    choices: [
      '6/8 is compound duple (two dotted-quarter beats divided into threes), while 3/4 is simple triple (three quarter beats divided into twos).',
      '6/8 always has a slower tempo than 3/4.',
      '3/4 cannot contain eighth notes, while 6/8 can.',
      '6/8 is played strictly without accents on beat one.',
    ],
    correctIndex: 0,
    rationale:
        'In 6/8, eighth notes group as (1-2-3, 4-5-6) giving two main beats (compound duple); in 3/4, they group as (1-and, 2-and, 3-and) giving three main beats (simple triple).',
  ),
  LptQuestion(
    id: 'mj_mp_exp_04',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Music Theory (Scales & Key Signatures)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A song is written in the key of G major (one sharp: F#). What is its relative minor key that shares the exact same key signature?',
    choices: [
      'A minor',
      'D minor',
      'E minor',
      'B minor',
    ],
    correctIndex: 2,
    rationale:
        'The relative minor starts on the sixth scale degree (or three half steps below) of the major key: three semitones below G is E, so E minor shares one sharp (F#).',
  ),
  LptQuestion(
    id: 'mj_mp_exp_05',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Philippine Rondalla',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In a traditional Philippine Rondalla ensemble, which pear-shaped 14-stringed instrument typically carries the main melody?',
    choices: [
      'Bajo de uñas',
      'Bandurria',
      'Octavina',
      'Guitar',
    ],
    correctIndex: 1,
    rationale:
        'The soprano bandurria plays the primary melody and rapid tremolo passages in a Rondalla, while the laud and octavina provide counter-melody and harmony, and the bajo de uñas provides the bass line.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_06',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Western Music Periods',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Which musical texture and structural hallmark best distinguishes Classical period symphonies (e.g., Mozart, Haydn) from Baroque orchestral works (e.g., Bach)?',
    choices: [
      'Dense, continuous polyphony with basso continuo harpsichord accompaniment',
      'Exclusive use of monophonic Gregorian chant without instruments',
      'Twelve-tone serialism and atonal clusters',
      'Clear homophonic texture with balanced symmetrical phrases and sonata-allegro form',
    ],
    correctIndex: 3,
    rationale:
        'Classical music favored clarity, singable melodies with chordal accompaniment (homophony), symmetrical phrasing, and sonata-allegro structure, moving away from Baroque basso continuo polyphony.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_07',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Music Composition & Rhythm',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A MAPEH teacher asks students to compose a 1-measure rhythmic ostinato in 4/4 time using a mix of notes and rests. Which student composition is rhythmically complete and accurate?',
    choices: [
      'Quarter note + two eighth notes + half note + quarter rest',
      'Half note + two eighth notes + quarter rest',
      'Quarter note + two eighth notes + quarter rest + quarter note',
      'Dotted half note + half note',
    ],
    correctIndex: 2,
    rationale:
        'In 4/4 time, each measure totals 4 quarter-note beats: 1 (quarter) + 1 (two eighths) + 1 (quarter rest) + 1 (quarter) = 4 beats.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_08',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Elements of Visual Art',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In visual arts, which element refers to the relative lightness or darkness of a color, altered by adding white (tint) or black (shade)?',
    choices: [
      'Texture',
      'Value',
      'Form',
      'Space',
    ],
    correctIndex: 1,
    rationale:
        'Value describes the lightness or darkness of a hue and is essential for creating depth, volume, and contrast in drawings and paintings.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_09',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Principles of Design',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A graphic designer places a single bright crimson flower against a muted grayscale background so the viewer’s eye goes straight to it. Which principle of design is primarily demonstrated?',
    choices: [
      'Symmetrical balance',
      'Repetition',
      'Proportion',
      'Emphasis (Focal Point)',
    ],
    correctIndex: 3,
    rationale:
        'Using stark color contrast isolates the flower and establishes a dominant focal point, which is the principle of emphasis.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_10',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Philippine National Artists',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which Philippine National Artist for Visual Arts is celebrated for his mastery of sunlit rural Philippine landscapes and "backlighting" technique, as seen in "Planting Rice" and "Fruit Gatherer"?',
    choices: [
      'Vicente Manansala',
      'Guillermo Tolentino',
      'Fernando Amorsolo',
      'Benedicto Cabrera (BenCab)',
    ],
    correctIndex: 2,
    rationale:
        'Fernando Amorsolo, the first Philippine National Artist (1972), is renowned for his luminous backlighting depicting idyllic rural Filipino life.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_11',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Western Art History',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Which 19th-century art movement—led by Claude Monet and Pierre-Auguste Renoir—emphasized painting outdoors (en plein air) with loose brushstrokes to capture fleeting effects of natural light?',
    choices: [
      'Impressionism',
      'Surrealism',
      'Neoclassicism',
      'Cubism',
    ],
    correctIndex: 0,
    rationale:
        'Impressionist painters broke from studio academic realism by painting en plein air with visible, broken dabs of color to capture shifting light and atmosphere.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_12',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Color Theory',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A stage designer wants maximum visual contrast between a dancer’s royal blue costume and the stage backdrop using a complementary color scheme. Which backdrop color should be chosen?',
    choices: [
      'Violet',
      'Green',
      'Orange',
      'Indigo',
    ],
    correctIndex: 2,
    rationale:
        'Complementary colors sit directly opposite each other on the traditional RYB color wheel: blue and orange form a high-contrast complementary pair.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_13',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Visual Composition & Design',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'You are guiding Grade 10 learners to design a school anti-bullying campaign poster that communicates clearly from 5 meters away. Which layout strategy is MOST effective?',
    choices: [
      'Establishing clear visual hierarchy with a bold headline, one compelling central visual, generous negative space, and high text-background contrast',
      'Filling every square inch with six different decorative fonts and long paragraphs',
      'Using pale yellow text on a white background for a soft mood',
      'Placing all details in small centered text at the bottom edge',
    ],
    correctIndex: 0,
    rationale:
        'Effective poster design relies on visual hierarchy, strong figure-ground contrast, concise typography, and purposeful negative space for immediate readability.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_14',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Anatomy & Kinesiology',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'During the upward (concentric) phase of a bicep curl when the elbow flexes, how do the biceps brachii and triceps brachii function?',
    choices: [
      'Biceps brachii is the antagonist; triceps brachii is the agonist.',
      'Biceps brachii is the agonist (prime mover); triceps brachii is the antagonist.',
      'Both muscles act simultaneously as prime flexors.',
      'Neither muscle crosses the elbow joint.',
    ],
    correctIndex: 1,
    rationale:
        'In elbow flexion, the biceps brachii contracts concentrically as the agonist (prime mover) while the opposing triceps brachii relaxes/lengthens as the antagonist.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_15',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Exercise Physiology (Target Heart Rate)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Using the standard maximum heart rate estimate (MHR = 220 − age), what is the moderate-to-vigorous target heart rate range (60% to 80% of MHR) for a 20-year-old athlete?',
    choices: [
      '100 to 120 bpm',
      '140 to 180 bpm',
      '160 to 200 bpm',
      '120 to 160 bpm',
    ],
    correctIndex: 3,
    rationale:
        'MHR = 220 − 20 = 200 bpm. 60% of 200 = 120 bpm and 80% of 200 = 160 bpm, giving a target zone of 120–160 bpm.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_16',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Philippine Folk Dances',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Who is honored as the "Mother of Philippine Folk Dance" and National Artist for Dance for her pioneering fieldwork documenting traditional dances across the archipelago?',
    choices: [
      'Lisa Macuja-Elizalde',
      'Alice Reyes',
      'Francisca Reyes-Aquino',
      'Leonor Orosa-Goquingco',
    ],
    correctIndex: 2,
    rationale:
        'Francisca Reyes-Aquino systematically researched, notated, and preserved Philippine folk dances and was named National Artist for Dance in 1973.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_17',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Sports Rules & Officiating (Volleyball)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Under official FIVB volleyball rules, which action is ILLEGAL for the designated Libero player during a rally?',
    choices: [
      'Replacing a back-row player without counting as a regular substitution',
      'Wearing a contrasting jersey color from teammates',
      'Completing an attack hit from anywhere on the court when the ball is entirely above the top of the net',
      'Digging a hard-driven spike from the back zone',
    ],
    correctIndex: 2,
    rationale:
        'The Libero is a defensive specialist restricted to the back row and may not complete an attack hit from anywhere if the ball is entirely higher than the top of the net, nor block or attempt to block.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_18',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Physical Fitness Testing',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In the DepEd Physical Fitness Test (PFT), which health-related fitness component is specifically measured by the Sit-and-Reach test?',
    choices: [
      'Muscular power',
      'Cardiorespiratory endurance',
      'Flexibility of the lower back and hamstrings',
      'Agility and reaction time',
    ],
    correctIndex: 2,
    rationale:
        'The Sit-and-Reach test assesses lower-back and hamstring flexibility, one of the five core health-related fitness components.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_19',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Inclusive PE Program Design',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'You are designing a 30-minute aerobic circuit for a Grade 9 PE class that includes both varsity athletes and sedentary beginners. Which design best upholds safety and the Principle of Individuality?',
    choices: [
      'Requiring every learner to complete the exact same sprint count at maximum intensity',
      'Setting tiered station options (low-, moderate-, and high-impact progressions) with self-monitored Rate of Perceived Exertion and proper warm-up/cool-down',
      'Excusing beginners from all movement while athletes exercise',
      'Skipping warm-up to maximize high-intensity drill time',
    ],
    correctIndex: 1,
    rationale:
        'Differentiated intensity tiers paired with warm-up, cool-down, and self-paced exertion monitoring respect individual fitness levels while keeping all learners safely engaged.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_20',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Nutrition (Pinggang Pinoy)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'According to the FNRI-DOST "Pinggang Pinoy" food guide for adolescents, which food group should occupy approximately HALF of the plate at each meal?',
    choices: [
      'Grow foods (meat, fish, eggs)',
      'Fats, oils, and sweets',
      'Go foods (rice and bread) alone',
      'Glow foods (vegetables and fruits)',
    ],
    correctIndex: 3,
    rationale:
        'Pinggang Pinoy recommends filling half the plate with Glow foods (more vegetables than fruits), one-third with Go foods (energy-giving grains/root crops), and one-sixth with Grow foods (protein).',
  ),
  LptQuestion(
    id: 'mj_mp_exp_21',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'First Aid & Emergency Response',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A student accidentally splashes boiling water on her forearm during a school activity, causing redness and mild blistering (minor second-degree burn). What is the safest immediate first-aid step?',
    choices: [
      'Pop the blisters immediately and apply toothpaste or butter',
      'Pack direct ice cubes tightly onto the burn',
      'Cool the burn under cool (not icy) running water for 10–20 minutes and cover loosely with a sterile, non-stick dressing',
      'Scrub the skin vigorously with alcohol',
    ],
    correctIndex: 2,
    rationale:
        'Cool running water dissipates heat and limits tissue damage; ice, toothpaste, butter, or popping blisters increases tissue injury and infection risk.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_22',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Communicable Diseases',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Why does the Department of Health’s Enhanced 4S Strategy against dengue emphasize "Search and Destroy" of stagnant clear water containers rather than fogging alone?',
    choices: [
      'Fogging kills only adult mosquitoes temporarily, whereas eliminating breeding sites breaks the Aedes aegypti larval life cycle.',
      'Aedes aegypti mosquitoes breed exclusively in polluted river mud.',
      'Dengue is transmitted through contaminated drinking water rather than mosquitoes.',
      'Fogging is effective only during midnight hours.',
    ],
    correctIndex: 0,
    rationale:
        'Aedes aegypti breeds in clean, stagnant water (flower vases, tires, roof gutters); destroying breeding habitats prevents larvae from maturing into biting vectors, whereas fogging only targets adult mosquitoes briefly.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_23',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Non-Communicable Diseases',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A 45-year-old teacher has a family history of hypertension, consumes high-sodium processed meals daily, and gets less than 30 minutes of weekly physical activity. Which intervention targets her MODIFIABLE risk factors?',
    choices: [
      'Adopting a low-sodium DASH-style diet and at least 150 minutes of moderate aerobic activity per week',
      'Attempting to alter her genetic family history',
      'Ignoring blood pressure readings until symptoms appear',
      'Eliminating all water intake to lower blood volume',
    ],
    correctIndex: 0,
    rationale:
        'While age and family history are non-modifiable, dietary sodium reduction and regular aerobic exercise are evidence-based modifiable lifestyle interventions for controlling hypertension.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_24',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Mental & Community Health',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'In promoting adolescent mental health under the Philippine Mental Health Act (RA 11036), which school-wide practice best reflects evidence-based psychosocial support?',
    choices: [
      'Publicly announcing students who visit the guidance office to deter absenteeism',
      'Integrating mental health literacy, destigmatizing help-seeking, and establishing confidential referral pathways to trained counselors',
      'Telling stressed learners to simply suppress their emotions during exams',
      'Replacing all guidance services with punitive disciplinary memos',
    ],
    correctIndex: 1,
    rationale:
        'RA 11036 mandates rights-based, non-stigmatizing mental health education, early identification, and accessible confidential psychosocial support in educational institutions.',
  ),
  LptQuestion(
    id: 'mj_mp_exp_25',
    subject: LptSubject.specialization,
    subCategory: 'MAPEH Major',
    majorTag: 'MAPEH',
    topic: 'Consumer Health',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'An online advertisement sells an unregistered herbal tonic claiming it "miraculously cures cancer, diabetes, and asthma in 3 days with secret ingredients." How should a health-literate consumer evaluate this product?',
    choices: [
      'Purchase it immediately because celebrity testimonials appear in the comments',
      'Mix it with prescribed maintenance medicine without telling a doctor',
      'Share the advertisement with elderly relatives as a low-cost alternative',
      'Recognize classic hallmarks of medical quackery—unverified miracle cure-all claims and lack of FDA registration—and avoid it',
    ],
    correctIndex: 3,
    rationale:
        'Promises of instant "miracle" cures for multiple unrelated diseases, secret formulas, and absence of FDA verification are textbook indicators of health fraud/quackery.',
  ),

  // =========================================================================
  // TLE / TVTEd MAJOR (25 items: mj_tl_exp_01 .. mj_tl_exp_25)
  // =========================================================================
  LptQuestion(
    id: 'mj_tl_exp_01',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Food Safety & HACCP',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In food safety and HACCP protocols, what is the "Temperature Danger Zone" where pathogenic bacteria multiply most rapidly in potentially hazardous foods?',
    choices: [
      '-18°C to 0°C (0°F to 32°F)',
      '4°C to 60°C (40°F to 140°F)',
      '65°C to 100°C (149°F to 212°F)',
      '100°C to 120°C (212°F to 248°F)',
    ],
    correctIndex: 1,
    rationale:
        'Bacteria grow rapidly between 4°C and 60°C (40°F–140°F). Cold foods must be kept at or below 4°C, and hot foods held at or above 60°C.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_02',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Baking & Culinary Principles',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A culinary student substitutes baking soda for double-acting baking powder in a plain vanilla cake recipe that contains no acidic ingredient (like buttermilk or vinegar). What is the most likely result?',
    choices: [
      'A taller, fluffier cake with bright citrus flavor',
      'Faster caramelization without affecting texture',
      'Complete conversion of starch into yeast',
      'Poor leavening rise and an unpleasant soapy or metallic aftertaste',
    ],
    correctIndex: 3,
    rationale:
        'Baking soda (sodium bicarbonate) requires an acid to react and release carbon dioxide; without an acid, leavening is weak and unreacted soda leaves a bitter, soapy taste.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_03',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Sewing & Pattern Drafting',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'When laying out a commercial dress pattern on woven cotton fabric prior to cutting, how should the straight-grain arrow on the pattern piece be aligned?',
    choices: [
      'Diagonally at a random angle to save fabric scraps',
      'Parallel to the fabric’s selvage (lengthwise grain)',
      'Perpendicular to the pattern’s fold line only',
      'Across the frayed cut edge without measuring',
    ],
    correctIndex: 1,
    rationale:
        'Aligning the grainline arrow parallel to the selvage (warp/lengthwise grain) ensures the finished garment hangs properly and resists twisting after laundering.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_04',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Caregiving & Body Mechanics',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which body-mechanics practice protects a caregiver’s spine when lifting a heavy supply box or assisting a patient transfer?',
    choices: [
      'Bending at the waist with straight knees and twisting the torso',
      'Holding the load as far away from the body as possible',
      'Keeping a wide base of support, bending the knees, keeping the back straight, and lifting with the leg muscles',
      'Locking the ankles together and jerking the load upward quickly',
    ],
    correctIndex: 2,
    rationale:
        'Proper ergonomics relies on the strong leg muscles, a wide stance, close load proximity, and a neutral spine—avoiding waist bending and spinal twisting.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_05',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Culinary Menu Planning',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A Home Economics teacher tasks learners with designing a 5-day school canteen snack menu compliant with DepEd Order No. 13, s. 2017 (Healthy Food and Beverage Choices in Schools). Which menu set best meets the "Green" category standard?',
    choices: [
      'Boiled camote/saba banana, fresh fruit cups, whole-grain arroz caldo, and safe drinking water',
      'Sugar-sweetened iced tea, deep-fried cheese sticks, and frosted donuts',
      'Energy drinks, instant noodles, and salted potato chips',
      'Carbonated soda, hotdogs on sticks, and candy bars',
    ],
    correctIndex: 0,
    rationale:
        'DepEd’s "Green" category prioritizes nutrient-dense, minimally processed local foods (root crops, fruits, vegetables, whole grains) and clean water over high-sugar, high-sodium, or ultra-processed items.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_06',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Crop Production (Plant Nutrition)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In a complete fertilizer labeled 14-14-14 (N-P-K), which primary macronutrient is chiefly responsible for vigorous green leafy and vegetative growth in crops like pechay and lettuce?',
    choices: [
      'Nitrogen (N)',
      'Phosphorus (P)',
      'Potassium (K)',
      'Calcium (Ca)',
    ],
    correctIndex: 0,
    rationale:
        'Nitrogen (N) drives chlorophyll synthesis and lush leafy growth; Phosphorus (P) supports root and flower development; Potassium (K) strengthens overall vigor and fruit quality.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_07',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Organic Farming & IPM',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In Integrated Pest Management (IPM) for sustainable vegetable farming, how are synthetic chemical pesticides positioned?',
    choices: [
      'Applied daily on a fixed calendar schedule regardless of pest presence',
      'Used as the very first line of defense before inspecting crops',
      'Reserved as a targeted last resort only when cultural, mechanical, and biological controls cannot keep pests below economic injury levels',
      'Mixed at double the label concentration to guarantee eradication',
    ],
    correctIndex: 2,
    rationale:
        'IPM prioritizes prevention, monitoring, crop rotation, physical barriers, and beneficial predators, resorting to selective chemical treatments only when pest thresholds are exceeded.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_08',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Aquaculture Management',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Early one morning, a fishpond manager observes tilapia gasping at the water surface ("piping") after several cloudy days in a heavily stocked pond. What is the primary cause and immediate corrective action?',
    choices: [
      'Excessive dissolved oxygen; turn off all water inlets',
      'Critically low dissolved oxygen due to nighttime algal/fish respiration; start mechanical aeration or fresh water exchange immediately',
      'Over-salinity; add agricultural lime immediately',
      'Excessive sunlight; cover the entire pond with black plastic',
    ],
    correctIndex: 1,
    rationale:
        'At dawn—especially after cloudy days with reduced photosynthesis—phytoplankton and fish respiration deplete dissolved oxygen, causing surface gasping that requires urgent aeration or water exchange.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_09',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Animal Husbandry (Poultry)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'While inspecting day-old broiler chicks in a brooder house, you notice the chicks are tightly huddled directly beneath the heat lamp and chirping loudly. What does this behavior indicate?',
    choices: [
      'The brooder temperature is too hot and needs more ventilation.',
      'The chicks are evenly comfortable and well-distributed.',
      'There is a strong draft pushing them toward the far walls.',
      'The brooder temperature is too cold and the heat source should be increased or lowered safely.',
    ],
    correctIndex: 3,
    rationale:
        'Huddling tightly under the heat source indicates chilling; evenly spread chicks signal ideal temperature, while crowding along the outer walls indicates overheating.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_10',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Basic Electricity & Wiring Safety',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Why are household lighting fixtures and convenience outlets wired in PARALLEL rather than in series?',
    choices: [
      'Parallel circuits reduce the voltage to each appliance by half.',
      'In a parallel circuit, each load receives full line voltage and continues working independently even if one bulb burns out or is switched off.',
      'Parallel wiring requires no circuit breaker or grounding conductor.',
      'Series circuits cannot conduct alternating current.',
    ],
    correctIndex: 1,
    rationale:
        'Parallel connections supply uniform rated voltage across each branch and allow independent switching so a single failed lamp does not shut off the rest of the circuit.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_11',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Carpentry & Lumber Estimation',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Using the standard lumber formula (Board Feet = [Thickness in inches × Width in inches × Length in feet] ÷ 12), how many board feet are in 5 pieces of 2" × 6" × 12\' lumber?',
    choices: [
      '12 board feet',
      '36 board feet',
      '60 board feet',
      '72 board feet',
    ],
    correctIndex: 2,
    rationale:
        'One piece = (2 × 6 × 12) ÷ 12 = 12 board feet. For 5 pieces: 5 × 12 = 60 board feet.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_12',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Plumbing Systems',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'What is the primary sanitary function of the U-shaped P-trap installed beneath a kitchen sink or lavatory drain?',
    choices: [
      'To increase hot-water pressure in the faucet',
      'To filter drinking water before it reaches the tap',
      'To connect electrical grounding wires to the pipe',
      'To hold a water seal that blocks foul and hazardous sewer gases from entering the room',
    ],
    correctIndex: 3,
    rationale:
        'The P-trap retains a small standing barrier of water (water seal) after each use, preventing sewer odors and methane gas from backing up into indoor spaces.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_13',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Masonry & Concrete',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In standard Philippine masonry practice, what is the proportion of cement, sand, and gravel in a Class A concrete mix used for slabs, beams, and columns?',
    choices: [
      '1 : 1 : 2',
      '1 : 2 : 4',
      '1 : 3 : 6',
      '1 : 4 : 8',
    ],
    correctIndex: 1,
    rationale:
        'Class A structural concrete uses a 1:2:4 ratio (1 part Portland cement, 2 parts clean sand, 4 parts coarse gravel/crushed stone).',
  ),
  LptQuestion(
    id: 'mj_tl_exp_14',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Technical Drafting',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In an orthographic multiview drawing, a drafter draws evenly spaced short dashes across the front view of a machined block. What feature do these lines represent?',
    choices: [
      'Visible outer edges of the block',
      'The center axis of a symmetrical cylinder',
      'Dimension arrows showing total length',
      'Internal edges or holes that are hidden from direct sight in that view',
    ],
    correctIndex: 3,
    rationale:
        'In the Alphabet of Lines, short uniform dashed lines are hidden lines depicting surfaces, edges, or cavities concealed behind the visible face.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_15',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'ICT (Computer Hardware)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Why should a computer systems servicing technician wear an anti-static wrist strap grounded to the chassis before handling a motherboard or RAM module?',
    choices: [
      'To boost the processor’s clock speed during installation',
      'To prevent electrostatic discharge (ESD) from damaging sensitive microchip circuits',
      'To protect against high-voltage AC power while the PC is plugged in',
      'To keep screws magnetized on the workbench',
    ],
    correctIndex: 1,
    rationale:
        'Even an imperceptible static shock from a technician’s body can destroy delicate semiconductor components; a grounded anti-static wrist strap safely dissipates static charge.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_16',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'ICT (Computer Networking)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'When crimping a standard UTP Ethernet cable to connect a desktop computer to a network switch in a school ICT lab, which wiring configuration is used?',
    choices: [
      'Straight-through cable (T568B on both ends, or T568A on both ends)',
      'Rollover console cable',
      'Coaxial RG-6 termination',
      'Random wire pairing as long as all eight pins touch',
    ],
    correctIndex: 0,
    rationale:
        'Connecting unlike devices (such as a PC to a switch) uses a straight-through Ethernet cable with identical pinouts (usually T568B–T568B) on both RJ-45 connectors.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_17',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'ICT (Spreadsheets)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'In a spreadsheet inventory sheet, cell `\$B\$1` holds a fixed 12% VAT rate, while column A lists item prices (`A2:A20`). If you enter `=A2*\$B\$1` in cell `C2` and drag-fill down to `C20`, what happens?',
    choices: [
      'Both `A2` and `\$B\$1` shift downward to `A3*B2`, causing wrong calculations.',
      '`A2` updates relatively (`A3`, `A4`, …) while `\$B\$1` stays locked on the fixed VAT rate cell.',
      'The formula produces a `#DIV/0!` error in every row.',
      'Excel converts the numbers into text strings.',
    ],
    correctIndex: 1,
    rationale:
        'The dollar signs in `\$B\$1` create an absolute cell reference that stays fixed during autofill, while `A2` remains a relative reference that increments row by row.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_18',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'ICT (Digital Productivity Design)',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A student cooperative wants a single-sheet spreadsheet dashboard that automatically flags any school-supply item whose stock falls below 10 units and totals revenue only for "Paid" orders. Which combination of spreadsheet features should you design?',
    choices: [
      'Conditional Formatting (`< 10`) for low-stock alerts paired with `SUMIF` for summing "Paid" orders',
      'Manual font coloring and hand-typing sums into a calculator',
      'Merging all cells into one paragraph and using Spell Check',
      'Converting the table into a static JPEG image',
    ],
    correctIndex: 0,
    rationale:
        'Conditional Formatting dynamically highlights threshold alerts (`< 10`), while `SUMIF` accurately aggregates totals based on a specified criterion ("Paid").',
  ),
  LptQuestion(
    id: 'mj_tl_exp_19',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Entrepreneurship (Business Planning)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In conducting a SWOT analysis for a proposed student-run milk tea kiosk, a newly opened competing milk tea chain across the street is classified as a:',
    choices: [
      'Strength (internal positive)',
      'Weakness (internal negative)',
      'Opportunity (external positive)',
      'Threat (external negative)',
    ],
    correctIndex: 3,
    rationale:
        'Strengths and Weaknesses are internal factors within the business’s control, whereas Opportunities and Threats are external market forces—making a new competitor a Threat.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_20',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Entrepreneurship (Break-Even Analysis)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A student handicraft enterprise has monthly fixed costs of ₱6,000. Each tote bag sells for ₱150 and has a variable material/labor cost of ₱90. How many tote bags must be sold per month to break even?',
    choices: [
      '40 bags',
      '67 bags',
      '100 bags',
      '150 bags',
    ],
    correctIndex: 2,
    rationale:
        'Contribution margin per unit = ₱150 − ₱90 = ₱60. Break-even point = Fixed Costs ÷ Contribution Margin = ₱6,000 ÷ ₱60 = 100 tote bags.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_21',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Entrepreneurship (Marketing 4Ps)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A local organic jam producer has an acclaimed product and fair pricing, yet sales remain sluggish because buyers outside her town have no convenient way to purchase it. Which element of the Marketing Mix (4Ps) most urgently needs strategic improvement?',
    choices: [
      'Product',
      'Price',
      'Place (Distribution)',
      'Packaging weight',
    ],
    correctIndex: 2,
    rationale:
        'Place covers distribution channels, retail availability, and logistics—expanding to local groceries, pasalubong centers, or online delivery directly resolves accessibility bottlenecks.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_22',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Entrepreneurship (Venture Design)',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Your TVL students want to launch a sustainable school-based enterprise using discarded tarpaulins from local events. Which business concept best integrates value creation, market viability, and circular economy principles?',
    choices: [
      'Storing the tarpaulins indefinitely in a rented warehouse',
      'Upcycling cleaned tarpaulins into durable, water-resistant laptop sleeves and tool pouches marketed to students and commuters with transparent unit costing',
      'Selling uncut dirty tarpaulins at the same price as brand-new canvas',
      'Burning the tarpaulins to clear campus space',
    ],
    correctIndex: 1,
    rationale:
        'Upcycling waste into functional, high-demand water-resistant goods backed by sound costing creates genuine customer value while reducing landfill waste.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_23',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'TESDA Competency-Based Training (CBT)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In TESDA’s Competency-Based Training (CBT) delivery framework, how is a trainee’s mastery of a unit of competency reported after assessment?',
    choices: [
      'Norm-referenced percentile rank against classmates',
      'Criterion-referenced rating of either "Competent" (C) or "Not Yet Competent" (NYC) against industry Training Regulations',
      'A letter grade from A to F based on attendance alone',
      'A curved score adjusted so half the class passes',
    ],
    correctIndex: 1,
    rationale:
        'CBT is strictly criterion-referenced: trainees are assessed against industry standards in the Training Regulations and rated Competent or Not Yet Competent (with opportunities for reassessment).',
  ),
  LptQuestion(
    id: 'mj_tl_exp_24',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'TESDA NC II & Training Regulations',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A Senior High School TVL learner passes all three Core Competencies of Bread and Pastry Production NC II except Cake Decoration during the TESDA National Assessment. What credential is the candidate entitled to receive?',
    choices: [
      'Automatic Full National Certificate (NC II) despite the missed core unit',
      'Permanent disqualification from future TESDA assessments',
      'National Certificate Level IV (NC IV)',
      'Certificate of Competency (COC) for the specific core units passed, with eligibility for reassessment on the remaining unit',
    ],
    correctIndex: 3,
    rationale:
        'Under TESDA rules, a full NC is awarded only when all required units of competency are demonstrated; a Certificate of Competency (COC) recognizes mastery of individual clusters/units passed.',
  ),
  LptQuestion(
    id: 'mj_tl_exp_25',
    subject: LptSubject.specialization,
    subCategory: 'TLE / TVTEd Major',
    majorTag: 'TLE / TVTEd',
    topic: 'Occupational Health & Safety (OHS)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'According to the OHS Hierarchy of Controls, a woodworking laboratory suffers from excessive fine sawdust around a table saw. Which control measure is MOST effective at the source before relying solely on dust masks (PPE)?',
    choices: [
      'Posting a warning sign telling students to hold their breath',
      'Installing a local exhaust dust-collection system attached directly to the saw (Engineering Control)',
      'Shortening shop periods without changing equipment',
      'Issuing cloth handkerchiefs to learners',
    ],
    correctIndex: 1,
    rationale:
        'In the Hierarchy of Controls (Elimination → Substitution → Engineering Controls → Administrative Controls → PPE), engineering controls like local exhaust ventilation remove the hazard at the source and are far more reliable than PPE alone.',
  ),
];
