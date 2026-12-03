import '../../models/bloom_models.dart';

/// 75 original board-style Philippine PRC LET Secondary Specialization questions:
/// 25 Biological Science, 25 Physical Science, and 25 Social Studies.
const List<LptQuestion> majorsSciSocQuestions = [
  // =========================================================================
  // 1. BIOLOGICAL SCIENCE MAJOR (25 items: mj_bs_exp_01 .. mj_bs_exp_25)
  // =========================================================================
  LptQuestion(
    id: 'mj_bs_exp_01',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Cell Structure & Organelles',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'A pancreatic cell actively synthesizes and secretes digestive enzymes. Which sequence accurately traces the pathway of a newly synthesized secretory protein?',
    choices: [
      'Free ribosome → central vacuole → chloroplast → cell wall',
      'Smooth ER → lysosome → mitochondrion → plasma membrane',
      'Golgi apparatus → rough ER → peroxisome → nuclear envelope',
      'Rough ER → Golgi apparatus → secretory vesicle → plasma membrane',
    ],
    correctIndex: 3,
    rationale:
        'Secretory proteins are translated on rough ER ribosomes, modified and sorted in the Golgi apparatus, and exported via secretory vesicles fusing with the plasma membrane.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_02',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Cell Membrane & Transport',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'When a fresh Elodea leaf cell is mounted in a 10% NaCl solution and observed under a compound microscope, its plasma membrane pulls away from the cell wall. What phenomenon is occurring?',
    choices: [
      'Cytolysis in a hypotonic solution',
      'Endocytosis via active transport',
      'Turgidity in an isotonic solution',
      'Plasmolysis in a hypertonic solution',
    ],
    correctIndex: 3,
    rationale:
        'A 10% NaCl solution is hypertonic relative to the plant cell cytoplasm, causing water to exit by osmosis and the protoplast to shrink away from the cell wall (plasmolysis).',
  ),
  LptQuestion(
    id: 'mj_bs_exp_03',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Photosynthesis',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'During the Calvin cycle of photosynthesis, which enzyme catalyzes the fixation of atmospheric CO₂ onto ribulose-1,5-bisphosphate (RuBP)?',
    choices: [
      'ATP synthase',
      'Phosphofructokinase',
      'DNA polymerase',
      'RuBisCO',
    ],
    correctIndex: 3,
    rationale:
        'Ribulose-1,5-bisphosphate carboxylase/oxygenase (RuBisCO) catalyzes the carbon fixation step in the chloroplast stroma.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_04',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Cellular Respiration',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'What is the specific role of molecular oxygen (O₂) in aerobic cellular respiration?',
    choices: [
      'It directly splits glucose into two pyruvate molecules during glycolysis.',
      'It donates high-energy electrons to NAD⁺ during the Krebs cycle.',
      'It converts lactic acid into acetyl-CoA in the cytosol.',
      'It serves as the final electron acceptor at the end of the mitochondrial electron transport chain.',
    ],
    correctIndex: 3,
    rationale:
        'Oxygen accepts low-energy electrons and protons at Complex IV of the inner mitochondrial membrane to form water, keeping the electron transport chain running.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_05',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Cellular Respiration & Fermentation',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A yeast culture growing in sealed grape juice stops receiving oxygen yet continues to produce a small amount of ATP. Why is alcoholic fermentation necessary for glycolysis to continue?',
    choices: [
      'It regenerates NAD⁺ from NADH so glycolysis can keep oxidizing glucose.',
      'It generates large amounts of FADH₂ for the Krebs cycle.',
      'It converts ethanol directly into ATP inside mitochondria.',
      'It breaks down cellulose into glucose monomers.',
    ],
    correctIndex: 0,
    rationale:
        'Fermentation transfers electrons from NADH to acetaldehyde (forming ethanol), replenishing the NAD⁺ pool required for substrate-level phosphorylation in glycolysis.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_06',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Mitosis & Meiosis',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'During which stage of meiosis do homologous chromosomes pair up in synapsis and exchange genetic segments via crossing-over?',
    choices: [
      'Metaphase II',
      'Anaphase I',
      'Telophase II',
      'Prophase I',
    ],
    correctIndex: 3,
    rationale:
        'Synapsis (formation of tetrads) and crossing-over at chiasmata occur during Prophase I, generating new allele combinations.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_07',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Chromosomal Nondisjunction',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'If homologous chromosomes fail to separate during Anaphase I of oogenesis, what will be the chromosome complement of the resulting gametes after Meiosis II?',
    choices: [
      'Two gametes will be n + 1 and two will be n − 1.',
      'All four gametes will be normal haploid (n).',
      'Two gametes will be normal (n), one will be n + 1, and one will be n − 1.',
      'All four gametes will be diploid (2n).',
    ],
    correctIndex: 0,
    rationale:
        'Nondisjunction in Meiosis I sends both homologs to one daughter cell and none to the other, yielding two trisomic-potential (n + 1) and two monosomic-potential (n − 1) gametes.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_08',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Non-Mendelian Genetics',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A mother with blood type AB (IᴬIᴮ) and a father with blood type O (ii) have a biological child. What are the possible blood types of their child?',
    choices: [
      'Type AB or Type O only',
      'Type O only',
      'Type A, Type B, Type AB, or Type O',
      'Type A or Type B only',
    ],
    correctIndex: 3,
    rationale:
        'The cross IᴬIᴮ × ii produces only Iᴬi (Type A) and Iᴮi (Type B) genotypes in a 1:1 ratio.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_09',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'DNA Replication',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Why is the lagging strand synthesized discontinuously as Okazaki fragments during DNA replication?',
    choices: [
      'DNA polymerase can only add nucleotides to the free 3′ OH end, synthesizing exclusively in the 5′ → 3′ direction.',
      'Helicase unwinds only one strand of the DNA double helix.',
      'RNA primase cannot attach to the leading strand template.',
      'DNA ligase prevents continuous synthesis on both strands.',
    ],
    correctIndex: 0,
    rationale:
        'Because the two DNA strands are antiparallel and DNA polymerase synthesizes strictly 5′ → 3′, the strand oriented 5′ → 3′ toward the fork must be built in short backward segments.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_10',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Transcription & Translation',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A DNA template strand reads 3′-TAC-GGA-CTT-5′. What is the complementary mRNA sequence transcribed from this segment?',
    choices: [
      '5′-AUG-CCU-GAA-3′',
      '5′-ATG-CCT-GAA-3′',
      '3′-AUG-CCU-GAA-5′',
      '5′-UAC-GGA-CUU-3′',
    ],
    correctIndex: 0,
    rationale:
        'RNA polymerase reads the 3′ → 5′ template antiparallel and pairs A→U, T→A, C→G, G→C, yielding 5′-AUG-CCU-GAA-3′.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_11',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Taxonomy & Three-Domain System',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In Carl Woese’s Three-Domain System based on ribosomal RNA (16S/18S rRNA) sequences, which three domains encompass all cellular life?',
    choices: [
      'Monera, Protista, and Eukarya',
      'Bacteria, Archaea, and Eukarya',
      'Prokaryota, Fungi, and Animalia',
      'Archaea, Protista, and Plantae',
    ],
    correctIndex: 1,
    rationale:
        'Molecular rRNA phylogeny divides life into Bacteria, Archaea (distinct prokaryotes often inhabiting extreme environments), and Eukarya.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_12',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Phylogeny & Cladistics',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'On a cladogram, a grouping that includes a common ancestor and ALL of its descendants is defined as a:',
    choices: [
      'Paraphyletic group',
      'Polyphyletic group',
      'Analogous assemblage',
      'Monophyletic group (clade)',
    ],
    correctIndex: 3,
    rationale:
        'A monophyletic taxon (true clade) contains an ancestral species and every lineage descended from it, supported by shared derived characters (synapomorphies).',
  ),
  LptQuestion(
    id: 'mj_bs_exp_13',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Microbiology',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Why do Gram-positive bacteria retain the crystal violet–iodine stain and appear purple after alcohol decolorization?',
    choices: [
      'They possess a thick peptidoglycan layer that traps the dye complex.',
      'They have an outer lipopolysaccharide membrane that repels safranin.',
      'They lack a cell wall entirely and absorb crystal violet into their nucleus.',
      'They produce endospores that bind only to purple dyes.',
    ],
    correctIndex: 0,
    rationale:
        'Gram-positive cell walls have a thick, multilayered peptidoglycan mesh that dehydrates during alcohol washing and retains the crystal violet–iodine complex.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_14',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Virology',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Which enzyme enables retroviruses such as HIV to synthesize complementary DNA from their single-stranded RNA genome inside a host cell?',
    choices: [
      'RNA replicase',
      'Reverse transcriptase',
      'Restriction endonuclease',
      'Telomerase',
    ],
    correctIndex: 1,
    rationale:
        'Reverse transcriptase performs RNA-dependent DNA synthesis, allowing the viral DNA to integrate into the host genome as a provirus.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_15',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Plant Physiology & Transport',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which mechanism primarily drives the upward movement of water from the roots to the canopy of tall tropical trees through xylem vessels?',
    choices: [
      'Transpiration-cohesion-tension pull',
      'Active pumping of water by root hair mitochondria',
      'Pressure-flow translocation of sucrose',
      'Stomatal closure during midday heat',
    ],
    correctIndex: 0,
    rationale:
        'Evaporation of water from leaf stomata (transpiration) creates negative pressure (tension) that pulls an unbroken hydrogen-bonded column of water (cohesion) up the xylem.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_16',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Plant Hormones',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A potted seedling placed near a sunny window bends toward the light. How does auxin (IAA) mediate this positive phototropism?',
    choices: [
      'Auxin triggers fruit ripening on the illuminated side of the shoot.',
      'Auxin destroys chlorophyll on the sunlit side so the stem shrinks toward light.',
      'Auxin migrates to the roots to increase water uptake on the lit side.',
      'Auxin accumulates on the shaded side of the stem, stimulating greater cell elongation there.',
    ],
    correctIndex: 3,
    rationale:
        'Lateral redistribution of auxin to the shaded side activates proton pumps that loosen cell walls, causing shaded cells to elongate faster and curve the shoot toward light.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_17',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Human Excretory System',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'When a runner becomes dehydrated on a hot afternoon, the posterior pituitary releases antidiuretic hormone (ADH). How does ADH restore blood osmolarity?',
    choices: [
      'It inserts aquaporin water channels into the collecting duct, increasing water reabsorption into the blood.',
      'It inhibits glomerular filtration completely so no urine forms.',
      'It stimulates excretion of excess water and glucose in the proximal convoluted tubule.',
      'It lowers blood pressure by dilating renal arteries.',
    ],
    correctIndex: 0,
    rationale:
        'ADH increases the permeability of the distal tubule and collecting duct to water via aquaporins, conserving body water and producing concentrated urine.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_18',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Human Circulatory System',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which heart chamber pumps oxygenated blood into the aorta for distribution throughout the systemic circulation?',
    choices: [
      'Right atrium',
      'Right ventricle',
      'Left atrium',
      'Left ventricle',
    ],
    correctIndex: 3,
    rationale:
        'The thick-walled left ventricle generates the high pressure required to propel oxygenated blood through the aortic valve into the systemic circuit.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_19',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Neurophysiology',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'What ion movement is directly responsible for the rapid depolarization phase of an action potential along a mammalian axon?',
    choices: [
      'Efflux of K⁺ through voltage-gated potassium channels',
      'Influx of Na⁺ through voltage-gated sodium channels',
      'Active export of Ca²⁺ by the sodium-potassium pump',
      'Influx of Cl⁻ through ligand-gated chloride channels',
    ],
    correctIndex: 1,
    rationale:
        'Once threshold is reached, voltage-gated Na⁺ channels open rapidly, allowing Na⁺ to rush into the axon and drive the membrane potential from −70 mV toward +30 mV.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_20',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Biogeochemical Cycles',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In the nitrogen cycle, what is the ecological role of Rhizobium bacteria living symbiotically in the root nodules of legumes?',
    choices: [
      'Oxidizing carbon dioxide into glucose during photosynthesis',
      'Breaking down nitrates back into atmospheric N₂ gas',
      'Converting atmospheric N₂ gas into ammonia (NH₃) usable by plants',
      'Decomposing phosphate rocks into soluble calcium',
    ],
    correctIndex: 2,
    rationale:
        'Rhizobium uses the enzyme nitrogenase to fix inert atmospheric nitrogen (N₂) into bioavailable ammonia, enriching soil fertility.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_21',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Ecology & Trophic Dynamics',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'According to Lindeman’s 10% energy transfer rule, if primary producers in a grassland capture 50,000 kcal of chemical energy, approximately how much energy is available to secondary consumers?',
    choices: [
      '5,000 kcal',
      '500 kcal',
      '50 kcal',
      '10,000 kcal',
    ],
    correctIndex: 1,
    rationale:
        'Primary consumers receive ~10% of 50,000 kcal = 5,000 kcal, and secondary consumers receive ~10% of 5,000 kcal = 500 kcal.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_22',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Evolution & Population Genetics',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A typhoon wipes out 90% of a small island population of endemic snails, drastically altering allele frequencies purely by chance. Which evolutionary mechanism best explains this shift?',
    choices: [
      'Stabilizing natural selection',
      'Genetic drift (bottleneck effect)',
      'Gene flow through migration',
      'Assortative sexual selection',
    ],
    correctIndex: 1,
    rationale:
        'A sudden, non-selective drastic reduction in population size causes a bottleneck effect—a form of genetic drift that reduces genetic diversity randomly.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_23',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Speciation & Evolutionary Evidence',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'The wings of a Philippine fruit bat and the wings of an atlas moth both enable flight, yet they evolved independently from different ancestral structures. These structures are classified as:',
    choices: [
      'Homologous structures indicating divergent evolution',
      'Vestigial structures with no current function',
      'Analogous structures resulting from convergent evolution',
      'Synapomorphic traits shared from a recent winged ancestor',
    ],
    correctIndex: 2,
    rationale:
        'Analogous structures perform similar functions due to similar selective pressures (convergent evolution) rather than inheritance from a common winged ancestor.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_24',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Biotechnology',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Why is Taq polymerase isolated from the thermophilic bacterium Thermus aquaticus essential in Polymerase Chain Reaction (PCR)?',
    choices: [
      'It cuts DNA at palindromic restriction sites without needing heat.',
      'It permanently seals plasmid vectors into bacterial chromosomes.',
      'It translates mRNA directly into recombinant insulin.',
      'It remains heat-stable during the 95°C denaturation step, allowing automated thermal cycling.',
    ],
    correctIndex: 3,
    rationale:
        'Standard DNA polymerases denature at 95°C; heat-stable Taq polymerase survives repeated denaturation cycles to amplify target DNA exponentially.',
  ),
  LptQuestion(
    id: 'mj_bs_exp_25',
    subject: LptSubject.specialization,
    subCategory: 'Biological Science Major',
    majorTag: 'Biological Science',
    topic: 'Lab Safety & Experimental Design',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A Biology teacher asks students to design a controlled investigation testing how pH affects catalase enzyme activity in potato extract. Which experimental design best ensures validity and lab safety?',
    choices: [
      'Test multiple buffer pH levels while holding temperature, substrate concentration, and potato mass constant, including a boiled-extract control and requiring goggles and gloves.',
      'Vary both pH and temperature simultaneously across trials while using bare hands with concentrated acid.',
      'Measure oxygen bubbles in a single test tube at pH 7 without any comparison group.',
      'Replace hydrogen peroxide with plain water in all experimental setups to eliminate chemical hazards.',
    ],
    correctIndex: 0,
    rationale:
        'A valid scientific design isolates one independent variable (pH), controls confounding variables, includes a negative control (denatured enzyme), and enforces appropriate PPE.',
  ),

  // =========================================================================
  // 2. PHYSICAL SCIENCE MAJOR (25 items: mj_ps_exp_01 .. mj_ps_exp_25)
  // =========================================================================
  LptQuestion(
    id: 'mj_ps_exp_01',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Kinematics',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A jeepney accelerates uniformly from 10 m/s to 30 m/s in 4.0 seconds along a straight highway. What distance does it cover during this interval?',
    choices: [
      '40 m',
      '60 m',
      '80 m',
      '120 m',
    ],
    correctIndex: 2,
    rationale:
        'For uniform acceleration, d = ((v₀ + v) / 2) × t = ((10 + 30) / 2) × 4.0 = 20 × 4.0 = 80 m.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_02',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Uniform Circular Motion',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A 2.0 kg stone is whirled in a horizontal circle of radius 0.50 m at a constant speed of 4.0 m/s. What is the magnitude of the centripetal force acting on the stone?',
    choices: [
      '16 N',
      '32 N',
      '64 N',
      '128 N',
    ],
    correctIndex: 2,
    rationale:
        'Using F_c = mv² / r = (2.0 kg × (4.0 m/s)²) / 0.50 m = (2.0 × 16) / 0.50 = 32 / 0.50 = 64 N.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_03',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Work, Energy & Power',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A motor lifts a 3.0 kg block vertically at constant speed to a height of 5.0 m in 6.0 seconds (use g = 9.8 m/s²). What is the average power output of the motor?',
    choices: [
      '14.7 W',
      '24.5 W',
      '49.0 W',
      '147.0 W',
    ],
    correctIndex: 1,
    rationale:
        'Work done against gravity W = mgh = 3.0 × 9.8 × 5.0 = 147 J. Power P = W / t = 147 J / 6.0 s = 24.5 W.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_04',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Kinetic Energy',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'If the speed of a moving vehicle doubles while its mass remains constant, how does its kinetic energy change?',
    choices: [
      'It quadruples.',
      'It doubles.',
      'It remains the same.',
      'It increases by a factor of eight.',
    ],
    correctIndex: 0,
    rationale:
        'Since KE = ½mv², doubling v yields ½m(2v)² = 4(½mv²), so kinetic energy increases by a factor of 4.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_05',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Conservation of Momentum',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'A 4.0 kg dynamics cart moving right at 6.0 m/s collides and sticks to a stationary 2.0 kg cart on a frictionless track. What is their common velocity immediately after impact?',
    choices: [
      '2.0 m/s',
      '3.0 m/s',
      '4.0 m/s',
      '6.0 m/s',
    ],
    correctIndex: 2,
    rationale:
        'By conservation of linear momentum: m₁v₁ + m₂v₂ = (m₁ + m₂)v_f → (4.0)(6.0) + 0 = (6.0)v_f → v_f = 24.0 / 6.0 = 4.0 m/s.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_06',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Impulse-Momentum Theorem',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'How do automobile airbags and crumple zones reduce the severity of injuries during a collision?',
    choices: [
      'They reduce the car’s total change in momentum to zero.',
      'They lengthen the collision time interval, thereby decreasing the average impact force for the same impulse.',
      'They convert all kinetic energy into gravitational potential energy.',
      'They increase the passenger’s deceleration rate to stop the body faster.',
    ],
    correctIndex: 1,
    rationale:
        'From Impulse J = F_avg Δt = Δp, extending the impact duration Δt for a fixed momentum change Δp lowers the average force F_avg exerted on the occupant.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_07',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Waves & Sound',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'A sound wave travels through air at 340 m/s with a frequency of 170 Hz. What is its wavelength?',
    choices: [
      '0.50 m',
      '2.0 m',
      '170 m',
      '510 m',
    ],
    correctIndex: 1,
    rationale:
        'Using the wave speed equation v = fλ, λ = v / f = 340 m/s ÷ 170 Hz = 2.0 m.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_08',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Geometric Optics',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'An object is placed 30 cm in front of a converging (convex) lens with a focal length of 10 cm. Where is the image formed, and what is its nature?',
    choices: [
      '15 cm on the opposite side; real and inverted',
      '15 cm on the same side; virtual and upright',
      '20 cm on the opposite side; real and enlarged',
      '7.5 cm on the same side; virtual and reduced',
    ],
    correctIndex: 0,
    rationale:
        'By the thin-lens equation 1/f = 1/d_o + 1/d_i: 1/d_i = 1/10 − 1/30 = 2/30 = 1/15 → d_i = +15 cm. A positive d_i indicates a real, inverted image on the opposite side.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_09',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Electric Circuits',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Two resistors of 6 Ω and 3 Ω are connected in parallel across a 12 V battery. What is the total current drawn from the battery?',
    choices: [
      '1.33 A',
      '2.0 A',
      '6.0 A',
      '9.0 A',
    ],
    correctIndex: 2,
    rationale:
        'Parallel equivalent resistance: 1/R_eq = 1/6 + 1/3 = 3/6 = 1/2 → R_eq = 2 Ω. Total current I = V / R_eq = 12 V / 2 Ω = 6.0 A.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_10',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Electrical Power',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'An electric kettle rated at 1,100 W operates on a standard Philippine 220 V household outlet. How much current does it draw?',
    choices: [
      '0.20 A',
      '5.0 A',
      '10.0 A',
      '22.0 A',
    ],
    correctIndex: 1,
    rationale:
        'Using P = VI, the current is I = P / V = 1,100 W / 220 V = 5.0 A.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_11',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Electromagnetism',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Pushing a bar magnet rapidly into a closed coil of copper wire deflects a connected galvanometer. Which law states that the induced EMF is proportional to the rate of change of magnetic flux?',
    choices: [
      'Coulomb’s Law',
      'Pascal’s Principle',
      'Hooke’s Law',
      'Faraday’s Law of Electromagnetic Induction',
    ],
    correctIndex: 3,
    rationale:
        'Faraday’s Law states that ε = −N(ΔΦ_B / Δt): a changing magnetic flux through a loop induces an electromotive force.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_12',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Thermodynamics & Calorimetry',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'How much heat energy is required to raise the temperature of 200 g of liquid water (c = 4.18 J/g·°C) from 25°C to 75°C?',
    choices: [
      '8.36 kJ',
      '20.9 kJ',
      '41.8 kJ',
      '83.6 kJ',
    ],
    correctIndex: 2,
    rationale:
        'Using Q = mcΔT = (200 g)(4.18 J/g·°C)(75°C − 25°C) = 200 × 4.18 × 50 = 41,800 J = 41.8 kJ.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_13',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Laws of Thermodynamics',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'According to the Second Law of Thermodynamics, why is it impossible to build a cyclic heat engine that converts 100% of absorbed heat into mechanical work?',
    choices: [
      'Energy is destroyed whenever heat flows from a hot reservoir.',
      'Frictionless pistons violate the Law of Conservation of Mass.',
      'Some thermal energy must always be rejected to a colder reservoir because total entropy cannot decrease.',
      'Heat can never be converted into mechanical work under any condition.',
    ],
    correctIndex: 2,
    rationale:
        'The Kelvin-Planck statement of the Second Law forbids a 100% efficient cyclic heat engine; maximum efficiency is bounded by the Carnot limit η = 1 − T_C/T_H.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_14',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Atomic Structure',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which neutral element has the ground-state electron configuration 1s² 2s² 2p⁶ 3s² 3p⁵?',
    choices: [
      'Sulfur (Z = 16)',
      'Argon (Z = 18)',
      'Chlorine (Z = 17)',
      'Fluorine (Z = 9)',
    ],
    correctIndex: 2,
    rationale:
        'Summing the superscripts gives 2 + 2 + 6 + 2 + 5 = 17 electrons, which corresponds to neutral Chlorine (Group 17 halogen).',
  ),
  LptQuestion(
    id: 'mj_ps_exp_15',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Periodic Trends',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Why does atomic radius generally decrease from left to right across Period 3 (from Na to Cl)?',
    choices: [
      'Effective nuclear charge increases as protons are added to the nucleus while valence electrons enter the same principal energy level.',
      'Additional inner electron shells shield the outer electrons more strongly.',
      'Neutrons repel valence electrons toward the center of the atom.',
      'Electronegativity drops steadily across a period.',
    ],
    correctIndex: 0,
    rationale:
        'Adding protons across a period raises effective nuclear charge (Z_eff) without adding a new principal shell, pulling valence electrons closer to the nucleus.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_16',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Chemical Bonding & VSEPR',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Although each C=O bond in carbon dioxide (CO₂) is polar covalent, why is the overall CO₂ molecule nonpolar?',
    choices: [
      'Carbon and oxygen have identical electronegativities.',
      'CO₂ has a linear molecular geometry (180°), so the two equal bond dipoles cancel each other.',
      'CO₂ forms ionic crystals that lack bond dipoles.',
      'Two lone pairs on carbon neutralize the oxygen charges.',
    ],
    correctIndex: 1,
    rationale:
        'With two bonding domains and zero lone pairs on the central carbon, CO₂ is linear; its symmetrical opposing bond dipoles sum to a net dipole moment of zero.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_17',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Stoichiometry',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Given the balanced equation 2 H₂(g) + O₂(g) → 2 H₂O(l), how many grams of water (molar mass = 18.0 g/mol) are produced when 4.0 mol of H₂ react completely with excess O₂?',
    choices: [
      '18.0 g',
      '36.0 g',
      '72.0 g',
      '144.0 g',
    ],
    correctIndex: 2,
    rationale:
        'The mole ratio of H₂ to H₂O is 2:2 (1:1), so 4.0 mol of H₂ yields 4.0 mol of H₂O. Mass = 4.0 mol × 18.0 g/mol = 72.0 g.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_18',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Solution Concentration',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'What is the molarity of an aqueous solution prepared by dissolving 20.0 g of NaOH (molar mass = 40.0 g/mol) in enough water to make 250 mL of solution?',
    choices: [
      '0.50 M',
      '1.0 M',
      '2.0 M',
      '4.0 M',
    ],
    correctIndex: 2,
    rationale:
        'Moles of NaOH = 20.0 g / 40.0 g/mol = 0.50 mol. Volume = 250 mL = 0.250 L. Molarity M = 0.50 mol / 0.250 L = 2.0 M.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_19',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Acids, Bases & pH',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'What is the pH of a 0.001 M aqueous solution of hydrochloric acid (HCl), a strong monoprotic acid, at 25°C?',
    choices: [
      '1.0',
      '3.0',
      '7.0',
      '11.0',
    ],
    correctIndex: 1,
    rationale:
        'Strong acid HCl dissociates completely, giving [H⁺] = 1.0 × 10⁻³ M. Therefore, pH = −log₁₀(10⁻³) = 3.0.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_20',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Brønsted-Lowry Acid-Base Theory',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In the reversible reaction NH₃(aq) + H₂O(l) ⇌ NH₄⁺(aq) + OH⁻(aq), which species acts as the Brønsted-Lowry base and what is its conjugate acid?',
    choices: [
      'OH⁻ is the base; NH₃ is its conjugate acid.',
      'H₂O is the base; OH⁻ is its conjugate acid.',
      'NH₄⁺ is the base; H₂O is its conjugate acid.',
      'NH₃ is the base; NH₄⁺ is its conjugate acid.',
    ],
    correctIndex: 3,
    rationale:
        'Ammonia (NH₃) accepts a proton (H⁺) from water, acting as a Brønsted-Lowry base, and becomes its conjugate acid, the ammonium ion (NH₄⁺).',
  ),
  LptQuestion(
    id: 'mj_ps_exp_21',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Gas Laws',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'A sample of nitrogen gas occupies 4.0 L at a pressure of 1.5 atm. If the pressure is increased to 3.0 atm at constant temperature, what is its new volume?',
    choices: [
      '1.0 L',
      '2.0 L',
      '6.0 L',
      '8.0 L',
    ],
    correctIndex: 1,
    rationale:
        'By Boyle’s Law (P₁V₁ = P₂V₂ at constant T and n): V₂ = (1.5 atm × 4.0 L) / 3.0 atm = 6.0 / 3.0 = 2.0 L.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_22',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Organic Chemistry',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which functional group characterizes organic carboxylic acids such as acetic acid (CH₃COOH) found in vinegar?',
    choices: [
      'Hydroxyl group (−OH)',
      'Amino group (−NH₂)',
      'Carboxyl group (−COOH)',
      'Ether linkage (−O−)',
    ],
    correctIndex: 2,
    rationale:
        'Carboxylic acids contain the carboxyl functional group (−COOH), consisting of a carbonyl (C=O) bonded to a hydroxyl (−OH) on the same carbon.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_23',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Nuclear Chemistry & Half-Life',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A medical radioisotope has a half-life of 6.0 hours. Starting with an 80 g sample, how many grams of the isotope remain undecayed after 18.0 hours?',
    choices: [
      '40 g',
      '20 g',
      '10 g',
      '5 g',
    ],
    correctIndex: 2,
    rationale:
        'Number of half-lives n = 18.0 h / 6.0 h = 3. Remaining mass = 80 g × (1/2)³ = 80 / 8 = 10 g.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_24',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Earth Science & Plate Tectonics',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'The Philippine Trench and active volcanic arcs such as Mayon and Taal are primarily formed at which type of tectonic boundary?',
    choices: [
      'Convergent subduction boundary where a denser oceanic plate sinks beneath an overriding plate',
      'Divergent mid-ocean ridge where plates pull apart',
      'Transform boundary where plates slide horizontally without magma generation',
      'Intraplate hot spot far from any plate margin',
    ],
    correctIndex: 0,
    rationale:
        'Subduction of oceanic lithosphere (such as the Philippine Sea Plate) lowers the melting point of the overlying mantle wedge, producing deep trenches and volcanic arcs.',
  ),
  LptQuestion(
    id: 'mj_ps_exp_25',
    subject: LptSubject.specialization,
    subCategory: 'Physical Science Major',
    majorTag: 'Physical Science',
    topic: 'Astronomy & Science Instruction',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'To correct the misconception that Earth’s seasons are caused by changing distance from the Sun, which classroom demonstration should a Physical Science teacher design?',
    choices: [
      'Spin a flat disk around a lamp in an exaggerated ellipse without tilting the disk.',
      'Heat two identical thermometers at different distances from a Bunsen burner.',
      'Have students memorize the dates of perihelion and aphelion without visual models.',
      'Revolve a globe tilted at 23.5° around a central lamp while keeping its axis pointed in a fixed direction, comparing light beam intensity and daylight arc on both hemispheres.',
    ],
    correctIndex: 3,
    rationale:
        'Maintaining a fixed 23.5° axial tilt while orbiting a light source lets learners directly observe why the Northern and Southern Hemispheres experience opposite seasons.',
  ),

  // =========================================================================
  // 3. SOCIAL STUDIES MAJOR (25 items: mj_ss_exp_01 .. mj_ss_exp_25)
  // =========================================================================
  LptQuestion(
    id: 'mj_ss_exp_01',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Pre-Colonial Philippine History',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'In pre-colonial Tagalog barangay society, how did an aliping namamahay differ from an aliping sagigilid?',
    choices: [
      'An aliping namamahay served as the barangay chieftain, whereas an aliping sagigilid was a warrior noble.',
      'An aliping namamahay lived in their own house and could own property, whereas an aliping sagigilid lived in the master’s household and could be sold.',
      'An aliping namamahay was a Spanish friar’s tenant, whereas an aliping sagigilid was a Chinese merchant.',
      'Both classes were legally barred from ever gaining freedom or marrying.',
    ],
    correctIndex: 1,
    rationale:
        'Pre-colonial Filipino debt-peonage was distinct from chattel slavery; aliping namamahay maintained independent households and property rights, unlike household dependents (sagigilid).',
  ),
  LptQuestion(
    id: 'mj_ss_exp_02',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Spanish Colonial Period',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'During the Spanish colonial era in the Philippines, what was the fee paid by male natives to be exempted from forced community labor (polo y servicio)?',
    choices: [
      'Bandala',
      'Diezmos prediales',
      'Cedula personal',
      'Falla',
    ],
    correctIndex: 3,
    rationale:
        'Men aged 16 to 60 rendered 40 days (later reduced to 15 days) of forced labor (polo y servicio) unless they paid the exemption fee known as the falla.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_03',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Philippine Nationalism & Revolution',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'How did the primary political objective of the Propaganda Movement (La Solidaridad) differ from that of Andres Bonifacio’s Katipunan?',
    choices: [
      'The Propagandists advocated immediate armed rebellion, whereas the Katipunan lobbied only for friar land grants.',
      'The Propagandists sought peaceful assimilation and representation in the Spanish Cortes, whereas the Katipunan pursued complete independence through armed revolution.',
      'Both groups demanded annexation of the Philippines to the United States.',
      'The Katipunan was composed exclusively of Spanish peninsulares in Madrid.',
    ],
    correctIndex: 1,
    rationale:
        'Ilustrados like Rizal, del Pilar, and Lopez Jaena campaigned for colonial reforms and assimilation; when reforms failed, Bonifacio founded the KKK in 1892 for total separation.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_04',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'American Colonial Period',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which 1934 U.S. law established the 10-year Philippine Commonwealth government as a transition toward full Philippine independence?',
    choices: [
      'Jones Law of 1916',
      'Payne-Aldrich Tariff Act of 1909',
      'Tydings-McDuffie Act',
      'Philippine Organic Act of 1902',
    ],
    correctIndex: 2,
    rationale:
        'The Tydings-McDuffie Act (Philippine Independence Act of 1934) authorized the drafting of the 1935 Constitution and set a 10-year Commonwealth period leading to July 4, 1946.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_05',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Japanese Occupation',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which peasant-based guerrilla movement formed in Central Luzon in 1942 waged sustained armed resistance against Japanese occupation forces?',
    choices: [
      'HUKBALAHAP',
      'KALIBAPI',
      'MAKAPILI',
      'Sakdalista',
    ],
    correctIndex: 0,
    rationale:
        'The Hukbo ng Bayan Laban sa Hapon (HUKBALAHAP), led by Luis Taruc and others, organized widespread anti-Japanese guerrilla operations in Central Luzon.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_06',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Post-War Philippine History',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Why did nationalist lawmakers strongly oppose the "Parity Rights" amendment attached to the 1946 Bell Trade Act?',
    choices: [
      'It prohibited Philippine agricultural exports from entering the U.S. market.',
      'It required the Philippines to cede Mindanao to the United Nations.',
      'It abolished the Philippine peso in favor of the Japanese yen.',
      'It granted American citizens equal rights with Filipinos to exploit Philippine natural resources and operate public utilities, infringing economic sovereignty.',
    ],
    correctIndex: 3,
    rationale:
        'Parity Rights required amending the 1935 Constitution to give U.S. citizens equal access to natural resources and utilities as a condition for war damage rehabilitation funds.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_07',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Ancient World Civilizations',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'What archaeological evidence from Mohenjo-Daro and Harappa demonstrates advanced centralized urban planning in the ancient Indus Valley Civilization?',
    choices: [
      'Cuneiform clay tablets recording maritime trade with Rome',
      'Massive stone pyramids aligned with the constellation Orion',
      'Grid-pattern streets, standardized baked bricks, and covered drainage systems',
      'Terracotta armies buried beneath imperial palaces',
    ],
    correctIndex: 2,
    rationale:
        'Indus Valley cities featured planned rectilinear street grids, uniform brick ratios, granaries, and sophisticated household sanitation and sewer drains.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_08',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Enlightenment & Modern World History',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which Enlightenment thinker’s theory of the separation of powers into executive, legislative, and judicial branches directly shaped modern democratic constitutions including that of the Philippines?',
    choices: [
      'Thomas Hobbes',
      'Baron de Montesquieu',
      'Niccolò Machiavelli',
      'Karl Marx',
    ],
    correctIndex: 1,
    rationale:
        'In The Spirit of the Laws (1748), Montesquieu argued that dividing governmental authority among three distinct branches prevents tyranny.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_09',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Asian History',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'How did Japan’s Meiji Restoration (1868) enable the country to avoid Western colonization during the late 19th century?',
    choices: [
      'By rapidly modernizing its industry, military, education, and constitutional government through selective adoption of Western technology',
      'By closing all ports permanently under strict Tokugawa isolation',
      'By surrendering its sovereignty to the British Empire as a protectorate',
      'By dismantling its samurai army without creating a national defense force',
    ],
    correctIndex: 0,
    rationale:
        'Under the motto "Enrich the country, strengthen the military," Meiji leaders abolished feudalism and industrialized rapidly, turning Japan into an independent power.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_10',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Philippine Physical Geography',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Why does the Sierra Madre mountain range significantly reduce the wind intensity of typhoons approaching Central Luzon from the Pacific Ocean?',
    choices: [
      'It pulls cold polar air directly from Antarctica.',
      'It reflects solar radiation back into the stratosphere.',
      'It shifts the Coriolis effect from right to left across Luzon.',
      'Its elevated terrain disrupts storm circulation through orographic friction and cuts off warm ocean moisture.',
    ],
    correctIndex: 3,
    rationale:
        'When tropical cyclones make landfall against the Sierra Madre, surface friction and loss of warm oceanic latent heat weaken their wind structure.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_11',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Human Geography & Demography',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'In the Demographic Transition Model, what characterizes a country in Stage 2 (Early Expanding)?',
    choices: [
      'Death rates fall sharply due to improved sanitation and medicine while birth rates remain high, producing rapid population growth.',
      'Both birth rates and death rates are very low, causing population decline.',
      'Both birth rates and death rates are equally high, keeping population stagnant.',
      'Birth rates drop below zero while immigration halts completely.',
    ],
    correctIndex: 0,
    rationale:
        'Stage 2 exhibits a wide gap between declining mortality (better healthcare, nutrition, sanitation) and persistently high fertility, driving rapid natural increase.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_12',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Cartography & Geography',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Manila lies near 120°E longitude (UTC+8), while London lies near 0° longitude (UTC+0). When it is 2:00 PM in Manila, what is the standard time in London (ignoring Daylight Saving Time)?',
    choices: [
      '6:00 AM',
      '10:00 PM',
      '8:00 AM',
      '6:00 PM',
    ],
    correctIndex: 0,
    rationale:
        'Earth rotates 15° per hour (120° ÷ 15° = 8 hours). Since Manila is 8 hours ahead of London, 2:00 PM − 8 hours = 6:00 AM.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_13',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Microeconomics & Elasticity',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Suppose the price of a life-saving maintenance medicine increases by 20%, and the quantity demanded falls by only 4%. What does this indicate about the demand for the medicine?',
    choices: [
      'Demand is price elastic (|E_d| = 5.0), so total revenue falls.',
      'Demand is price inelastic (|E_d| = 0.2), so total revenue increases.',
      'Demand is unit elastic (|E_d| = 1.0), so total revenue stays unchanged.',
      'Demand is perfectly elastic, so consumers stop buying completely.',
    ],
    correctIndex: 1,
    rationale:
        'Price elasticity |E_d| = |%ΔQ / %ΔP| = 4% / 20% = 0.2 < 1 (inelastic). Because quantity falls proportionally less than price rises, total revenue increases.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_14',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Macroeconomics & Monetary Policy',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'To curb rising demand-pull inflation in the Philippines, which contractionary monetary policy tool can the Bangko Sentral ng Pilipinas (BSP) implement?',
    choices: [
      'Lower the benchmark policy interest rate to encourage borrowing',
      'Cut personal income tax rates across all brackets',
      'Raise the policy interest rate and/or increase the reserve requirement ratio of banks',
      'Increase public infrastructure spending by Congress',
    ],
    correctIndex: 2,
    rationale:
        'Raising policy interest rates or bank reserve requirements tightens credit and reduces money supply growth, cooling excessive aggregate demand.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_15',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Macroeconomics & Fiscal Policy',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'During a severe economic recession with high unemployment, which expansionary fiscal policy combination is prescribed by Keynesian economics?',
    choices: [
      'Increasing government spending on public projects and/or reducing taxes',
      'Decreasing government spending and raising consumption taxes',
      'Selling central bank bonds to withdraw liquidity from commercial banks',
      'Imposing price ceilings on all agricultural exports',
    ],
    correctIndex: 0,
    rationale:
        'Expansionary fiscal policy injects demand into the economy through higher public spending and lower taxes, stimulating output and job creation.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_16',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Taxation & Public Finance',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Why is the 12% Value-Added Tax (VAT) on everyday consumer goods often analyzed by economists as regressive in impact?',
    choices: [
      'Higher-income households pay a lower statutory VAT rate than poor households.',
      'VAT applies only to luxury real estate transactions.',
      'VAT is collected exclusively from agricultural workers in rural provinces.',
      'Lower-income households spend a larger proportion of their total income on taxed basic consumption than wealthier households do.',
    ],
    correctIndex: 3,
    rationale:
        'Although VAT has a uniform statutory rate, low-income families consume nearly all their income, causing VAT to take a larger percentage share of their earnings.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_17',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: '1987 Philippine Constitution',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Under Article VIII, Section 1 of the 1987 Philippine Constitution, what expanded power allows the Supreme Court to determine whether any branch or instrumentality of government committed grave abuse of discretion?',
    choices: [
      'Power of Eminent Domain',
      'Expanded Power of Judicial Review',
      'Executive Clemency',
      'Power of Appropriation',
    ],
    correctIndex: 1,
    rationale:
        'The 1987 Constitution explicitly expanded judicial power to review and nullify acts involving grave abuse of discretion amounting to lack or excess of jurisdiction.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_18',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Bill of Rights',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.moderate,
    prompt:
        'Which constitutional remedy is specifically designed to protect a person’s right to life, liberty, and security when threatened by unlawful acts such as enforced disappearances or extralegal killings?',
    choices: [
      'Writ of Quo Warranto',
      'Writ of Mandamus',
      'Writ of Amparo',
      'Writ of Certiorari',
    ],
    correctIndex: 2,
    rationale:
        'Promulgated by the Supreme Court in 2007 under its constitutional rulemaking power, the Writ of Amparo provides rapid judicial protection against violations or threats to life, liberty, and security.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_19',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Local Governance & Decentralization',
    bloomLevel: BloomLevel.remember,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Which landmark Philippine statute devolved basic public services (health, agriculture, social welfare) and fiscal autonomy to provinces, cities, municipalities, and barangays?',
    choices: [
      'Republic Act No. 7160 (Local Government Code of 1991)',
      'Republic Act No. 6657 (Comprehensive Agrarian Reform Law)',
      'Republic Act No. 9155 (Governance of Basic Education Act)',
      'Republic Act No. 8371 (Indigenous Peoples’ Rights Act)',
    ],
    correctIndex: 0,
    rationale:
        'RA 7160 operationalized Article X of the 1987 Constitution by transferring powers, responsibilities, and national tax shares to local government units.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_20',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Sociology & Social Change',
    bloomLevel: BloomLevel.apply,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'Generative AI tools rapidly transform workplace practices while national privacy laws and school academic integrity policies struggle to catch up. Which sociological concept coined by William Ogburn best describes this gap?',
    choices: [
      'Cultural diffusion',
      'Cultural lag',
      'Role conflict',
      'Social Darwinism',
    ],
    correctIndex: 1,
    rationale:
        'Cultural lag occurs when material culture (technology) evolves faster than non-material culture (laws, ethics, and institutional norms).',
  ),
  LptQuestion(
    id: 'mj_ss_exp_21',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Anthropology & Kinship',
    bloomLevel: BloomLevel.understand,
    difficultyOverride: QuestionDifficulty.easy,
    prompt:
        'Traditional Filipino families trace descent, inheritance, and kinship ties equally through both the mother’s and father’s sides. Anthropologists classify this system as:',
    choices: [
      'Patrilineal descent',
      'Matrilineal descent',
      'Bilateral kinship',
      'Unilineal clan descent',
    ],
    correctIndex: 2,
    rationale:
        'Bilateral kinship recognizes relatives equally on both maternal and paternal lines, characteristic of Philippine and much of Southeast Asian society.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_22',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Comparative Politics',
    bloomLevel: BloomLevel.analyze,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'What is a defining structural difference between a parliamentary system (e.g., United Kingdom, Japan) and a presidential system (e.g., Philippines, United States)?',
    choices: [
      'Parliamentary systems forbid political parties from contesting elections.',
      'In a parliamentary system, citizens directly elect the Prime Minister on a separate national ballot.',
      'Presidential systems have no written constitutions.',
      'In a parliamentary system, the head of government (Prime Minister) is drawn from and directly accountable to the legislature, whereas a presidential system separates executive and legislative mandates.',
    ],
    correctIndex: 3,
    rationale:
        'Parliamentary governance fuses the executive and legislative branches (the cabinet must retain parliamentary confidence), whereas presidential governance separates their election and terms.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_23',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'International Relations & Maritime Law',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'What was a central legal conclusion of the July 2016 Permanent Court of Arbitration (PCA) Award in Philippines v. China under UNCLOS?',
    choices: [
      'There is no legal basis for China to claim historic rights to resources within the "nine-dash line" exceeding its UNCLOS maritime entitlements, affirming Philippine sovereign rights in its EEZ.',
      'Historic "nine-dash line" claims override the 200-nautical-mile Exclusive Economic Zone (EEZ) under UNCLOS.',
      'All islands in the South China Sea were placed under joint European Union trusteeship.',
      'UNCLOS applies only to landlocked nations and not archipelagic states.',
    ],
    correctIndex: 0,
    rationale:
        'The 2016 arbitral tribunal ruled that UNCLOS supersedes expansive historic claims and affirmed the Philippines’ sovereign rights over resources within its 200-NM EEZ.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_24',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Historical Research Methodology',
    bloomLevel: BloomLevel.evaluate,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'A historian examining an alleged 1898 Katipunan letter tests the paper’s age, ink composition, and handwriting signature before analyzing the writer’s bias. Which step of historical criticism is the historian performing first?',
    choices: [
      'Internal criticism to evaluate the truthfulness of the claims',
      'Secondary synthesis to summarize textbook interpretations',
      'External criticism to verify the physical authenticity of the document',
      'Quantitative regression modeling',
    ],
    correctIndex: 2,
    rationale:
        'External criticism establishes a primary source’s authenticity (provenance, ink, paper, handwriting), whereas internal criticism evaluates the credibility and bias of its content.',
  ),
  LptQuestion(
    id: 'mj_ss_exp_25',
    subject: LptSubject.specialization,
    subCategory: 'Social Studies Major',
    majorTag: 'Social Studies',
    topic: 'Teaching Araling Panlipunan',
    bloomLevel: BloomLevel.create,
    difficultyOverride: QuestionDifficulty.difficult,
    prompt:
        'An Araling Panlipunan teacher wants Grade 10 learners to develop civic competence on local solid-waste management using an inquiry-based approach. Which culminating performance task best aligns with the K–12 AP curriculum?',
    choices: [
      'Having students copy the full text of RA 9003 verbatim into their notebooks',
      'Guiding students to audit barangay waste data, interview local officials, and draft an evidence-based policy brief to present at a simulated barangay council hearing',
      'Administering a 50-item matching test on environmental acronyms only',
      'Lecturing for three consecutive periods without learner participation',
    ],
    correctIndex: 1,
    rationale:
        'Authentic inquiry-based civic action engages learners in gathering local evidence, analyzing public policy, and proposing workable community solutions.',
  ),
];
