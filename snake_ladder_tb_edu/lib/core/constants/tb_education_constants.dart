class TBEducationConstants {
  // TB Information Categories
  static const String categoryOverview = 'overview';
  static const String categorySymptoms = 'symptoms';
  static const String categoryTransmission = 'transmission';
  static const String categoryPrevention = 'prevention';
  static const String categoryTreatment = 'treatment';
  static const String categoryMyths = 'myths';
  
  // Symptoms
  static const List<String> commonSymptoms = [
    'Persistent cough lasting 3 weeks or more',
    'Coughing up blood or sputum',
    'Chest pain',
    'Weakness or fatigue',
    'Weight loss',
    'Loss of appetite',
    'Fever',
    'Night sweats',
    'Chills',
  ];
  
  // Prevention Tips
  static const List<String> preventionTips = [
    'Complete the full course of TB medication',
    'Cover your mouth when coughing or sneezing',
    'Ensure good ventilation in living spaces',
    'Maintain a healthy immune system',
    'Get vaccinated (BCG vaccine)',
    'Avoid close contact with TB patients during infectious period',
    'Practice good hygiene',
    'Regular health check-ups',
    'Maintain good nutrition',
    'Avoid smoking and excessive alcohol',
  ];
  
  // Transmission Facts
  static const List<String> transmissionFacts = [
    'TB spreads through the air when an infected person coughs or sneezes',
    'Close and prolonged contact increases transmission risk',
    'Not everyone exposed to TB becomes infected',
    'TB does NOT spread through handshakes, sharing food, or touching surfaces',
    'Sunlight kills TB bacteria',
    'Well-ventilated spaces reduce transmission',
    'Treatment makes patients non-infectious within 2-3 weeks',
  ];
  
  // Treatment Information
  static const List<String> treatmentInfo = [
    'TB is curable with proper treatment',
    'Standard treatment lasts 6-9 months',
    'Multiple antibiotics are used together',
    'Never skip doses or stop treatment early',
    'Drug-resistant TB requires longer treatment',
    'Treatment is usually free in public health programs',
    'Regular monitoring is essential',
    'Side effects should be reported to healthcare provider',
  ];
  
  // Common Myths
  static const Map<String, String> commonMyths = {
    'TB only affects the lungs': 
        'False. TB can affect any part of the body including bones, brain, and kidneys.',
    'TB is hereditary': 
        'False. TB is an infectious disease, not inherited.',
    'TB cannot be cured': 
        'False. TB is completely curable with proper treatment.',
    'TB spreads through food': 
        'False. TB spreads through air, not through food or water.',
    'Only poor people get TB': 
        'False. TB can affect anyone regardless of socioeconomic status.',
    'TB treatment has severe side effects': 
        'Mostly false. While some side effects exist, most are manageable.',
  };
  
  // Risk Factors
  static const List<String> riskFactors = [
    'Close contact with TB patient',
    'Weakened immune system (HIV, diabetes, etc.)',
    'Malnutrition',
    'Smoking and substance abuse',
    'Living in crowded conditions',
    'Healthcare workers',
    'Elderly and young children',
    'People with chronic kidney disease',
    'Cancer patients undergoing chemotherapy',
  ];
  
  // Types of TB
  static const Map<String, String> tbTypes = {
    'Latent TB': 'TB bacteria in the body but not active. No symptoms, not contagious.',
    'Active TB': 'TB bacteria are multiplying and causing symptoms. Contagious.',
    'Pulmonary TB': 'TB affecting the lungs. Most common form.',
    'Extrapulmonary TB': 'TB affecting other parts of the body.',
    'Drug-Resistant TB': 'TB that doesn\'t respond to standard drugs.',
    'MDR-TB': 'Multi-drug resistant TB. Resistant to at least two main drugs.',
    'XDR-TB': 'Extensively drug-resistant TB. Very difficult to treat.',
  };
  
  // Diagnosis Methods
  static const List<String> diagnosisMethods = [
    'Tuberculin Skin Test (TST)',
    'Chest X-ray',
    'Sputum Test',
    'Blood Tests (IGRA)',
    'CT Scan',
    'Biopsy',
    'Molecular Tests (GeneXpert)',
  ];
  
  // Quiz Difficulty Levels
  static const Map<String, Map<String, dynamic>> quizLevels = {
    'beginner': {
      'name': 'Beginner',
      'description': 'Basic TB awareness questions',
      'questionsCount': 10,
      'timePerQuestion': 30,
      'passingScore': 60,
    },
    'intermediate': {
      'name': 'Intermediate',
      'description': 'Moderate difficulty TB questions',
      'questionsCount': 15,
      'timePerQuestion': 25,
      'passingScore': 70,
    },
    'advanced': {
      'name': 'Advanced',
      'description': 'Challenging TB knowledge questions',
      'questionsCount': 20,
      'timePerQuestion': 20,
      'passingScore': 80,
    },
  };
  
  // Learning Modules
  static const List<Map<String, dynamic>> learningModules = [
    {
      'id': 'module_1',
      'title': 'Understanding TB',
      'description': 'Basic introduction to tuberculosis',
      'duration': '10 min',
      'topics': ['What is TB?', 'History', 'Global Impact'],
    },
    {
      'id': 'module_2',
      'title': 'Recognizing Symptoms',
      'description': 'Learn to identify TB symptoms',
      'duration': '15 min',
      'topics': ['Common Symptoms', 'Warning Signs', 'When to Seek Help'],
    },
    {
      'id': 'module_3',
      'title': 'Prevention Strategies',
      'description': 'How to prevent TB infection',
      'duration': '12 min',
      'topics': ['Vaccination', 'Hygiene', 'Lifestyle'],
    },
    {
      'id': 'module_4',
      'title': 'Treatment Journey',
      'description': 'Understanding TB treatment',
      'duration': '20 min',
      'topics': ['Medications', 'Duration', 'Compliance'],
    },
    {
      'id': 'module_5',
      'title': 'Living with TB',
      'description': 'Managing life during treatment',
      'duration': '15 min',
      'topics': ['Daily Life', 'Nutrition', 'Support'],
    },
  ];
  
  // Emergency Symptoms (Requires immediate medical attention)
  static const List<String> emergencySymptoms = [
    'Coughing up large amounts of blood',
    'Severe chest pain',
    'Difficulty breathing',
    'High fever with confusion',
    'Severe weight loss (>10% body weight)',
  ];
  
  // Success Stories Categories
  static const List<String> successStoryCategories = [
    'Recovery Journey',
    'Overcoming Challenges',
    'Community Support',
    'Healthcare Heroes',
    'Prevention Success',
  ];
  
  // Resources Links (Placeholder - to be updated)
  static const Map<String, String> externalResources = {
    'WHO TB Information': 'https://www.who.int/health-topics/tuberculosis',
    'CDC TB Guide': 'https://www.cdc.gov/tb/',
    'Stop TB Partnership': 'https://www.stoptb.org/',
    'TB Alliance': 'https://www.tballiance.org/',
    'Find a TB Clinic': 'https://findahealthcenter.hrsa.gov/',
  };
  
  // Educational Badges
  static const List<Map<String, dynamic>> educationalBadges = [
    {
      'id': 'badge_beginner',
      'name': 'TB Awareness Beginner',
      'description': 'Complete beginner module',
      'icon': 'badge_beginner.png',
      'points': 10,
    },
    {
      'id': 'badge_scholar',
      'name': 'TB Scholar',
      'description': 'Complete all learning modules',
      'icon': 'badge_scholar.png',
      'points': 50,
    },
    {
      'id': 'badge_advocate',
      'name': 'TB Advocate',
      'description': 'Share TB awareness with others',
      'icon': 'badge_advocate.png',
      'points': 30,
    },
    {
      'id': 'badge_expert',
      'name': 'TB Expert',
      'description': 'Score 100% in advanced quiz',
      'icon': 'badge_expert.png',
      'points': 100,
    },
  ];
  
  // Content Tags
  static const List<String> contentTags = [
    'basic',
    'symptoms',
    'prevention',
    'treatment',
    'diagnosis',
    'myths',
    'statistics',
    'research',
    'children',
    'elderly',
    'hiv-tb',
    'drug-resistance',
  ];
}