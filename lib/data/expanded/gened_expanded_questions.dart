import '../../models/bloom_models.dart';

const List<LptQuestion> genEdExpandedQuestions = [
  // =========================================================================
  // GENED SUBJECT 1: English (16 items: ge_en_exp_01 .. ge_en_exp_16)
  // =========================================================================
  LptQuestion(
    id: 'ge_en_exp_01',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Purposive Communication (Barriers)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'A speaker uses dense legal jargon during a barangay health assembly, causing residents to misunderstand the instructions. What type of communication barrier occurred?',
    choices: [
      'Semantic noise',
      'Physical noise',
      'Physiological noise',
      'Environmental interference',
    ],
    correctIndex: 0,
    rationale:
        'Semantic noise arises from unfamiliar vocabulary, technical jargon, or ambiguous language that prevents shared meaning between sender and receiver.',
  ),
  LptQuestion(
    id: 'ge_en_exp_02',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Subject–Verb Agreement (Compound Subjects)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Choose the correct verb to complete the sentence: "Neither the teacher nor the students ___ informed about the sudden schedule change."',
    choices: [
      'was',
      'were',
      'has been',
      'is being',
    ],
    correctIndex: 1,
    rationale:
        'With correlative conjunctions "neither...nor," the verb agrees with the nearer subject ("the students"), which is plural, taking "were."',
  ),
  LptQuestion(
    id: 'ge_en_exp_03',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Pronoun–Antecedent Agreement',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Select the sentence that demonstrates standard formal pronoun–antecedent agreement.',
    choices: [
      'Everyone in the seminar submitted their reflection paper early.',
      'Each of the female athletes brought their own water bottle.',
      'Every applicant must bring his or her valid identification card.',
      'Neither of the boys remembered to bring their notebook.',
    ],
    correctIndex: 2,
    rationale:
        'In traditional prescriptive grammar tested on the LET, singular indefinite pronouns ("every," "each," "neither") take singular pronouns ("his or her").',
  ),
  LptQuestion(
    id: 'ge_en_exp_04',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Dangling and Misplaced Modifiers',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Which sentence is FREE from a dangling or misplaced modifier?',
    choices: [
      'Walking through the library, the dusty manuscripts caught her eye.',
      'Having finished the exam early, the proctor allowed him to leave.',
      'Covered in mud, the coach told the runner to wash his shoes.',
      'Exhausted after the long review session, Maria decided to rest.',
    ],
    correctIndex: 3,
    rationale:
        'In the fourth option, the participial phrase "Exhausted after the long review session" logically and immediately modifies the subject "Maria."',
  ),
  LptQuestion(
    id: 'ge_en_exp_05',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Verb Tenses (Past Perfect)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Complete the sentence accurately: "By the time the rescue team arrived at the coastal village, the residents ___ to the evacuation center."',
    choices: [
      'had already moved',
      'have already moved',
      'already move',
      'will have moved',
    ],
    correctIndex: 0,
    rationale:
        'The past perfect tense ("had already moved") expresses an action completed prior to another past action ("arrived").',
  ),
  LptQuestion(
    id: 'ge_en_exp_06',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Active and Passive Voice',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which sentence correctly transforms "The committee approved the revised syllabus" into the passive voice?',
    choices: [
      'The revised syllabus was approving by the committee.',
      'The revised syllabus was approved by the committee.',
      'The revised syllabus has been approved by the committee.',
      'The committee was approved by the revised syllabus.',
    ],
    correctIndex: 1,
    rationale:
        'Simple past active ("approved") converts to simple past passive ("was approved") with the original object becoming the subject.',
  ),
  LptQuestion(
    id: 'ge_en_exp_07',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Vocabulary in Context',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In the sentence "Despite the harsh criticism, the scientist remained steadfast in defending her evidence-based findings," what does "steadfast" mean?',
    choices: [
      'Uncertain and hesitant',
      'Overly aggressive',
      'Firm and unwavering',
      'Indifferent and careless',
    ],
    correctIndex: 2,
    rationale:
        '"Steadfast" means resolutely firm, loyal, and unwavering in purpose or conviction.',
  ),
  LptQuestion(
    id: 'ge_en_exp_08',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Idiomatic Expressions',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'What does the idiom "to burn the midnight oil" mean?',
    choices: [
      'To waste household resources recklessly',
      'To postpone a task until the last minute',
      'To argue heatedly over minor issues',
      'To study or work late into the night',
    ],
    correctIndex: 3,
    rationale:
        '"Burning the midnight oil" refers to working or studying diligently late at night, historically by the light of an oil lamp.',
  ),
  LptQuestion(
    id: 'ge_en_exp_09',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Reading Comprehension (Inference)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Read the excerpt: "Although rainfall decreased by 30% this quarter, municipal reservoirs stayed above critical levels because households adopted rainwater harvesting." What can be validly inferred?',
    choices: [
      'Community water conservation helped offset the drop in rainfall.',
      'The municipality experienced severe flooding during the quarter.',
      'Rainwater harvesting completely replaced municipal water pipes.',
      'Rainfall levels have no effect on reservoir storage.',
    ],
    correctIndex: 0,
    rationale:
        'The passage links stable reservoir levels during reduced rainfall directly to household rainwater harvesting, supporting the inference that conservation offset the deficit.',
  ),
  LptQuestion(
    id: 'ge_en_exp_10',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Figures of Speech (Synecdoche)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Identify the figure of speech used in the line: "All hands on deck to prepare the auditorium before the guests arrive!"',
    choices: [
      'Hyperbole',
      'Synecdoche',
      'Litotes',
      'Apostrophe',
    ],
    correctIndex: 1,
    rationale:
        'Synecdoche uses a part ("hands") to represent the whole (the people or workers assisting with the task).',
  ),
  LptQuestion(
    id: 'ge_en_exp_11',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Speech Act Theory (Austin & Searle)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A teacher says, "It is quite warm in here," intending for a student seated near the window to open it. In Speech Act Theory, what is the illocutionary act?',
    choices: [
      'The literal utterance of five English words',
      'The student actually standing up and opening the window',
      'The indirect request to open the window',
      'The thermometer reading in the classroom',
    ],
    correctIndex: 2,
    rationale:
        'The locutionary act is the literal statement, the illocutionary act is the speaker’s intended function (an indirect request), and the perlocutionary act is the listener’s resulting action.',
  ),
  LptQuestion(
    id: 'ge_en_exp_12',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Philippine Literature in English',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which Filipino National Artist for Literature wrote "May Day Eve" and "The Woman Who Had Two Navels"?',
    choices: [
      'Bienvenido Santos',
      'N. V. M. Gonzalez',
      'Edith Tiempo',
      'Nick Joaquin',
    ],
    correctIndex: 3,
    rationale:
        'Nick Joaquin (Quijano de Manila) authored "May Day Eve," "The Woman Who Had Two Navels," and "A Portrait of the Artist as Filipino."',
  ),
  LptQuestion(
    id: 'ge_en_exp_13',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'World Literature (Greek Tragedy)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In Sophocles’ tragedy "Oedipus Rex," what term refers to the protagonist’s tragic flaw—such as excessive pride—that contributes to his downfall?',
    choices: [
      'Hamartia',
      'Catharsis',
      'Anagnorisis',
      'Peripeteia',
    ],
    correctIndex: 0,
    rationale:
        'Hamartia is the tragic flaw or error in judgment leading to a tragic hero’s downfall, whereas catharsis is emotional purging and anagnorisis is recognition.',
  ),
  LptQuestion(
    id: 'ge_en_exp_14',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'World Literature (Shakespeare)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In which Shakespearean play does Portia deliver the famous "The quality of mercy is not strained" speech?',
    choices: [
      'Macbeth',
      'The Merchant of Venice',
      'Othello',
      'Julius Caesar',
    ],
    correctIndex: 1,
    rationale:
        'In Act IV, Scene 1 of "The Merchant of Venice," Portia (disguised as a legal doctor) appeals to Shylock with the mercy speech.',
  ),
  LptQuestion(
    id: 'ge_en_exp_15',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Purposive Communication (Rhetorical Appeals)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A public health advocate cites peer-reviewed vaccination statistics from the WHO to persuade parents. Which Aristotelian appeal is primarily emphasized?',
    choices: [
      'Pathos',
      'Kairos',
      'Logos',
      'Bathos',
    ],
    correctIndex: 2,
    rationale:
        'Logos appeals to logic, data, and empirical evidence; ethos relies on speaker credibility, and pathos appeals to emotion.',
  ),
  LptQuestion(
    id: 'ge_en_exp_16',
    subject: LptSubject.genEd,
    subCategory: 'English',
    topic: 'Academic Writing & Thesis Construction',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Which thesis statement is BEST crafted for an argumentative academic essay on bilingual education?',
    choices: [
      'Bilingual education is a topic many teachers talk about today.',
      'This paper will discuss the history of languages in the Philippines.',
      'Some people like bilingual classrooms, while others do not.',
      'Structured bilingual instruction strengthens early literacy and cognitive flexibility when paired with sustained teacher training.',
    ],
    correctIndex: 3,
    rationale:
        'An effective argumentative thesis makes a specific, debatable claim with clear scope and supporting rationale rather than a vague announcement.',
  ),

  // =========================================================================
  // GENED SUBJECT 2: Filipino (16 items: ge_fi_exp_01 .. ge_fi_exp_16)
  // =========================================================================
  LptQuestion(
    id: 'ge_fi_exp_01',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Wastong Gamit ng Pinto at Pintuan',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Piliin ang wastong salita: "Huwag kang humarang sa ___ upang makadaan ang mga mag-aaral."',
    choices: [
      'pintuan',
      'pinto',
      'hagdan',
      'bintana',
    ],
    correctIndex: 0,
    rationale:
        'Ang "pintuan" (doorway) ay ang lagusan o daanan ng tao, samantalang ang "pinto" (door) ay ang isinasara at ibinubukas na bahagi.',
  ),
  LptQuestion(
    id: 'ge_fi_exp_02',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Wastong Gamit ng Pahirin at Pahiran',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Aling pangungusap ang may WASTONG gamit ng "pahirin" at "pahiran"?',
    choices: [
      'Pahirin mo ng mantikilya ang mainit na pandesal.',
      'Pahirin mo ang luha sa iyong mga mata.',
      'Pahiran mo ang alikabok sa ibabaw ng mesa.',
      'Pahirin mo ng langis ang sumasakit niyang tuhod.',
    ],
    correctIndex: 1,
    rationale:
        'Ang "pahirin" ay nangangahulugang pag-alis o pagpunas (pahirin ang luha), samantalang ang "pahiran" ay paglalagay ng isang bagay (pahiran ng mantikilya).',
  ),
  LptQuestion(
    id: 'ge_fi_exp_03',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Wastong Gamit ng Kong at Kung',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Punan ang patlang nang wasto: "Hindi ko alam ___ makadadalo ang aking kaibigang matagal ___ hindi nakikita."',
    choices: [
      'kong – kung',
      'kong – kong',
      'kung – kong',
      'kung – kung',
    ],
    correctIndex: 2,
    rationale:
        'Ang "kung" ay pangatnig na panubali (if/whether), habang ang "kong" ay pinaikling "ko na" (matagal ko nang hindi nakikita).',
  ),
  LptQuestion(
    id: 'ge_fi_exp_04',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Wastong Gamit ng Daw at Raw',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Alin sa mga sumusunod ang gumagamit nang WASTO ng "daw" o "raw"?',
    choices: [
      'Pupunta daw sila sa silid-aklatan mamaya.',
      'Umalis raw nang maaga ang punong-guro.',
      'Masarap raw ang kape sa kantina.',
      'Nagsimula raw ang paligsahan bago pa umulan.',
    ],
    correctIndex: 3,
    rationale:
        'Ginagamit ang "raw" kung ang sinusundang salita ("nagsimula") ay nagtatapos sa patinig o malapatinig (w, y), at "daw" kung sa katinig.',
  ),
  LptQuestion(
    id: 'ge_fi_exp_05',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Tayutay (Pagmamalabis)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Anong tayutay ang ginamit sa pahayag na "Bumaha ng luha sa buong nayon nang pumanaw ang iginagalang na guro"?',
    choices: [
      'Pagmamalabis (Hyperbole)',
      'Pagtutulad (Simile)',
      'Pagwawangis (Metaphor)',
      'Pagtawag (Apostrophe)',
    ],
    correctIndex: 0,
    rationale:
        'Ang "bumaha ng luha" ay lubhang pinalabis na paglalarawan ng matinding kalungkutan, na siyang katangian ng pagmamalabis (hyperbole).',
  ),
  LptQuestion(
    id: 'ge_fi_exp_06',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Tayutay (Pagsasatao)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Suriin ang taludtod: "Sumasayaw ang mga kawayan sa saliw ng hanging amihan." Anong tayutay ang litaw dito?',
    choices: [
      'Pag-uyam (Irony)',
      'Pagsasatao (Personification)',
      'Pagpapalit-saklaw (Synecdoche)',
      'Paghihimig (Onomatopoeia)',
    ],
    correctIndex: 1,
    rationale:
        'Ang pagsasatao ay nagbibigay ng kilos o katangiang pantao ("sumasayaw") sa mga bagay na walang buhay o hindi tao ("kawayan").',
  ),
  LptQuestion(
    id: 'ge_fi_exp_07',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Bahagi ng Pananalita (Pangatnig)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Sa pangungusap na "Nagtapos siya nang may karangalan BAGAMAN naranasan niya ang matinding kahirapan," anong bahagi ng pananalita ang salitang nakamalaking titik?',
    choices: [
      'Pang-ukol',
      'Pang-angkop',
      'Pangatnig',
      'Panghalip',
    ],
    correctIndex: 2,
    rationale:
        'Ang "bagaman" ay pangatnig na paninsay na nag-uugnay ng dalawang sugnay na may magkasalungat na diwa.',
  ),
  LptQuestion(
    id: 'ge_fi_exp_08',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Pokus ng Pandiwa (Tagaganap)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Tukuyin ang pokus ng pandiwa sa pangungusap: "Ipinagluto ni Aling Rosa ng sinigang ang kanyang mga anak."',
    choices: [
      'Pokus sa Tagaganap (Aktor)',
      'Pokus sa Kagamitan (Instrumental)',
      'Pokus sa Ganapan (Lokatib)',
      'Pokus sa Tagatanggap (Benepaktib)',
    ],
    correctIndex: 3,
    rationale:
        'Ang paksa ("ang kanyang mga anak") ang pinaglalaanan ng kilos na "ipinagluto," kaya ito ay nasa pokus sa tagatanggap o benepaktib.',
  ),
  LptQuestion(
    id: 'ge_fi_exp_09',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Pokus ng Pandiwa (Kagamitan)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Aling pangungusap ang nasa Pokus sa Kagamitan (Instrumental)?',
    choices: [
      'Ipinampunas niya sa pisara ang bagong basahan.',
      'Pinuntahan ng mga mag-aaral ang pambansang museo.',
      'Ikinatuwa ng guro ang mataas na marka ng klase.',
      'Nagbasa ng tula si Marco sa harap ng madla.',
    ],
    correctIndex: 0,
    rationale:
        'Sa pokus sa kagamitan, ang paksa ("ang bagong basahan") ang kasangkapang ginamit upang maisagawa ang kilos ("ipinampunas").',
  ),
  LptQuestion(
    id: 'ge_fi_exp_10',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Kasaysayan ng Wikang Pambansa',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Sino ang Pangulo ng Komonwelt na nagproklama sa Tagalog bilang batayan ng Wikang Pambansa noong Disyembre 30, 1937?',
    choices: [
      'Sergio Osmeña',
      'Manuel L. Quezon',
      'Jose P. Laurel',
      'Manuel Roxas',
    ],
    correctIndex: 1,
    rationale:
        'Sa bisa ng Kautusang Tagapagpaganap Blg. 134, ipinahayag ni Pangulong Manuel L. Quezon na Tagalog ang batayan ng Wikang Pambansa.',
  ),
  LptQuestion(
    id: 'ge_fi_exp_11',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Saligang Batas 1987 at Wikang Filipino',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Ayon sa Artikulo XIV, Seksyon 6 ng Saligang Batas ng 1987, ano ang opisyal na tawag sa wikang pambansa ng Pilipinas na patuloy na pinagyayaman batay sa umiiral na mga wika sa bansa?',
    choices: [
      'Pilipino',
      'Tagalog',
      'Filipino',
      'Kastila-Tagalog',
    ],
    correctIndex: 2,
    rationale:
        'Itinatakda ng Artikulo XIV, Seksyon 6 ng 1987 Konstitusyon na ang wikang pambansa ng Pilipinas ay Filipino.',
  ),
  LptQuestion(
    id: 'ge_fi_exp_12',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Panitikang Pilipino (Epiko)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Alin sa mga sumusunod ang itinuturing na kilalang epiko ng mga Ilokano na isinalaysay ni Pedro Bukaneg?',
    choices: [
      'Hudhud ni Aliguyon',
      'Ibalon',
      'Darangen',
      'Biag ni Lam-ang',
    ],
    correctIndex: 3,
    rationale:
        'Ang "Biag ni Lam-ang" ang tanyag na epikong-bayan ng mga Ilokano; ang Hudhud ay sa Ifugao, Ibalon sa Bicol, at Darangen sa Maranao.',
  ),
  LptQuestion(
    id: 'ge_fi_exp_13',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Komunikasyon at Pananaliksik (Tungkulin ng Wika)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Ayon kay M. A. K. Halliday, anong tungkulin ng wika ang ginagamit kapag ang isang mananaliksik ay nagtatanong at nagsisiyasat upang makatuklas ng bagong kaalaman?',
    choices: [
      'Heuristiko',
      'Regulatori',
      'Interaksyonal',
      'Personal',
    ],
    correctIndex: 0,
    rationale:
        'Ang tungkuling heuristiko ay ginagamit sa paghahanap at pagkalap ng impormasyon sa pamamagitan ng pagtatanong, panayam, at pananaliksik.',
  ),
  LptQuestion(
    id: 'ge_fi_exp_14',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Pagbasa at Pagsulat (Teorya ng Pagbasa)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Aling teorya ng pagbasa ang nagsasaad na ang pag-unawa ay nagaganap kapag iniuugnay ng mambabasa ang bagong impormasyon sa kanyang dating kaalaman (prior knowledge)?',
    choices: [
      'Teoryang Bottom-Up lamang',
      'Teoryang Iskema (Schema Theory)',
      'Teoryang Behaviorist',
      'Teoryang Pormalistiko',
    ],
    correctIndex: 1,
    rationale:
        'Binibigyang-diin ng Teoryang Iskema na ang dating kaalaman o iskema ng mambabasa ay mahalagang salik sa pagbuo ng kahulugan mula sa teksto.',
  ),
  LptQuestion(
    id: 'ge_fi_exp_15',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Pananaliksik (Etika sa Pagsulat)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Kinuha ng isang mag-aaral ang buong talata mula sa isang journal at pinalitan lamang ang ilang salita nang hindi binabanggit ang orihinal na may-akda. Anong paglabag ito?',
    choices: [
      'Wastong pagbubuod',
      'Malayang pagsasalin',
      'Plagyarismo (Plagiarism)',
      'Balidasyon ng datos',
    ],
    correctIndex: 2,
    rationale:
        'Ang pagpapalit ng iilang salita nang walang kaukulang pagkilala sa pinagkunang sanggunian ay malinaw na anyo ng plagyarismo.',
  ),
  LptQuestion(
    id: 'ge_fi_exp_16',
    subject: LptSubject.genEd,
    subCategory: 'Filipino',
    topic: 'Pagsulat ng Abstrak at Pamagat ng Pananaliksik',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Alin sa mga sumusunod ang PINAKAMABISANG pamagat ng pananaliksik dahil tiyak ang paksa, kalahok, at saklaw nito?',
    choices: [
      'Epekto ng Social Media sa mga Tao',
      'Pagbabasa sa Pilipinas Ngayon',
      'Mga Problema ng mga Estudyante sa Paaralan',
      'Antas ng Kasanayan sa Mapanuring Pagbasa ng mga Mag-aaral sa Baitang 10 ng Mataas na Paaralang Bayan ng San Isidro',
    ],
    correctIndex: 3,
    rationale:
        'Ang mabuting pamagat ng pananaliksik ay tiyak, malinaw, at tumutukoy sa baryabol, kalahok, at lugar ng pag-aaral.',
  ),

  // =========================================================================
  // GENED SUBJECT 3: Mathematics (16 items: ge_ma_exp_01 .. ge_ma_exp_16)
  // =========================================================================
  LptQuestion(
    id: 'ge_ma_exp_01',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Number Theory (LCM)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'What is the least common multiple (LCM) of 12, 18, and 24?',
    choices: [
      '72',
      '36',
      '48',
      '144',
    ],
    correctIndex: 0,
    rationale:
        'Prime factorizations: 12 = 2² × 3, 18 = 2 × 3², 24 = 2³ × 3. Taking the highest power of each prime gives 2³ × 3² = 8 × 9 = 72.',
  ),
  LptQuestion(
    id: 'ge_ma_exp_02',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Number Theory (Prime Factorization)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which expression gives the complete prime factorization of 180?',
    choices: [
      '2 × 3² × 10',
      '2² × 3² × 5',
      '2³ × 3 × 5',
      '4 × 9 × 5',
    ],
    correctIndex: 1,
    rationale:
        '180 = 4 × 9 × 5 = 2² × 3² × 5, where every base (2, 3, and 5) is a prime number.',
  ),
  LptQuestion(
    id: 'ge_ma_exp_03',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Ratios and Proportions',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In a school faculty, the ratio of male to female teachers is 3:5. If there are 40 teachers in total, how many are female?',
    choices: [
      '15',
      '20',
      '25',
      '30',
    ],
    correctIndex: 2,
    rationale:
        'Total parts = 3 + 5 = 8. Each part equals 40 ÷ 8 = 5 teachers. Female teachers = 5 × 5 = 25.',
  ),
  LptQuestion(
    id: 'ge_ma_exp_04',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Percentage Increase',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A teachers’ cooperative increased its membership from 80 to 100 members in one year. What is the percentage increase?',
    choices: [
      '15%',
      '20%',
      '30%',
      '25%',
    ],
    correctIndex: 3,
    rationale:
        'Percent increase = [(100 − 80) ÷ 80] × 100% = (20 ÷ 80) × 100% = 25%.',
  ),
  LptQuestion(
    id: 'ge_ma_exp_05',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Simple Interest',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'How much simple interest is earned on ₱15,000 invested at an annual rate of 6% for 3 years?',
    choices: [
      '₱2,700',
      '₱1,800',
      '₱2,400',
      '₱3,000',
    ],
    correctIndex: 0,
    rationale:
        'Using I = Prt: I = ₱15,000 × 0.06 × 3 = ₱900 × 3 = ₱2,700.',
  ),
  LptQuestion(
    id: 'ge_ma_exp_06',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Compound Interest',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'If ₱10,000 is deposited in a savings account paying 10% interest compounded annually, what will be the total balance after 2 years?',
    choices: [
      '₱12,000',
      '₱12,100',
      '₱11,500',
      '₱12,200',
    ],
    correctIndex: 1,
    rationale:
        'Using A = P(1 + r)^t: A = 10,000(1.10)² = 10,000 × 1.21 = ₱12,100.',
  ),
  LptQuestion(
    id: 'ge_ma_exp_07',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Linear Equations',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Solve for x in the linear equation: 3(2x − 4) = 2x + 12.',
    choices: [
      'x = 3',
      'x = 4',
      'x = 6',
      'x = 8',
    ],
    correctIndex: 2,
    rationale:
        'Expanding gives 6x − 12 = 2x + 12. Subtracting 2x and adding 12 yields 4x = 24, so x = 6.',
  ),
  LptQuestion(
    id: 'ge_ma_exp_08',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Systems of Linear Equations',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'The sum of two numbers is 42, and their difference is 10. What is the larger number?',
    choices: [
      '16',
      '21',
      '24',
      '26',
    ],
    correctIndex: 3,
    rationale:
        'Adding (x + y = 42) and (x − y = 10) gives 2x = 52, so the larger number is x = 26 (and y = 16).',
  ),
  LptQuestion(
    id: 'ge_ma_exp_09',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Plane Geometry (Perimeter)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'A rectangular school garden measures 14 meters in length and 9 meters in width. What is its perimeter?',
    choices: [
      '46 meters',
      '23 meters',
      '63 meters',
      '126 meters',
    ],
    correctIndex: 0,
    rationale:
        'Perimeter of a rectangle = 2(l + w) = 2(14 + 9) = 2(23) = 46 meters.',
  ),
  LptQuestion(
    id: 'ge_ma_exp_10',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Solid Geometry (Volume of Cylinder)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A cylindrical rainwater tank has a radius of 3 meters and a height of 7 meters. Using π ≈ 22/7, what is its volume?',
    choices: [
      '66 m³',
      '198 m³',
      '132 m³',
      '264 m³',
    ],
    correctIndex: 1,
    rationale:
        'Volume of a cylinder = πr²h = (22/7) × 3² × 7 = 22 × 9 = 198 cubic meters.',
  ),
  LptQuestion(
    id: 'ge_ma_exp_11',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Geometry (Pythagorean Theorem)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A 13-meter ladder leans against a vertical wall with its foot 5 meters from the base of the wall. How high up the wall does the ladder reach?',
    choices: [
      '8 meters',
      '10 meters',
      '12 meters',
      '11 meters',
    ],
    correctIndex: 2,
    rationale:
        'By the Pythagorean theorem, h = √(13² − 5²) = √(169 − 25) = √144 = 12 meters.',
  ),
  LptQuestion(
    id: 'ge_ma_exp_12',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Statistics (Median of Even Data Set)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'What is the median of the following six quiz scores: 14, 22, 18, 25, 19, 22?',
    choices: [
      '19.5',
      '20.0',
      '22.0',
      '20.5',
    ],
    correctIndex: 3,
    rationale:
        'Arranged in ascending order: 14, 18, 19, 22, 22, 25. The median is the average of the two middle values: (19 + 22) ÷ 2 = 20.5.',
  ),
  LptQuestion(
    id: 'ge_ma_exp_13',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Probability (Single Event)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A fair six-sided die is rolled once. What is the probability of rolling an even number greater than 2?',
    choices: [
      '1/3',
      '1/2',
      '1/6',
      '2/3',
    ],
    correctIndex: 0,
    rationale:
        'The favorable outcomes among {1, 2, 3, 4, 5, 6} are {4, 6}, giving 2/6 = 1/3.',
  ),
  LptQuestion(
    id: 'ge_ma_exp_14',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Number Patterns & Inductive Reasoning',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Find the next term in the number sequence: 3, 7, 15, 31, 63, ___',
    choices: [
      '95',
      '127',
      '125',
      '129',
    ],
    correctIndex: 1,
    rationale:
        'Each term follows the rule 2n + 1 (and successive differences double: 4, 8, 16, 32, 64). Thus, 2(63) + 1 = 127.',
  ),
  LptQuestion(
    id: 'ge_ma_exp_15',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Mathematical Logic (Contrapositive)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Which statement is the logically equivalent contrapositive of "If a candidate passes the LET, then the candidate earns a teaching license"?',
    choices: [
      'If a candidate earns a teaching license, then the candidate passed the LET.',
      'If a candidate does not pass the LET, then the candidate does not earn a teaching license.',
      'If a candidate does not earn a teaching license, then the candidate did not pass the LET.',
      'A candidate passes the LET if and only if the candidate earns a teaching license.',
    ],
    correctIndex: 2,
    rationale:
        'The contrapositive of (p → q) is (~q → ~p), which always shares the same truth value as the original conditional.',
  ),
  LptQuestion(
    id: 'ge_ma_exp_16',
    subject: LptSubject.genEd,
    subCategory: 'Mathematics',
    topic: 'Word Problems (Combined Work Rate)',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Ana can paint a classroom in 6 hours, while Ben can paint the same classroom in 3 hours. Working together at their constant rates, how many hours will it take them to finish?',
    choices: [
      '4.5 hours',
      '3 hours',
      '1.5 hours',
      '2 hours',
    ],
    correctIndex: 3,
    rationale:
        'Combined work rate = 1/6 + 1/3 = 3/6 = 1/2 classroom per hour. Therefore, together they complete the job in 2 hours.',
  ),

  // =========================================================================
  // GENED SUBJECT 4: Science (16 items: ge_sc_exp_01 .. ge_sc_exp_16)
  // =========================================================================
  LptQuestion(
    id: 'ge_sc_exp_01',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Science, Technology & Society (Scientific Revolution)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Who proposed the heliocentric model of the solar system, challenging the long-held geocentric view during the Scientific Revolution?',
    choices: [
      'Nicolaus Copernicus',
      'Claudius Ptolemy',
      'Gregor Mendel',
      'Louis Pasteur',
    ],
    correctIndex: 0,
    rationale:
        'Nicolaus Copernicus placed the Sun at the center of the solar system in "De revolutionibus orbium coelestium" (1543).',
  ),
  LptQuestion(
    id: 'ge_sc_exp_02',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Cell Biology (Mitosis vs. Meiosis)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which type of cell division produces four genetically distinct haploid gametes for sexual reproduction?',
    choices: [
      'Mitosis',
      'Meiosis',
      'Binary fission',
      'Budding',
    ],
    correctIndex: 1,
    rationale:
        'Meiosis involves two successive divisions and crossing-over, yielding four haploid cells with half the chromosome number.',
  ),
  LptQuestion(
    id: 'ge_sc_exp_03',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Genetics (Mendelian Inheritance)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In pea plants, tall (T) is dominant over short (t). Crossing two heterozygous tall plants (Tt × Tt) produces what expected phenotypic ratio?',
    choices: [
      '1 tall : 1 short',
      '2 tall : 1 short',
      '3 tall : 1 short',
      '1 tall : 3 short',
    ],
    correctIndex: 2,
    rationale:
        'A Tt × Tt cross yields genotypes TT, Tt, Tt, and tt—producing 3 tall (TT, Tt, Tt) to 1 short (tt).',
  ),
  LptQuestion(
    id: 'ge_sc_exp_04',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Ecology & Symbiotic Relationships',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Orchids growing harmlessly on tree branches to gain better sunlight without taking nutrients from the host tree illustrate which ecological relationship?',
    choices: [
      'Parasitism',
      'Mutualism',
      'Predation',
      'Commensalism',
    ],
    correctIndex: 3,
    rationale:
        'In commensalism, one organism benefits (the orchid receives support and sunlight) while the host (the tree) is neither helped nor harmed.',
  ),
  LptQuestion(
    id: 'ge_sc_exp_05',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Biodiversity & Philippine Endemic Species',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Why is the Philippines classified as one of the world’s 18 megadiverse countries and a biodiversity hotspot?',
    choices: [
      'It has exceptionally high species endemism coupled with severe habitat threats.',
      'It has a uniform desert climate across all islands.',
      'It contains no introduced or invasive species.',
      'Its coral reefs are isolated from the Coral Triangle.',
    ],
    correctIndex: 0,
    rationale:
        'A biodiversity hotspot combines extraordinary concentrations of endemic species with significant habitat loss requiring urgent conservation.',
  ),
  LptQuestion(
    id: 'ge_sc_exp_06',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Matter & Chemical vs. Physical Changes',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Which of the following processes represents a CHEMICAL change rather than a physical change?',
    choices: [
      'Melting ice cubes in a glass of water',
      'Rusting of an iron gate exposed to humid air',
      'Dissolving table salt in warm water',
      'Cutting a sheet of aluminum foil into strips',
    ],
    correctIndex: 1,
    rationale:
        'Rusting forms a new substance (iron oxide) through oxidation, whereas melting, dissolving, and cutting alter only physical form.',
  ),
  LptQuestion(
    id: 'ge_sc_exp_07',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Force & Motion (Newton’s Second Law)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A net horizontal force of 24 N acts on a 6-kg wooden crate across a frictionless floor. What is the crate’s acceleration?',
    choices: [
      '2 m/s²',
      '3 m/s²',
      '4 m/s²',
      '18 m/s²',
    ],
    correctIndex: 2,
    rationale:
        'From Newton’s second law (F = ma), acceleration a = F ÷ m = 24 N ÷ 6 kg = 4 m/s².',
  ),
  LptQuestion(
    id: 'ge_sc_exp_08',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Energy Transformations',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In a hydroelectric power plant, what energy transformation occurs as falling water spins a turbine connected to a generator?',
    choices: [
      'Chemical → Thermal → Nuclear',
      'Electrical → Mechanical → Potential',
      'Light → Sound → Chemical',
      'Gravitational Potential → Kinetic/Mechanical → Electrical',
    ],
    correctIndex: 3,
    rationale:
        'Stored water at height possesses gravitational potential energy, which becomes kinetic/mechanical energy in the turbine and then electrical energy in the generator.',
  ),
  LptQuestion(
    id: 'ge_sc_exp_09',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Earth Science (Plate Tectonics)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Why does the Philippine archipelago experience frequent earthquakes and active volcanism?',
    choices: [
      'It lies along convergent plate boundaries in the Pacific Ring of Fire.',
      'It sits in the stable interior of the Eurasian tectonic plate.',
      'Its islands are formed exclusively by glacial erosion.',
      'Earthquakes in the Philippines are caused solely by ocean tides.',
    ],
    correctIndex: 0,
    rationale:
        'Subduction zones along the Philippine Sea Plate and Eurasian Plate generate intense seismic and volcanic activity along the Pacific Ring of Fire.',
  ),
  LptQuestion(
    id: 'ge_sc_exp_10',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Meteorology (Philippine Typhoons)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Why do tropical cyclones typically weaken rapidly after making landfall over the mountainous terrain of Luzon?',
    choices: [
      'Cold ocean currents suddenly reverse direction on land.',
      'They lose their warm ocean moisture supply and encounter increased surface friction.',
      'The Coriolis effect becomes zero over land masses.',
      'Atmospheric pressure drops further once over mountains.',
    ],
    correctIndex: 1,
    rationale:
        'Typhoons draw latent heat energy from warm ocean waters; moving over land cuts off moisture while terrain friction disrupts wind circulation.',
  ),
  LptQuestion(
    id: 'ge_sc_exp_11',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Astronomy (Earth’s Seasons)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'What is the primary cause of Earth’s four astronomical seasons in temperate latitudes?',
    choices: [
      'Variations in Earth’s distance from the Sun alone',
      'Changes in the Moon’s gravitational pull',
      'The 23.5° axial tilt of Earth as it revolves around the Sun',
      'Sunspot cycles occurring every 11 years',
    ],
    correctIndex: 2,
    rationale:
        'Earth’s 23.5° axial tilt causes different hemispheres to receive more direct sunlight and longer daylight hours at different points in its orbit.',
  ),
  LptQuestion(
    id: 'ge_sc_exp_12',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Astronomy (Solar vs. Lunar Eclipse)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'During which lunar phase does a total solar eclipse occur?',
    choices: [
      'Full moon',
      'First quarter',
      'Last quarter',
      'New moon',
    ],
    correctIndex: 3,
    rationale:
        'A solar eclipse occurs when the Moon passes directly between Earth and the Sun, which only happens during the new moon phase.',
  ),
  LptQuestion(
    id: 'ge_sc_exp_13',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Climate Change & Greenhouse Effect',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'How do excess greenhouse gases such as carbon dioxide (CO₂) and methane (CH₄) intensify global warming?',
    choices: [
      'They absorb and re-radiate outgoing infrared heat back toward Earth’s surface.',
      'They block all visible sunlight from reaching the troposphere.',
      'They destroy nitrogen molecules that cool the oceans.',
      'They increase Earth’s rotational speed around its axis.',
    ],
    correctIndex: 0,
    rationale:
        'Greenhouse gases allow incoming shortwave solar radiation through but trap outgoing longwave infrared radiation, warming the lower atmosphere.',
  ),
  LptQuestion(
    id: 'ge_sc_exp_14',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Renewable Energy in the Philippines',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Which renewable energy source is uniquely well-suited to volcanic provinces like Albay, Leyte, and Negros Oriental because it provides reliable 24/7 baseload power?',
    choices: [
      'Rooftop solar panels without battery storage',
      'Geothermal energy',
      'Tidal barrage systems',
      'Diesel micro-generators',
    ],
    correctIndex: 1,
    rationale:
        'Geothermal power taps underground volcanic heat reservoirs and supplies continuous baseload electricity independent of weather or daylight.',
  ),
  LptQuestion(
    id: 'ge_sc_exp_15',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'STS & Bioethics (GMOs)',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'When evaluating the adoption of Vitamin A-enriched Golden Rice in the Philippines, which balanced STS perspective is most scientifically sound?',
    choices: [
      'Reject all biotechnology automatically regardless of clinical data.',
      'Approve every genetically modified crop without biosafety testing.',
      'Weigh nutritional benefits against peer-reviewed biosafety, ecological, and socioeconomic evidence.',
      'Rely solely on social media polls to determine food safety.',
    ],
    correctIndex: 2,
    rationale:
        'Responsible Science, Technology, and Society (STS) governance integrates empirical biosafety evidence with public health and socioeconomic impacts.',
  ),
  LptQuestion(
    id: 'ge_sc_exp_16',
    subject: LptSubject.genEd,
    subCategory: 'Science',
    topic: 'Experimental Design (Variables)',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A student wants to test whether organic compost increases pechay leaf growth compared to plain garden soil. To ensure a fair controlled experiment, what must be kept constant across both groups?',
    choices: [
      'Only the type of fertilizer used',
      'Nothing, so natural variation can dominate',
      'The final leaf height measured at harvest',
      'Sunlight exposure, watering volume, pot size, and seed variety',
    ],
    correctIndex: 3,
    rationale:
        'Controlling extraneous variables (light, water, pot size, seed variety) ensures that observed growth differences can be attributed to the independent variable (compost).',
  ),

  // =========================================================================
  // GENED SUBJECT 5: Social Sciences & Ethics (16 items: ge_ss_exp_01 .. ge_ss_exp_16)
  // =========================================================================
  LptQuestion(
    id: 'ge_ss_exp_01',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Readings in Philippine History (Primary Sources)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which of the following is a PRIMARY historical source for studying the 1521 Magellan expedition in the Philippines?',
    choices: [
      'Antonio Pigafetta’s firsthand chronicle "Primo Viaggio Intorno al Mondo"',
      'A 2020 university textbook summarizing Spanish colonization',
      'A modern documentary film about Lapu-Lapu',
      'An encyclopedia entry on the Battle of Mactan',
    ],
    correctIndex: 0,
    rationale:
        'Pigafetta was an eyewitness chronicler aboard the voyage, making his account a primary source.',
  ),
  LptQuestion(
    id: 'ge_ss_exp_02',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Philippine History (Katipunan & Kartilya)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Who authored the "Kartilya ng Katipunan," the moral and ethical guidebook of the Kataastaasan, Kagalanggalangang Katipunan ng mga Anak ng Bayan (KKK)?',
    choices: [
      'Apolinario Mabini',
      'Emilio Jacinto',
      'Marcelo H. del Pilar',
      'Graciano Lopez Jaena',
    ],
    correctIndex: 1,
    rationale:
        'Emilio Jacinto, the "Brains of the Katipunan," wrote the Kartilya ng Katipunan to guide Katipuneros in civic virtue and equality.',
  ),
  LptQuestion(
    id: 'ge_ss_exp_03',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Life and Works of Rizal (Novels)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'To whom did Jose Rizal dedicate his second novel, "El Filibusterismo" (1891)?',
    choices: [
      'The Filipino youth in Europe',
      'His mother, Teodora Alonso',
      'The three martyred priests Mariano Gomez, Jose Burgos, and Jacinto Zamora (Gomburza)',
      'Governor-General Emilio Terrero',
    ],
    correctIndex: 2,
    rationale:
        'Rizal dedicated "El Filibusterismo" to the memory of Fathers Gomez, Burgos, and Zamora, who were executed in 1872.',
  ),
  LptQuestion(
    id: 'ge_ss_exp_04',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Life and Works of Rizal (Essays)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In his essay "The Indolence of the Filipinos" (La Indolencia de los Filipinos), what central argument did Jose Rizal advance?',
    choices: [
      'Filipinos are biologically predisposed to avoid manual labor.',
      'Pre-colonial Filipinos had no trade or agriculture before Spain arrived.',
      'Tropical climate alone makes economic productivity impossible.',
      'Perceived indolence was a result of colonial abuses, forced labor, and lack of incentives rather than an inherent racial trait.',
    ],
    correctIndex: 3,
    rationale:
        'Rizal refuted Spanish racial stereotypes by showing how colonial exploitation, polo y servicio, and trade monopolies discouraged industry.',
  ),
  LptQuestion(
    id: 'ge_ss_exp_05',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'The Contemporary World (ASEAN)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which regional organization was founded in Bangkok on August 8, 1967, with the Philippines as one of its five original founding members?',
    choices: [
      'Association of Southeast Asian Nations (ASEAN)',
      'European Union (EU)',
      'Organization of Petroleum Exporting Countries (OPEC)',
      'North Atlantic Treaty Organization (NATO)',
    ],
    correctIndex: 0,
    rationale:
        'Indonesia, Malaysia, the Philippines, Singapore, and Thailand signed the 1967 Bangkok Declaration establishing ASEAN.',
  ),
  LptQuestion(
    id: 'ge_ss_exp_06',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'The Contemporary World (United Nations)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Which principal organ of the United Nations bears primary responsibility for maintaining international peace and security and can authorize peacekeeping missions?',
    choices: [
      'Trusteeship Council',
      'United Nations Security Council (UNSC)',
      'Economic and Social Council (ECOSOC)',
      'International Court of Justice (ICJ)',
    ],
    correctIndex: 1,
    rationale:
        'Under the UN Charter, the Security Council holds primary authority over peace and security, sanctions, and peacekeeping mandates.',
  ),
  LptQuestion(
    id: 'ge_ss_exp_07',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: '1987 Philippine Constitution (Bill of Rights)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Under Article III (Bill of Rights) of the 1987 Constitution, which writ protects a citizen against unlawful detention by requiring authorities to produce the person before a court?',
    choices: [
      'Writ of Kalikasan',
      'Writ of Certiorari',
      'Writ of Habeas Corpus',
      'Writ of Quo Warranto',
    ],
    correctIndex: 2,
    rationale:
        'The Writ of Habeas Corpus ("produce the body") safeguards personal liberty against illegal arrest or detention.',
  ),
  LptQuestion(
    id: 'ge_ss_exp_08',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: '1987 Philippine Constitution (Education Mandate)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Under Article XIV, Section 5(5) of the 1987 Philippine Constitution, which sector is mandated to receive the HIGHEST budgetary priority from the State?',
    choices: [
      'National defense',
      'Tourism promotion',
      'Public works and highways',
      'Education',
    ],
    correctIndex: 3,
    rationale:
        'Article XIV, Section 5(5) explicitly directs the State to assign the highest budgetary priority to education.',
  ),
  LptQuestion(
    id: 'ge_ss_exp_09',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Economics (Law of Demand)',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Holding all other factors constant (ceteris paribus), what happens to the quantity demanded of a normal good when its market price rises sharply?',
    choices: [
      'Quantity demanded decreases.',
      'Quantity demanded increases.',
      'Quantity demanded remains permanently fixed.',
      'Supply disappears completely.',
    ],
    correctIndex: 0,
    rationale:
        'The Law of Demand states an inverse relationship between price and quantity demanded, ceteris paribus.',
  ),
  LptQuestion(
    id: 'ge_ss_exp_10',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Economics (Inflation & Purchasing Power)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'When a country experiences sustained high inflation while workers’ nominal wages remain unchanged, what happens to their real purchasing power?',
    choices: [
      'It increases proportionally with prices.',
      'It decreases because each peso buys fewer goods and services.',
      'It stays completely unaffected.',
      'It doubles automatically every year.',
    ],
    correctIndex: 1,
    rationale:
        'Inflation erodes the purchasing power of money; if prices rise faster than wages, real income declines.',
  ),
  LptQuestion(
    id: 'ge_ss_exp_11',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Economics (GDP vs. GNP/GNI)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Remittances and earnings generated by Overseas Filipino Workers (OFWs) abroad are counted in the Philippines’ Gross National Income (GNI) but NOT in its Gross Domestic Product (GDP). Why?',
    choices: [
      'GDP measures only agricultural output.',
      'OFW earnings are excluded from all national accounts.',
      'GDP measures production within Philippine geographic borders, whereas GNI measures income earned by Filipino nationals anywhere.',
      'GNI excludes all domestic manufacturing.',
    ],
    correctIndex: 2,
    rationale:
        'GDP is territorial (produced inside the country), whereas GNI/GNP is nationality-based (earned by a country’s citizens domestically and abroad).',
  ),
  LptQuestion(
    id: 'ge_ss_exp_12',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Ethics (Kantian Deontology)',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A teacher refuses to alter a failing student’s grade despite pressure from an influential official, stating that honesty is a universal moral duty regardless of consequences. Which ethical theory is exemplified?',
    choices: [
      'Ethical Egoism',
      'Act Utilitarianism',
      'Cultural Relativism',
      'Kantian Deontology',
    ],
    correctIndex: 3,
    rationale:
        'Immanuel Kant’s deontological ethics grounds morality in universalizable duty (the Categorical Imperative) rather than personal gain or outcomes.',
  ),
  LptQuestion(
    id: 'ge_ss_exp_13',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Ethics (Aristotelian Virtue Ethics)',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In Aristotle’s "Nicomachean Ethics," moral virtue—such as courage lying between cowardice and recklessness—is achieved by practicing which principle?',
    choices: [
      'The Golden Mean',
      'The Veil of Ignorance',
      'The Social Contract',
      'The Hedonic Calculus',
    ],
    correctIndex: 0,
    rationale:
        'Aristotle taught that virtue is a habitual mean between two extremes: deficiency and excess (the Golden Mean).',
  ),
  LptQuestion(
    id: 'ge_ss_exp_14',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Filipino Values & Ethics',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'How should a Filipino educator ethically apply "pakikisama" in a school setting?',
    choices: [
      'By staying silent whenever colleagues commit academic dishonesty',
      'By fostering harmonious teamwork while upholding integrity and fair standards',
      'By granting automatic passing grades to relatives and friends',
      'By avoiding all constructive feedback during faculty meetings',
    ],
    correctIndex: 1,
    rationale:
        'Positive pakikisama promotes solidarity and mutual respect without compromising ethical principles or professional accountability.',
  ),
  LptQuestion(
    id: 'ge_ss_exp_15',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Art Appreciation (Philippine Visual Arts)',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Which Filipino painter won the gold medal at the 1884 Madrid Exposition of Fine Arts for his monumental canvas "Spoliarium"?',
    choices: [
      'Fernando Amorsolo',
      'Carlos "Botong" Francisco',
      'Juan Luna',
      'Benedicto Cabrera (BenCab)',
    ],
    correctIndex: 2,
    rationale:
        'Juan Luna painted "Spoliarium," winning the first-class gold medal in Madrid in 1884 and symbolizing Filipino excellence during the Propaganda Movement.',
  ),
  LptQuestion(
    id: 'ge_ss_exp_16',
    subject: LptSubject.genEd,
    subCategory: 'Social Sciences & Ethics',
    topic: 'Contemporary World (Sustainable Development)',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A municipal council wants to design a local livelihood ordinance aligned with the UN Sustainable Development Goals (SDGs). Which policy design BEST integrates economic, social, and environmental sustainability?',
    choices: [
      'Clear coastal mangroves immediately to build short-term parking lots.',
      'Ban all local small businesses without offering transition support.',
      'Import disposable plastics to lower packaging costs for vendors.',
      'Train displaced fishers in eco-tourism and mangrove rehabilitation while funding zero-waste community markets.',
    ],
    correctIndex: 3,
    rationale:
        'True sustainable development balances economic livelihood, social inclusion, and ecological preservation for both present and future generations.',
  ),
];
