// Generated from the verified English and native-language knowledge bases.
class DiseaseText {
  final String crop;
  final String name;
  final List<String> symptoms;
  final List<String> management;
  final List<String> prevention;

  const DiseaseText({
    required this.crop,
    required this.name,
    required this.symptoms,
    required this.management,
    required this.prevention,
  });
}

class DiseaseCommonText {
  final String managementHeading;
  final String disclaimer;
  final String chemicalGuidance;
  final String localGuidance;
  final String reviewNotice;

  const DiseaseCommonText({
    required this.managementHeading,
    required this.disclaimer,
    required this.chemicalGuidance,
    required this.localGuidance,
    required this.reviewNotice,
  });
}

class DiseaseMetadata {
  final String status;
  final String priority;
  final List<String> sources;

  const DiseaseMetadata({
    required this.status,
    required this.priority,
    required this.sources,
  });
}

class SupportedCrop {
  final Map<String, String> names;
  final int diseaseClasses;

  const SupportedCrop({required this.names, required this.diseaseClasses});
  String name(String language) => names[language] ?? names['en']!;
}

const diseaseKnowledgeBaseId = 'agrocare_disease_knowledge_v1';
const diseaseKnowledgeReview =
    'source_based_draft_pending_local_agricultural_expert_review';
const diseaseCatalog = <String, Map<String, DiseaseText>>{
  'Apple___Apple_scab': {
    'en': DiseaseText(
      crop: 'Apple',
      name: 'Apple scab',
      symptoms: [
        'Velvety olive-colored leaf spots that become darker.',
        'Heavy infection may cause yellowing and premature leaf drop.',
      ],
      management: [
        'Remove fallen infected leaves from the orchard to reduce inoculum.',
        'Ask an adviser to assess disease severity and management timing.',
      ],
      prevention: [
        'Select locally suitable scab-resistant cultivars.',
        'Prune for air movement and avoid long periods of leaf wetness.',
      ],
    ),
    'si': DiseaseText(
      crop: 'ඇපල්',
      name: 'ඇපල් කොරපොතු රෝගය (Apple scab)',
      symptoms: [
        'පත්‍ර මත මුලින් ඔලිව් කොළ පැහැති වෙල්වට් වැනි ලප ඇති වී පසුව අඳුරු වේ.',
        'දැඩි ආසාදනයකදී පත්‍ර කහ වී කලින් වැටිය හැක.',
      ],
      management: [
        'රෝග කාරක ප්‍රමාණය අඩු කිරීමට වැටුණු ආසාදිත පත්‍ර පලතුරු වත්තෙන් ඉවත් කරන්න.',
        'රෝගයේ බරපතළකම හා පාලනයට සුදුසු කාලය තක්සේරු කිරීමට උපදේශකයෙකුගෙන් විමසන්න.',
      ],
      prevention: [
        'ප්‍රදේශයට ගැළපෙන රෝගයට ඔරොත්තු දෙන ප්‍රභේද තෝරන්න.',
        'වාතාශ්‍රය වැඩි වන ලෙස කප්පාදු කර පත්‍ර දිගු වේලාවක් තෙත් වීම වළක්වන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'ஆப்பிள்',
      name: 'ஆப்பிள் சொறி நோய் (Apple scab)',
      symptoms: [
        'இலைகளில் ஆலிவ் பச்சை நிற மென்மயிர் போன்ற புள்ளிகள் தோன்றி பின்னர் கருமையாகும்.',
        'கடுமையான தொற்று இலைகள் மஞ்சளாதலையும் முன்கூட்டியே உதிர்தலையும் ஏற்படுத்தலாம்.',
      ],
      management: [
        'தொற்றுக் காரணிகளைக் குறைக்க உதிர்ந்த நோயுற்ற இலைகளைப் பழத்தோட்டத்திலிருந்து அகற்றவும்.',
        'நோயின் தீவிரத்தையும் மேலாண்மைக்கான காலத்தையும் மதிப்பிட ஆலோசகரிடம் கேட்கவும்.',
      ],
      prevention: [
        'உள்ளூருக்குப் பொருத்தமான சொறி நோய் எதிர்ப்புத் திறனுள்ள வகைகளைத் தேர்ந்தெடுக்கவும்.',
        'காற்றோட்டத்திற்காகக் கிளைகளை வெட்டி, இலைகள் நீண்ட நேரம் ஈரமாக இருப்பதைத் தவிர்க்கவும்.',
      ],
    ),
  },
  'Apple___Black_rot': {
    'en': DiseaseText(
      crop: 'Apple',
      name: 'Black rot / frogeye leaf spot',
      symptoms: [
        'Small purple spots may enlarge with brown centers.',
        'Check also for dead wood, cankers and shriveled fruit.',
      ],
      management: [
        'Have cankers assessed; prune confirmed diseased or dead wood using clean tools.',
        'Collect and dispose of infected fruit and prunings away from the orchard as locally advised.',
      ],
      prevention: [
        'Remove fruit mummies and dead wood regularly.',
        'Maintain tree vigor and clean pruning tools.',
      ],
    ),
    'si': DiseaseText(
      crop: 'ඇපල්',
      name: 'කළු කුණුවීම / ගෙම්බාගේ ඇස වැනි පත්‍ර ලප',
      symptoms: [
        'කුඩා දම් පැහැති ලප විශාල වී මධ්‍යය දුඹුරු විය හැක.',
        'මැරුණු අතු, කඳේ තුවාල සහ හැකිළුණු ගෙඩිද පරීක්ෂා කරන්න.',
      ],
      management: [
        'කඳේ තුවාල තක්සේරු කරවා තහවුරු කළ රෝගී හෝ මැරුණු දැව කොටස් පිරිසිදු මෙවලම්වලින් කප්පාදු කරන්න.',
        'දේශීය උපදෙස් අනුව ආසාදිත ගෙඩි හා කපා ඉවත් කළ අතු එකතු කර වත්තෙන් පිටත සුදුසු ලෙස බැහැර කරන්න.',
      ],
      prevention: [
        'හැකිළී වියළුණු ගෙඩි හා මැරුණු අතු නිතිපතා ඉවත් කරන්න.',
        'ගස්වල සෞඛ්‍යය පවත්වාගෙන කප්පාදු මෙවලම් පිරිසිදුව තබන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'ஆப்பிள்',
      name: 'கருப்பு அழுகல் / தவளைக் கண் இலைப்புள்ளி',
      symptoms: [
        'சிறிய ஊதா புள்ளிகள் பழுப்பு நிற மையத்துடன் பெரிதாகலாம்.',
        'இறந்த மரப்பகுதிகள், தண்டுப் புண்கள் மற்றும் சுருங்கிய பழங்களையும் பரிசோதிக்கவும்.',
      ],
      management: [
        'தண்டுப் புண்களை மதிப்பிடச் செய்து உறுதிப்படுத்தப்பட்ட நோயுற்ற அல்லது இறந்த மரப்பகுதிகளைச் சுத்தமான கருவிகளால் வெட்டவும்.',
        'உள்ளூர் ஆலோசனையின்படி தொற்றுற்ற பழங்களையும் வெட்டிய கிளைகளையும் சேகரித்துத் தோட்டத்திற்கு வெளியே அகற்றவும்.',
      ],
      prevention: [
        'சுருங்கிக் காய்ந்த பழங்களையும் இறந்த மரப்பகுதிகளையும் தொடர்ந்து அகற்றவும்.',
        'மரங்களின் ஆரோக்கியத்தைப் பேணி, கிளை வெட்டும் கருவிகளைச் சுத்தமாக வைத்திருக்கவும்.',
      ],
    ),
  },
  'Apple___Cedar_apple_rust': {
    'en': DiseaseText(
      crop: 'Apple',
      name: 'Cedar-apple rust',
      symptoms: [
        'Yellow to orange spots may develop on apple leaves.',
        'Spore-producing structures may appear below lesions.',
      ],
      management: [
        'Assess severity and inspect nearby junipers for symptoms.',
        'Minor infections may require monitoring rather than intervention.',
      ],
      prevention: [
        'Choose resistant apple cultivars suitable for the area.',
        'Discuss alternate-host management with an orchard adviser.',
      ],
    ),
    'si': DiseaseText(
      crop: 'ඇපල්',
      name: 'සීඩර්–ඇපල් මලකඩ රෝගය',
      symptoms: [
        'ඇපල් පත්‍රවල කහ සිට තැඹිලි පැහැය දක්වා ලප ඇති විය හැක.',
        'තුවාලවල යටි පැත්තේ බීජාණු නිපදවන ව්‍යුහ පෙනිය හැක.',
      ],
      management: [
        'රෝගයේ තීව්‍රතාව තක්සේරු කර අසල ජුනිපර් ශාකවලත් ලක්ෂණ ඇත්දැයි බලන්න.',
        'සුළු ආසාදන සඳහා පාලන ක්‍රියාමාර්ග වෙනුවට නිරීක්ෂණය ප්‍රමාණවත් විය හැක.',
      ],
      prevention: [
        'ප්‍රදේශයට සුදුසු ප්‍රතිරෝධී ඇපල් ප්‍රභේද තෝරන්න.',
        'විකල්ප ධාරක ශාක කළමනාකරණය ගැන පලතුරු වතු උපදේශකයෙකු සමඟ සාකච්ඡා කරන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'ஆப்பிள்',
      name: 'சீடர்–ஆப்பிள் துரு நோய்',
      symptoms: [
        'ஆப்பிள் இலைகளில் மஞ்சள் முதல் ஆரஞ்சு நிறப் புள்ளிகள் தோன்றலாம்.',
        'புண்களின் அடிப்புறத்தில் வித்திகளை உற்பத்தி செய்யும் அமைப்புகள் காணப்படலாம்.',
      ],
      management: [
        'நோயின் தீவிரத்தை மதிப்பிட்டு அருகிலுள்ள ஜூனிபர் தாவரங்களிலும் அறிகுறிகளைப் பாருங்கள்.',
        'சிறிய தொற்றுகளுக்கு நடவடிக்கைக்குப் பதிலாகக் கண்காணிப்பு போதுமானதாக இருக்கலாம்.',
      ],
      prevention: [
        'பகுதிக்குப் பொருத்தமான நோய் எதிர்ப்புள்ள ஆப்பிள் வகைகளைத் தேர்ந்தெடுக்கவும்.',
        'மாற்று ஓம்புயிர்த் தாவரங்களின் மேலாண்மை குறித்து பழத்தோட்ட ஆலோசகருடன் கலந்துரையாடவும்.',
      ],
    ),
  },
  'Apple___healthy': {
    'en': DiseaseText(
      crop: 'Apple',
      name: 'Healthy (model classification)',
      symptoms: [
        'No supported disease or pest was selected as the top prediction; this does not establish that the plant is healthy.',
      ],
      management: [
        'Do not initiate disease treatment solely because of this result.',
        'Inspect additional leaves, stems and fruit if symptoms are present; obtain expert advice if symptoms persist.',
      ],
      prevention: [
        'Monitor plants regularly.',
        'Use suitable clean planting material and crop-appropriate irrigation, nutrition and spacing.',
      ],
    ),
    'si': DiseaseText(
      crop: 'ඇපල්',
      name: 'නිරෝගී බවට AI අනාවැකිය',
      symptoms: [
        'ඉහළම අනාවැකිය ලෙස ආකෘතිය හඳුනාගන්නා රෝගයක් හෝ පළිබෝධයක් තෝරා නැත. එයින් ශාකය නිරෝගී බව තහවුරු නොවේ.',
      ],
      management: [
        'මෙම ප්‍රතිඵලය පමණක් පදනම් කරගෙන රෝග සඳහා ප්‍රතිකාර ආරම්භ නොකරන්න.',
        'ලක්ෂණ තිබේ නම් තවත් පත්‍ර, කඳන් හා ගෙඩි පරීක්ෂා කරන්න. ලක්ෂණ දිගටම පවතී නම් විශේෂඥ උපදෙස් ගන්න.',
      ],
      prevention: [
        'ශාක නිතිපතා නිරීක්ෂණය කරන්න.',
        'සුදුසු පිරිසිදු රෝපණ ද්‍රව්‍ය භාවිත කර බෝගයට ගැළපෙන ජලය, පෝෂණය හා පරතරය පවත්වා ගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'ஆப்பிள்',
      name: 'ஆரோக்கியமானதாக AI கணிப்பு',
      symptoms: [
        'முதன்மைக் கணிப்பாக மாதிரி ஆதரிக்கும் நோய் அல்லது பூச்சி எதுவும் தேர்ந்தெடுக்கப்படவில்லை. இது தாவரம் ஆரோக்கியமானது என்பதை உறுதிப்படுத்தாது.',
      ],
      management: [
        'இந்த முடிவை மட்டும் அடிப்படையாகக் கொண்டு நோய்க்கான சிகிச்சையைத் தொடங்க வேண்டாம்.',
        'அறிகுறிகள் இருந்தால் மேலும் இலைகள், தண்டுகள், பழங்களைப் பரிசோதிக்கவும். அறிகுறிகள் தொடர்ந்தால் நிபுணர் ஆலோசனை பெறவும்.',
      ],
      prevention: [
        'தாவரங்களைத் தொடர்ந்து கண்காணிக்கவும்.',
        'பொருத்தமான சுத்தமான நடவுப் பொருட்களையும் பயிருக்கு ஏற்ற நீர்ப்பாசனம், ஊட்டச்சத்து, இடைவெளியையும் பயன்படுத்தவும்.',
      ],
    ),
  },
  'Blueberry___healthy': {
    'en': DiseaseText(
      crop: 'Blueberry',
      name: 'Healthy (model classification)',
      symptoms: [
        'No supported disease or pest was selected as the top prediction; this does not establish that the plant is healthy.',
      ],
      management: [
        'Do not initiate disease treatment solely because of this result.',
        'Inspect additional leaves, stems and fruit if symptoms are present; obtain expert advice if symptoms persist.',
      ],
      prevention: [
        'Monitor plants regularly.',
        'Use suitable clean planting material and crop-appropriate irrigation, nutrition and spacing.',
      ],
    ),
    'si': DiseaseText(
      crop: 'බ්ලූබෙරි',
      name: 'නිරෝගී බවට AI අනාවැකිය',
      symptoms: [
        'ඉහළම අනාවැකිය ලෙස ආකෘතිය හඳුනාගන්නා රෝගයක් හෝ පළිබෝධයක් තෝරා නැත. එයින් ශාකය නිරෝගී බව තහවුරු නොවේ.',
      ],
      management: [
        'මෙම ප්‍රතිඵලය පමණක් පදනම් කරගෙන රෝග සඳහා ප්‍රතිකාර ආරම්භ නොකරන්න.',
        'ලක්ෂණ තිබේ නම් තවත් පත්‍ර, කඳන් හා ගෙඩි පරීක්ෂා කරන්න. ලක්ෂණ දිගටම පවතී නම් විශේෂඥ උපදෙස් ගන්න.',
      ],
      prevention: [
        'ශාක නිතිපතා නිරීක්ෂණය කරන්න.',
        'සුදුසු පිරිසිදු රෝපණ ද්‍රව්‍ය භාවිත කර බෝගයට ගැළපෙන ජලය, පෝෂණය හා පරතරය පවත්වා ගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'புளூபெர்ரி',
      name: 'ஆரோக்கியமானதாக AI கணிப்பு',
      symptoms: [
        'முதன்மைக் கணிப்பாக மாதிரி ஆதரிக்கும் நோய் அல்லது பூச்சி எதுவும் தேர்ந்தெடுக்கப்படவில்லை. இது தாவரம் ஆரோக்கியமானது என்பதை உறுதிப்படுத்தாது.',
      ],
      management: [
        'இந்த முடிவை மட்டும் அடிப்படையாகக் கொண்டு நோய்க்கான சிகிச்சையைத் தொடங்க வேண்டாம்.',
        'அறிகுறிகள் இருந்தால் மேலும் இலைகள், தண்டுகள், பழங்களைப் பரிசோதிக்கவும். அறிகுறிகள் தொடர்ந்தால் நிபுணர் ஆலோசனை பெறவும்.',
      ],
      prevention: [
        'தாவரங்களைத் தொடர்ந்து கண்காணிக்கவும்.',
        'பொருத்தமான சுத்தமான நடவுப் பொருட்களையும் பயிருக்கு ஏற்ற நீர்ப்பாசனம், ஊட்டச்சத்து, இடைவெளியையும் பயன்படுத்தவும்.',
      ],
    ),
  },
  'Cherry_(including_sour)___Powdery_mildew': {
    'en': DiseaseText(
      crop: 'Cherry',
      name: 'Powdery mildew',
      symptoms: [
        'White powder-like patches on foliage, particularly young growth.',
        'Affected leaves may distort.',
      ],
      management: [
        'Inspect susceptible growth and assess spread.',
        'Manage dense canopy growth and seek advice on confirmed infection.',
      ],
      prevention: [
        'Improve light penetration and airflow through appropriate pruning.',
        'Monitor young leaves regularly during susceptible growth stages.',
      ],
    ),
    'si': DiseaseText(
      crop: 'චෙරි',
      name: 'පිටිපුස් රෝගය',
      symptoms: [
        'විශේෂයෙන් ළපටි වර්ධන කොටස්වල සුදු පිටි වැනි පැල්ලම් පෙනේ.',
        'බලපෑ පත්‍ර විකෘති විය හැක.',
      ],
      management: [
        'රෝගයට ගොදුරු විය හැකි වර්ධන කොටස් පරීක්ෂා කර පැතිරීම තක්සේරු කරන්න.',
        'අධික ඝන පත්‍ර වියන කළමනාකරණය කර තහවුරු කළ ආසාදනයට උපදෙස් ගන්න.',
      ],
      prevention: [
        'සුදුසු කප්පාදුව මඟින් ආලෝකය හා වාතාශ්‍රය වැඩි කරන්න.',
        'රෝගයට ගොදුරු විය හැකි වර්ධන අවධිවල ළපටි පත්‍ර නිතිපතා පරීක්ෂා කරන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'செர்ரி',
      name: 'சாம்பல் நோய்',
      symptoms: [
        'குறிப்பாக இளம் வளர்ச்சிப் பகுதிகளின் இலைகளில் வெள்ளைத் தூள் போன்ற படலங்கள் தோன்றும்.',
        'பாதிக்கப்பட்ட இலைகள் உருமாறலாம்.',
      ],
      management: [
        'நோய்க்கு எளிதில் ஆளாகும் வளர்ச்சிப் பகுதிகளைப் பரிசோதித்துப் பரவலை மதிப்பிடவும்.',
        'அடர்ந்த இலை வளர்ச்சியைக் கட்டுப்படுத்தி உறுதிப்படுத்தப்பட்ட தொற்றுக்கு ஆலோசனை பெறவும்.',
      ],
      prevention: [
        'பொருத்தமான கிளை வெட்டுதல் மூலம் ஒளியும் காற்றோட்டமும் அதிகரிக்கச் செய்யவும்.',
        'நோய்க்கு ஆளாகக்கூடிய வளர்ச்சி நிலைகளில் இளம் இலைகளைத் தொடர்ந்து கண்காணிக்கவும்.',
      ],
    ),
  },
  'Cherry_(including_sour)___healthy': {
    'en': DiseaseText(
      crop: 'Cherry',
      name: 'Healthy (model classification)',
      symptoms: [
        'No supported disease or pest was selected as the top prediction; this does not establish that the plant is healthy.',
      ],
      management: [
        'Do not initiate disease treatment solely because of this result.',
        'Inspect additional leaves, stems and fruit if symptoms are present; obtain expert advice if symptoms persist.',
      ],
      prevention: [
        'Monitor plants regularly.',
        'Use suitable clean planting material and crop-appropriate irrigation, nutrition and spacing.',
      ],
    ),
    'si': DiseaseText(
      crop: 'චෙරි',
      name: 'නිරෝගී බවට AI අනාවැකිය',
      symptoms: [
        'ඉහළම අනාවැකිය ලෙස ආකෘතිය හඳුනාගන්නා රෝගයක් හෝ පළිබෝධයක් තෝරා නැත. එයින් ශාකය නිරෝගී බව තහවුරු නොවේ.',
      ],
      management: [
        'මෙම ප්‍රතිඵලය පමණක් පදනම් කරගෙන රෝග සඳහා ප්‍රතිකාර ආරම්භ නොකරන්න.',
        'ලක්ෂණ තිබේ නම් තවත් පත්‍ර, කඳන් හා ගෙඩි පරීක්ෂා කරන්න. ලක්ෂණ දිගටම පවතී නම් විශේෂඥ උපදෙස් ගන්න.',
      ],
      prevention: [
        'ශාක නිතිපතා නිරීක්ෂණය කරන්න.',
        'සුදුසු පිරිසිදු රෝපණ ද්‍රව්‍ය භාවිත කර බෝගයට ගැළපෙන ජලය, පෝෂණය හා පරතරය පවත්වා ගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'செர்ரி',
      name: 'ஆரோக்கியமானதாக AI கணிப்பு',
      symptoms: [
        'முதன்மைக் கணிப்பாக மாதிரி ஆதரிக்கும் நோய் அல்லது பூச்சி எதுவும் தேர்ந்தெடுக்கப்படவில்லை. இது தாவரம் ஆரோக்கியமானது என்பதை உறுதிப்படுத்தாது.',
      ],
      management: [
        'இந்த முடிவை மட்டும் அடிப்படையாகக் கொண்டு நோய்க்கான சிகிச்சையைத் தொடங்க வேண்டாம்.',
        'அறிகுறிகள் இருந்தால் மேலும் இலைகள், தண்டுகள், பழங்களைப் பரிசோதிக்கவும். அறிகுறிகள் தொடர்ந்தால் நிபுணர் ஆலோசனை பெறவும்.',
      ],
      prevention: [
        'தாவரங்களைத் தொடர்ந்து கண்காணிக்கவும்.',
        'பொருத்தமான சுத்தமான நடவுப் பொருட்களையும் பயிருக்கு ஏற்ற நீர்ப்பாசனம், ஊட்டச்சத்து, இடைவெளியையும் பயன்படுத்தவும்.',
      ],
    ),
  },
  'Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot': {
    'en': DiseaseText(
      crop: 'Corn (maize)',
      name: 'Gray leaf spot',
      symptoms: [
        'Elongated tan, gray or brown patches with straight edges constrained by leaf veins.',
      ],
      management: [
        'Scout multiple plants to assess severity, especially in humid conditions.',
        'Discuss whether intervention is justified based on growth stage and disease pressure.',
      ],
      prevention: [
        'Use resistant hybrids.',
        'Rotate with suitable non-host crops and manage infected crop residues.',
      ],
    ),
    'si': DiseaseText(
      crop: 'බඩඉරිඟු',
      name: 'අළු පත්‍ර ලප රෝගය',
      symptoms: [
        'පත්‍ර නාරටි අතරට සීමා වූ සෘජු දාර සහිත දිගටි ලා දුඹුරු, අළු හෝ දුඹුරු පැල්ලම් ඇති වේ.',
      ],
      management: [
        'විශේෂයෙන් තෙත් වාතාවරණයක ශාක කිහිපයක් පරීක්ෂා කර බරපතළකම තක්සේරු කරන්න.',
        'වර්ධන අවධිය හා රෝග බලපෑම අනුව පාලන ක්‍රියාමාර්ග අවශ්‍යදැයි සාකච්ඡා කරන්න.',
      ],
      prevention: [
        'ප්‍රතිරෝධී දෙමුහුන් ප්‍රභේද භාවිත කරන්න.',
        'රෝග කාරකයට ධාරක නොවන සුදුසු බෝග සමඟ බෝග මාරුව සිදු කර ආසාදිත බෝග අවශේෂ කළමනාකරණය කරන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'மக்காச்சோளம்',
      name: 'சாம்பல் இலைப்புள்ளி நோய்',
      symptoms: [
        'இலை நரம்புகளால் வரையறுக்கப்பட்ட நேரான விளிம்புகளுடன் நீளமான இளம்பழுப்பு, சாம்பல் அல்லது பழுப்பு நிறத் திட்டுகள் தோன்றும்.',
      ],
      management: [
        'குறிப்பாக ஈரப்பதமான நிலையில் பல தாவரங்களைப் பரிசோதித்து நோயின் தீவிரத்தை மதிப்பிடவும்.',
        'வளர்ச்சி நிலை மற்றும் நோய்த் தாக்கத்தைப் பொறுத்து கட்டுப்பாட்டு நடவடிக்கை தேவையா என ஆலோசிக்கவும்.',
      ],
      prevention: [
        'நோய் எதிர்ப்புள்ள கலப்பின வகைகளைப் பயன்படுத்தவும்.',
        'நோய்க்காரணிக்கு ஓம்புயிராகாத பொருத்தமான பயிர்களுடன் பயிர்ச் சுழற்சி செய்து தொற்றுற்ற பயிர் எச்சங்களை நிர்வகிக்கவும்.',
      ],
    ),
  },
  'Corn_(maize)___Common_rust_': {
    'en': DiseaseText(
      crop: 'Corn (maize)',
      name: 'Common rust',
      symptoms: [
        'Raised reddish-brown pustules may occur on both leaf surfaces.',
      ],
      management: [
        'Check affected and nearby plants for rust pustules.',
        'Monitor spread; seek an adviser if infection is substantial.',
      ],
      prevention: [
        'Select resistant hybrids and scout during the growing season.',
      ],
    ),
    'si': DiseaseText(
      crop: 'බඩඉරිඟු',
      name: 'සාමාන්‍ය මලකඩ රෝගය',
      symptoms: [
        'පත්‍රයේ දෙපසම උස් වූ රතු දුඹුරු පැහැති කුඩා බිබිලි පෙනිය හැක.',
      ],
      management: [
        'බලපෑ ශාක හා අසල ශාකවල මලකඩ බිබිලි පරීක්ෂා කරන්න.',
        'පැතිරීම නිරීක්ෂණය කර ආසාදනය සැලකිය යුතු නම් උපදේශකයෙකුගෙන් උපදෙස් ගන්න.',
      ],
      prevention: [
        'ප්‍රතිරෝධී දෙමුහුන් ප්‍රභේද තෝරා වර්ධන සමයේදී වගාව පරීක්ෂා කරන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'மக்காச்சோளம்',
      name: 'பொதுத் துரு நோய்',
      symptoms: [
        'இலையின் இருபுறங்களிலும் உயர்ந்த செம்பழுப்பு நிறத் துருத் திண்மங்கள் தோன்றலாம்.',
      ],
      management: [
        'பாதிக்கப்பட்ட மற்றும் அருகிலுள்ள தாவரங்களில் துருத் திண்மங்களைப் பரிசோதிக்கவும்.',
        'பரவலைக் கண்காணித்து தொற்று அதிகமாக இருந்தால் ஆலோசகரை அணுகவும்.',
      ],
      prevention: [
        'நோய் எதிர்ப்புள்ள கலப்பின வகைகளைத் தேர்ந்தெடுத்து வளர்ச்சிப் பருவத்தில் பயிரைக் கண்காணிக்கவும்.',
      ],
    ),
  },
  'Corn_(maize)___Northern_Leaf_Blight': {
    'en': DiseaseText(
      crop: 'Corn (maize)',
      name: 'Northern leaf blight',
      symptoms: ['Long elliptical, cigar-like gray-green to tan leaf lesions.'],
      management: [
        'Inspect multiple plants and assess progression.',
        'Consult an adviser about severity and crop stage before considering control.',
      ],
      prevention: [
        'Select resistant hybrids.',
        'Where suitable, rotate crops and manage infected residue.',
      ],
    ),
    'si': DiseaseText(
      crop: 'බඩඉරිඟු',
      name: 'උතුරු පත්‍ර අංගමාරය',
      symptoms: [
        'අළු කොළ සිට ලා දුඹුරු පැහැය දක්වා දිගටි, සිගාර් හැඩැති පත්‍ර තුවාල පෙනේ.',
      ],
      management: [
        'ශාක කිහිපයක් පරීක්ෂා කර රෝගය වැඩි වන ආකාරය තක්සේරු කරන්න.',
        'පාලන ක්‍රියාමාර්ග ගැන සලකා බැලීමට පෙර රෝගයේ තීව්‍රතාව හා බෝග අවධිය පිළිබඳ උපදේශකයෙකුගෙන් විමසන්න.',
      ],
      prevention: [
        'ප්‍රතිරෝධී දෙමුහුන් ප්‍රභේද තෝරන්න.',
        'සුදුසු අවස්ථාවල බෝග මාරුව හා ආසාදිත අවශේෂ කළමනාකරණය කරන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'மக்காச்சோளம்',
      name: 'வடக்கு இலைக் கருகல் நோய்',
      symptoms: [
        'சாம்பல் பச்சை முதல் இளம்பழுப்பு வரை நீண்ட நீள்வட்டச் சுருட்டு வடிவ இலைப் புண்கள் தோன்றும்.',
      ],
      management: [
        'பல தாவரங்களைப் பரிசோதித்து நோய் முன்னேற்றத்தை மதிப்பிடவும்.',
        'கட்டுப்பாட்டைக் கருதுமுன் நோயின் தீவிரம் மற்றும் பயிர் வளர்ச்சி நிலை குறித்து ஆலோசகரிடம் கேட்கவும்.',
      ],
      prevention: [
        'நோய் எதிர்ப்புள்ள கலப்பின வகைகளைத் தேர்ந்தெடுக்கவும்.',
        'பொருத்தமான இடங்களில் பயிர்ச் சுழற்சி செய்து தொற்றுற்ற எச்சங்களை நிர்வகிக்கவும்.',
      ],
    ),
  },
  'Corn_(maize)___healthy': {
    'en': DiseaseText(
      crop: 'Corn (maize)',
      name: 'Healthy (model classification)',
      symptoms: [
        'No supported disease or pest was selected as the top prediction; this does not establish that the plant is healthy.',
      ],
      management: [
        'Do not initiate disease treatment solely because of this result.',
        'Inspect additional leaves, stems and fruit if symptoms are present; obtain expert advice if symptoms persist.',
      ],
      prevention: [
        'Monitor plants regularly.',
        'Use suitable clean planting material and crop-appropriate irrigation, nutrition and spacing.',
      ],
    ),
    'si': DiseaseText(
      crop: 'බඩඉරිඟු',
      name: 'නිරෝගී බවට AI අනාවැකිය',
      symptoms: [
        'ඉහළම අනාවැකිය ලෙස ආකෘතිය හඳුනාගන්නා රෝගයක් හෝ පළිබෝධයක් තෝරා නැත. එයින් ශාකය නිරෝගී බව තහවුරු නොවේ.',
      ],
      management: [
        'මෙම ප්‍රතිඵලය පමණක් පදනම් කරගෙන රෝග සඳහා ප්‍රතිකාර ආරම්භ නොකරන්න.',
        'ලක්ෂණ තිබේ නම් තවත් පත්‍ර, කඳන් හා ගෙඩි පරීක්ෂා කරන්න. ලක්ෂණ දිගටම පවතී නම් විශේෂඥ උපදෙස් ගන්න.',
      ],
      prevention: [
        'ශාක නිතිපතා නිරීක්ෂණය කරන්න.',
        'සුදුසු පිරිසිදු රෝපණ ද්‍රව්‍ය භාවිත කර බෝගයට ගැළපෙන ජලය, පෝෂණය හා පරතරය පවත්වා ගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'மக்காச்சோளம்',
      name: 'ஆரோக்கியமானதாக AI கணிப்பு',
      symptoms: [
        'முதன்மைக் கணிப்பாக மாதிரி ஆதரிக்கும் நோய் அல்லது பூச்சி எதுவும் தேர்ந்தெடுக்கப்படவில்லை. இது தாவரம் ஆரோக்கியமானது என்பதை உறுதிப்படுத்தாது.',
      ],
      management: [
        'இந்த முடிவை மட்டும் அடிப்படையாகக் கொண்டு நோய்க்கான சிகிச்சையைத் தொடங்க வேண்டாம்.',
        'அறிகுறிகள் இருந்தால் மேலும் இலைகள், தண்டுகள், பழங்களைப் பரிசோதிக்கவும். அறிகுறிகள் தொடர்ந்தால் நிபுணர் ஆலோசனை பெறவும்.',
      ],
      prevention: [
        'தாவரங்களைத் தொடர்ந்து கண்காணிக்கவும்.',
        'பொருத்தமான சுத்தமான நடவுப் பொருட்களையும் பயிருக்கு ஏற்ற நீர்ப்பாசனம், ஊட்டச்சத்து, இடைவெளியையும் பயன்படுத்தவும்.',
      ],
    ),
  },
  'Grape___Black_rot': {
    'en': DiseaseText(
      crop: 'Grape',
      name: 'Black rot',
      symptoms: [
        'Circular leaf spots may become reddish-brown with darker edges.',
        'Infected berries can shrivel into hard mummies.',
      ],
      management: [
        'Collect and remove infected grape mummies and affected debris.',
        'Seek advice on protecting uninfected developing fruit.',
      ],
      prevention: [
        'Remove residual mummified fruit and infected canes as appropriate.',
        'Monitor leaves and clusters during wet weather.',
      ],
    ),
    'si': DiseaseText(
      crop: 'මිදි',
      name: 'කළු කුණුවීමේ රෝගය',
      symptoms: [
        'වටකුරු පත්‍ර ලප අඳුරු දාර සහිත රතු දුඹුරු පැහැයට හැරිය හැක.',
        'ආසාදිත මිදි ගෙඩි හැකිළී තදින් වියළී යා හැක.',
      ],
      management: [
        'ආසාදිත වියළුණු ගෙඩි සහ බලපෑ අවශේෂ එකතු කර ඉවත් කරන්න.',
        'ආසාදනය නොවූ වර්ධනය වන ගෙඩි ආරක්ෂා කිරීම සඳහා උපදෙස් ගන්න.',
      ],
      prevention: [
        'ඉතිරි වූ වියළුණු ගෙඩි හා ආසාදිත වැල් කොටස් සුදුසු ලෙස ඉවත් කරන්න.',
        'තෙත් කාලගුණයේදී පත්‍ර හා මිදි පොකුරු නිරීක්ෂණය කරන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'திராட்சை',
      name: 'கருப்பு அழுகல் நோய்',
      symptoms: [
        'வட்டமான இலைப்புள்ளிகள் இருண்ட விளிம்புகளுடன் செம்பழுப்பு நிறமாகலாம்.',
        'தொற்றுற்ற திராட்சைப் பழங்கள் சுருங்கிக் கடினமாகக் காயலாம்.',
      ],
      management: [
        'தொற்றுற்ற காய்ந்த பழங்களையும் பாதிக்கப்பட்ட எச்சங்களையும் சேகரித்து அகற்றவும்.',
        'தொற்றாத வளர்ச்சியடையும் பழங்களைப் பாதுகாக்க ஆலோசனை பெறவும்.',
      ],
      prevention: [
        'எஞ்சியுள்ள காய்ந்த பழங்களையும் தொற்றுற்ற கொடிப் பகுதிகளையும் பொருத்தமாக அகற்றவும்.',
        'ஈரமான வானிலையில் இலைகளையும் பழக்குலைகளையும் கண்காணிக்கவும்.',
      ],
    ),
  },
  'Grape___Esca_(Black_Measles)': {
    'en': DiseaseText(
      crop: 'Grape',
      name: 'Esca (black measles)',
      symptoms: [
        'Discolored interveinal stripes with green tissue near veins; stripes may dry out.',
        'Some berries develop dark spots and vines may decline.',
      ],
      management: [
        'Arrange specialist inspection of symptomatic vines and woody tissue.',
        'Established wood infection is not cured by foliar spraying; ask about rehabilitation or removal options.',
      ],
      prevention: [
        'Seek local guidance on pruning timing and wound protection, especially during wet periods.',
      ],
    ),
    'si': DiseaseText(
      crop: 'මිදි',
      name: 'එස්කා රෝගය (කළු ලප)',
      symptoms: [
        'නාරටි අසල පටක කොළ පැහැයෙන් පවතින අතර නාරටි අතර පැහැය වෙනස් වූ ඉරි ඇති වී ඒවා වියළී යා හැක.',
        'සමහර ගෙඩිවල අඳුරු ලප ඇති වී වැල් දුර්වල විය හැක.',
      ],
      management: [
        'ලක්ෂණ ඇති වැල් හා දැව පටක විශේෂඥයෙකු ලවා පරීක්ෂා කරවන්න.',
        'දැව තුළ ස්ථාපිත ආසාදනය පත්‍ර මත දියර ඉසීමෙන් සුව නොවේ. වැල් යථා තත්ත්වයට පත් කිරීම හෝ ඉවත් කිරීම පිළිබඳ විමසන්න.',
      ],
      prevention: [
        'විශේෂයෙන් තෙත් කාලවල කප්පාදු කරන කාලය හා තුවාල ආරක්ෂා කිරීම ගැන දේශීය උපදෙස් ගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'திராட்சை',
      name: 'எஸ்கா நோய் (கரும்புள்ளி)',
      symptoms: [
        'நரம்புகளுக்கு அருகில் பச்சைத் திசுக்கள் இருக்க, நரம்புகளுக்கு இடையே நிறமாறிய கோடுகள் தோன்றிக் காயலாம்.',
        'சில பழங்களில் கரும்புள்ளிகள் தோன்றி கொடிகள் நலிவடையலாம்.',
      ],
      management: [
        'அறிகுறியுள்ள கொடிகளையும் மரத்திசுக்களையும் நிபுணரால் பரிசோதிக்கச் செய்யவும்.',
        'மரத்திசுவில் நிலைபெற்ற தொற்று இலைத் தெளிப்பால் குணமாகாது. மீளுருவாக்கம் அல்லது அகற்றும் வழிகள் குறித்து கேட்கவும்.',
      ],
      prevention: [
        'குறிப்பாக ஈரமான காலங்களில் கிளை வெட்டும் நேரம் மற்றும் காயப் பாதுகாப்பு குறித்து உள்ளூர் ஆலோசனை பெறவும்.',
      ],
    ),
  },
  'Grape___Leaf_blight_(Isariopsis_Leaf_Spot)': {
    'en': DiseaseText(
      crop: 'Grape',
      name: 'Leaf blight (Isariopsis leaf spot)',
      symptoms: [
        'Leaf spotting may develop; multiple grape pathogens produce similar-looking lesions.',
      ],
      management: [
        'Confirm the cause rather than distinguishing leaf spot fungi using a photo alone.',
        'Improve vine vigor and assess whether disease is significant.',
      ],
      prevention: [
        'Maintain canopy air circulation with suitable pruning, thinning, spacing and weed management.',
      ],
    ),
    'si': DiseaseText(
      crop: 'මිදි',
      name: 'පත්‍ර අංගමාරය (Isariopsis පත්‍ර ලප)',
      symptoms: [
        'පත්‍ර ලප ඇති විය හැකි අතර මිදිවල විවිධ රෝග කාරක සමාන පෙනුමක් ඇති තුවාල ඇති කරයි.',
      ],
      management: [
        'ඡායාරූපයකින් පමණක් පත්‍ර ලප ඇති කරන දිලීර වෙන්කර හඳුනා ගැනීම වෙනුවට හේතුව තහවුරු කරන්න.',
        'වැල්වල සෞඛ්‍යය වැඩිදියුණු කර රෝගය සැලකිය යුතුදැයි තක්සේරු කරන්න.',
      ],
      prevention: [
        'සුදුසු කප්පාදුව, ඝනත්වය අඩු කිරීම, පරතරය හා වල් පැළ පාලනය මඟින් පත්‍ර වියනේ වාතාශ්‍රය පවත්වා ගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'திராட்சை',
      name: 'இலைக் கருகல் (Isariopsis இலைப்புள்ளி)',
      symptoms: [
        'இலைப்புள்ளிகள் தோன்றலாம். திராட்சையின் பல நோய்க்காரணிகளும் ஒரே போன்ற புண்களை ஏற்படுத்துகின்றன.',
      ],
      management: [
        'புகைப்படத்தை மட்டும் வைத்து இலைப்புள்ளிப் பூஞ்சைகளை வேறுபடுத்தாமல் காரணத்தை உறுதிப்படுத்தவும்.',
        'கொடிகளின் ஆரோக்கியத்தை மேம்படுத்தி நோய் குறிப்பிடத்தக்கதா என மதிப்பிடவும்.',
      ],
      prevention: [
        'பொருத்தமான கிளை வெட்டுதல், அடர்த்தி குறைத்தல், இடைவெளி மற்றும் களைக் கட்டுப்பாடு மூலம் இலைப்பரப்பில் காற்றோட்டத்தைப் பேணவும்.',
      ],
    ),
  },
  'Grape___healthy': {
    'en': DiseaseText(
      crop: 'Grape',
      name: 'Healthy (model classification)',
      symptoms: [
        'No supported disease or pest was selected as the top prediction; this does not establish that the plant is healthy.',
      ],
      management: [
        'Do not initiate disease treatment solely because of this result.',
        'Inspect additional leaves, stems and fruit if symptoms are present; obtain expert advice if symptoms persist.',
      ],
      prevention: [
        'Monitor plants regularly.',
        'Use suitable clean planting material and crop-appropriate irrigation, nutrition and spacing.',
      ],
    ),
    'si': DiseaseText(
      crop: 'මිදි',
      name: 'නිරෝගී බවට AI අනාවැකිය',
      symptoms: [
        'ඉහළම අනාවැකිය ලෙස ආකෘතිය හඳුනාගන්නා රෝගයක් හෝ පළිබෝධයක් තෝරා නැත. එයින් ශාකය නිරෝගී බව තහවුරු නොවේ.',
      ],
      management: [
        'මෙම ප්‍රතිඵලය පමණක් පදනම් කරගෙන රෝග සඳහා ප්‍රතිකාර ආරම්භ නොකරන්න.',
        'ලක්ෂණ තිබේ නම් තවත් පත්‍ර, කඳන් හා ගෙඩි පරීක්ෂා කරන්න. ලක්ෂණ දිගටම පවතී නම් විශේෂඥ උපදෙස් ගන්න.',
      ],
      prevention: [
        'ශාක නිතිපතා නිරීක්ෂණය කරන්න.',
        'සුදුසු පිරිසිදු රෝපණ ද්‍රව්‍ය භාවිත කර බෝගයට ගැළපෙන ජලය, පෝෂණය හා පරතරය පවත්වා ගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'திராட்சை',
      name: 'ஆரோக்கியமானதாக AI கணிப்பு',
      symptoms: [
        'முதன்மைக் கணிப்பாக மாதிரி ஆதரிக்கும் நோய் அல்லது பூச்சி எதுவும் தேர்ந்தெடுக்கப்படவில்லை. இது தாவரம் ஆரோக்கியமானது என்பதை உறுதிப்படுத்தாது.',
      ],
      management: [
        'இந்த முடிவை மட்டும் அடிப்படையாகக் கொண்டு நோய்க்கான சிகிச்சையைத் தொடங்க வேண்டாம்.',
        'அறிகுறிகள் இருந்தால் மேலும் இலைகள், தண்டுகள், பழங்களைப் பரிசோதிக்கவும். அறிகுறிகள் தொடர்ந்தால் நிபுணர் ஆலோசனை பெறவும்.',
      ],
      prevention: [
        'தாவரங்களைத் தொடர்ந்து கண்காணிக்கவும்.',
        'பொருத்தமான சுத்தமான நடவுப் பொருட்களையும் பயிருக்கு ஏற்ற நீர்ப்பாசனம், ஊட்டச்சத்து, இடைவெளியையும் பயன்படுத்தவும்.',
      ],
    ),
  },
  'Orange___Haunglongbing_(Citrus_greening)': {
    'en': DiseaseText(
      crop: 'Orange',
      name: 'Huanglongbing (citrus greening)',
      symptoms: [
        'Uneven yellow-green blotching that may differ between the two halves of a leaf.',
        'Fruit may be misshapen and bitter; trees can decline.',
      ],
      management: [
        'Contact a local plant health authority promptly for confirmation.',
        'Avoid moving suspect citrus plants or propagation material.',
        'There is no established cure for infected trees; follow official guidance for confirmed cases.',
      ],
      prevention: [
        'Obtain certified disease-free citrus planting material.',
        'Monitor for Asian citrus psyllid and follow local plant health guidance.',
      ],
    ),
    'si': DiseaseText(
      crop: 'දොඩම්',
      name: 'හුආංලෝංබිං රෝගය (Citrus greening)',
      symptoms: [
        'පත්‍රයේ දෙපස අසමාන ලෙස පෙනිය හැකි කහ-කොළ පැල්ලම් ඇති වේ.',
        'ගෙඩි විකෘති වී තිත්ත විය හැකි අතර ගස් දුර්වල විය හැක.',
      ],
      management: [
        'තහවුරු කර ගැනීම සඳහා කඩිනමින් දේශීය ශාක සෞඛ්‍ය බලධාරීන් අමතන්න.',
        'සැක සහිත සිට්‍රස් පැළ හෝ ප්‍රචාරණ ද්‍රව්‍ය වෙනත් ස්ථානවලට ගෙන යාමෙන් වළකින්න.',
        'ආසාදිත ගස් සඳහා තහවුරු වූ සුව කිරීමේ ප්‍රතිකාරයක් නොමැත. තහවුරු කළ අවස්ථාවල නිල උපදෙස් අනුගමනය කරන්න.',
      ],
      prevention: [
        'සහතික කළ රෝගවලින් තොර සිට්‍රස් රෝපණ ද්‍රව්‍ය ලබාගන්න.',
        'ආසියානු සිට්‍රස් සයිලිඩ් කෘමියා පිළිබඳ නිරීක්ෂණය කර දේශීය ශාක සෞඛ්‍ය උපදෙස් අනුගමනය කරන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'ஆரஞ்சு',
      name: 'ஹுவாங்லாங்பிங் (சிட்ரஸ் பசுமையாதல்)',
      symptoms: [
        'இலையின் இரு பாதிகளிலும் வேறுபடக்கூடிய சீரற்ற மஞ்சள்-பச்சைத் திட்டுகள் தோன்றும்.',
        'பழங்கள் வடிவம் மாறிக் கசப்பாகலாம்; மரங்கள் நலிவடையலாம்.',
      ],
      management: [
        'உறுதிப்படுத்துவதற்கு உள்ளூர் தாவர சுகாதார அதிகாரியை உடனடியாக அணுகவும்.',
        'சந்தேகத்திற்குரிய சிட்ரஸ் தாவரங்கள் அல்லது இனப்பெருக்கப் பொருட்களை இடமாற்ற வேண்டாம்.',
        'தொற்றுற்ற மரங்களுக்கு நிறுவப்பட்ட குணப்படுத்தும் சிகிச்சை இல்லை; உறுதிப்படுத்தப்பட்ட நோய்க்கு அதிகாரப்பூர்வ வழிகாட்டலைப் பின்பற்றவும்.',
      ],
      prevention: [
        'சான்றளிக்கப்பட்ட நோயற்ற சிட்ரஸ் நடவுப் பொருட்களைப் பெறவும்.',
        'ஆசிய சிட்ரஸ் சிலிட் பூச்சியைக் கண்காணித்து உள்ளூர் தாவர சுகாதார வழிகாட்டலைப் பின்பற்றவும்.',
      ],
    ),
  },
  'Peach___Bacterial_spot': {
    'en': DiseaseText(
      crop: 'Peach',
      name: 'Bacterial spot',
      symptoms: [
        'Small angular red-purple marks, sometimes surrounded by yellow tissue.',
        'Centers can fall out, leaving holes; leaves may drop.',
      ],
      management: [
        'Seek confirmation, especially if fruit or shoots are affected.',
        'Remove confirmed diseased wood at suitable pruning times and dispose of debris appropriately.',
      ],
      prevention: [
        'Select resistant cultivars and provide adequate spacing.',
        'Avoid establishing new trees near infected trees.',
      ],
    ),
    'si': DiseaseText(
      crop: 'පීච්',
      name: 'බැක්ටීරියා පත්‍ර ලප',
      symptoms: [
        'කුඩා කෝණාකාර රතු දම් ලප ඇති අතර සමහරවිට වටා කහ පටක පවතී.',
        'ලපවල මධ්‍යය ගැලවී සිදුරු ඇති විය හැකි අතර පත්‍ර වැටිය හැක.',
      ],
      management: [
        'විශේෂයෙන් ගෙඩි හෝ ළපටි අතු බලපෑමට ලක් වී නම් රෝගය තහවුරු කරගන්න.',
        'සුදුසු කප්පාදු කාලවල තහවුරු කළ රෝගී දැව කොටස් ඉවත් කර අවශේෂ සුදුසු ලෙස බැහැර කරන්න.',
      ],
      prevention: [
        'ප්‍රතිරෝධී ප්‍රභේද තෝරා ප්‍රමාණවත් පරතරයක් ලබා දෙන්න.',
        'ආසාදිත ගස් අසල නව ගස් සිටුවීමෙන් වළකින්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'பீச்',
      name: 'பாக்டீரியா இலைப்புள்ளி',
      symptoms: [
        'சிறிய கோண வடிவச் சிவப்பு-ஊதா குறிகள், சில நேரங்களில் சுற்றிலும் மஞ்சள் திசுக்களுடன் தோன்றும்.',
        'புள்ளிகளின் மையம் உதிர்ந்து துளைகள் ஏற்படலாம்; இலைகள் உதிரலாம்.',
      ],
      management: [
        'குறிப்பாகப் பழங்கள் அல்லது இளந்தளிர்கள் பாதிக்கப்பட்டால் நோயை உறுதிப்படுத்தவும்.',
        'பொருத்தமான கிளை வெட்டும் நேரத்தில் உறுதிப்படுத்தப்பட்ட நோயுற்ற மரப்பகுதிகளை அகற்றி எச்சங்களைச் சரியாக அகற்றவும்.',
      ],
      prevention: [
        'நோய் எதிர்ப்புள்ள வகைகளைத் தேர்ந்தெடுத்துப் போதுமான இடைவெளி வழங்கவும்.',
        'தொற்றுற்ற மரங்களுக்கு அருகில் புதிய மரங்களை வளர்ப்பதைத் தவிர்க்கவும்.',
      ],
    ),
  },
  'Peach___healthy': {
    'en': DiseaseText(
      crop: 'Peach',
      name: 'Healthy (model classification)',
      symptoms: [
        'No supported disease or pest was selected as the top prediction; this does not establish that the plant is healthy.',
      ],
      management: [
        'Do not initiate disease treatment solely because of this result.',
        'Inspect additional leaves, stems and fruit if symptoms are present; obtain expert advice if symptoms persist.',
      ],
      prevention: [
        'Monitor plants regularly.',
        'Use suitable clean planting material and crop-appropriate irrigation, nutrition and spacing.',
      ],
    ),
    'si': DiseaseText(
      crop: 'පීච්',
      name: 'නිරෝගී බවට AI අනාවැකිය',
      symptoms: [
        'ඉහළම අනාවැකිය ලෙස ආකෘතිය හඳුනාගන්නා රෝගයක් හෝ පළිබෝධයක් තෝරා නැත. එයින් ශාකය නිරෝගී බව තහවුරු නොවේ.',
      ],
      management: [
        'මෙම ප්‍රතිඵලය පමණක් පදනම් කරගෙන රෝග සඳහා ප්‍රතිකාර ආරම්භ නොකරන්න.',
        'ලක්ෂණ තිබේ නම් තවත් පත්‍ර, කඳන් හා ගෙඩි පරීක්ෂා කරන්න. ලක්ෂණ දිගටම පවතී නම් විශේෂඥ උපදෙස් ගන්න.',
      ],
      prevention: [
        'ශාක නිතිපතා නිරීක්ෂණය කරන්න.',
        'සුදුසු පිරිසිදු රෝපණ ද්‍රව්‍ය භාවිත කර බෝගයට ගැළපෙන ජලය, පෝෂණය හා පරතරය පවත්වා ගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'பீச்',
      name: 'ஆரோக்கியமானதாக AI கணிப்பு',
      symptoms: [
        'முதன்மைக் கணிப்பாக மாதிரி ஆதரிக்கும் நோய் அல்லது பூச்சி எதுவும் தேர்ந்தெடுக்கப்படவில்லை. இது தாவரம் ஆரோக்கியமானது என்பதை உறுதிப்படுத்தாது.',
      ],
      management: [
        'இந்த முடிவை மட்டும் அடிப்படையாகக் கொண்டு நோய்க்கான சிகிச்சையைத் தொடங்க வேண்டாம்.',
        'அறிகுறிகள் இருந்தால் மேலும் இலைகள், தண்டுகள், பழங்களைப் பரிசோதிக்கவும். அறிகுறிகள் தொடர்ந்தால் நிபுணர் ஆலோசனை பெறவும்.',
      ],
      prevention: [
        'தாவரங்களைத் தொடர்ந்து கண்காணிக்கவும்.',
        'பொருத்தமான சுத்தமான நடவுப் பொருட்களையும் பயிருக்கு ஏற்ற நீர்ப்பாசனம், ஊட்டச்சத்து, இடைவெளியையும் பயன்படுத்தவும்.',
      ],
    ),
  },
  'Pepper,_bell___Bacterial_spot': {
    'en': DiseaseText(
      crop: 'Bell pepper',
      name: 'Bacterial spot',
      symptoms: [
        'Small dark leaf lesions, sometimes with a surrounding yellow area.',
        'Spots may also occur on fruit.',
      ],
      management: [
        'Remove affected leaves where practical after confirmation.',
        'Avoid handling plants while wet and limit splashing water.',
      ],
      prevention: [
        'Use clean seed or symptom-free transplants from reliable suppliers.',
        'Rotate away from susceptible nightshade crops and use drip or base irrigation.',
      ],
    ),
    'si': DiseaseText(
      crop: 'බෙල් පෙපර් (මිහිරි මිරිස්)',
      name: 'බැක්ටීරියා පත්‍ර ලප',
      symptoms: [
        'කුඩා අඳුරු පත්‍ර තුවාල පෙනෙන අතර සමහරවිට වටා කහ පැහැ ප්‍රදේශයක් ඇත.',
        'ගෙඩිවලද ලප ඇති විය හැක.',
      ],
      management: [
        'තහවුරු කිරීමෙන් පසුව ප්‍රායෝගිකව කළ හැකි විට බලපෑ පත්‍ර ඉවත් කරන්න.',
        'ශාක තෙත්ව තිබියදී අතපත ගෑමෙන් වළකින්න. ජලය විසිරීම සීමා කරන්න.',
      ],
      prevention: [
        'විශ්වාසදායක සැපයුම්කරුවන්ගෙන් පිරිසිදු බීජ හෝ ලක්ෂණ නොමැති පැළ ලබාගන්න.',
        'රෝගයට ගොදුරු විය හැකි සොලනේසි කුලයේ බෝගවලින් බැහැරව බෝග මාරුව සිදු කර බිංදු ජල සම්පාදනය හෝ ශාක පාදයට ජලය යොදන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'குடைமிளகாய்',
      name: 'பாக்டீரியா இலைப்புள்ளி',
      symptoms: [
        'சிறிய கருமையான இலைப் புண்கள், சில நேரங்களில் சுற்றிலும் மஞ்சள் பகுதியுடன் தோன்றும்.',
        'பழங்களிலும் புள்ளிகள் தோன்றலாம்.',
      ],
      management: [
        'நோய் உறுதிப்படுத்தப்பட்ட பின் நடைமுறைக்கு ஏற்ப பாதிக்கப்பட்ட இலைகளை அகற்றவும்.',
        'தாவரங்கள் ஈரமாக இருக்கும்போது கையாள வேண்டாம்; நீர் தெறிப்பைக் குறைக்கவும்.',
      ],
      prevention: [
        'நம்பகமான வழங்குநர்களிடமிருந்து சுத்தமான விதை அல்லது அறிகுறியற்ற நாற்றுகளைப் பெறவும்.',
        'நோய்க்கு ஆளாகும் சொலனேசி குடும்பப் பயிர்களைத் தவிர்த்துப் பயிர்ச் சுழற்சி செய்து சொட்டுநீர்ப் பாசனம் அல்லது அடிப்பகுதி நீர்ப்பாசனம் பயன்படுத்தவும்.',
      ],
    ),
  },
  'Pepper,_bell___healthy': {
    'en': DiseaseText(
      crop: 'Bell pepper',
      name: 'Healthy (model classification)',
      symptoms: [
        'No supported disease or pest was selected as the top prediction; this does not establish that the plant is healthy.',
      ],
      management: [
        'Do not initiate disease treatment solely because of this result.',
        'Inspect additional leaves, stems and fruit if symptoms are present; obtain expert advice if symptoms persist.',
      ],
      prevention: [
        'Monitor plants regularly.',
        'Use suitable clean planting material and crop-appropriate irrigation, nutrition and spacing.',
      ],
    ),
    'si': DiseaseText(
      crop: 'බෙල් පෙපර් (මිහිරි මිරිස්)',
      name: 'නිරෝගී බවට AI අනාවැකිය',
      symptoms: [
        'ඉහළම අනාවැකිය ලෙස ආකෘතිය හඳුනාගන්නා රෝගයක් හෝ පළිබෝධයක් තෝරා නැත. එයින් ශාකය නිරෝගී බව තහවුරු නොවේ.',
      ],
      management: [
        'මෙම ප්‍රතිඵලය පමණක් පදනම් කරගෙන රෝග සඳහා ප්‍රතිකාර ආරම්භ නොකරන්න.',
        'ලක්ෂණ තිබේ නම් තවත් පත්‍ර, කඳන් හා ගෙඩි පරීක්ෂා කරන්න. ලක්ෂණ දිගටම පවතී නම් විශේෂඥ උපදෙස් ගන්න.',
      ],
      prevention: [
        'ශාක නිතිපතා නිරීක්ෂණය කරන්න.',
        'සුදුසු පිරිසිදු රෝපණ ද්‍රව්‍ය භාවිත කර බෝගයට ගැළපෙන ජලය, පෝෂණය හා පරතරය පවත්වා ගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'குடைமிளகாய்',
      name: 'ஆரோக்கியமானதாக AI கணிப்பு',
      symptoms: [
        'முதன்மைக் கணிப்பாக மாதிரி ஆதரிக்கும் நோய் அல்லது பூச்சி எதுவும் தேர்ந்தெடுக்கப்படவில்லை. இது தாவரம் ஆரோக்கியமானது என்பதை உறுதிப்படுத்தாது.',
      ],
      management: [
        'இந்த முடிவை மட்டும் அடிப்படையாகக் கொண்டு நோய்க்கான சிகிச்சையைத் தொடங்க வேண்டாம்.',
        'அறிகுறிகள் இருந்தால் மேலும் இலைகள், தண்டுகள், பழங்களைப் பரிசோதிக்கவும். அறிகுறிகள் தொடர்ந்தால் நிபுணர் ஆலோசனை பெறவும்.',
      ],
      prevention: [
        'தாவரங்களைத் தொடர்ந்து கண்காணிக்கவும்.',
        'பொருத்தமான சுத்தமான நடவுப் பொருட்களையும் பயிருக்கு ஏற்ற நீர்ப்பாசனம், ஊட்டச்சத்து, இடைவெளியையும் பயன்படுத்தவும்.',
      ],
    ),
  },
  'Potato___Early_blight': {
    'en': DiseaseText(
      crop: 'Potato',
      name: 'Early blight',
      symptoms: [
        'Brown spots with concentric rings, often starting on older leaves.',
        'Yellowing may accompany the lesions.',
      ],
      management: [
        'Remove affected foliage when appropriate and keep it out of the production area.',
        'Reduce soil splash and keep foliage dry during irrigation.',
      ],
      prevention: [
        'Rotate with non-host crops and use resistant varieties where available.',
        'Use suitable mulch and water at the base.',
      ],
    ),
    'si': DiseaseText(
      crop: 'අර්තාපල්',
      name: 'මුල් අංගමාරය',
      symptoms: [
        'විශේෂයෙන් පැරණි පත්‍රවලින් ආරම්භ වන එකම මධ්‍යයක් වටා වළලු සහිත දුඹුරු පැහැ ලප ඇති වේ.',
        'ලප අවට පත්‍ර කහ විය හැක.',
      ],
      management: [
        'සුදුසු අවස්ථාවල බලපෑමට ලක් වූ පත්‍ර කොටස් ඉවත් කර වගා බිමෙන් පිටත තබන්න.',
        'පස් විසිරීම අඩු කර ජලය සපයන විට පත්‍ර වියළිව තබාගන්න.',
      ],
      prevention: [
        'ධාරක නොවන බෝග සමඟ බෝග මාරුව සිදු කර ලබාගත හැකි විට ප්‍රතිරෝධී ප්‍රභේද භාවිත කරන්න.',
        'සුදුසු පස ආවරණයක් යොදා ශාක පාදයට ජලය සපයන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'உருளைக்கிழங்கு',
      name: 'ஆரம்ப இலைக் கருகல்',
      symptoms: [
        'பழைய இலைகளில் பெரும்பாலும் தொடங்கும் ஒரே மையத்தைச் சுற்றிய வளையங்களுடன் பழுப்பு நிறப் புள்ளிகள் தோன்றும்.',
        'புண்களுடன் இலை மஞ்சளாதலும் ஏற்படலாம்.',
      ],
      management: [
        'பொருத்தமான நேரத்தில் பாதிக்கப்பட்ட இலைப்பகுதிகளை அகற்றிச் சாகுபடிப் பகுதிக்கு வெளியே வைக்கவும்.',
        'மண் தெறிப்பைக் குறைத்து நீர்ப்பாசனத்தின்போது இலைகளை உலர்வாக வைத்திருக்கவும்.',
      ],
      prevention: [
        'நோய்க்காரணிக்கு ஓம்புயிராகாத பயிர்களுடன் பயிர்ச் சுழற்சி செய்து கிடைக்கும்போது நோய் எதிர்ப்புள்ள வகைகளைப் பயன்படுத்தவும்.',
        'பொருத்தமான நிலப்போர்வையைப் பயன்படுத்தி செடியின் அடிப்பகுதியில் நீர் ஊற்றவும்.',
      ],
    ),
  },
  'Potato___Late_blight': {
    'en': DiseaseText(
      crop: 'Potato',
      name: 'Late blight',
      symptoms: [
        'Irregular water-soaked or dark leaf lesions that can expand rapidly.',
        'In humid conditions, pale growth may be visible at lesion margins or on the underside.',
      ],
      management: [
        'Seek prompt confirmation because late blight can spread rapidly to nearby crops.',
        'Limit handling and movement of suspect plant material; ask an adviser how to dispose of confirmed infected plants.',
      ],
      prevention: [
        'Use certified potato seed or healthy tomato transplants, as appropriate.',
        'Choose resistant varieties where suitable and monitor during cool wet conditions.',
      ],
    ),
    'si': DiseaseText(
      crop: 'අර්තාපල්',
      name: 'පසු අංගමාරය',
      symptoms: [
        'වේගයෙන් විශාල විය හැකි අක්‍රමවත් ජලයෙන් තෙත් වූ සේ පෙනෙන හෝ අඳුරු පත්‍ර තුවාල ඇති වේ.',
        'අධික ආර්ද්‍රතාව ඇති විට තුවාල දාරවල හෝ යටි පැත්තේ ලා පැහැති වර්ධනයක් පෙනිය හැක.',
      ],
      management: [
        'පසු අංගමාරය ආසන්න බෝගවලට වේගයෙන් පැතිරිය හැකි බැවින් කඩිනමින් තහවුරු කරගන්න.',
        'සැක සහිත ශාක ද්‍රව්‍ය අතපත ගෑම හා ගෙනයාම සීමා කරන්න. තහවුරු කළ ආසාදිත ශාක බැහැර කළ යුතු ආකාරය උපදේශකයෙකුගෙන් විමසන්න.',
      ],
      prevention: [
        'අදාළ පරිදි සහතික කළ බීජ අර්තාපල් හෝ නිරෝගී තක්කාලි පැළ භාවිත කරන්න.',
        'සුදුසු විට ප්‍රතිරෝධී ප්‍රභේද තෝරා සිසිල් තෙත් තත්ත්වවලදී නිරීක්ෂණය කරන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'உருளைக்கிழங்கு',
      name: 'பிந்திய இலைக் கருகல்',
      symptoms: [
        'விரைவாக விரிவடையக்கூடிய ஒழுங்கற்ற நீர் ஊறிய தோற்றமுள்ள அல்லது கருமையான இலைப் புண்கள் தோன்றும்.',
        'ஈரப்பதமான நிலையில் புண்களின் விளிம்பில் அல்லது இலையின் அடிப்புறத்தில் வெளிர் நிற வளர்ச்சி காணப்படலாம்.',
      ],
      management: [
        'பிந்திய இலைக் கருகல் அருகிலுள்ள பயிர்களுக்கு வேகமாகப் பரவலாம் என்பதால் உடனடியாக உறுதிப்படுத்தவும்.',
        'சந்தேகமான தாவரப் பொருட்களைக் கையாளுதல் மற்றும் இடமாற்றுவதைக் குறைக்கவும்; உறுதிப்படுத்தப்பட்ட தொற்றுற்ற தாவரங்களை அகற்றுவது குறித்து ஆலோசகரிடம் கேட்கவும்.',
      ],
      prevention: [
        'பொருத்தமாகச் சான்றளிக்கப்பட்ட விதை உருளைக்கிழங்கு அல்லது ஆரோக்கியமான தக்காளி நாற்றுகளைப் பயன்படுத்தவும்.',
        'பொருத்தமான இடங்களில் நோய் எதிர்ப்புள்ள வகைகளைத் தேர்ந்தெடுத்துக் குளிர்ந்த ஈரமான நிலையில் கண்காணிக்கவும்.',
      ],
    ),
  },
  'Potato___healthy': {
    'en': DiseaseText(
      crop: 'Potato',
      name: 'Healthy (model classification)',
      symptoms: [
        'No supported disease or pest was selected as the top prediction; this does not establish that the plant is healthy.',
      ],
      management: [
        'Do not initiate disease treatment solely because of this result.',
        'Inspect additional leaves, stems and fruit if symptoms are present; obtain expert advice if symptoms persist.',
      ],
      prevention: [
        'Monitor plants regularly.',
        'Use suitable clean planting material and crop-appropriate irrigation, nutrition and spacing.',
      ],
    ),
    'si': DiseaseText(
      crop: 'අර්තාපල්',
      name: 'නිරෝගී බවට AI අනාවැකිය',
      symptoms: [
        'ඉහළම අනාවැකිය ලෙස ආකෘතිය හඳුනාගන්නා රෝගයක් හෝ පළිබෝධයක් තෝරා නැත. එයින් ශාකය නිරෝගී බව තහවුරු නොවේ.',
      ],
      management: [
        'මෙම ප්‍රතිඵලය පමණක් පදනම් කරගෙන රෝග සඳහා ප්‍රතිකාර ආරම්භ නොකරන්න.',
        'ලක්ෂණ තිබේ නම් තවත් පත්‍ර, කඳන් හා ගෙඩි පරීක්ෂා කරන්න. ලක්ෂණ දිගටම පවතී නම් විශේෂඥ උපදෙස් ගන්න.',
      ],
      prevention: [
        'ශාක නිතිපතා නිරීක්ෂණය කරන්න.',
        'සුදුසු පිරිසිදු රෝපණ ද්‍රව්‍ය භාවිත කර බෝගයට ගැළපෙන ජලය, පෝෂණය හා පරතරය පවත්වා ගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'உருளைக்கிழங்கு',
      name: 'ஆரோக்கியமானதாக AI கணிப்பு',
      symptoms: [
        'முதன்மைக் கணிப்பாக மாதிரி ஆதரிக்கும் நோய் அல்லது பூச்சி எதுவும் தேர்ந்தெடுக்கப்படவில்லை. இது தாவரம் ஆரோக்கியமானது என்பதை உறுதிப்படுத்தாது.',
      ],
      management: [
        'இந்த முடிவை மட்டும் அடிப்படையாகக் கொண்டு நோய்க்கான சிகிச்சையைத் தொடங்க வேண்டாம்.',
        'அறிகுறிகள் இருந்தால் மேலும் இலைகள், தண்டுகள், பழங்களைப் பரிசோதிக்கவும். அறிகுறிகள் தொடர்ந்தால் நிபுணர் ஆலோசனை பெறவும்.',
      ],
      prevention: [
        'தாவரங்களைத் தொடர்ந்து கண்காணிக்கவும்.',
        'பொருத்தமான சுத்தமான நடவுப் பொருட்களையும் பயிருக்கு ஏற்ற நீர்ப்பாசனம், ஊட்டச்சத்து, இடைவெளியையும் பயன்படுத்தவும்.',
      ],
    ),
  },
  'Raspberry___healthy': {
    'en': DiseaseText(
      crop: 'Raspberry',
      name: 'Healthy (model classification)',
      symptoms: [
        'No supported disease or pest was selected as the top prediction; this does not establish that the plant is healthy.',
      ],
      management: [
        'Do not initiate disease treatment solely because of this result.',
        'Inspect additional leaves, stems and fruit if symptoms are present; obtain expert advice if symptoms persist.',
      ],
      prevention: [
        'Monitor plants regularly.',
        'Use suitable clean planting material and crop-appropriate irrigation, nutrition and spacing.',
      ],
    ),
    'si': DiseaseText(
      crop: 'රාස්ප්බෙරි',
      name: 'නිරෝගී බවට AI අනාවැකිය',
      symptoms: [
        'ඉහළම අනාවැකිය ලෙස ආකෘතිය හඳුනාගන්නා රෝගයක් හෝ පළිබෝධයක් තෝරා නැත. එයින් ශාකය නිරෝගී බව තහවුරු නොවේ.',
      ],
      management: [
        'මෙම ප්‍රතිඵලය පමණක් පදනම් කරගෙන රෝග සඳහා ප්‍රතිකාර ආරම්භ නොකරන්න.',
        'ලක්ෂණ තිබේ නම් තවත් පත්‍ර, කඳන් හා ගෙඩි පරීක්ෂා කරන්න. ලක්ෂණ දිගටම පවතී නම් විශේෂඥ උපදෙස් ගන්න.',
      ],
      prevention: [
        'ශාක නිතිපතා නිරීක්ෂණය කරන්න.',
        'සුදුසු පිරිසිදු රෝපණ ද්‍රව්‍ය භාවිත කර බෝගයට ගැළපෙන ජලය, පෝෂණය හා පරතරය පවත්වා ගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'ராஸ்பெர்ரி',
      name: 'ஆரோக்கியமானதாக AI கணிப்பு',
      symptoms: [
        'முதன்மைக் கணிப்பாக மாதிரி ஆதரிக்கும் நோய் அல்லது பூச்சி எதுவும் தேர்ந்தெடுக்கப்படவில்லை. இது தாவரம் ஆரோக்கியமானது என்பதை உறுதிப்படுத்தாது.',
      ],
      management: [
        'இந்த முடிவை மட்டும் அடிப்படையாகக் கொண்டு நோய்க்கான சிகிச்சையைத் தொடங்க வேண்டாம்.',
        'அறிகுறிகள் இருந்தால் மேலும் இலைகள், தண்டுகள், பழங்களைப் பரிசோதிக்கவும். அறிகுறிகள் தொடர்ந்தால் நிபுணர் ஆலோசனை பெறவும்.',
      ],
      prevention: [
        'தாவரங்களைத் தொடர்ந்து கண்காணிக்கவும்.',
        'பொருத்தமான சுத்தமான நடவுப் பொருட்களையும் பயிருக்கு ஏற்ற நீர்ப்பாசனம், ஊட்டச்சத்து, இடைவெளியையும் பயன்படுத்தவும்.',
      ],
    ),
  },
  'Soybean___healthy': {
    'en': DiseaseText(
      crop: 'Soybean',
      name: 'Healthy (model classification)',
      symptoms: [
        'No supported disease or pest was selected as the top prediction; this does not establish that the plant is healthy.',
      ],
      management: [
        'Do not initiate disease treatment solely because of this result.',
        'Inspect additional leaves, stems and fruit if symptoms are present; obtain expert advice if symptoms persist.',
      ],
      prevention: [
        'Monitor plants regularly.',
        'Use suitable clean planting material and crop-appropriate irrigation, nutrition and spacing.',
      ],
    ),
    'si': DiseaseText(
      crop: 'සෝයා බෝංචි',
      name: 'නිරෝගී බවට AI අනාවැකිය',
      symptoms: [
        'ඉහළම අනාවැකිය ලෙස ආකෘතිය හඳුනාගන්නා රෝගයක් හෝ පළිබෝධයක් තෝරා නැත. එයින් ශාකය නිරෝගී බව තහවුරු නොවේ.',
      ],
      management: [
        'මෙම ප්‍රතිඵලය පමණක් පදනම් කරගෙන රෝග සඳහා ප්‍රතිකාර ආරම්භ නොකරන්න.',
        'ලක්ෂණ තිබේ නම් තවත් පත්‍ර, කඳන් හා ගෙඩි පරීක්ෂා කරන්න. ලක්ෂණ දිගටම පවතී නම් විශේෂඥ උපදෙස් ගන්න.',
      ],
      prevention: [
        'ශාක නිතිපතා නිරීක්ෂණය කරන්න.',
        'සුදුසු පිරිසිදු රෝපණ ද්‍රව්‍ය භාවිත කර බෝගයට ගැළපෙන ජලය, පෝෂණය හා පරතරය පවත්වා ගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'சோயா அவரை',
      name: 'ஆரோக்கியமானதாக AI கணிப்பு',
      symptoms: [
        'முதன்மைக் கணிப்பாக மாதிரி ஆதரிக்கும் நோய் அல்லது பூச்சி எதுவும் தேர்ந்தெடுக்கப்படவில்லை. இது தாவரம் ஆரோக்கியமானது என்பதை உறுதிப்படுத்தாது.',
      ],
      management: [
        'இந்த முடிவை மட்டும் அடிப்படையாகக் கொண்டு நோய்க்கான சிகிச்சையைத் தொடங்க வேண்டாம்.',
        'அறிகுறிகள் இருந்தால் மேலும் இலைகள், தண்டுகள், பழங்களைப் பரிசோதிக்கவும். அறிகுறிகள் தொடர்ந்தால் நிபுணர் ஆலோசனை பெறவும்.',
      ],
      prevention: [
        'தாவரங்களைத் தொடர்ந்து கண்காணிக்கவும்.',
        'பொருத்தமான சுத்தமான நடவுப் பொருட்களையும் பயிருக்கு ஏற்ற நீர்ப்பாசனம், ஊட்டச்சத்து, இடைவெளியையும் பயன்படுத்தவும்.',
      ],
    ),
  },
  'Squash___Powdery_mildew': {
    'en': DiseaseText(
      crop: 'Squash',
      name: 'Powdery mildew',
      symptoms: [
        'White, dusty patches on foliage that expand and merge.',
        'Older leaves may yellow and die.',
      ],
      management: [
        'Monitor affected leaves and extent of infection.',
        'Improve airflow around vines by managing crowding and weeds.',
      ],
      prevention: [
        'Select mildew-resistant varieties.',
        'Provide adequate spacing and avoid unnecessary fertilizer.',
      ],
    ),
    'si': DiseaseText(
      crop: 'ස්කොෂ්',
      name: 'පිටිපුස් රෝගය',
      symptoms: [
        'පත්‍රවල සුදු දූවිලි වැනි පැල්ලම් විශාල වී එකට එක් වේ.',
        'පැරණි පත්‍ර කහ වී මිය යා හැක.',
      ],
      management: [
        'බලපෑ පත්‍ර හා ආසාදනයේ පැතිරීම නිරීක්ෂණය කරන්න.',
        'අධික ඝනත්වය හා වල් පැළ පාලනය කර වැල් වටා වාතාශ්‍රය වැඩි කරන්න.',
      ],
      prevention: [
        'පිටිපුස් රෝගයට ප්‍රතිරෝධී ප්‍රභේද තෝරන්න.',
        'ප්‍රමාණවත් පරතරය ලබා දී අනවශ්‍ය පොහොර යෙදීමෙන් වළකින්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'ஸ்குவாஷ்',
      name: 'சாம்பல் நோய்',
      symptoms: [
        'இலைகளில் வெள்ளைத் தூள் போன்ற திட்டுகள் விரிவடைந்து ஒன்றுசேரும்.',
        'பழைய இலைகள் மஞ்சளாகி இறக்கலாம்.',
      ],
      management: [
        'பாதிக்கப்பட்ட இலைகளையும் தொற்றின் பரவலையும் கண்காணிக்கவும்.',
        'அடர்த்தியையும் களைகளையும் கட்டுப்படுத்திக் கொடிகளைச் சுற்றிய காற்றோட்டத்தை அதிகரிக்கவும்.',
      ],
      prevention: [
        'சாம்பல் நோய் எதிர்ப்புள்ள வகைகளைத் தேர்ந்தெடுக்கவும்.',
        'போதுமான இடைவெளி வழங்கி தேவையற்ற உரமிடுதலைத் தவிர்க்கவும்.',
      ],
    ),
  },
  'Strawberry___Leaf_scorch': {
    'en': DiseaseText(
      crop: 'Strawberry',
      name: 'Leaf scorch',
      symptoms: [
        'Purple to brown leaf spots that may merge.',
        'Leaf margins can dry, curl and look scorched.',
      ],
      management: [
        'Reduce prolonged leaf wetness and remove infected foliage or residues at suitable times.',
        'Assess disease severity before deciding on additional control.',
      ],
      prevention: [
        'Choose clean plants and resistant cultivars where available.',
        'Allow air circulation and favor drip irrigation.',
      ],
    ),
    'si': DiseaseText(
      crop: 'ස්ට්‍රෝබෙරි',
      name: 'පත්‍ර දැවීමේ රෝගය',
      symptoms: [
        'දම් සිට දුඹුරු පැහැය දක්වා වූ පත්‍ර ලප එකට එක් විය හැක.',
        'පත්‍ර දාර වියළී, රැළි ගැසී දැවුණු සේ පෙනිය හැක.',
      ],
      management: [
        'පත්‍ර දිගු කාලයක් තෙත් වීම අඩු කර ආසාදිත පත්‍ර හෝ අවශේෂ සුදුසු කාලවලදී ඉවත් කරන්න.',
        'අමතර පාලන ක්‍රියාමාර්ග තීරණය කිරීමට පෙර රෝගයේ තීව්‍රතාව තක්සේරු කරන්න.',
      ],
      prevention: [
        'පිරිසිදු පැළ හා ලබාගත හැකි විට ප්‍රතිරෝධී ප්‍රභේද තෝරන්න.',
        'වාතාශ්‍රයට ඉඩ සලසා බිංදු ජල සම්පාදනයට ප්‍රමුඛතාව දෙන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'ஸ்ட்ராபெர்ரி',
      name: 'இலைத் தீய்வு நோய்',
      symptoms: [
        'ஊதா முதல் பழுப்பு நிற இலைப்புள்ளிகள் ஒன்றாக இணையலாம்.',
        'இலை விளிம்புகள் காய்ந்து சுருண்டு தீய்ந்த தோற்றம் பெறலாம்.',
      ],
      management: [
        'இலைகள் நீண்ட நேரம் ஈரமாக இருப்பதைக் குறைத்து பொருத்தமான நேரத்தில் தொற்றுற்ற இலைகள் அல்லது எச்சங்களை அகற்றவும்.',
        'கூடுதல் கட்டுப்பாட்டைத் தீர்மானிப்பதற்கு முன் நோயின் தீவிரத்தை மதிப்பிடவும்.',
      ],
      prevention: [
        'சுத்தமான நாற்றுகளையும் கிடைக்கும்போது எதிர்ப்புத் திறனுள்ள வகைகளையும் தேர்ந்தெடுக்கவும்.',
        'காற்றோட்டத்தை அனுமதித்து சொட்டுநீர்ப் பாசனத்தை விரும்பிப் பயன்படுத்தவும்.',
      ],
    ),
  },
  'Strawberry___healthy': {
    'en': DiseaseText(
      crop: 'Strawberry',
      name: 'Healthy (model classification)',
      symptoms: [
        'No supported disease or pest was selected as the top prediction; this does not establish that the plant is healthy.',
      ],
      management: [
        'Do not initiate disease treatment solely because of this result.',
        'Inspect additional leaves, stems and fruit if symptoms are present; obtain expert advice if symptoms persist.',
      ],
      prevention: [
        'Monitor plants regularly.',
        'Use suitable clean planting material and crop-appropriate irrigation, nutrition and spacing.',
      ],
    ),
    'si': DiseaseText(
      crop: 'ස්ට්‍රෝබෙරි',
      name: 'නිරෝගී බවට AI අනාවැකිය',
      symptoms: [
        'ඉහළම අනාවැකිය ලෙස ආකෘතිය හඳුනාගන්නා රෝගයක් හෝ පළිබෝධයක් තෝරා නැත. එයින් ශාකය නිරෝගී බව තහවුරු නොවේ.',
      ],
      management: [
        'මෙම ප්‍රතිඵලය පමණක් පදනම් කරගෙන රෝග සඳහා ප්‍රතිකාර ආරම්භ නොකරන්න.',
        'ලක්ෂණ තිබේ නම් තවත් පත්‍ර, කඳන් හා ගෙඩි පරීක්ෂා කරන්න. ලක්ෂණ දිගටම පවතී නම් විශේෂඥ උපදෙස් ගන්න.',
      ],
      prevention: [
        'ශාක නිතිපතා නිරීක්ෂණය කරන්න.',
        'සුදුසු පිරිසිදු රෝපණ ද්‍රව්‍ය භාවිත කර බෝගයට ගැළපෙන ජලය, පෝෂණය හා පරතරය පවත්වා ගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'ஸ்ட்ராபெர்ரி',
      name: 'ஆரோக்கியமானதாக AI கணிப்பு',
      symptoms: [
        'முதன்மைக் கணிப்பாக மாதிரி ஆதரிக்கும் நோய் அல்லது பூச்சி எதுவும் தேர்ந்தெடுக்கப்படவில்லை. இது தாவரம் ஆரோக்கியமானது என்பதை உறுதிப்படுத்தாது.',
      ],
      management: [
        'இந்த முடிவை மட்டும் அடிப்படையாகக் கொண்டு நோய்க்கான சிகிச்சையைத் தொடங்க வேண்டாம்.',
        'அறிகுறிகள் இருந்தால் மேலும் இலைகள், தண்டுகள், பழங்களைப் பரிசோதிக்கவும். அறிகுறிகள் தொடர்ந்தால் நிபுணர் ஆலோசனை பெறவும்.',
      ],
      prevention: [
        'தாவரங்களைத் தொடர்ந்து கண்காணிக்கவும்.',
        'பொருத்தமான சுத்தமான நடவுப் பொருட்களையும் பயிருக்கு ஏற்ற நீர்ப்பாசனம், ஊட்டச்சத்து, இடைவெளியையும் பயன்படுத்தவும்.',
      ],
    ),
  },
  'Tomato___Bacterial_spot': {
    'en': DiseaseText(
      crop: 'Tomato',
      name: 'Bacterial spot',
      symptoms: [
        'Small dark leaf lesions, sometimes with a surrounding yellow area.',
        'Spots may also occur on fruit.',
      ],
      management: [
        'Remove affected leaves where practical after confirmation.',
        'Avoid handling plants while wet and limit splashing water.',
      ],
      prevention: [
        'Use clean seed or symptom-free transplants from reliable suppliers.',
        'Rotate away from susceptible nightshade crops and use drip or base irrigation.',
      ],
    ),
    'si': DiseaseText(
      crop: 'තක්කාලි',
      name: 'බැක්ටීරියා පත්‍ර ලප',
      symptoms: [
        'කුඩා අඳුරු පත්‍ර තුවාල පෙනෙන අතර සමහරවිට වටා කහ පැහැ ප්‍රදේශයක් ඇත.',
        'ගෙඩිවලද ලප ඇති විය හැක.',
      ],
      management: [
        'තහවුරු කිරීමෙන් පසුව ප්‍රායෝගිකව කළ හැකි විට බලපෑ පත්‍ර ඉවත් කරන්න.',
        'ශාක තෙත්ව තිබියදී අතපත ගෑමෙන් වළකින්න. ජලය විසිරීම සීමා කරන්න.',
      ],
      prevention: [
        'විශ්වාසදායක සැපයුම්කරුවන්ගෙන් පිරිසිදු බීජ හෝ ලක්ෂණ නොමැති පැළ ලබාගන්න.',
        'රෝගයට ගොදුරු විය හැකි සොලනේසි කුලයේ බෝගවලින් බැහැරව බෝග මාරුව සිදු කර බිංදු ජල සම්පාදනය හෝ ශාක පාදයට ජලය යොදන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'தக்காளி',
      name: 'பாக்டீரியா இலைப்புள்ளி',
      symptoms: [
        'சிறிய கருமையான இலைப் புண்கள், சில நேரங்களில் சுற்றிலும் மஞ்சள் பகுதியுடன் தோன்றும்.',
        'பழங்களிலும் புள்ளிகள் தோன்றலாம்.',
      ],
      management: [
        'நோய் உறுதிப்படுத்தப்பட்ட பின் நடைமுறைக்கு ஏற்ப பாதிக்கப்பட்ட இலைகளை அகற்றவும்.',
        'தாவரங்கள் ஈரமாக இருக்கும்போது கையாள வேண்டாம்; நீர் தெறிப்பைக் குறைக்கவும்.',
      ],
      prevention: [
        'நம்பகமான வழங்குநர்களிடமிருந்து சுத்தமான விதை அல்லது அறிகுறியற்ற நாற்றுகளைப் பெறவும்.',
        'நோய்க்கு ஆளாகும் சொலனேசி குடும்பப் பயிர்களைத் தவிர்த்துப் பயிர்ச் சுழற்சி செய்து சொட்டுநீர்ப் பாசனம் அல்லது அடிப்பகுதி நீர்ப்பாசனம் பயன்படுத்தவும்.',
      ],
    ),
  },
  'Tomato___Early_blight': {
    'en': DiseaseText(
      crop: 'Tomato',
      name: 'Early blight',
      symptoms: [
        'Brown spots with concentric rings, often starting on older leaves.',
        'Yellowing may accompany the lesions.',
      ],
      management: [
        'Remove affected foliage when appropriate and keep it out of the production area.',
        'Reduce soil splash and keep foliage dry during irrigation.',
      ],
      prevention: [
        'Rotate with non-host crops and use resistant varieties where available.',
        'Use suitable mulch and water at the base.',
      ],
    ),
    'si': DiseaseText(
      crop: 'තක්කාලි',
      name: 'මුල් අංගමාරය',
      symptoms: [
        'විශේෂයෙන් පැරණි පත්‍රවලින් ආරම්භ වන එකම මධ්‍යයක් වටා වළලු සහිත දුඹුරු පැහැ ලප ඇති වේ.',
        'ලප අවට පත්‍ර කහ විය හැක.',
      ],
      management: [
        'සුදුසු අවස්ථාවල බලපෑමට ලක් වූ පත්‍ර කොටස් ඉවත් කර වගා බිමෙන් පිටත තබන්න.',
        'පස් විසිරීම අඩු කර ජලය සපයන විට පත්‍ර වියළිව තබාගන්න.',
      ],
      prevention: [
        'ධාරක නොවන බෝග සමඟ බෝග මාරුව සිදු කර ලබාගත හැකි විට ප්‍රතිරෝධී ප්‍රභේද භාවිත කරන්න.',
        'සුදුසු පස ආවරණයක් යොදා ශාක පාදයට ජලය සපයන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'தக்காளி',
      name: 'ஆரம்ப இலைக் கருகல்',
      symptoms: [
        'பழைய இலைகளில் பெரும்பாலும் தொடங்கும் ஒரே மையத்தைச் சுற்றிய வளையங்களுடன் பழுப்பு நிறப் புள்ளிகள் தோன்றும்.',
        'புண்களுடன் இலை மஞ்சளாதலும் ஏற்படலாம்.',
      ],
      management: [
        'பொருத்தமான நேரத்தில் பாதிக்கப்பட்ட இலைப்பகுதிகளை அகற்றிச் சாகுபடிப் பகுதிக்கு வெளியே வைக்கவும்.',
        'மண் தெறிப்பைக் குறைத்து நீர்ப்பாசனத்தின்போது இலைகளை உலர்வாக வைத்திருக்கவும்.',
      ],
      prevention: [
        'நோய்க்காரணிக்கு ஓம்புயிராகாத பயிர்களுடன் பயிர்ச் சுழற்சி செய்து கிடைக்கும்போது நோய் எதிர்ப்புள்ள வகைகளைப் பயன்படுத்தவும்.',
        'பொருத்தமான நிலப்போர்வையைப் பயன்படுத்தி செடியின் அடிப்பகுதியில் நீர் ஊற்றவும்.',
      ],
    ),
  },
  'Tomato___Late_blight': {
    'en': DiseaseText(
      crop: 'Tomato',
      name: 'Late blight',
      symptoms: [
        'Irregular water-soaked or dark leaf lesions that can expand rapidly.',
        'In humid conditions, pale growth may be visible at lesion margins or on the underside.',
      ],
      management: [
        'Seek prompt confirmation because late blight can spread rapidly to nearby crops.',
        'Limit handling and movement of suspect plant material; ask an adviser how to dispose of confirmed infected plants.',
      ],
      prevention: [
        'Use certified potato seed or healthy tomato transplants, as appropriate.',
        'Choose resistant varieties where suitable and monitor during cool wet conditions.',
      ],
    ),
    'si': DiseaseText(
      crop: 'තක්කාලි',
      name: 'පසු අංගමාරය',
      symptoms: [
        'වේගයෙන් විශාල විය හැකි අක්‍රමවත් ජලයෙන් තෙත් වූ සේ පෙනෙන හෝ අඳුරු පත්‍ර තුවාල ඇති වේ.',
        'අධික ආර්ද්‍රතාව ඇති විට තුවාල දාරවල හෝ යටි පැත්තේ ලා පැහැති වර්ධනයක් පෙනිය හැක.',
      ],
      management: [
        'පසු අංගමාරය ආසන්න බෝගවලට වේගයෙන් පැතිරිය හැකි බැවින් කඩිනමින් තහවුරු කරගන්න.',
        'සැක සහිත ශාක ද්‍රව්‍ය අතපත ගෑම හා ගෙනයාම සීමා කරන්න. තහවුරු කළ ආසාදිත ශාක බැහැර කළ යුතු ආකාරය උපදේශකයෙකුගෙන් විමසන්න.',
      ],
      prevention: [
        'අදාළ පරිදි සහතික කළ බීජ අර්තාපල් හෝ නිරෝගී තක්කාලි පැළ භාවිත කරන්න.',
        'සුදුසු විට ප්‍රතිරෝධී ප්‍රභේද තෝරා සිසිල් තෙත් තත්ත්වවලදී නිරීක්ෂණය කරන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'தக்காளி',
      name: 'பிந்திய இலைக் கருகல்',
      symptoms: [
        'விரைவாக விரிவடையக்கூடிய ஒழுங்கற்ற நீர் ஊறிய தோற்றமுள்ள அல்லது கருமையான இலைப் புண்கள் தோன்றும்.',
        'ஈரப்பதமான நிலையில் புண்களின் விளிம்பில் அல்லது இலையின் அடிப்புறத்தில் வெளிர் நிற வளர்ச்சி காணப்படலாம்.',
      ],
      management: [
        'பிந்திய இலைக் கருகல் அருகிலுள்ள பயிர்களுக்கு வேகமாகப் பரவலாம் என்பதால் உடனடியாக உறுதிப்படுத்தவும்.',
        'சந்தேகமான தாவரப் பொருட்களைக் கையாளுதல் மற்றும் இடமாற்றுவதைக் குறைக்கவும்; உறுதிப்படுத்தப்பட்ட தொற்றுற்ற தாவரங்களை அகற்றுவது குறித்து ஆலோசகரிடம் கேட்கவும்.',
      ],
      prevention: [
        'பொருத்தமாகச் சான்றளிக்கப்பட்ட விதை உருளைக்கிழங்கு அல்லது ஆரோக்கியமான தக்காளி நாற்றுகளைப் பயன்படுத்தவும்.',
        'பொருத்தமான இடங்களில் நோய் எதிர்ப்புள்ள வகைகளைத் தேர்ந்தெடுத்துக் குளிர்ந்த ஈரமான நிலையில் கண்காணிக்கவும்.',
      ],
    ),
  },
  'Tomato___Leaf_Mold': {
    'en': DiseaseText(
      crop: 'Tomato',
      name: 'Leaf mold',
      symptoms: [
        'Pale yellow areas on upper leaf surfaces.',
        'Olive to brown velvety growth beneath corresponding spots.',
      ],
      management: [
        'Inspect leaf undersides and confirm the cause.',
        'Improve ventilation, reduce excessive humidity and avoid overhead irrigation.',
      ],
      prevention: [
        'Use suitable resistant varieties and healthy seed.',
        'Keep tools and growing structures clean and provide spacing.',
      ],
    ),
    'si': DiseaseText(
      crop: 'තක්කාලි',
      name: 'පත්‍ර පුස් රෝගය',
      symptoms: [
        'පත්‍ර උඩුපස ලා කහ පැහැ ප්‍රදේශ ඇති වේ.',
        'එම ලපවල යටිපස ඔලිව් කොළ සිට දුඹුරු පැහැය දක්වා වෙල්වට් වැනි වර්ධනයක් පෙනේ.',
      ],
      management: [
        'පත්‍ර යටිපස පරීක්ෂා කර හේතුව තහවුරු කරගන්න.',
        'වාතාශ්‍රය වැඩි කර අධික ආර්ද්‍රතාව අඩු කරන්න. ශාකයට උඩින් ජලය ඉසීමෙන් වළකින්න.',
      ],
      prevention: [
        'සුදුසු ප්‍රතිරෝධී ප්‍රභේද හා නිරෝගී බීජ භාවිත කරන්න.',
        'මෙවලම් හා වගා ව්‍යුහ පිරිසිදුව තබා ප්‍රමාණවත් පරතරය ලබා දෙන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'தக்காளி',
      name: 'இலைப் பூஞ்சை நோய்',
      symptoms: [
        'இலையின் மேற்புறத்தில் வெளிர் மஞ்சள் பகுதிகள் தோன்றும்.',
        'அந்தப் புள்ளிகளுக்குக் கீழே ஆலிவ் பச்சை முதல் பழுப்பு வரை மென்மயிர் போன்ற வளர்ச்சி காணப்படும்.',
      ],
      management: [
        'இலைகளின் அடிப்புறத்தைப் பரிசோதித்துக் காரணத்தை உறுதிப்படுத்தவும்.',
        'காற்றோட்டத்தை அதிகரித்து அதிக ஈரப்பதத்தைக் குறைக்கவும்; மேலிருந்து நீர் பாய்ச்சுவதைத் தவிர்க்கவும்.',
      ],
      prevention: [
        'பொருத்தமான எதிர்ப்புத் திறனுள்ள வகைகளையும் ஆரோக்கியமான விதைகளையும் பயன்படுத்தவும்.',
        'கருவிகள் மற்றும் வளர்ப்பு அமைப்புகளைச் சுத்தமாக வைத்துப் போதுமான இடைவெளி வழங்கவும்.',
      ],
    ),
  },
  'Tomato___Septoria_leaf_spot': {
    'en': DiseaseText(
      crop: 'Tomato',
      name: 'Septoria leaf spot',
      symptoms: [
        'Small rounded spots with lighter centers and dark borders.',
        'Tiny dark specks may appear within spots, often on lower leaves first.',
      ],
      management: [
        'Remove confirmed affected leaves and crop debris when appropriate.',
        'Reduce water splash onto leaves.',
      ],
      prevention: [
        'Rotate crops and avoid carrying over infected debris.',
        'Monitor lower foliage and keep leaves dry when watering.',
      ],
    ),
    'si': DiseaseText(
      crop: 'තක්කාලි',
      name: 'සෙප්ටෝරියා පත්‍ර ලප රෝගය',
      symptoms: [
        'ලා පැහැති මධ්‍ය සහ අඳුරු දාර සහිත කුඩා වටකුරු ලප පෙනේ.',
        'ලප තුළ කුඩා අඳුරු තිත් ඇති විය හැකි අතර බොහෝවිට මුලින් පහළ පත්‍රවල පෙනේ.',
      ],
      management: [
        'සුදුසු විට තහවුරු කළ ආසාදිත පත්‍ර හා බෝග අවශේෂ ඉවත් කරන්න.',
        'පත්‍ර මත ජලය විසිරීම අඩු කරන්න.',
      ],
      prevention: [
        'බෝග මාරුව සිදු කර ආසාදිත අවශේෂ ඉදිරි වගාවට පැවතීම වළක්වන්න.',
        'පහළ පත්‍ර නිරීක්ෂණය කර ජලය සපයන විට පත්‍ර වියළිව තබාගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'தக்காளி',
      name: 'செப்டோரியா இலைப்புள்ளி நோய்',
      symptoms: [
        'வெளிர் மையங்களுடனும் கருமையான விளிம்புகளுடனும் சிறிய வட்டப் புள்ளிகள் தோன்றும்.',
        'புள்ளிகளுக்குள் சிறிய கருந்திட்டுகள் தோன்றலாம்; பெரும்பாலும் கீழ் இலைகளில் முதலில் தோன்றும்.',
      ],
      management: [
        'பொருத்தமான நேரத்தில் உறுதிப்படுத்தப்பட்ட பாதிக்கப்பட்ட இலைகளையும் பயிர் எச்சங்களையும் அகற்றவும்.',
        'இலைகளில் நீர் தெறிப்பதைக் குறைக்கவும்.',
      ],
      prevention: [
        'பயிர்ச் சுழற்சி செய்து தொற்றுற்ற எச்சங்கள் அடுத்த பயிருக்குச் செல்வதைத் தவிர்க்கவும்.',
        'கீழ் இலைகளைக் கண்காணித்து நீர்ப்பாசனத்தின்போது இலைகளை உலர்வாக வைத்திருக்கவும்.',
      ],
    ),
  },
  'Tomato___Spider_mites Two-spotted_spider_mite': {
    'en': DiseaseText(
      crop: 'Tomato',
      name: 'Two-spotted spider mite',
      symptoms: [
        'Fine pale speckling, bronzing or yellowing of leaves.',
        'Inspect leaf undersides for mites and fine webbing.',
      ],
      management: [
        'Confirm mites using magnification.',
        'Address drought and dust stress, and conserve natural predators; discuss biological control with an adviser.',
      ],
      prevention: [
        'Maintain suitable irrigation and avoid excessive nitrogen.',
        'Avoid unnecessary broad-spectrum pesticide applications that disrupt natural enemies.',
      ],
    ),
    'si': DiseaseText(
      crop: 'තක්කාලි',
      name: 'ලප දෙකක් සහිත මකුළු මයිටා පළිබෝධය',
      symptoms: [
        'පත්‍ර මත ඉතා කුඩා ලා පැහැති තිත්, ලෝකඩ පැහැය හෝ කහ වීම පෙනිය හැක.',
        'මයිටාවන් හා සියුම් දැල් සඳහා පත්‍ර යටිපස පරීක්ෂා කරන්න.',
      ],
      management: [
        'විශාල කර පෙන්වන උපකරණයකින් මයිටාවන් සිටින බව තහවුරු කරගන්න.',
        'නියඟය හා දූවිලි නිසා ඇති පීඩනය අඩු කර ස්වාභාවික විලෝපිකයන් ආරක්ෂා කරන්න. ජෛව පාලනය ගැන උපදේශකයෙකුගෙන් විමසන්න.',
      ],
      prevention: [
        'සුදුසු ජල සම්පාදනය පවත්වා අධික නයිට්‍රජන් යෙදීමෙන් වළකින්න.',
        'ස්වාභාවික සතුරන්ට හානි කරන අනවශ්‍ය පුළුල් පරාසයේ පළිබෝධනාශක යෙදීමෙන් වළකින්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'தக்காளி',
      name: 'இருபுள்ளிச் சிலந்திப் பூச்சி',
      symptoms: [
        'இலைகளில் நுண்ணிய வெளிர் புள்ளிகள், வெண்கல நிறம் அல்லது மஞ்சளாதல் காணப்படலாம்.',
        'இலைகளின் அடிப்புறத்தில் சிறு சிலந்திப் பூச்சிகளையும் நுண் வலைகளையும் தேடவும்.',
      ],
      management: [
        'உருப்பெருக்கி மூலம் பூச்சிகளை உறுதிப்படுத்தவும்.',
        'வறட்சி மற்றும் தூசு அழுத்தத்தைக் குறைத்து இயற்கை இரைகொல்லிகளைப் பாதுகாக்கவும்; உயிரியல் கட்டுப்பாடு குறித்து ஆலோசகரிடம் கேட்கவும்.',
      ],
      prevention: [
        'பொருத்தமான நீர்ப்பாசனத்தைப் பேணி அதிக நைட்ரஜனைத் தவிர்க்கவும்.',
        'இயற்கை எதிரிகளைப் பாதிக்கும் தேவையற்ற பரந்த செயல்பாடுடைய பூச்சிக்கொல்லி பயன்பாட்டைத் தவிர்க்கவும்.',
      ],
    ),
  },
  'Tomato___Target_Spot': {
    'en': DiseaseText(
      crop: 'Tomato',
      name: 'Target spot',
      symptoms: [
        'Small brown lesions with pale centers and darker borders.',
        'Damage can start inside dense foliage; fruit lesions may become sunken.',
      ],
      management: [
        'Inspect interior foliage and confirm the cause because other tomato spots look similar.',
        'Reduce canopy crowding and avoid overhead watering.',
      ],
      prevention: [
        'Start with healthy seedlings and manage weed hosts.',
        'Rotate with appropriately selected non-host crops.',
      ],
    ),
    'si': DiseaseText(
      crop: 'තක්කාලි',
      name: 'ඉලක්ක හැඩැති පත්‍ර ලප',
      symptoms: [
        'ලා පැහැ මධ්‍ය සහ අඳුරු දාර සහිත කුඩා දුඹුරු තුවාල ඇති වේ.',
        'ඝන පත්‍ර වියන ඇතුළතින් හානි ආරම්භ විය හැකි අතර ගෙඩිවල තුවාල ගිලා බැසිය හැක.',
      ],
      management: [
        'අනෙකුත් තක්කාලි ලපද සමාන බැවින් ඇතුළත පත්‍ර පරීක්ෂා කර හේතුව තහවුරු කරන්න.',
        'අධික ඝන පත්‍ර වියන අඩු කර උඩින් ජලය ඉසීමෙන් වළකින්න.',
      ],
      prevention: [
        'නිරෝගී පැළවලින් ආරම්භ කර ධාරක වන වල් පැළ පාලනය කරන්න.',
        'සුදුසු ලෙස තෝරාගත් ධාරක නොවන බෝග සමඟ බෝග මාරුව සිදු කරන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'தக்காளி',
      name: 'இலக்கு வடிவ இலைப்புள்ளி',
      symptoms: [
        'வெளிர் மையங்களுடனும் இருண்ட விளிம்புகளுடனும் சிறிய பழுப்பு புண்கள் தோன்றும்.',
        'அடர்ந்த இலைகளின் உட்புறத்தில் சேதம் தொடங்கலாம்; பழப்புண்கள் குழிவடையலாம்.',
      ],
      management: [
        'மற்ற தக்காளிப் புள்ளிகளும் ஒரேபோல் தோன்றுவதால் உள் இலைப்பகுதிகளைப் பரிசோதித்துக் காரணத்தை உறுதிப்படுத்தவும்.',
        'இலை அடர்த்தியைக் குறைத்து மேலிருந்து நீர் பாய்ச்சுவதைத் தவிர்க்கவும்.',
      ],
      prevention: [
        'ஆரோக்கியமான நாற்றுகளுடன் தொடங்கி ஓம்புயிரான களைகளைக் கட்டுப்படுத்தவும்.',
        'பொருத்தமாகத் தேர்ந்தெடுக்கப்பட்ட ஓம்புயிரல்லாத பயிர்களுடன் பயிர்ச் சுழற்சி செய்யவும்.',
      ],
    ),
  },
  'Tomato___Tomato_Yellow_Leaf_Curl_Virus': {
    'en': DiseaseText(
      crop: 'Tomato',
      name: 'Tomato yellow leaf curl virus',
      symptoms: ['Leaves may curl upward and yellow; growth may be stunted.'],
      management: [
        'Inspect for whiteflies and seek diagnostic confirmation.',
        'Discuss removal of confirmed infected plants and integrated whitefly management; sprays do not cure a virus-infected plant.',
      ],
      prevention: [
        'Start with virus-free transplants and select tolerant varieties where suitable.',
        'Manage whitefly exposure and remove crop residues after harvest.',
      ],
    ),
    'si': DiseaseText(
      crop: 'තක්කාලි',
      name: 'තක්කාලි කහ පත්‍ර රැළි වෛරස් රෝගය',
      symptoms: [
        'පත්‍ර උඩට රැළි ගැසී කහ විය හැකි අතර ශාක වර්ධනය අඩාල විය හැක.',
      ],
      management: [
        'සුදු මැස්සන් සිටීදැයි පරීක්ෂා කර රෝග නිර්ණය තහවුරු කරගන්න.',
        'තහවුරු කළ ආසාදිත ශාක ඉවත් කිරීම හා ඒකාබද්ධ සුදු මැස්සා පාලනය සම්බන්ධයෙන් සාකච්ඡා කරන්න. දියර ඉසීමෙන් වෛරස් ආසාදිත ශාකයක් සුව කළ නොහැක.',
      ],
      prevention: [
        'වෛරස්වලින් තොර පැළවලින් ආරම්භ කර සුදුසු විට ඔරොත්තු දෙන ප්‍රභේද තෝරන්න.',
        'සුදු මැස්සන්ට නිරාවරණය වීම පාලනය කර අස්වැන්නෙන් පසු බෝග අවශේෂ ඉවත් කරන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'தக்காளி',
      name: 'தக்காளி மஞ்சள் இலைச்சுருள் வைரஸ்',
      symptoms: [
        'இலைகள் மேல்நோக்கிச் சுருண்டு மஞ்சளாகலாம்; வளர்ச்சி குன்றலாம்.',
      ],
      management: [
        'வெள்ளை ஈக்கள் உள்ளனவா எனப் பரிசோதித்து நோயறிதலை உறுதிப்படுத்தவும்.',
        'உறுதிப்படுத்தப்பட்ட தொற்றுற்ற தாவரங்களை அகற்றுதல் மற்றும் ஒருங்கிணைந்த வெள்ளை ஈ மேலாண்மை குறித்து ஆலோசிக்கவும்; தெளிப்புகள் வைரஸ் தொற்றுற்ற தாவரத்தைக் குணப்படுத்தாது.',
      ],
      prevention: [
        'வைரஸ் இல்லாத நாற்றுகளுடன் தொடங்கி பொருத்தமான இடங்களில் சகிப்புத்திறனுள்ள வகைகளைத் தேர்ந்தெடுக்கவும்.',
        'வெள்ளை ஈ தாக்கத்தைக் கட்டுப்படுத்தி அறுவடைக்குப் பின் பயிர் எச்சங்களை அகற்றவும்.',
      ],
    ),
  },
  'Tomato___Tomato_mosaic_virus': {
    'en': DiseaseText(
      crop: 'Tomato',
      name: 'Tomato mosaic virus',
      symptoms: [
        'Light and dark green mosaic coloring; leaves may become distorted.',
      ],
      management: [
        'Limit handling of suspect plants and avoid sharing contaminated tools.',
        'Seek confirmation and guidance on removing infected plants; pesticide treatment cannot cure virus infection.',
      ],
      prevention: [
        'Choose clean seed and suitable resistant cultivars.',
        'Practice strict tool, hand and equipment hygiene.',
      ],
    ),
    'si': DiseaseText(
      crop: 'තක්කාලි',
      name: 'තක්කාලි මොසෙයික් වෛරස් රෝගය',
      symptoms: [
        'ලා සහ තද කොළ පැහැති මොසෙයික් ආකාරයේ පැල්ලම් ඇති වන අතර පත්‍ර විකෘති විය හැක.',
      ],
      management: [
        'සැක සහිත ශාක අතපත ගෑම සීමා කර දූෂිත මෙවලම් හුවමාරු කිරීමෙන් වළකින්න.',
        'රෝගය තහවුරු කරගෙන ආසාදිත ශාක ඉවත් කිරීම පිළිබඳ උපදෙස් ගන්න. පළිබෝධනාශක යෙදීමෙන් වෛරස් ආසාදනය සුව කළ නොහැක.',
      ],
      prevention: [
        'පිරිසිදු බීජ හා සුදුසු ප්‍රතිරෝධී ප්‍රභේද තෝරන්න.',
        'මෙවලම්, අත් හා උපකරණ සම්බන්ධ දැඩි සනීපාරක්ෂක ක්‍රම අනුගමනය කරන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'தக்காளி',
      name: 'தக்காளி மொசைக் வைரஸ்',
      symptoms: [
        'வெளிர் மற்றும் அடர் பச்சை மொசைக் நிறத் திட்டுகள் தோன்றும்; இலைகள் வடிவம் மாறலாம்.',
      ],
      management: [
        'சந்தேகத்திற்குரிய தாவரங்களைக் கையாள்வதைக் குறைத்து மாசடைந்த கருவிகளைப் பகிர்வதைத் தவிர்க்கவும்.',
        'நோயை உறுதிப்படுத்தி தொற்றுற்ற தாவரங்களை அகற்றுவதற்கான வழிகாட்டல் பெறவும்; பூச்சிக்கொல்லி சிகிச்சையால் வைரஸ் தொற்றைக் குணப்படுத்த முடியாது.',
      ],
      prevention: [
        'சுத்தமான விதை மற்றும் பொருத்தமான எதிர்ப்புத் திறனுள்ள வகைகளைத் தேர்ந்தெடுக்கவும்.',
        'கருவிகள், கைகள், உபகரணங்களில் கடுமையான சுகாதார முறைகளைப் பின்பற்றவும்.',
      ],
    ),
  },
  'Tomato___healthy': {
    'en': DiseaseText(
      crop: 'Tomato',
      name: 'Healthy (model classification)',
      symptoms: [
        'No supported disease or pest was selected as the top prediction; this does not establish that the plant is healthy.',
      ],
      management: [
        'Do not initiate disease treatment solely because of this result.',
        'Inspect additional leaves, stems and fruit if symptoms are present; obtain expert advice if symptoms persist.',
      ],
      prevention: [
        'Monitor plants regularly.',
        'Use suitable clean planting material and crop-appropriate irrigation, nutrition and spacing.',
      ],
    ),
    'si': DiseaseText(
      crop: 'තක්කාලි',
      name: 'නිරෝගී බවට AI අනාවැකිය',
      symptoms: [
        'ඉහළම අනාවැකිය ලෙස ආකෘතිය හඳුනාගන්නා රෝගයක් හෝ පළිබෝධයක් තෝරා නැත. එයින් ශාකය නිරෝගී බව තහවුරු නොවේ.',
      ],
      management: [
        'මෙම ප්‍රතිඵලය පමණක් පදනම් කරගෙන රෝග සඳහා ප්‍රතිකාර ආරම්භ නොකරන්න.',
        'ලක්ෂණ තිබේ නම් තවත් පත්‍ර, කඳන් හා ගෙඩි පරීක්ෂා කරන්න. ලක්ෂණ දිගටම පවතී නම් විශේෂඥ උපදෙස් ගන්න.',
      ],
      prevention: [
        'ශාක නිතිපතා නිරීක්ෂණය කරන්න.',
        'සුදුසු පිරිසිදු රෝපණ ද්‍රව්‍ය භාවිත කර බෝගයට ගැළපෙන ජලය, පෝෂණය හා පරතරය පවත්වා ගන්න.',
      ],
    ),
    'ta': DiseaseText(
      crop: 'தக்காளி',
      name: 'ஆரோக்கியமானதாக AI கணிப்பு',
      symptoms: [
        'முதன்மைக் கணிப்பாக மாதிரி ஆதரிக்கும் நோய் அல்லது பூச்சி எதுவும் தேர்ந்தெடுக்கப்படவில்லை. இது தாவரம் ஆரோக்கியமானது என்பதை உறுதிப்படுத்தாது.',
      ],
      management: [
        'இந்த முடிவை மட்டும் அடிப்படையாகக் கொண்டு நோய்க்கான சிகிச்சையைத் தொடங்க வேண்டாம்.',
        'அறிகுறிகள் இருந்தால் மேலும் இலைகள், தண்டுகள், பழங்களைப் பரிசோதிக்கவும். அறிகுறிகள் தொடர்ந்தால் நிபுணர் ஆலோசனை பெறவும்.',
      ],
      prevention: [
        'தாவரங்களைத் தொடர்ந்து கண்காணிக்கவும்.',
        'பொருத்தமான சுத்தமான நடவுப் பொருட்களையும் பயிருக்கு ஏற்ற நீர்ப்பாசனம், ஊட்டச்சத்து, இடைவெளியையும் பயன்படுத்தவும்.',
      ],
    ),
  },
};

const diseaseMetadata = <String, DiseaseMetadata>{
  'Apple___Apple_scab': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Minnesota Extension — Apple scab\nhttps://extension.umn.edu/garden-and-home/yard-and-garden/gardening-in-minnesota/yard-and-garden-problems/apple-scab',
    ],
  ),
  'Apple___Black_rot': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'Iowa State University Extension — Frog-eye / black rot\nhttps://yardandgarden.extension.iastate.edu/encyclopedia/frog-eye-black-rot-apples-and-pears',
    ],
  ),
  'Apple___Cedar_apple_rust': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Minnesota Extension — Cedar-apple rust\nhttps://extension.umn.edu/garden-and-home/yard-and-garden/gardening-in-minnesota/yard-and-garden-problems/cedar-apple-rust',
    ],
  ),
  'Apple___healthy': DiseaseMetadata(
    status: 'healthy',
    priority: 'routine_monitoring',
    sources: [
      'FAO — Integrated Pest Management\nhttps://www.fao.org/agriculture/crops/thematic-sitemap/theme/spi/scpi-home/managing-ecosystems/integrated-pest-management',
    ],
  ),
  'Blueberry___healthy': DiseaseMetadata(
    status: 'healthy',
    priority: 'routine_monitoring',
    sources: [
      'FAO — Integrated Pest Management\nhttps://www.fao.org/agriculture/crops/thematic-sitemap/theme/spi/scpi-home/managing-ecosystems/integrated-pest-management',
    ],
  ),
  'Cherry_(including_sour)___Powdery_mildew': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of California IPM — Cherry powdery mildew\nhttps://ipm.ucanr.edu/agriculture/cherry/powdery-mildew/',
    ],
  ),
  'Cherry_(including_sour)___healthy': DiseaseMetadata(
    status: 'healthy',
    priority: 'routine_monitoring',
    sources: [
      'FAO — Integrated Pest Management\nhttps://www.fao.org/agriculture/crops/thematic-sitemap/theme/spi/scpi-home/managing-ecosystems/integrated-pest-management',
    ],
  ),
  'Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Minnesota Extension — Gray leaf spot on corn\nhttps://extension.umn.edu/agriculture/crop-production/corn/gray-leaf-spot-on-corn',
    ],
  ),
  'Corn_(maize)___Common_rust_': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Minnesota Extension — Common rust on corn\nhttps://extension.umn.edu/agriculture/crop-production/corn/common-rust-on-corn',
    ],
  ),
  'Corn_(maize)___Northern_Leaf_Blight': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Minnesota Extension — Northern corn leaf blight\nhttps://extension.umn.edu/agriculture/crop-production/corn/northern-corn-leaf-blight',
    ],
  ),
  'Corn_(maize)___healthy': DiseaseMetadata(
    status: 'healthy',
    priority: 'routine_monitoring',
    sources: [
      'FAO — Integrated Pest Management\nhttps://www.fao.org/agriculture/crops/thematic-sitemap/theme/spi/scpi-home/managing-ecosystems/integrated-pest-management',
    ],
  ),
  'Grape___Black_rot': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Minnesota Extension — Black rot on grapes\nhttps://blog-fruit-vegetable-ipm.extension.umn.edu/2026/06/black-rot-on-grapes-guignardia-bidwellii.html',
    ],
  ),
  'Grape___Esca_(Black_Measles)': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'prompt_expert_review',
    sources: [
      'University of California IPM — Esca\nhttps://ipm.ucanr.edu/agriculture/grape/esca-black-measles/',
    ],
  ),
  'Grape___Leaf_blight_(Isariopsis_Leaf_Spot)': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Kentucky — Leaf spots of grapes\nhttps://fruitscout.mgcafe.uky.edu/leaf-spots-grapes',
    ],
  ),
  'Grape___healthy': DiseaseMetadata(
    status: 'healthy',
    priority: 'routine_monitoring',
    sources: [
      'FAO — Integrated Pest Management\nhttps://www.fao.org/agriculture/crops/thematic-sitemap/theme/spi/scpi-home/managing-ecosystems/integrated-pest-management',
    ],
  ),
  'Orange___Haunglongbing_(Citrus_greening)': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'prompt_expert_review',
    sources: [
      'USDA APHIS — Citrus greening and Asian citrus psyllid\nhttps://www.aphis.usda.gov/plant-pests-diseases/citrus-diseases/citrus-greening-and-asian-citrus-psyllid',
      'Sri Lanka Department of Agriculture — HORDI Plant Pathology\nhttps://doa.gov.lk/hordi-division2-plant-pathology/',
    ],
  ),
  'Peach___Bacterial_spot': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Kentucky — Bacterial leaf spot of peach\nhttps://fruitscout.mgcafe.uky.edu/bacterial-leaf-spot-peach',
    ],
  ),
  'Peach___healthy': DiseaseMetadata(
    status: 'healthy',
    priority: 'routine_monitoring',
    sources: [
      'FAO — Integrated Pest Management\nhttps://www.fao.org/agriculture/crops/thematic-sitemap/theme/spi/scpi-home/managing-ecosystems/integrated-pest-management',
    ],
  ),
  'Pepper,_bell___Bacterial_spot': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Minnesota Extension — Bacterial spot of tomato and pepper\nhttps://extension.umn.edu/agriculture/specialty-crops/vegetable-farming/disease-and-insect-management/bacterial-spot-of-tomato-and-pepper',
    ],
  ),
  'Pepper,_bell___healthy': DiseaseMetadata(
    status: 'healthy',
    priority: 'routine_monitoring',
    sources: [
      'FAO — Integrated Pest Management\nhttps://www.fao.org/agriculture/crops/thematic-sitemap/theme/spi/scpi-home/managing-ecosystems/integrated-pest-management',
    ],
  ),
  'Potato___Early_blight': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Minnesota Extension — Early blight in tomato and potato\nhttps://extension.umn.edu/agriculture/specialty-crops/vegetable-farming/disease-management/early-blight-in-tomato-and-potato',
    ],
  ),
  'Potato___Late_blight': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'prompt_expert_review',
    sources: [
      'University of Minnesota Extension — Late blight of tomato and potato\nhttps://extension.umn.edu/agriculture/specialty-crops/vegetable-farming/disease-management/late-blight',
    ],
  ),
  'Potato___healthy': DiseaseMetadata(
    status: 'healthy',
    priority: 'routine_monitoring',
    sources: [
      'FAO — Integrated Pest Management\nhttps://www.fao.org/agriculture/crops/thematic-sitemap/theme/spi/scpi-home/managing-ecosystems/integrated-pest-management',
    ],
  ),
  'Raspberry___healthy': DiseaseMetadata(
    status: 'healthy',
    priority: 'routine_monitoring',
    sources: [
      'FAO — Integrated Pest Management\nhttps://www.fao.org/agriculture/crops/thematic-sitemap/theme/spi/scpi-home/managing-ecosystems/integrated-pest-management',
    ],
  ),
  'Soybean___healthy': DiseaseMetadata(
    status: 'healthy',
    priority: 'routine_monitoring',
    sources: [
      'FAO — Integrated Pest Management\nhttps://www.fao.org/agriculture/crops/thematic-sitemap/theme/spi/scpi-home/managing-ecosystems/integrated-pest-management',
    ],
  ),
  'Squash___Powdery_mildew': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Minnesota Extension — Powdery mildew of cucurbits\nhttps://extension.umn.edu/agriculture/specialty-crops/vegetable-farming/disease-management/powdery-mildew-of-cucurbits',
    ],
  ),
  'Strawberry___Leaf_scorch': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of California IPM — Leaf scorch of strawberries\nhttps://ipm.ucanr.edu/home-and-landscape/leaf-scorch-of-strawberries/',
    ],
  ),
  'Strawberry___healthy': DiseaseMetadata(
    status: 'healthy',
    priority: 'routine_monitoring',
    sources: [
      'FAO — Integrated Pest Management\nhttps://www.fao.org/agriculture/crops/thematic-sitemap/theme/spi/scpi-home/managing-ecosystems/integrated-pest-management',
    ],
  ),
  'Tomato___Bacterial_spot': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Minnesota Extension — Bacterial spot of tomato and pepper\nhttps://extension.umn.edu/agriculture/specialty-crops/vegetable-farming/disease-and-insect-management/bacterial-spot-of-tomato-and-pepper',
    ],
  ),
  'Tomato___Early_blight': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Minnesota Extension — Early blight in tomato and potato\nhttps://extension.umn.edu/agriculture/specialty-crops/vegetable-farming/disease-management/early-blight-in-tomato-and-potato',
    ],
  ),
  'Tomato___Late_blight': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'prompt_expert_review',
    sources: [
      'University of Minnesota Extension — Late blight of tomato and potato\nhttps://extension.umn.edu/agriculture/specialty-crops/vegetable-farming/disease-management/late-blight',
      'Sri Lanka Department of Agriculture — HORDI tomato crop guidance\nhttps://doa.gov.lk/hordi-crop-tomato/',
    ],
  ),
  'Tomato___Leaf_Mold': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Minnesota Extension — Tomato leaf mold\nhttps://extension.umn.edu/agriculture/specialty-crops/vegetable-farming/disease-management/tomato-leaf-mold',
    ],
  ),
  'Tomato___Septoria_leaf_spot': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Illinois Extension — Septoria leaf spot of tomato\nhttps://extension.illinois.edu/plant-problems/septoria-leaf-spot-tomato',
    ],
  ),
  'Tomato___Spider_mites Two-spotted_spider_mite': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'Pacific Northwest Insect Management Handbook — Tomato spider mite\nhttps://pnwhandbooks.org/node/7875/print',
      'University of Maryland Extension — Two-spotted spider mites in vegetables\nhttps://extension.umd.edu/resource/expect-see-two-spotted-spider-mites-vegetables',
    ],
  ),
  'Tomato___Target_Spot': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'consult_if_suspected',
    sources: [
      'University of Florida IFAS — Disease management, target spot of tomato\nhttps://ipm.ifas.ufl.edu/pdfs/Chapter5-Disease_Mgmt.pdf#page=29',
      'Pacific Pests, Pathogens & Weeds — Tomato target spot\nhttps://apps.lucidcentral.org/pppw_v10/text/web_full/entities/tomato_target_spot_163.htm',
    ],
  ),
  'Tomato___Tomato_Yellow_Leaf_Curl_Virus': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'prompt_expert_review',
    sources: [
      'University of Florida IFAS — Whitefly and tomato yellow leaf curl virus management\nhttps://ask.ifas.ufl.edu/publication/IN1430',
    ],
  ),
  'Tomato___Tomato_mosaic_virus': DiseaseMetadata(
    status: 'potential_issue',
    priority: 'prompt_expert_review',
    sources: [
      'University of California IPM — Tomato-infecting tobamoviruses\nhttps://ipm.ucanr.edu/agriculture/tomato/tobacco-mosaic/',
    ],
  ),
  'Tomato___healthy': DiseaseMetadata(
    status: 'healthy',
    priority: 'routine_monitoring',
    sources: [
      'FAO — Integrated Pest Management\nhttps://www.fao.org/agriculture/crops/thematic-sitemap/theme/spi/scpi-home/managing-ecosystems/integrated-pest-management',
    ],
  ),
};

