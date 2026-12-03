import '../models/bloom_models.dart';
import 'expanded/gened_expanded_questions.dart';
import 'expanded/majors_lang_math_questions.dart';
import 'expanded/majors_sci_soc_questions.dart';
import 'expanded/majors_val_mapeh_tle_questions.dart';
import 'expanded/profed_expanded_questions.dart';
import 'major_questions.dart';
import 'profed_gened_questions.dart';

/// Authentic PRC BLEPT / LET (LPT) study reviewers and 502-item board-style
/// question bank organized by official PRC Enhanced TOS clusters, GenEd subjects,
/// and all 9 Secondary Areas of Specialization (Majorship).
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

  /// 19 structured PRC reviewers (all starting at 0% unread):
  /// - 5 ProfEd Enhanced TOS Clusters (100% of ProfEd blueprint)
  /// - 5 GenEd Subject Areas (English, Filipino, Math, Science, Social Sciences & Ethics)
  /// - 9 Dedicated Secondary Majorship Reviewers (1 per major, auto-filtered to user's major!)
  static const List<StudyModule> modules = [
    // ================= PROFED (5 PRC TOS Clusters) =================
    StudyModule(
      id: 'mod_teaching_profession',
      subject: LptSubject.profEd,
      subCategory: 'The Teaching Profession',
      moduleLabel: 'ProfEd • 15% TOS',
      title: 'The Teaching Profession, Ethics & PPST',
      summary:
          'RA 7836, RA 4670 (Magna Carta), Code of Ethics (PRC Res. 435), and the 7 PPST Domains.',
      pages: 16,
      readMinutes: 14,
      iconName: 'gavel',
      keyPoints: [
        'RA 7836 (Philippine Teachers Professionalization Act of 1994) institutionalizes the LET under PRC.',
        'RA 4670 (Magna Carta for Public School Teachers) safeguards tenure, academic freedom, study leave, and a maximum of 6 hours of actual classroom teaching.',
        'Code of Ethics (Article VIII): Evaluation of learners must be based strictly on merit and quality of academic work.',
        'PPST (DepEd Order No. 42, s. 2017) defines 7 Domains and 4 Career Stages: Beginning, Proficient, Highly Proficient, and Distinguished.',
      ],
    ),
    StudyModule(
      id: 'mod_curriculum_edtech',
      subject: LptSubject.profEd,
      subCategory: 'Curriculum, Methods & EdTech',
      moduleLabel: 'ProfEd • 30% TOS',
      title: 'Curriculum, Teaching Methods & EdTech',
      summary:
          'Tyler & Taba models, Understanding by Design (UbD), Revised Bloom’s Taxonomy, TPACK, and New Literacies.',
      pages: 26,
      readMinutes: 20,
      iconName: 'devices',
      keyPoints: [
        'Ralph Tyler’s Linear Model starts with objectives; Hilda Taba’s Grassroots Model starts inductively by diagnosing learner needs.',
        'Backward Design (UbD): 1) Identify desired results, 2) Determine acceptable evidence, 3) Plan learning experiences.',
        'Revised Bloom’s Taxonomy: Remember → Understand → Apply → Analyze → Evaluate → Create.',
        'TPACK integrates Technological, Pedagogical, and Content Knowledge for purposeful digital instruction.',
      ],
    ),
    StudyModule(
      id: 'mod_child_dev',
      subject: LptSubject.profEd,
      subCategory: 'Child & Adolescent Learners',
      moduleLabel: 'ProfEd • 20% TOS',
      title: 'Child & Adolescent Learners & Principles',
      summary:
          'Piaget, Vygotsky (ZPD), Erikson, Kohlberg, Bandura, Bronfenbrenner, and Inclusive Education.',
      pages: 22,
      readMinutes: 18,
      iconName: 'child_care',
      keyPoints: [
        'Piaget’s Stages: Sensorimotor (0–2), Preoperational (2–7, centration/lack of conservation), Concrete Operational (7–11), Formal Operational (12+).',
        'Vygotsky’s Zone of Proximal Development (ZPD): Guided mastery through scaffolding from a More Knowledgeable Other.',
        'Erikson’s Crises: Elementary = Industry vs. Inferiority; Adolescence = Identity vs. Role Confusion.',
        'Bronfenbrenner’s Ecological Systems: Microsystem, Mesosystem (home–school link), Exosystem, Macrosystem, Chronosystem.',
      ],
    ),
    StudyModule(
      id: 'mod_assessment',
      subject: LptSubject.profEd,
      subCategory: 'Assessment of Learning',
      moduleLabel: 'ProfEd • 15% TOS',
      title: 'Assessment of Learning 1 & 2',
      summary:
          'Assessment FOR/AS/OF learning, Table of Specifications (TOS), validity, reliability, and DepEd Order No. 8.',
      pages: 24,
      readMinutes: 20,
      iconName: 'fact_check',
      keyPoints: [
        'Assessment FOR learning (formative) guides teaching; AS learning builds self-reflection; OF learning (summative) certifies achievement.',
        'A Table of Specifications (TOS) ensures content validity by matching test items to objectives and teaching hours.',
        'A test can be reliable without being valid, but cannot be valid without being reliable.',
        'DepEd Order No. 8, s. 2015: Performance Tasks carry 60% weight in MAPEH and EPP/TLE, and 50% in Languages/AP/EsP.',
      ],
    ),
    StudyModule(
      id: 'mod_field_study',
      subject: LptSubject.profEd,
      subCategory: 'Field Study & Teaching Internship',
      moduleLabel: 'ProfEd • 20% TOS',
      title: 'Field Study, Internship & Action Research',
      summary:
          'Proactive classroom management (Kounin), Classroom Action Research, and official DepEd School Forms (SF1–SF10).',
      pages: 18,
      readMinutes: 15,
      iconName: 'menu_book',
      keyPoints: [
        'Jacob Kounin’s "With-it-ness" reflects continuous teacher awareness of all classroom areas without halting lesson momentum.',
        'Classroom Action Research is practitioner-led inquiry aimed at solving immediate, localized instructional challenges.',
        'Essential DepEd School Forms: SF1 (School Register), SF2 (Daily Attendance), SF9 (Progress Report Card), SF10 (Permanent Record).',
        'Proactive classroom management establishes clear routines, shared group roles, and transition cues beforehand.',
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
          'Communication models, grammar mechanics, figures of speech, and Philippine/World literature.',
      pages: 16,
      readMinutes: 15,
      iconName: 'article',
      keyPoints: [
        'Communication Models: Shannon-Weaver (linear), Schramm (interactive), Barnlund (transactional simultaneous exchange).',
        'Subject–Verb Agreement: Intervening phrases ("along with", "as well as") never change the number of the subject.',
        'Figures of Speech: Metonymy (associated substitute like "Malacañang"), Synecdoche (part for whole), Irony, Metaphor.',
        'Paz Marquez Benitez’s "Dead Stars" (1925) is the landmark first modern Philippine short story in English.',
      ],
    ),
    StudyModule(
      id: 'mod_gened_filipino',
      subject: LptSubject.genEd,
      subCategory: 'Filipino',
      moduleLabel: 'GenEd • Filipino',
      title: 'Malayuning Komunikasyon at Panitikan',
      summary:
          'Wastong gamit (nang/ng, rin/din), antas ng wika, at mga klasikong akdang Pilipino.',
      pages: 16,
      readMinutes: 14,
      iconName: 'translate',
      keyPoints: [
        'Gamit ng "nang": sumasagot sa paano/kailan, inuulit na pandiwa, o kapalit ng "upang" at "noong"; "ng" bago ang pangngalan.',
        'Gumamit ng "rin/raw" kapag ang sinusundang salita ay nagtatapos sa patinig (a, e, i, o, u) o malapatinig (w, y).',
        'Lope K. Santos ang "Ama ng Balarilang Tagalog" at may-akda ng "Banaag at Sikat".',
        'Antas ng Wika: Pormal (Pambansa, Pampanitikan) at Impormal (Lalawiganin, Kolokyal, Balbal).',
      ],
    ),
    StudyModule(
      id: 'mod_gened_math',
      subject: LptSubject.genEd,
      subCategory: 'Mathematics',
      moduleLabel: 'GenEd • Math',
      title: 'Mathematics, Algebra & Statistics',
      summary:
          'Central tendency, discounts/percentages, plane geometry, and LET word problem strategies.',
      pages: 18,
      readMinutes: 16,
      iconName: 'science',
      keyPoints: [
        'Mean = arithmetic average (sensitive to outliers); Median = middle value (best for skewed data); Mode = most frequent.',
        'Discount Price = Original Price × (1 − Discount Rate); Markup Price = Cost × (1 + Markup Rate).',
        'Plane Geometry: Triangle interior angles sum to 180°; Quadrilateral interior angles sum to 360°.',
        'Probability = Favorable Outcomes / Total Possible Outcomes (always between 0 and 1).',
      ],
    ),
    StudyModule(
      id: 'mod_gened_science',
      subject: LptSubject.genEd,
      subCategory: 'Science',
      moduleLabel: 'GenEd • Science',
      title: 'Biological, Physical & Earth Science',
      summary:
          'Cell organelles, ecosystems, acids & bases, atmospheric layers, and Science-Technology-Society (STS).',
      pages: 20,
      readMinutes: 18,
      iconName: 'science',
      keyPoints: [
        'Mitochondria generate ATP via aerobic cellular respiration; Chloroplasts run photosynthesis; Ribosomes build proteins.',
        'Atmosphere: Troposphere (weather), Stratosphere (ozone layer absorbing UV), Mesosphere, Thermosphere.',
        'pH Scale: pH < 7 is acidic (turns blue litmus red); pH = 7 is neutral; pH > 7 is basic/alkaline.',
        'Decomposers (fungi & bacteria) recycle nutrients from dead organic matter back into ecosystems.',
      ],
    ),
    StudyModule(
      id: 'mod_gened_socsci',
      subject: LptSubject.genEd,
      subCategory: 'Social Sciences & Ethics',
      moduleLabel: 'GenEd • SocSci & Ethics',
      title: 'Philippine History, Rizal, Constitution & Ethics',
      summary:
          'Historical criticism, RA 1425 (Rizal Law), 1987 Constitution, Contemporary World, and ethical theories.',
      pages: 20,
      readMinutes: 18,
      iconName: 'history_edu',
      keyPoints: [
        'External criticism checks physical authenticity of a document; Internal criticism evaluates truthfulness of its content.',
        'RA 1425 (Rizal Law) mandates the study of Jose Rizal’s life and writings in all Philippine schools.',
        '1987 Constitution establishes three co-equal branches with separation of powers and checks and balances.',
        'Ethical Frameworks: Utilitarianism (greatest good for greatest number), Deontology (duty/rules), Virtue Ethics (character).',
      ],
    ),

    // ================= SECONDARY MAJORSHIP REVIEWERS (9 Majors) =================
    StudyModule(
      id: 'mod_major_english',
      subject: LptSubject.specialization,
      subCategory: 'English Major',
      majorTag: 'English',
      moduleLabel: 'Major • English (40% LET)',
      title: 'English Majorship: Linguistics, Literature & CLT',
      summary:
          'Morphology, syntax, stylistics, literary criticism (Formalism/Marxism), and Communicative Language Teaching.',
      pages: 22,
      readMinutes: 18,
      iconName: 'school',
      keyPoints: [
        'Morphemes are the smallest meaningful units (e.g., "un-" + "happy" + "-ness" = 3 morphemes).',
        'Communicative Language Teaching (CLT) emphasizes authentic meaning-making over isolated mechanical drills.',
        'Formalism / New Criticism examines the text’s internal form, imagery, and paradox independent of author biography.',
        'ESP (English for Specific Purposes) tailors vocabulary and discourse to learners’ academic or workplace contexts.',
      ],
    ),
    StudyModule(
      id: 'mod_major_filipino',
      subject: LptSubject.specialization,
      subCategory: 'Filipino Major',
      majorTag: 'Filipino',
      moduleLabel: 'Major • Filipino (40% LET)',
      title: 'Filipino Majorship: Linggwistika at Pagsasalin',
      summary:
          'Ponolohiya, pagbabagong morpoponemiko (asimilasyon, metatesis), panunuring pampanitikan, at pagsasaling-wika.',
      pages: 20,
      readMinutes: 16,
      iconName: 'translate',
      keyPoints: [
        'Ponema ang pinakamaliit na makabuluhang tunog (pares minimal: bala/pala); Morpema ang pinakamaliit na yunit ng kahulugan.',
        'Asimilasyong parsyal: pang- + bansa → pambansa; Asimilasyong ganap: pang- + tali → panali.',
        'Sa pagsasaling idyomatiko, ang diwa at kultural na konteksto ang isinasalin, hindi ang literal na salita.',
        'Panunuring Pampanitikan: Realismo, Romantisismo, Eksistensyalismo, Peminismo, at Marxismo.',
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
          'Analytic geometry, trigonometric identities, differentiation/integration rules, and problem-solving pedagogy.',
      pages: 24,
      readMinutes: 20,
      iconName: 'school',
      keyPoints: [
        'Slope formula: m = (y₂ − y₁) / (x₂ − x₁); Point-slope form: y − y₁ = m(x − x₁).',
        'Power Rule for Derivatives: d/dx(axⁿ) = n·axⁿ⁻¹; derivative of any constant is 0.',
        'Fundamental Pythagorean Identity: sin²(θ) + cos²(θ) = 1; tan(θ) = sin(θ)/cos(θ).',
        'Polya’s 4-Step Problem Solving: Understand the problem → Devise a plan → Carry out the plan → Look back.',
      ],
    ),
    StudyModule(
      id: 'mod_major_biosci',
      subject: LptSubject.specialization,
      subCategory: 'Biological Science Major',
      majorTag: 'Biological Science',
      moduleLabel: 'Major • BioSci (40% LET)',
      title: 'Biological Science: Genetics, Cell Division & 5E',
      summary:
          'Mendelian genetics, mitosis vs. meiosis, taxonomy, ecology, and the 5E Inquiry Instructional Model.',
      pages: 22,
      readMinutes: 18,
      iconName: 'science',
      keyPoints: [
        'Monohybrid heterozygous cross (Tt × Tt) yields a 1:2:1 genotypic ratio and 3:1 phenotypic ratio.',
        'Mitosis produces 2 identical diploid cells for growth/repair; Meiosis produces 4 genetically varied haploid gametes.',
        '5E Science Inquiry Model: Engage → Explore → Explain → Elaborate → Evaluate.',
        'Linnaean Taxonomy Hierarchy: Domain → Kingdom → Phylum → Class → Order → Family → Genus → Species.',
      ],
    ),
    StudyModule(
      id: 'mod_major_physci',
      subject: LptSubject.specialization,
      subCategory: 'Physical Science Major',
      majorTag: 'Physical Science',
      moduleLabel: 'Major • PhySci (40% LET)',
      title: 'Physical Science: Mechanics, Bonding & Circuits',
      summary:
          'Newton’s laws of motion, covalent vs. ionic bonding, Ohm’s Law, thermodynamics, and lab safety.',
      pages: 22,
      readMinutes: 18,
      iconName: 'science',
      keyPoints: [
        'Newton’s Laws: 1st (Inertia), 2nd (F = ma), 3rd (Action–Reaction).',
        'Covalent bonds share electrons (nonmetal + nonmetal); Ionic bonds transfer electrons (metal + nonmetal).',
        'Ohm’s Law: V = I·R (Voltage = Current × Resistance); Power P = V·I.',
        'Conservation of Energy: Energy cannot be created or destroyed, only transformed from one form to another.',
      ],
    ),
    StudyModule(
      id: 'mod_major_socstud',
      subject: LptSubject.specialization,
      subCategory: 'Social Studies Major',
      majorTag: 'Social Studies',
      moduleLabel: 'Major • SocStudies (40% LET)',
      title: 'Social Studies: Economics, History & Sociology',
      summary:
          'Opportunity cost, Malolos to 1987 Constitutions, ethnocentrism vs. cultural relativism, and world geography.',
      pages: 22,
      readMinutes: 18,
      iconName: 'history_edu',
      keyPoints: [
        'Opportunity cost is the value of the next best alternative foregone in any economic allocation choice.',
        'The 1899 Malolos Constitution established the First Philippine Republic with Emilio Aguinaldo as President.',
        'Ethnocentrism judges other cultures by one’s own standards; Cultural Relativism understands cultures in context.',
        'Law of Demand: Price and quantity demanded move inversely, ceteris paribus.',
      ],
    ),
    StudyModule(
      id: 'mod_major_values',
      subject: LptSubject.specialization,
      subCategory: 'Values Education Major',
      majorTag: 'Values Education',
      moduleLabel: 'Major • Values Ed (40% LET)',
      title: 'Values Education: Moral Reasoning & Affective Growth',
      summary:
          'Kohlberg’s stages, Values Clarification (Choosing/Prizing/Acting), and Krathwohl’s Affective Domain.',
      pages: 18,
      readMinutes: 15,
      iconName: 'school',
      keyPoints: [
        'Values Clarification (Raths, Harmin & Simon): Choosing freely → Prizing/cherishing → Acting consistently.',
        'Krathwohl’s Affective Domain: Receiving → Responding → Valuing → Organization → Characterization by a Value.',
        'Structured ethical dilemma discussions develop post-conventional moral reasoning grounded in human dignity.',
        'Core DepEd Values: Maka-Diyos, Maka-tao, Makakalikasan, at Makabansa.',
      ],
    ),
    StudyModule(
      id: 'mod_major_mapeh',
      subject: LptSubject.specialization,
      subCategory: 'MAPEH Major',
      majorTag: 'MAPEH',
      moduleLabel: 'Major • MAPEH (40% LET)',
      title: 'MAPEH: Music, Arts, PE (FITT) & First Aid',
      summary:
          'Philippine gong ensembles (Kulintang), design principles, FITT fitness prescription, and R.I.C.E. first aid.',
      pages: 20,
      readMinutes: 16,
      iconName: 'school',
      keyPoints: [
        'F.I.T.T. Fitness Principle: Frequency, Intensity, Time, and Type of physical activity.',
        'Kulintang is the traditional Southern Philippine horizontal knobbed gong ensemble (Maguindanao/Maranao).',
        'R.I.C.E. First Aid for acute sprains: Rest, Ice, Compression, Elevation.',
        'Elements of Visual Art: Line, Shape, Form, Space, Color, Value, and Texture.',
      ],
    ),
    StudyModule(
      id: 'mod_major_tle',
      subject: LptSubject.specialization,
      subCategory: 'TLE / TVTEd Major',
      majorTag: 'TLE / TVTEd',
      moduleLabel: 'Major • TLE/TVTEd (40% LET)',
      title: 'TLE / TVTEd: 5S Safety, Costing & Competency Tasks',
      summary:
          '5S workplace management, markup costing, Home Economics/ICT/Industrial Arts foundations, and authentic rubrics.',
      pages: 20,
      readMinutes: 16,
      iconName: 'school',
      keyPoints: [
        '5S Shop Management: Seiri (Sort), Seiton (Set in Order), Seiso (Shine), Seiketsu (Standardize), Shitsuke (Sustain).',
        'Selling Price = Unit Cost + (Unit Cost × Markup Rate).',
        'Performance-based practical demonstrations with analytic rubrics are the most valid assessment for technical skills.',
        'OHS (Occupational Health & Safety) requires hazard identification and proper PPE before shop operations.',
      ],
    ),
  ];

  /// Full 502-item PRC LET board-style practice question bank:
  /// - 150 Professional Education (30 per official PRC TOS cluster × 5)
  /// - 100 General Education (20 per GenEd subject × 5)
  /// - 252 Secondary Education Majors (28 per major × 9)
  static const List<LptQuestion> questions = [
    ...profEdGenEdQuestions,
    ...profEdExpandedQuestions,
    ...genEdExpandedQuestions,
    ...majorQuestions,
    ...majorsLangMathQuestions,
    ...majorsSciSocQuestions,
    ...majorsValMapehTleQuestions,
  ];
}
