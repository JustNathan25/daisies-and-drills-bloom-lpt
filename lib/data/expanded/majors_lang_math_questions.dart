import '../../models/bloom_models.dart';

/// 75 PRC LET Secondary Specialization (Majorship) questions:
/// - 25 English Major (`mj_en_exp_01` .. `mj_en_exp_25`)
/// - 25 Filipino Major (`mj_fi_exp_01` .. `mj_fi_exp_25`)
/// - 25 Mathematics Major (`mj_ma_exp_01` .. `mj_ma_exp_25`)
const List<LptQuestion> majorsLangMathQuestions = [
  // =========================================================================
  // 1. ENGLISH MAJOR (25 items: mj_en_exp_01 .. mj_en_exp_25)
  // =========================================================================
  LptQuestion(
    id: 'mj_en_exp_01',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Phonetics & Phonology',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which English consonant phoneme is classified as a voiceless labiodental fricative?',
    choices: [
      '/θ/',
      '/v/',
      '/f/',
      '/p/',
    ],
    correctIndex: 2,
    rationale:
        '/f/ is articulated by bringing the lower lip against the upper teeth (labiodental), forcing air through a narrow constriction (fricative), without vocal fold vibration (voiceless). /v/ is voiced, /θ/ is dental, and /p/ is a bilabial stop.',
  ),
  LptQuestion(
    id: 'mj_en_exp_02',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Phonetics & Phonology',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'A student pronounces "CONduct" (noun) and "conDUCT" (verb) to show their difference in grammatical category. Which suprasegmental feature is being demonstrated?',
    choices: [
      'Word stress',
      'Pitch contour',
      'Juncture',
      'Vowel length',
    ],
    correctIndex: 0,
    rationale:
        'English uses phonemic word stress to distinguish certain noun-verb homographs (initial stress for the noun CONduct, second-syllable stress for the verb conDUCT).',
  ),
  LptQuestion(
    id: 'mj_en_exp_03',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Morphology',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Which pair of bound morphemes consists EXCLUSIVELY of inflectional suffixes in English?',
    choices: [
      '-ment and -ize',
      '-ness and -s (plural)',
      're- and -ing (progressive)',
      '-ed (past tense) and -er (comparative)',
    ],
    correctIndex: 3,
    rationale:
        'English has only eight inflectional morphemes, all suffixes, including past tense -ed and comparative -er. They express grammatical relations without changing the word’s part of speech, unlike derivational affixes (-ment, -ize, -ness, re-).',
  ),
  LptQuestion(
    id: 'mj_en_exp_04',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Morphology',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'The words "smog" (smoke + fog) and "infotainment" (information + entertainment) were formed through which morphological process?',
    choices: [
      'Clipping',
      'Blending',
      'Reduplication',
      'Back-formation',
    ],
    correctIndex: 1,
    rationale:
        'Blending merges parts of two existing words—typically the beginning of the first and the end of the second—to create a new lexeme.',
  ),
  LptQuestion(
    id: 'mj_en_exp_05',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Syntax',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Why is the sentence "The researcher observed the bird with a telescope" considered structurally ambiguous?',
    choices: [
      'The verb "observed" can function as either transitive or ditransitive.',
      'The prepositional phrase "with a telescope" can modify either the verb phrase "observed" or the noun phrase "the bird".',
      'The word "bird" has multiple lexical meanings in English.',
      'The sentence lacks an explicit subordinating conjunction.',
    ],
    correctIndex: 1,
    rationale:
        'Structural (syntactic) ambiguity arises when a single surface string maps to two distinct phrase-structure trees: here, "with a telescope" can attach to VP (instrument used by the researcher) or to NP (attribute of the bird).',
  ),
  LptQuestion(
    id: 'mj_en_exp_06',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Syntax',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Which sentence correctly uses the mandative subjunctive mood in formal Standard English?',
    choices: [
      'The principal insisted that every adviser submits the report on Friday.',
      'The principal insisted that every adviser will submit the report on Friday.',
      'The principal insisted that every adviser submitted the report on Friday.',
      'The principal insisted that every adviser submit the report on Friday.',
    ],
    correctIndex: 3,
    rationale:
        'After verbs of demand, recommendation, or insistence (insist, suggest, require), the mandative subjunctive takes the bare infinitive form ("submit") regardless of subject number.',
  ),
  LptQuestion(
    id: 'mj_en_exp_07',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Semantics',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In lexical semantics, what is the sense relation between the word "sampaguita" and the more general category "flower"?',
    choices: [
      'Hyponymy',
      'Homonymy',
      'Antonymy',
      'Metonymy',
    ],
    correctIndex: 0,
    rationale:
        'Hyponymy is a hierarchical "kind-of" relation: "sampaguita" is a hyponym (subordinate term) of its hypernym/superordinate "flower".',
  ),
  LptQuestion(
    id: 'mj_en_exp_08',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Pragmatics',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'When asked, "How did Mateo perform in his thesis defense?", a panelist replies, "Well, his slides had very nice fonts." Under Grice’s Cooperative Principle, which maxim is deliberately flouted to generate a conversational implicature?',
    choices: [
      'Maxim of Quality',
      'Maxim of Manner',
      'Maxim of Relation (Relevance)',
      'Maxim of Quantity only through excessive detail',
    ],
    correctIndex: 2,
    rationale:
        'Commenting on slide fonts instead of academic substance blatantly flouts the Maxim of Relation (and Quantity), implicating politely that Mateo’s defense performance was weak.',
  ),
  LptQuestion(
    id: 'mj_en_exp_09',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Second Language Acquisition',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'According to Stephen Krashen’s Input Hypothesis, language acquisition occurs most effectively when learners receive input that is:',
    choices: [
      'Delivered exclusively in the learners’ first language',
      'Strictly below their current proficiency level so zero errors occur',
      'Composed entirely of explicit grammar rules memorized in isolation',
      'Comprehensible and slightly beyond their current level of competence (i + 1)',
    ],
    correctIndex: 3,
    rationale:
        'Krashen’s Input Hypothesis posits that learners acquire language when exposed to comprehensible input at i + 1—just one step beyond their current stage (i)—supported by context.',
  ),
  LptQuestion(
    id: 'mj_en_exp_10',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Second Language Acquisition',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A Grade 9 ESL learner chats effortlessly with classmates during lunch but struggles to write a comparative literary analysis essay. How would Jim Cummins explain this gap?',
    choices: [
      'The learner has mastered CALP but lacks BICS.',
      'The learner has developed BICS but is still developing CALP.',
      'The learner suffers from complete fossilization of L1 phonology.',
      'The learner has exceeded the Critical Period for all literacy skills.',
    ],
    correctIndex: 1,
    rationale:
        'Basic Interpersonal Communicative Skills (BICS) develop within 1–3 years in context-embedded social interaction, whereas Cognitive Academic Language Proficiency (CALP) requires 5–7+ years for context-reduced academic tasks.',
  ),
  LptQuestion(
    id: 'mj_en_exp_11',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Second Language Acquisition',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which linguist argued against Skinner’s behaviorism by proposing that humans possess an innate Universal Grammar enabling rapid language acquisition despite impoverished input?',
    choices: [
      'Michael Halliday',
      'Lev Vygotsky',
      'Noam Chomsky',
      'Dell Hymes',
    ],
    correctIndex: 2,
    rationale:
        'Noam Chomsky challenged behaviorist habit-formation models with the "poverty of the stimulus" argument and proposed an innate Language Acquisition Device (LAD) / Universal Grammar.',
  ),
  LptQuestion(
    id: 'mj_en_exp_12',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Teaching Listening',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Before playing an audio news report on climate resilience, a teacher asks students to predict three challenges coastal towns might face. Which listening processing strategy is the teacher activating?',
    choices: [
      'Top-down processing using prior background knowledge',
      'Phonemic transcription',
      'Mechanical shadow-reading',
      'Bottom-up decoding of minimal pairs',
    ],
    correctIndex: 0,
    rationale:
        'Top-down listening relies on learners’ prior knowledge (schemata), expectations, and predictions to construct meaning from spoken discourse.',
  ),
  LptQuestion(
    id: 'mj_en_exp_13',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Teaching Speaking',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'An English teacher wants to design a speaking task that compels Grade 10 pairs to negotiate meaning authentically because each partner holds unique details needed to solve a scheduling problem. Which task design best achieves this?',
    choices: [
      'A two-way information-gap activity with complementary timetables',
      'Individual memorization and recitation of a 19th-century speech',
      'Choral repetition of a scripted textbook dialogue',
      'A silent gap-fill grammar worksheet read aloud afterward',
    ],
    correctIndex: 0,
    rationale:
        'A two-way information-gap task distributes unique information to each participant, creating a genuine communicative need to ask questions, clarify, and negotiate meaning.',
  ),
  LptQuestion(
    id: 'mj_en_exp_14',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Teaching Reading',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'When a teacher uses a K-W-L chart (What I Know, What I Want to Know, What I Learned) around an expository article, which reading theory is primarily being applied?',
    choices: [
      'Behaviorist conditioning theory',
      'Audiolingual habit theory',
      'Schema theory',
      'Pure phonics decoding theory',
    ],
    correctIndex: 2,
    rationale:
        'Schema theory holds that reading comprehension depends on activating and integrating learners’ existing mental frameworks (schemata) with new textual information, which K-W-L scaffolds systematically.',
  ),
  LptQuestion(
    id: 'mj_en_exp_15',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Teaching Writing',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In the Process Writing Approach, how does the "revising" stage differ from the "editing" stage?',
    choices: [
      'Revising focuses on punctuation and spelling, whereas editing focuses on thesis development.',
      'Revising addresses global concerns like organization, clarity, and argument, whereas editing addresses surface-level grammar and mechanics.',
      'Revising is performed only by the teacher, whereas editing is skipped in secondary schools.',
      'Revising happens before prewriting, whereas editing happens before drafting.',
    ],
    correctIndex: 1,
    rationale:
        'Revising ("re-seeing") improves higher-order elements such as content, structure, and coherence; editing/proofreading polishes sentence-level grammar, spelling, and punctuation.',
  ),
  LptQuestion(
    id: 'mj_en_exp_16',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'World Literature',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In Aristotle’s "Poetics", what term refers to the tragic hero’s moment of critical discovery or recognition of the truth, as seen when Oedipus realizes his own identity?',
    choices: [
      'Catharsis',
      'Hamartia',
      'Deus ex machina',
      'Anagnorisis',
    ],
    correctIndex: 3,
    rationale:
        'Anagnorisis is the moment of startling recognition or discovery (Oedipus discovering he killed his father and married his mother), often paired with peripeteia (reversal of fortune).',
  ),
  LptQuestion(
    id: 'mj_en_exp_17',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Afro-Asian Literature',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In Chinua Achebe’s "Things Fall Apart", what central tension drives the tragedy of Okonkwo and the village of Umuofia?',
    choices: [
      'A purely comic misunderstanding between rival merchants',
      'The collision between traditional Igbo social order and encroaching British colonialism and missionary influence',
      'A futuristic rebellion against automated governance',
      'A romantic rivalry set in Victorian London',
    ],
    correctIndex: 1,
    rationale:
        'Achebe portrays the richness and internal tensions of pre-colonial Igbo society and how British colonial administration and missionary activity fracture communal cohesion.',
  ),
  LptQuestion(
    id: 'mj_en_exp_18',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Afro-Asian Literature',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In traditional Japanese haiku popularized by Matsuo Bashō, what is the "kigo"?',
    choices: [
      'A seasonal word or phrase that anchors the poem in nature and time of year',
      'The rhyming couplet at the end of a stanza',
      'A heroic epic invocation to a deity',
      'A satirical twist directed at court officials',
    ],
    correctIndex: 0,
    rationale:
        'Traditional haiku follow a 5-7-5 mora pattern and include a kigo (season word, e.g., cherry blossoms for spring, cicadas for summer) alongside a kireji (cutting word).',
  ),
  LptQuestion(
    id: 'mj_en_exp_19',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'English & American Literature',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which structural pattern characterizes a Shakespearean (English) sonnet?',
    choices: [
      'An octave (ABBAABBA) followed by a sestet (CDECDE)',
      'Fourteen unrhymed lines in trochaic tetrameter',
      'Five tercets followed by a single refrain line',
      'Three quatrains followed by a concluding rhyming couplet (ABAB CDCD EFEF GG)',
    ],
    correctIndex: 3,
    rationale:
        'A Shakespearean sonnet consists of 14 lines in iambic pentameter arranged into three quatrains and a final rhyming couplet (ABAB CDCD EFEF GG) that often delivers the volta or resolution.',
  ),
  LptQuestion(
    id: 'mj_en_exp_20',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'English & American Literature',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Which narrative technique, prominently used by Modernist writers such as Virginia Woolf and James Joyce, attempts to capture the continuous, associative flow of a character’s inner thoughts and perceptions?',
    choices: [
      'Epistolary framing',
      'Allegorical beast fable',
      'Stream of consciousness',
      'Omniscient didactic intrusion',
    ],
    correctIndex: 2,
    rationale:
        'Stream of consciousness depicts the unbroken, nonlinear interior monologue of characters’ thoughts, memories, and sensory impressions—a hallmark of Modernist fiction.',
  ),
  LptQuestion(
    id: 'mj_en_exp_21',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Philippine Literature in English',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In Paz Marquez Benitez’s landmark short story "Dead Stars", what do the "dead stars" symbolize at the conclusion of Alfredo Salazar’s visit to Julia Salas?',
    choices: [
      'The political triumph of the American colonial bureaucracy',
      'The literal collapse of astronomical bodies observed in Manila',
      'The lingering illusion of a past infatuation whose reality has long since faded',
      'The eternal, undying passion that reunites Alfredo and Julia',
    ],
    correctIndex: 2,
    rationale:
        'Just as the light of dead stars remains visible long after they have burned out, Alfredo realizes his idealized longing for Julia was merely the afterglow of a love that no longer existed.',
  ),
  LptQuestion(
    id: 'mj_en_exp_22',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Literary Criticism',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A critic examines how a 19th-century travel narrative constructs colonized peoples as "exotic" and "irrational" to justify imperial rule. Which critical lens is being applied?',
    choices: [
      'Archetypal Criticism',
      'Psychoanalytic Dream Analysis',
      'New Historicism focused strictly on meter',
      'Postcolonial Criticism',
    ],
    correctIndex: 3,
    rationale:
        'Postcolonial criticism (informed by Edward Said’s Orientalism, Homi Bhabha, and Gayatri Spivak) interrogates how colonial discourse "others" colonized subjects to legitimize domination.',
  ),
  LptQuestion(
    id: 'mj_en_exp_23',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Stylistics',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'In literary stylistics, E. E. Cummings’s line "he sang his didn’t he danced his did" achieves artistic prominence through which device?',
    choices: [
      'Lexical redundancy without stylistic effect',
      'Foregrounding via grammatical deviation',
      'Standard journalistic conciseness',
      'Strict adherence to prescriptive syntax',
    ],
    correctIndex: 1,
    rationale:
        'Foregrounding draws attention to language itself through deviation (here, functional shift of auxiliary verbs "didn’t" and "did" into nouns) and parallelism.',
  ),
  LptQuestion(
    id: 'mj_en_exp_24',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'Campus Journalism',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Why do straight news articles in campus papers follow the inverted pyramid structure?',
    choices: [
      'To present the most vital facts (5Ws and 1H) first so readers grasp the news immediately and editors can trim from the bottom without losing key facts',
      'To match the chronological plot diagram of a short story',
      'To allow the writer to insert personal editorial opinions in the lead',
      'To hide the main event until the final paragraph for suspense',
    ],
    correctIndex: 0,
    rationale:
        'The inverted pyramid places the most newsworthy details in the lead and tapers to least essential background, aiding quick reading and space-constrained copyediting.',
  ),
  LptQuestion(
    id: 'mj_en_exp_25',
    subject: LptSubject.specialization,
    subCategory: 'English Major',
    majorTag: 'English',
    topic: 'English for Specific Purposes (ESP)',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'You are tasked with designing an English for Specific Purposes (ESP) syllabus for Senior High School Maritime students. What should be your FIRST step in course design?',
    choices: [
      'Focus solely on creative poetry writing to build general vocabulary',
      'Adopt a general British literature anthology used in humanities classes',
      'Prepare a final multiple-choice exam before selecting any learning competencies',
      'Conduct a needs analysis examining target maritime communication tasks and learners’ current language gaps',
    ],
    correctIndex: 3,
    rationale:
        'Needs analysis (combining Target Situation Analysis and Present Situation Analysis) is the defining cornerstone of ESP course design, ensuring materials match authentic occupational demands.',
  ),

  // =========================================================================
  // 2. FILIPINO MAJOR (25 items: mj_fi_exp_01 .. mj_fi_exp_25)
  // =========================================================================
  LptQuestion(
    id: 'mj_fi_exp_01',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Ponolohiya',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Paano nagkakaiba ng kahulugan ang "Hindi ako ang kumuha." at "Hindi, ako ang kumuha." batay sa ponemang suprasegmental?',
    choices: [
      'Sa haba ng patinig sa dulo ng pangungusap',
      'Sa antala o hinto na nagbabago sa itinuturong gumawa ng kilos',
      'Sa dami ng klaster sa mga salita',
      'Sa paggamit ng diptonggo sa unang pantig',
    ],
    correctIndex: 1,
    rationale:
        'Ang antala o hinto (juncture) na kinakatawan ng kuwit ay nagpapabago ng diwa: sa una ay itinatanggi ng nagsasalita ang akusasyon, samantalang sa ikalawa ay inaamin niya na siya nga ang kumuha.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_02',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Ponolohiya',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Alin sa mga sumusunod na salita ang nagtataglay ng diptonggo?',
    choices: [
      'klase',
      'trabaho',
      'plano',
      'bahay',
    ],
    correctIndex: 3,
    rationale:
        'Ang diptonggo ay magkasamang patinig at malapatinig (/w/ o /y/) sa loob ng iisang pantig tulad ng "ay" sa ba-hay. Ang klase, trabaho, at plano ay nagtataglay ng klaster (kambal-katinig).',
  ),
  LptQuestion(
    id: 'mj_fi_exp_03',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Morpolohiya',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Anong pagbabagong morpoponemiko ang naganap nang ang "-in- + lipad" ay naging "nilipad" at ang "tanim + -an" ay naging "tamnan"?',
    choices: [
      'Metatesis',
      'Pagpapalit ng ponemang /d/ tungo sa /r/',
      'Paglilipat-diin lamang',
      'Asimilasyong ganap',
    ],
    correctIndex: 0,
    rationale:
        'Sa metatesis, nagpapalitan ng posisyon ang dalawang ponema (gaya ng /l/ at /n/ sa *linipad → nilipad*, at pagkaltas sabay palitan sa *taniman → tamnan*).',
  ),
  LptQuestion(
    id: 'mj_fi_exp_04',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Morpolohiya',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Alin sa mga sumusunod ang halimbawa ng tambalang ganap (tambalang may bagong kahulugang nabubuo)?',
    choices: [
      'silid-aklatan',
      'bahay-kubo',
      'hampaslupa',
      'punong-guro',
    ],
    correctIndex: 2,
    rationale:
        'Sa tambalang ganap tulad ng "hampaslupa" (maralita o palaboy), nawawala ang literal na kahulugan ng dalawang salitang pinagsama at nakabubuo ng bagong kahulugan.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_05',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Sintaks',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Sa pangungusap na "Ipinaghanda ni Ana ng mainit na sopas ang kaniyang ina," ano ang pokus ng pandiwang "ipinaghanda"?',
    choices: [
      'Pokus sa tagatanggap (benepaktib)',
      'Pokus sa tagaganap (aktor)',
      'Pokus sa kagamitan (instrumental)',
      'Pokus sa ganapan (lokatib)',
    ],
    correctIndex: 0,
    rationale:
        'Ang paksang "ang kaniyang ina" ang nakikinabang sa kilos ng pandiwang "ipinaghanda" (panlaping ipag-), kaya ito ay nasa pokus sa tagatanggap o benepaktib.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_06',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Sintaks',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Alin sa mga sumusunod na pangungusap ang nasa karaniwang ayos sa wikang Filipino?',
    choices: [
      'Ang mga mag-aaral ay masigasig na nagbasa sa silid-aklatan.',
      'Si Bb. Santos ay naghanda ng bagong banghay-aralin.',
      'Masigasig na nagbasa sa silid-aklatan ang mga mag-aaral.',
      'Ang pananaliksik ay mahalaga sa pag-unlad ng bayan.',
    ],
    correctIndex: 2,
    rationale:
        'Sa karaniwang ayos ng pangungusap sa Filipino, nauuna ang panaguri kaysa paksa at walang panandang "ay".',
  ),
  LptQuestion(
    id: 'mj_fi_exp_07',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Semantika',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Sa pangungusap na "Siya ay may pusong-bato sa mga humihingi ng tulong," anong uri ng pagpapakahulugan ang taglay ng "pusong-bato"?',
    choices: [
      'Denotasyon',
      'Homonimiya',
      'Etimolohiya',
      'Konotasyon',
    ],
    correctIndex: 3,
    rationale:
        'Ang konotasyon ay ang pahiwatig, damdamin, o matalinghagang kahulugang ikinakabit sa salita—dito, ang "pusong-bato" ay nangangahulugang manhid o walang habag.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_08',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Pragmatika',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Sinabi ng guro habang nakatingin sa nakabukas na pinto, "Napakalamig dito sa loob ng silid." Tumayo agad ang isang estudyante upang isara ang pinto. Sa Speech Act Theory ni Austin, anong akto ang kinakatawan ng pagsara ng pinto ng estudyante?',
    choices: [
      'Aktong ilokusyonaryo',
      'Aktong perlokusyonaryo',
      'Aktong lokusyonaryo',
      'Aktong morpolohikal',
    ],
    correctIndex: 1,
    rationale:
        'Ang lokusyonaryo ay ang literal na pahayag, ang ilokusyonaryo ay ang intensiyon ng nagsasalita (pakiusap na isara ang pinto), at ang perlokusyonaryo ay ang aktuwal na epekto o tugon ng tagapakinig (pagsasara ng pinto).',
  ),
  LptQuestion(
    id: 'mj_fi_exp_09',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Pagsasaling-Wika',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Ayon kay Peter Newmark, kailan higit na angkop gamitin ang "komunikatibong salin" kaysa "semantikong salin"?',
    choices: [
      'Kapag pinananatili ang bawat estrukturang panggramatika ng orihinal kahit maging malabo sa target na wika',
      'Kapag pinapalitan nang salita-sa-salita ang bawat parirala nang walang pagsasaalang-alang sa konteksto',
      'Kapag nagsasalin ng mga pampublikong babala, polyeto, at tekstong naglalayong magdulot ng agarang bisa sa target na mambabasa',
      'Kapag isinasalin lamang ang mga pangngalang pantangi ng mga tao',
    ],
    correctIndex: 2,
    rationale:
        'Ang komunikatibong salin ni Newmark ay nakatuon sa mambabasa ng tunguhing wika upang maging natural, malinaw, at magkaroon ng katulad na epekto gaya ng orihinal—angkop sa mga babala, anunsiyo, at tekstong impormatibo.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_10',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Pagsasaling-Wika',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Alinsunod sa Ortograpiyang Pambansa ng KWF, ano ang pinakaangkop na hakbang kapag nagsasalin ng katawagang pang-agham na walang katumbas sa katutubong wika tulad ng "photosynthesis" o "quarks"?',
    choices: [
      'Panatilihin ang orihinal na anyong teknikal o baybayin ayon sa tuntunin ng panghihiram nang hindi nasisira ang katumpakang siyentipiko',
      'Alisin na lamang ang buong pangungusap sa isinasaling teksto',
      'Umimbento ng bagong salitang hindi pa naririnig ng mga siyentista',
      'Isalin nang literal ang bawat bahagi sa pamamagitan ng balbal na wika',
    ],
    correctIndex: 0,
    rationale:
        'Sa gabay ng KWF, pinananatili ang mga katawagang teknikal at siyentipiko (o inaangkop nang maingat) upang mapanatili ang katumpakan at pandaigdigang pagkakaunawaan sa agham.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_11',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Panunuring Pampanitikan',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Sinuri ng isang mag-aaral ang nobelang "Mga Ibong Mandaragit" ni Amado V. Hernandez sa pamamagitan ng pagtalakay sa tunggalian ng mayayamang panginoong maylupa at aping manggagawa. Anong dulog pampanitikan ang ginamit?',
    choices: [
      'Formalismo',
      'Marxismo',
      'Romantisismo',
      'Impresyonismo',
    ],
    correctIndex: 1,
    rationale:
        'Ang dulog Marxismo ay sumusuri sa mga estrukturang pang-ekonomiya, tunggalian ng mga uri sa lipunan, at paglaban ng uring manggagawa laban sa pang-aapi.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_12',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Panunuring Pampanitikan',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Sa pagsusuri ng nobelang "Bata, Bata... Pa’no Ka Ginawa?" ni Lualhati Bautista gamit ang Teoryang Feminismo, alin sa mga sumusunod ang pangunahing pinagtutuunan ng kritiko?',
    choices: [
      'Ang paggamit ng mga salitang hiram mula sa wikang Pranses',
      'Ang bilang ng pantig at tugma ng bawat talata',
      'Ang paghahambing ng heograpiya ng Maynila noong panahon ng Kastila',
      'Ang pagpapakita ng lakas, boses, at paglaya ni Lea mula sa tradisyonal na patriyarkal na tungkulin ng kababaihan',
    ],
    correctIndex: 3,
    rationale:
        'Tinutuklas ng kritisismong feminista ang paglalarawan sa kababaihan, ang pagbasag sa estereotipo at patriyarka, at ang paggigiit ng ahensiya ng babaeng tauhan tulad ni Lea Bustamante.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_13',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Panunuring Pampanitikan',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Ano ang pangunahing pagkakaiba ng Teoryang Realismo sa Teoryang Romantisismo sa panitikan?',
    choices: [
      'Ang Realismo ay laging nakasulat sa patula, samantalang ang Romantisismo ay laging tuluyan.',
      'Walang pagkakaiba ang dalawa dahil pareho silang tumatanggi sa damdamin.',
      'Ang Realismo ay tumatalakay lamang sa mga diyos at diyosa, samantalang ang Romantisismo ay sa agham.',
      'Ang Realismo ay naglalarawan ng tunay na kalagayan at suliranin ng buhay nang walang labis na pagpapaganda, samantalang ang Romantisismo ay nagbibigay-diin sa damdamin, imahinasyon, at idealismo.',
    ],
    correctIndex: 3,
    rationale:
        'Ipinapakita ng Realismo ang konkretong realidad ng lipunan at karanasan ng tao, samantalang pinapahalagahan ng Romantisismo ang masidhing damdamin, kagandahan, at haraya.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_14',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Panunuring Pampanitikan',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Alin sa mga sumusunod na elemento ang PANGUNAHING sinisiyasat sa dulog Formalismo sa pagsusuri ng isang tula?',
    choices: [
      'Talambuhay ng may-akda at kaniyang pinag-aralan',
      'Sukat, tugma, talinghaga, tayutay, at organikong kaisahan ng teksto',
      'Kalagayang pang-ekonomiya ng bansang pinagmulan',
      'Opinyon ng mga mambabasa sa social media',
    ],
    correctIndex: 1,
    rationale:
        'Nakatuon ang Formalismo sa mismong anyo, estruktura, wika, at mga elementong pampanitikan sa loob ng akda.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_15',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Panitikang Pambansa',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Paano nagkaiba ang pangkalahatang tono at pananaw ng "Noli Me Tangere" at "El Filibusterismo" ni Dr. Jose Rizal?',
    choices: [
      'Parehong komedya ang dalawang nobela at walang kritisismo sa pamahalaang kolonyal.',
      'Ang Noli ay isinulat sa Tagalog, samantalang ang Fili ay isinulat sa Ingles.',
      'Ang Noli ay mas romantiko at naghahangad ng mapayapang reporma, samantalang ang Fili ay mas madilim, politikal, at sumusuri sa rebolusyonaryong paghihiganti.',
      'Ang Noli ay tungkol sa pananakop ng Hapon, samantalang ang Fili ay tungkol sa pananakop ng Amerikano.',
    ],
    correctIndex: 2,
    rationale:
        'Sa Noli Me Tangere (nobelang panlipunan), si Ibarra ay umaasa pa sa edukasyon at reporma; sa El Filibusterismo (nobelang politikal), nagbalik siya bilang si Simoun na puno ng poot at nagpaplano ng paghihimagsik.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_16',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Panitikang Pambansa',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Bakit inuuri ang "Florante at Laura" ni Francisco Balagtas bilang isang "awit" at hindi "korido"?',
    choices: [
      'Dahil ito ay may lalabindalawahing pantig bawat taludtod at marahan (andante) ang indayog',
      'Dahil ito ay may walong pantig bawat taludtod at mabilis ang pagbigkas',
      'Dahil ito ay nakasulat sa malayang taludturan na walang tugma',
      'Dahil ito ay isang dulang pantanghalan na may tatlong yugto',
    ],
    correctIndex: 0,
    rationale:
        'Ang awit (tulad ng Florante at Laura) ay may 12 pantig bawat taludtod at marahan ang himig, samantalang ang korido (tulad ng Ibong Adarna) ay may 8 pantig at mabilis ang bigkas.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_17',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Panitikang Rehiyonal',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Alin sa mga sumusunod ang wastong tambalan ng epikong-bayan at ng pangkat-etnikong pinagmulan nito?',
    choices: [
      'Hudhud — Ifugao',
      'Biag ni Lam-ang — Maranao',
      'Hinilawod — Ilokano',
      'Darangen — Bikolano',
    ],
    correctIndex: 0,
    rationale:
        'Ang Hudhud ay epiko ng mga Ifugao (kinilala ng UNESCO). Ang Biag ni Lam-ang ay Ilokano, ang Hinilawod ay Panay/Sulodnon, at ang Darangen ay Maranao.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_18',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Panitikang Pambansa',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Bakit tinaguriang "Gintong Panahon ng Panitikang Tagalog" ang Panahon ng Pananakop ng mga Hapones (1942–1945)?',
    choices: [
      'Dahil naitatag noon ang unang unibersidad na gumagamit ng Latin',
      'Dahil binigyan ng malaking gantimpalang ginto ang lahat ng manunulat sa Espanyol',
      'Dahil walang anumang sensura sa mga akdang pampolitika noong panahong iyon',
      'Dahil ipinagbawal ng mga Hapones ang paggamit ng wikang Ingles sa mga pahayagan at hinikayat ang pagsulat sa Tagalog at mga katutubong wika',
    ],
    correctIndex: 3,
    rationale:
        'Sa paghihigpit sa wikang Ingles, lumago ang pagsulat ng maiikling kuwento, dula, haiku, at tanaga sa wikang Tagalog sa mga publikasyong tulad ng Liwayway.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_19',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Pagtuturo ng Filipino (K-12)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Ano ang pangunahing tunguhin ng K-12 Kurikulum sa Filipino para sa mga mag-aaral sa batayang edukasyon?',
    choices: [
      'Pagsasaulo lamang ng lahat ng tuntuning panggramatika nang walang konteksto',
      'Paglinang ng kakayahang komunikatibo at replektibo o mapanuring pag-iisip gamit ang wika at panitikan',
      'Paglilimita ng pagbabasa sa mga tekstong banyaga lamang',
      'Pagsasanay sa pasalitang pagsasalin ng Latin tungo sa Filipino',
    ],
    correctIndex: 1,
    rationale:
        'Nilalayon ng K-12 Kurikulum sa Filipino na makahubog ng buo at ganap na Pilipinong may kakayahang komunikatibo, mapanuring pag-iisip, at pagpapahalaga sa panitikan at kultura.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_20',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Pagtuturo ng Filipino (K-12)',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Nais ng isang guro sa Baitang 10 na magdisenyo ng gawaing nakabatay sa Task-Based Language Teaching (TBLT) para sa araling "Tekstong Persuweysib." Alin ang pinakaangkop na awtentikong gawain?',
    choices: [
      'Pagpapahanap lamang ng mga pang-uri sa isang listahan ng mga hiwalay na salita',
      'Pagpapakopya ng kahulugan ng persuweysib mula sa pisara nang tatlong beses',
      'Pagpapabuo sa mga pangkat ng kampanyang pampaaralan (poster at maikling talumpati) upang kumbinsihin ang konseho sa isang proyektong pangkalikasan',
      'Pagpapasaulo ng talambuhay ng isang orador nang walang pagtatanghal',
    ],
    correctIndex: 2,
    rationale:
        'Sa TBLT, nakasentro ang pagkatuto sa isang makabuluhan at totoong-buhay na gawain (real-world task) kung saan ginagamit ang wika upang makamit ang malinaw na layuning pangkomunikasyon.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_21',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Pagtuturo ng Filipino (K-12)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Kailan higit na kapaki-pakinabang gumamit ng "analitikong rubrik" kaysa "holistikong rubrik" sa pagtataya ng sanaysay ng mga mag-aaral sa Filipino?',
    choices: [
      'Kapag nagmamadali ang guro at nais lamang magbigay ng iisang pangkalahatang marka nang walang puna',
      'Kapag nais magbigay ng detalyadong puna sa bawat pamantayan (nilalaman, organisasyon, gramatika, at mekaniks) para sa pagpapaunlad ng pagsulat',
      'Kapag ang pagsusulit ay binubuo lamang ng Tama o Mali',
      'Kapag hindi kailangang malaman ng mag-aaral kung saan siya nagkulang',
    ],
    correctIndex: 1,
    rationale:
        'Hinahati ng analitikong rubrik ang pagganap sa magkakahiwalay na dimensiyon, kaya nagbibigay ito ng tiyak at pormatibong fidbak kung alin ang malakas at dapat pang linangin ng mag-aaral.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_22',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Retorika',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Anong tayutay ang ginamit sa pahayag na "Sumasayaw ang mga dahon sa saliw ng malamig na hangin sa bukid"?',
    choices: [
      'Pagtutulad (Simili)',
      'Pagpapalit-saklaw (Sinekdoke)',
      'Pagsasatao (Personipikasyon)',
      'Pag-uyam (Ironiya)',
    ],
    correctIndex: 2,
    rationale:
        'Sa pagsasatao (personipikasyon), binibigyan ng katangian o kilos ng tao ("sumasayaw") ang mga bagay na walang buhay o hindi tao ("mga dahon").',
  ),
  LptQuestion(
    id: 'mj_fi_exp_23',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Retorika',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Aling katangian ng mabisang talata ang nalalabag kapag ang isang manunulat ay biglang nagpasok ng detalye tungkol sa presyo ng bigas sa gitna ng talatang nagpapaliwanag ng proseso ng fotosintesis?',
    choices: [
      'Kaisahan (Unity)',
      'Bantas',
      'Tugmaan',
      'Kapal ng sulat-kamay',
    ],
    correctIndex: 0,
    rationale:
        'Ang kaisahan (unity) ay nangangahulugang ang lahat ng pangungusap sa loob ng talata ay dapat sumuporta at nakatuon sa iisang paksang pangungusap.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_24',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Pamamahayag',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Sumulat ang patnugutan ng pampaaralang pahayagan ng isang editoryal na nagbibigay-pugay sa isang retiradong punong-guro dahil sa tatlumpung taong tapat na paglilingkod. Anong uri ng editoryal ito?',
    choices: [
      'Editoryal na nanlilibang',
      'Editoryal na pumupuna',
      'Editoryal na nangangatwiran laban sa batas',
      'Editoryal na nagpaparangal (o nagbibigay-puri)',
    ],
    correctIndex: 3,
    rationale:
        'Ang editoryal na nagpaparangal ay pumupuri o nagbibigay-pagkilala sa isang tao, samahan, o institusyong nagpamalas ng natatanging ambag sa komunidad.',
  ),
  LptQuestion(
    id: 'mj_fi_exp_25',
    subject: LptSubject.specialization,
    subCategory: 'Filipino Major',
    majorTag: 'Filipino',
    topic: 'Pananaliksik sa Wika',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Nais ng isang pangkat ng mananaliksik sa Filipino na unawain nang malalim ang mga natatanging bokabularyo at gawi sa pakikipag-usap ng mga mangingisda sa isang baybaying-bayan. Aling disenyo ng pananaliksik ang pinakaangkop nilang buuin?',
    choices: [
      'Eksperimental na pananaliksik sa laboratoryo',
      'Puro estadistikal na korelasyon nang hindi nakikipag-usap sa mga mangingisda',
      'Kwalitatibong etnograpiya na gumagamit ng pakikipamuhay, pakikipanayam, at obserbasyon',
      'Pagsasalin lamang ng diksyunaryong Ingles',
    ],
    correctIndex: 2,
    rationale:
        'Ang etnograpiya sa wika ay angkop sa malalimang pag-aaral ng kulturang pangwika sa natural nitong konteksto sa pamamagitan ng pakikipamuhay, obserbasyon, at panayam.',
  ),

  // =========================================================================
  // 3. MATHEMATICS MAJOR (25 items: mj_ma_exp_01 .. mj_ma_exp_25)
  // =========================================================================
  LptQuestion(
    id: 'mj_ma_exp_01',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'College Algebra',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'What are the sum and product of the roots of the quadratic equation 2x² − 10x + 12 = 0?',
    choices: [
      'Sum = 10, Product = 12',
      'Sum = −5, Product = 6',
      'Sum = 5, Product = 12',
      'Sum = 5, Product = 6',
    ],
    correctIndex: 3,
    rationale:
        'For ax² + bx + c = 0, the sum of roots is −b/a = −(−10)/2 = 5 and the product is c/a = 12/2 = 6. (The roots are 2 and 3.)',
  ),
  LptQuestion(
    id: 'mj_ma_exp_02',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'College Algebra',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Using the Remainder Theorem, what is the remainder when P(x) = x³ − 4x² + 5x − 7 is divided by (x − 2)?',
    choices: [
      '5',
      '−5',
      '−1',
      '3',
    ],
    correctIndex: 1,
    rationale:
        'By the Remainder Theorem, the remainder is P(2) = (2)³ − 4(2)² + 5(2) − 7 = 8 − 16 + 10 − 7 = −5.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_03',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'College Algebra',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Solve for x in the logarithmic equation: log₂(x − 3) + log₂(x + 3) = 4.',
    choices: [
      'x = ±5',
      'x = 4',
      'x = 5',
      'x = 7',
    ],
    correctIndex: 2,
    rationale:
        'Combining logs gives log₂((x − 3)(x + 3)) = 4 → x² − 9 = 2⁴ = 16 → x² = 25 → x = ±5. Since log₂(x − 3) requires x > 3, x = −5 is extraneous, leaving x = 5.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_04',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'College Algebra',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In an arithmetic sequence, the 4th term is 17 and the 10th term is 41. What is the 15th term?',
    choices: [
      '61',
      '57',
      '65',
      '69',
    ],
    correctIndex: 0,
    rationale:
        'The common difference is d = (a₁₀ − a₄) / (10 − 4) = (41 − 17) / 6 = 4. Thus a₁₅ = a₁₀ + 5d = 41 + 5(4) = 61.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_05',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'College Algebra',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'What is the sum of the infinite geometric series 12 + 4 + 4/3 + 4/9 + ...?',
    choices: [
      '16',
      '24',
      '18',
      '36',
    ],
    correctIndex: 2,
    rationale:
        'Here a₁ = 12 and common ratio r = 4/12 = 1/3. Since |r| < 1, S∞ = a₁ / (1 − r) = 12 / (1 − 1/3) = 12 / (2/3) = 18.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_06',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Plane Geometry',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'What is the sum of the measures of the interior angles of a convex decagon (10-sided polygon)?',
    choices: [
      '1440°',
      '1260°',
      '1800°',
      '1080°',
    ],
    correctIndex: 0,
    rationale:
        'The sum of interior angles of an n-gon is (n − 2) × 180°. For n = 10: (10 − 2) × 180° = 8 × 180° = 1440°.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_07',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Plane Geometry',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Two chords AB and CD intersect at point P inside a circle. If AP = 6 cm, PB = 8 cm, and CP = 4 cm, what is the length of PD?',
    choices: [
      '10 cm',
      '12 cm',
      '14 cm',
      '16 cm',
    ],
    correctIndex: 1,
    rationale:
        'By the Intersecting Chords Theorem, AP · PB = CP · PD → 6 × 8 = 4 × PD → 48 = 4 · PD → PD = 12 cm.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_08',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Solid Geometry',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A right circular cone has a base radius of 6 cm and a perpendicular height of 8 cm. What is its total surface area in terms of π?',
    choices: [
      '60π cm²',
      '120π cm²',
      '84π cm²',
      '96π cm²',
    ],
    correctIndex: 3,
    rationale:
        'The slant height is l = √(r² + h²) = √(6² + 8²) = 10 cm. Total surface area = πr² + πrl = π(36) + π(6)(10) = 36π + 60π = 96π cm².',
  ),
  LptQuestion(
    id: 'mj_ma_exp_09',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Analytic Geometry',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'What is the equation of the line passing through (3, −2) that is perpendicular to the line 3x − y = 7?',
    choices: [
      'x + 3y + 3 = 0',
      'x − 3y − 9 = 0',
      '3x + y − 7 = 0',
      'x + 3y − 3 = 0',
    ],
    correctIndex: 0,
    rationale:
        'The line 3x − y = 7 has slope m₁ = 3, so a perpendicular line has slope m₂ = −1/3. Using point-slope form: y + 2 = −(1/3)(x − 3) → 3y + 6 = −x + 3 → x + 3y + 3 = 0.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_10',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Analytic Geometry',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'What are the center and radius of the circle defined by x² + y² − 6x + 8y − 11 = 0?',
    choices: [
      'Center (−3, 4), radius 6',
      'Center (6, −8), radius 11',
      'Center (3, −4), radius 36',
      'Center (3, −4), radius 6',
    ],
    correctIndex: 3,
    rationale:
        'Completing the square yields (x² − 6x + 9) + (y² + 8y + 16) = 11 + 9 + 16 → (x − 3)² + (y + 4)² = 36, so the center is (3, −4) and radius is √36 = 6.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_11',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Analytic Geometry',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'What are the coordinates of the foci of the ellipse (x − 1)² / 25 + (y + 2)² / 9 = 1?',
    choices: [
      '(1, −6) and (1, 2)',
      '(−3, −2) and (5, −2)',
      '(−4, −2) and (6, −2)',
      '(−2, 1) and (2, 1)',
    ],
    correctIndex: 1,
    rationale:
        'The center is (1, −2) with horizontal major axis since a² = 25 > b² = 9. Here c = √(a² − b²) = √(25 − 9) = 4, so the foci are at (1 ± 4, −2), namely (−3, −2) and (5, −2).',
  ),
  LptQuestion(
    id: 'mj_ma_exp_12',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Trigonometry',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'What is the exact value of cos(120°) + sin(210°)?',
    choices: [
      '0',
      '1',
      '−1',
      '−√3',
    ],
    correctIndex: 2,
    rationale:
        'On the unit circle, cos(120°) = −1/2 (Quadrant II) and sin(210°) = −1/2 (Quadrant III). Their sum is −1/2 + (−1/2) = −1.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_13',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Trigonometry',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'If sin(θ) = 3/5 and θ terminates in Quadrant II, what is the exact value of sin(2θ)?',
    choices: [
      '24/25',
      '−24/25',
      '−12/25',
      '7/25',
    ],
    correctIndex: 1,
    rationale:
        'In Quadrant II, cos(θ) = −√(1 − (3/5)²) = −4/5. By the double-angle identity, sin(2θ) = 2 sin(θ) cos(θ) = 2(3/5)(−4/5) = −24/25.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_14',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Trigonometry',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In triangle ABC, side a = 5, side b = 8, and the included angle C = 60°. What is the length of side c?',
    choices: [
      '7',
      '9',
      '√69',
      '6',
    ],
    correctIndex: 0,
    rationale:
        'By the Law of Cosines, c² = a² + b² − 2ab cos(C) = 25 + 64 − 2(5)(8)(1/2) = 89 − 40 = 49, so c = 7.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_15',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Probability & Statistics',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'From a group of 8 mathematics teachers, in how many ways can a 3-member curriculum subcommittee be selected?',
    choices: [
      '336',
      '24',
      '120',
      '56',
    ],
    correctIndex: 3,
    rationale:
        'Order does not matter in a committee, so use combinations: C(8, 3) = 8! / (3! 5!) = (8 × 7 × 6) / (3 × 2 × 1) = 56.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_16',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Probability & Statistics',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Scores on a math achievement test are normally distributed with mean μ = 75 and standard deviation σ = 8. What is the z-score of a score of 91, and roughly what percentage of scores lie above it by the Empirical Rule?',
    choices: [
      'z = +1.5; about 16%',
      'z = +2.0; about 5%',
      'z = +2.0; about 2.5%',
      'z = +3.0; about 0.15%',
    ],
    correctIndex: 2,
    rationale:
        'z = (91 − 75) / 8 = 16 / 8 = +2.0. By the 68-95-99.7 Empirical Rule, 95% of data lie within ±2σ, leaving 5% split across both tails, or about 2.5% above z = +2.0.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_17',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Probability & Statistics',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'In a hypothesis test conducted at α = 0.05, a researcher computes p = 0.018. If the null hypothesis H₀ is actually true in the population, what decision does the researcher make and what error occurs?',
    choices: [
      'Fail to reject H₀; Type I error',
      'Reject H₀; Type II error',
      'Reject H₀; Type I error',
      'Fail to reject H₀; Type II error',
    ],
    correctIndex: 2,
    rationale:
        'Because p = 0.018 < α = 0.05, the decision is to reject H₀. Rejecting a null hypothesis that is in fact true constitutes a Type I error (false positive).',
  ),
  LptQuestion(
    id: 'mj_ma_exp_18',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Differential Calculus',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Evaluate the limit: lim (x → 3) [(x² − 9) / (x² − 5x + 6)].',
    choices: [
      '0',
      '6',
      'Does not exist',
      '3',
    ],
    correctIndex: 1,
    rationale:
        'Factoring numerator and denominator gives [(x − 3)(x + 3)] / [(x − 3)(x − 2)] = (x + 3) / (x − 2) for x ≠ 3. Substituting x = 3 yields (3 + 3) / (3 − 2) = 6.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_19',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Differential Calculus',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'At what value of x does the function f(x) = x³ − 3x² − 9x + 5 attain its relative minimum, and what is that minimum value?',
    choices: [
      'At x = 3, minimum value −22',
      'At x = −1, minimum value 10',
      'At x = 3, minimum value −17',
      'At x = 1, minimum value −6',
    ],
    correctIndex: 0,
    rationale:
        'f′(x) = 3x² − 6x − 9 = 3(x − 3)(x + 1) = 0 gives critical points x = 3 and x = −1. Since f″(x) = 6x − 6, f″(3) = 12 > 0 confirms a relative minimum at x = 3, where f(3) = 27 − 27 − 27 + 5 = −22.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_20',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Integral Calculus',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Evaluate the definite integral ∫₁³ (3x² − 2x + 1) dx.',
    choices: [
      '18',
      '22',
      '21',
      '20',
    ],
    correctIndex: 3,
    rationale:
        'An antiderivative is F(x) = x³ − x² + x. By the Fundamental Theorem of Calculus, F(3) − F(1) = (27 − 9 + 3) − (1 − 1 + 1) = 21 − 1 = 20.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_21',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Integral Calculus',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'What is the area of the plane region bounded by the parabola y = x² and the line y = 2x?',
    choices: [
      '4/3 square units',
      '8/3 square units',
      '2/3 square units',
      '4 square units',
    ],
    correctIndex: 0,
    rationale:
        'The curves intersect where x² = 2x, i.e., x = 0 and x = 2. On [0, 2], 2x ≥ x², so Area = ∫₀² (2x − x²) dx = [x² − x³/3]₀² = 4 − 8/3 = 4/3 square units.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_22',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Number Theory',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'What is the remainder when 2¹⁰⁰ is divided by 7?',
    choices: [
      '1',
      '6',
      '2',
      '4',
    ],
    correctIndex: 2,
    rationale:
        'Note that 2³ = 8 ≡ 1 (mod 7). Writing 100 = 3(33) + 1 gives 2¹⁰⁰ = (2³)³³ · 2¹ ≡ 1³³ · 2 = 2 (mod 7), so the remainder is 2.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_23',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Linear Algebra',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'What is the determinant of the 2 × 2 matrix A = [[5, −3], [4, 2]], and what does it imply about A⁻¹?',
    choices: [
      'det(A) = 0; A is not invertible',
      'det(A) = −2; A is invertible',
      'det(A) = 22; A is singular (not invertible)',
      'det(A) = 22; A is invertible',
    ],
    correctIndex: 3,
    rationale:
        'det(A) = (5)(2) − (−3)(4) = 10 − (−12) = 22. Because det(A) ≠ 0, matrix A is nonsingular and therefore invertible.',
  ),
  LptQuestion(
    id: 'mj_ma_exp_24',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Mathematics Pedagogy',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In the Van Hiele model of geometric thinking, at which level can a learner deduce that every square is a rectangle based on class inclusion of properties, even before constructing formal axiomatic proofs?',
    choices: [
      'Level 0: Visualization',
      'Level 2: Informal Deduction (Abstraction)',
      'Level 1: Analysis',
      'Level 4: Rigor',
    ],
    correctIndex: 1,
    rationale:
        'At Van Hiele Level 2 (Informal Deduction / Abstraction), students perceive logical relationships among properties and figures (e.g., class inclusion of squares within rectangles) without yet operating in a formal axiomatic proof system (Level 3).',
  ),
  LptQuestion(
    id: 'mj_ma_exp_25',
    subject: LptSubject.specialization,
    subCategory: 'Mathematics Major',
    majorTag: 'Mathematics',
    topic: 'Mathematics Pedagogy',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A Grade 8 mathematics teacher plans a lesson on factoring quadratic trinomials x² + bx + c using the Concrete–Representational–Abstract (CRA) sequence. Which instructional progression best implements CRA?',
    choices: [
      'Begin with physical algebra tiles arranged into rectangles, transition to drawn area-model box diagrams, and conclude with symbolic factoring (x + p)(x + q)',
      'Assign 40 symbolic factoring drills first, then show a single textbook figure',
      'Start with the quadratic formula, then draw graphs, and finish with algebra tiles',
      'Have students memorize factor pairs verbally without visual or concrete models',
    ],
    correctIndex: 0,
    rationale:
        'The CRA approach builds conceptual understanding by progressing from hands-on manipulatives (Concrete: algebra tiles) to visual drawings (Representational: area-model boxes) and finally to symbolic notation (Abstract: algebraic expressions).',
  ),
];