const diseaseCommonCatalog = <String, DiseaseCommonText>{
  'en': DiseaseCommonText(
    managementHeading: 'Management if the diagnosis is confirmed',
    disclaimer: 'This information is educational. A model result is not a confirmed diagnosis; symptoms may overlap with other diseases, pests or nutrient and environmental stress. Recommendations are conditional on confirmation. Model confidence is not a calibrated probability of a correct diagnosis.',
    chemicalGuidance: 'No pesticide product, dose or schedule is prescribed. Consult a qualified local agricultural adviser and use only products authorized for the crop and purpose in your location, following the label.',
    localGuidance: 'In Sri Lanka, contact the Department of Agriculture or a local agricultural extension officer for diagnosis and locally appropriate advice.',
    reviewNotice: 'Local agricultural expert review is pending.',
  ),
  'si': DiseaseCommonText(
    managementHeading: 'රෝගය තහවුරු කළ පසු ගත හැකි කළමනාකරණ ක්‍රියාමාර්ග',
    disclaimer: 'මෙම තොරතුරු අධ්‍යාපනික අරමුණු සඳහාය. AI ආකෘතියේ ප්‍රතිඵලයක් තහවුරු කළ රෝග නිර්ණයක් නොවේ. රෝග ලක්ෂණ වෙනත් රෝග, පළිබෝධ හා පෝෂක හෝ පාරිසරික පීඩන තත්ත්ව සමඟ සමාන විය හැක. නිර්දේශ අදාළ වන්නේ රෝගය තහවුරු කළ පසුව පමණි. ආකෘතියේ විශ්වාස මට්ටම නිවැරදි රෝග නිර්ණයක ක්‍රමාංකනය කළ සම්භාවිතාවක් නොවේ.',
    chemicalGuidance: 'කිසිදු පළිබෝධනාශක නිෂ්පාදනයක්, මාත්‍රාවක් හෝ යෙදීමේ කාලසටහනක් මෙහි නියම කර නොමැත. සුදුසුකම් ලත් දේශීය කෘෂිකර්ම උපදේශකයෙකුගෙන් විමසන්න. ඔබගේ ප්‍රදේශයේ අදාළ බෝගය සහ අරමුණ සඳහා අවසර ලත් නිෂ්පාදන පමණක් ලේබලයේ උපදෙස් අනුව භාවිත කරන්න.',
    localGuidance: 'ශ්‍රී ලංකාවේදී රෝගය නිර්ණය කිරීමට සහ දේශීය තත්ත්වයට සුදුසු උපදෙස් ලබාගැනීමට කෘෂිකර්ම දෙපාර්තමේන්තුව හෝ ප්‍රදේශයේ කෘෂිකර්ම ව්‍යාප්ති නිලධාරියෙකු අමතන්න.',
    reviewNotice: 'දේශීය කෘෂිකර්ම විශේෂඥ සමාලෝචනය සහ පරිවර්තන සමාලෝචනය තවම අවසන් කර නොමැත.',
  ),
  'ta': DiseaseCommonText(
    managementHeading:
        'நோயறிதல் உறுதிப்படுத்தப்பட்டால் மேற்கொள்ளக்கூடிய மேலாண்மை',
    disclaimer: 'இந்தத் தகவல் கல்வி நோக்கத்திற்கானது. AI மாதிரியின் முடிவு உறுதிப்படுத்தப்பட்ட நோயறிதல் அல்ல. அறிகுறிகள் மற்ற நோய்கள், பூச்சித் தாக்கங்கள், ஊட்டச்சத்து அல்லது சுற்றுச்சூழல் அழுத்தங்களுடன் ஒத்திருக்கலாம். நோயறிதல் உறுதிப்படுத்தப்பட்ட பின்னரே பரிந்துரைகள் பொருந்தும். மாதிரியின் நம்பிக்கை அளவு சரியான நோயறிதலுக்கான அளவுத்திருத்தப்பட்ட நிகழ்தகவு அல்ல.',
    chemicalGuidance: 'எந்தப் பூச்சிக்கொல்லி தயாரிப்பும், அளவும் அல்லது பயன்பாட்டு அட்டவணையும் இங்கே பரிந்துரைக்கப்படவில்லை. தகுதிபெற்ற உள்ளூர் விவசாய ஆலோசகரை அணுகவும். உங்கள் பகுதியில் பயிருக்கும் நோக்கத்திற்கும் அங்கீகரிக்கப்பட்ட தயாரிப்புகளை மட்டும் லேபிளின் வழிமுறைகளின்படி பயன்படுத்தவும்.',
    localGuidance: 'இலங்கையில் நோயறிதலுக்கும் உள்ளூருக்குப் பொருத்தமான ஆலோசனைக்கும் விவசாயத் திணைக்களத்தை அல்லது உள்ளூர் விவசாய விரிவாக்க அலுவலரை அணுகவும்.',
    reviewNotice: 'உள்ளூர் விவசாய நிபுணர் மதிப்பாய்வும் மொழிபெயர்ப்பு மதிப்பாய்வும் இன்னும் நிறைவடையவில்லை.',
  ),
};

const supportedCropCatalog = <SupportedCrop>[
  SupportedCrop(
    names: {'en': 'Apple', 'si': 'ඇපල්', 'ta': 'ஆப்பிள்'},
    diseaseClasses: 3,
  ),
  SupportedCrop(
    names: {
      'en': 'Bell pepper',
      'si': 'බෙල් පෙපර් (මිහිරි මිරිස්)',
      'ta': 'குடைமிளகாய்',
    },
    diseaseClasses: 1,
  ),
  SupportedCrop(
    names: {'en': 'Blueberry', 'si': 'බ්ලූබෙරි', 'ta': 'புளூபெர்ரி'},
    diseaseClasses: 0,
  ),
  SupportedCrop(
    names: {'en': 'Cherry', 'si': 'චෙරි', 'ta': 'செர்ரி'},
    diseaseClasses: 1,
  ),
  SupportedCrop(
    names: {'en': 'Corn (maize)', 'si': 'බඩඉරිඟු', 'ta': 'மக்காச்சோளம்'},
    diseaseClasses: 3,
  ),
  SupportedCrop(
    names: {'en': 'Grape', 'si': 'මිදි', 'ta': 'திராட்சை'},
    diseaseClasses: 3,
  ),
  SupportedCrop(
    names: {'en': 'Orange', 'si': 'දොඩම්', 'ta': 'ஆரஞ்சு'},
    diseaseClasses: 1,
  ),
  SupportedCrop(
    names: {'en': 'Peach', 'si': 'පීච්', 'ta': 'பீச்'},
    diseaseClasses: 1,
  ),
  SupportedCrop(
    names: {'en': 'Potato', 'si': 'අර්තාපල්', 'ta': 'உருளைக்கிழங்கு'},
    diseaseClasses: 2,
  ),
  SupportedCrop(
    names: {'en': 'Raspberry', 'si': 'රාස්ප්බෙරි', 'ta': 'ராஸ்பெர்ரி'},
    diseaseClasses: 0,
  ),
  SupportedCrop(
    names: {'en': 'Soybean', 'si': 'සෝයා බෝංචි', 'ta': 'சோயா அவரை'},
    diseaseClasses: 0,
  ),
  SupportedCrop(
    names: {'en': 'Squash', 'si': 'ස්කොෂ්', 'ta': 'ஸ்குவாஷ்'},
    diseaseClasses: 1,
  ),
  SupportedCrop(
    names: {'en': 'Strawberry', 'si': 'ස්ට්‍රෝබෙරි', 'ta': 'ஸ்ட்ராபெர்ரி'},
    diseaseClasses: 1,
  ),
  SupportedCrop(
    names: {'en': 'Tomato', 'si': 'තක්කාලි', 'ta': 'தக்காளி'},
    diseaseClasses: 9,
  ),
];
