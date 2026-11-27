import 'package:flutter/widgets.dart';

/// Comprehensive contextual localizer for agricultural categories, subcategories,
/// and marketplace filter options across Ethiopian languages (Amharic, Afaan Oromoo, Somali).
class CategoryLocalizer {
  static const Map<String, Map<String, String>> _translations = {
    // ==========================================
    // TOP-LEVEL CATEGORIES
    // ==========================================
    'crop nutrition & soil management': {
      'am': 'የሰብል ንጥረ-ነገር እና አፈር አያያዝ',
      'om': 'Kunuunsa Qotiisaa & Bulchiinsa Biyyee',
      'so': 'Nafaqada Dalagga & Maareynta Ciidda',
    },
    'crop protection & agrochemicals': {
      'am': 'የሰብል ጥበቃ እና ኬሚካሎች',
      'om': 'Eegumsa Biqiltootaa & Keemikaalota Qonnaa',
      'so': 'Ilaalinta Dalagga & Kiimikooyinka Beeraha',
    },
    'seeds, seedlings & planting material': {
      'am': 'ምርጥ ዘሮች፣ ችግኞች እና የመትከያ ግብዓቶች',
      'om': 'Sanyiiwwan, Dhaabbiiwwan & Meeshaalee Dhaabbii',
      'so': 'Abuurka, Geedaha Yaryar & Qalabka Beerista',
    },
    'tractors, heavy machinery & implements': {
      'am': 'ትራክተሮች፣ ከባድ ማሽኖች እና የእርሻ መሣሪያዎች',
      'om': 'Tiraaktaroota, Maashinoota Gurguddoo & Meeshaalee Qonnaa',
      'so': 'Tiriiktarrada, Mashiinnada Waaweyn & Qalabka Beeraha',
    },
    'irrigation, water management & solar pumping': {
      'am': 'መስኖ፣ የውሃ አጠቃቀም እና የፀሐይ ኃይል ፓምፖች',
      'om': 'Misooma Jallisii, Bulchiinsa Bishaanii & Pompoota Soolaaraa',
      'so': 'Waraabka, Maareynta Biyaha & Matoorada Cadceedda',
    },
    'post-harvest, processing & crop storage': {
      'am': 'ድኅረ-ምርት አያያዝ፣ ማቀነባበሪያ እና የሰብል ማከማቻ',
      'om': 'Oomisha Booda, Qophii & Bakka Kuusaa Oomishaa',
      'so': 'Dalag-goosashada Kadib, Farsamaynta & Kaydinta Dalagga',
    },
    'animal health, livestock nutrition & aquaculture': {
      'am': 'የእንስሳት ጤና፣ መኖ እና የዓሣ እርባታ',
      'om': 'Fayyaa Horii, Nyaata Beeyladootaa & Qotiisa Qurxummii',
      'so': 'Caafimaadka Xoolaha, Nafaqada Xoolaha & Kalluumeysiga',
    },
    'farm infrastructure, protected farming & hardware': {
      'am': 'የእርሻ መሠረተ-ልማት፣ ግሪንሃውስ እና የብረታ ብረት ዕቃዎች',
      'om': 'Ijaarsa Qonnaa, Mana Qorannoo Biqiltootaa & Meeshaalee jabaatoo',
      'so': 'Kaabayaasha Beeraha, Dhismaha Greenhowska & Qalabka Birta',
    },
    'equipment spare parts, wear items & maintenance': {
      'am': 'የማሽነሪ መለዋወጫዎች፣ መለዋወጫ እቃዎች እና ጥገና',
      'om': 'Meeshaalee Jijjiirraa Maashinootaa & Suphaa',
      'so': 'Qaybaha Beddelka Qalabka & Dayactirka',
    },

    // GENERAL / FRESH PRODUCE CATEGORIES
    'vegetables': {
      'am': 'ትኩስ አትክልቶች',
      'om': 'Kuduraalee Dhaabbii',
      'so': 'Khudaarta Cagaaran',
    },
    'fresh vegetables': {
      'am': 'ትኩስ አትክልቶች',
      'om': 'Kuduraalee Dhaabbii',
      'so': 'Khudaarta Cagaaran',
    },
    'fruits': {
      'am': 'ፍራፍሬዎች',
      'om': 'Fuduraalee',
      'so': 'Miro / Khudaar Mirood',
    },
    'grains & teff': {
      'am': 'እህል እና ጤፍ',
      'om': 'Midhaan & Xaafii',
      'so': 'Miro-hadhuudh & Xabbad',
    },
    'grains': {'am': 'ጥራጥሬ እና እህል', 'om': 'Midhaan', 'so': 'Hadhuudh & Digir'},
    'cereals': {
      'am': 'የብርዕ ሰብሎች',
      'om': 'Midhaan Dhedheeroo',
      'so': 'Miro-dalag',
    },
    'dairy & poultry': {
      'am': 'የወተት እና የዶሮ እርባታ ምርቶች',
      'om': 'Bu\'aalee Aannanii & Lukkuu',
      'so': 'Waxsoosaarka Caanaha & Digaagga',
    },
    'dairy': {
      'am': 'የወተት ተዋጽኦዎች',
      'om': 'Bu\'aalee Aannanii',
      'so': 'Waxsoosaarka Caanaha',
    },
    'coffee & spices': {
      'am': 'ቡና እና ቅመማ ቅመሞች',
      'om': 'Buna & Mi\'eessituu',
      'so': 'Bun & Xawaash',
    },
    'spices': {'am': 'ቅመማ ቅመሞች', 'om': 'Mi\'eessitoota', 'so': 'Xawaashyada'},
    'honey & natural products': {
      'am': 'ማር እና የተፈጥሮ ውጤቶች',
      'om': 'Damma & Bu\'aalee Uumamaa',
      'so': 'Malab & Waxsoosaarka Dabiiciga ah',
    },
    'honey': {'am': 'ማር', 'om': 'Damma', 'so': 'Malab'},
    'all categories': {
      'am': 'ሁሉም ምድቦች',
      'om': 'Ramaddii Hundumaa',
      'so': 'Dhammaan Qeybaha',
    },
    'all': {'am': 'ሁሉም', 'om': 'Hunda', 'so': 'Dhammaan'},
    'general': {'am': 'አጠቃላይ', 'om': 'Waliigala', 'so': 'Guud'},
    'agriculture': {'am': 'ግብርና', 'om': 'Qonnaa', 'so': 'Beeraha'},
    'vehicles': {
      'am': 'ተሽከርካሪዎች',
      'om': 'Konkolaattota',
      'so': 'Gaadiidka',
    },
    'property': {
      'am': 'ንብረትና ቤቶች',
      'om': 'Qabeenyaa fi Mana',
      'so': 'Hanti & Guryo',
    },
    'phones & tablets': {
      'am': 'ስልኮችና ታብሌቶች',
      'om': 'Bilbilootaa fi Taableetota',
      'so': 'Taleefannada & Taableetyada',
    },
    'electronics': {
      'am': 'ኤሌክትሮኒክስ',
      'om': 'Elektirooniksii',
      'so': 'Elektaroonigga',
    },
    'home, furniture & appliances': {
      'am': 'የቤት ዕቃዎችና ፈርኒቸር',
      'om': 'Meeshaalee Manaa fi Furnicharii',
      'so': 'Agabka Guriga & Qalabka',
    },
    'home & furniture': {
      'am': 'ቤትና ፈርኒቸር',
      'om': 'Mana fi Furnicharii',
      'so': 'Guriga & Alaabta',
    },
    'furniture': {
      'am': 'ፈርኒቸር',
      'om': 'Furnicharii',
      'so': 'Alaabta Guriga',
    },

    // Marketplace Subcategories
    'motorcycles': {
      'am': 'ሞተር ሳይክሎች',
      'om': 'Mootar Saayikiloota',
      'so': 'Mootooyinka',
    },
    'commercial vehicles': {
      'am': 'የንግድ ተሽከርካሪዎች',
      'om': 'Konkolaattota Daldalaa',
      'so': 'Gaadiidka Ganacsiga',
    },
    'cars': {'am': 'መኪኖች', 'om': 'Konkolaattota', 'so': 'Baabuurta'},
    'trucks & tippers': {
      'am': 'ከባድ መኪኖችና ገልባጮች',
      'om': 'Tiraakota Gurguddoo',
      'so': 'Gaadiidka Xamuulka',
    },
    'parts & batteries': {
      'am': 'መለዋወጫዎችና ባትሪዎች',
      'om': 'Meeshaalee Jijjiirraa fi Baatirii',
      'so': 'Qaybaha Beddelka & Baytariyada',
    },
    'warehouses': {'am': 'መጋዘኖች', 'om': 'Kuusaalee', 'so': 'Bakhaarrada'},
    'commercial buildings': {
      'am': 'የንግድ ሕንፃዎች',
      'om': 'Gamoowwan Daldalaa',
      'so': 'Dhismayaasha Ganacsiga',
    },
    'land & plots': {
      'am': 'መሬትና ቦታዎች',
      'om': 'Lafa fi Boqonnaa',
      'so': 'Dhulka & Boosaska',
    },
    'storage facilities': {
      'am': 'የማከማቻ ቦታዎች',
      'om': 'Bakka Kuusaa',
      'so': 'Xarumaha Kaydinta',
    },
    'residential': {
      'am': 'መኖሪያ ቤቶች',
      'om': 'Mana Jireenyaa',
      'so': 'Guryaha La Dego',
    },
    'smartphones 5g': {
      'am': '5G ስማርት ስልኮች',
      'om': 'Bilbiloota 5G',
      'so': 'Taleefannada Casriga 5G',
    },
    'tablets & ipads': {
      'am': 'ታብሌቶችና አይፓዶች',
      'om': 'Taableetotaa fi iPad',
      'so': 'Taableetyada & iPad',
    },
    'smartwatches': {
      'am': 'ስማርት ሰዓቶች',
      'om': 'Sa\'aatii Ammayyaa',
      'so': 'Saacadaha Casriga ah',
    },
    'accessories & cables': {
      'am': 'ተጨማሪ ዕቃዎችና ኬብሎች',
      'om': 'Meeshaalee Dabalataa fi Keebiloota',
      'so': 'Qalabka Dheeraadka & Fiilooyinka',
    },
    'laptops & computers': {
      'am': 'ላፕቶፖችና ኮምፒውተሮች',
      'om': 'Laaptooppiiwwanii fi Kompiitaroota',
      'so': 'Laabtoobyada & Kombuyuutarada',
    },
    'solar & energy systems': {
      'am': 'የፀሐይና የኃይል ሥርዓቶች',
      'om': 'Siisteemii Soolaaraa fi Aangoo',
      'so': 'Nidaamka Cadceedda & Tamarta',
    },
    'audio & headphones': {
      'am': 'የድምፅ መሳሪያዎችና ሄድፎኖች',
      'om': 'Meeshaalee Sagalee fi Heedfoonii',
      'so': 'Qalabka Codka & Dhegeysiga',
    },
    'drones & sensors': {
      'am': 'ድሮኖችና ዳሳሾች',
      'om': 'Diroonotaa fi Seensaroota',
      'so': 'Diyaaradaha aan Duuliyaha lahayn & Dareemayaasha',
    },
    'smart appliances': {
      'am': 'ዘመናዊ የቤት መገልገያዎች',
      'om': 'Meeshaalee Manaa Ammayyaa',
      'so': 'Qalabka Guriga ee Casriga ah',
    },
    'living room sofas': {
      'am': 'የሳሎን ሶፋዎች',
      'om': 'Soofaa Mana Keessummaa',
      'so': 'Fadhiga Qolka Fadhiga',
    },
    'mattresses & beds': {
      'am': 'ፍራሾችና አልጋዎች',
      'om': 'Furaashii fi Siree',
      'so': 'Joodariyada & Sariiraha',
    },
    'shelves & storage': {
      'am': 'መደርደሪያዎችና ማከማቻ',
      'om': 'Sheelfii fi Kuusaa',
      'so': 'Khaafadaha & Kaydinta',
    },
    'kitchen appliances': {
      'am': 'የኩሽና ዕቃዎች',
      'om': 'Meeshaalee Kushinaa',
      'so': 'Qalabka Jikada',
    },
    'dining furniture': {
      'am': 'የመመገቢያ ጠረጴዛና ወንበሮች',
      'om': 'Furnicharii Nyaataa',
      'so': 'Miisaska & Kuraasta Cuntada',
    },
    'fresh oranges': {
      'am': 'ትኩስ ብርቱካን',
      'om': 'Burtukaana Haaraa',
      'so': 'Liin Macaan Cusub',
    },
    'sweet peaches': {
      'am': 'ጣፋጭ ኮክ',
      'om': 'Kookii Mi\'aawaa',
      'so': 'Khudaar Macaan (Peach)',
    },
    'apples & pears': {
      'am': 'ፖምና ፒርስ',
      'om': 'Appilii fi Piirsii',
      'so': 'Tufaax & Peeras',
    },
    'citrus crates': {
      'am': 'የብርቱካንና ሎሚ ሳጥኖች',
      'om': 'Saanduqa Burtukaanaa',
      'so': 'Sandaqyada Liinta',
    },
    'tropical fruits': {
      'am': 'የሞቃታማ አካባቢ ፍራፍሬዎች',
      'om': 'Fuduraalee Hoo\'aa',
      'so': 'Miraha Kulaylaha',
    },

    // ==========================================
    // SUBCATEGORIES
    // ==========================================
    'inorganic & chemical fertilizers': {
      'am': 'ሰው ሠራሽ እና ኬሚካል ማዳበሪያዎች (DAP/Urea)',
      'om': 'Xaa\'oo Keemikaalaa & Siintetikii',
      'so': 'Bacrimiyayaasha Kiimikada',
    },
    'organic & bio-fertilizers': {
      'am': 'ተፈጥሯዊ እና ባዮ-ማዳበሪያዎች (ኮምፖስት)',
      'om': 'Xaa\'oo Uumamaa & Baayoo-xaa\'oo',
      'so': 'Bacrimiyayaasha Dabiiciga ah',
    },
    'foliar nutrition & chelated micronutrients': {
      'am': 'በቅጠል የሚረጩ አልሚ ንጥረ-ነገሮች',
      'om': 'Soorata Baalaa & Maykiroo-nuttiriyeentii',
      'so': 'Nafaqada Caleemaha & Nafaqooyinka Yaryar',
    },
    'soil conditioners & ph amendments': {
      'am': 'የአፈር ማስተካከያ እና ኖራ (pH)',
      'om': 'Qulqulleessitoota Biyyee & Sirreessituu pH',
      'so': 'Daryeelka Ciidda & Saxidda pH-ga',
    },
    'hydroponic & controlled-environment nutrients': {
      'am': 'ያለ አፈር የሚበቅሉ የሃይድሮፖኒክስ ንጥረ-ነገሮች',
      'om': 'Nutiriyeentii Haaydiroopooniksii',
      'so': 'Nafaqada Beeraha Biyo-ku-koriska',
    },
    'herbicides (weed management)': {
      'am': 'የአረም ማጥፊያ ኬሚካሎች',
      'om': 'Qoricha Aramaa Balleessu',
      'so': 'Daawada Harameha (Dhirta Xun)',
    },
    'insecticides & nematicides': {
      'am': 'የነፍሳት እና የተባይ ማጥፊያዎች',
      'om': 'Qoricha Ilbiisotaa & Gooroo',
      'so': 'Daawada Cayayaanka & Dulin-biyoodka',
    },
    'fungicides & bactericides': {
      'am': 'የፈንገስ እና የባክቴሪያ መከላከያዎች',
      'om': 'Qoricha Fangasii & Baakteeriyaa',
      'so': 'Daawada Caaryada & Bakteeriyada',
    },
    'biological control & biopesticides': {
      'am': 'ተፈጥሯዊ የተባይ መከላከያዎች',
      'om': 'To\'annoo Baayoloojikaalaa & Qoricha Uumamaa',
      'so': 'Xakamaynta Dabiiciga ah ee Cayayaanka',
    },
    'adjuvants, surfactants & wetting agents': {
      'am': 'የመርጫ አጋዥ ቅባቶች እና አሟሚዎች',
      'om': 'Gargaartoota Biifaa & Meeshaalee Jiisuu',
      'so': 'Qalabka Caawiya Buufinta & Qoyaanka',
    },
    'pesticide safety & chemical handling': {
      'am': 'የኬሚካል አያያዝ እና ደህንነት መጠበቂያዎች',
      'om': 'Eegumsa Nageenya Qorichaa',
      'so': 'Badbaadada Kiimikooyinka & Maareynta',
    },
    'row crops & cereals': {
      'am': 'የጥራጥሬ እና የብርዕ ሰብሎች ዘር',
      'om': 'Sanyiiwwan Midhaanii & Boqqolloo/Qamadii',
      'so': 'Abuurka Dalagyada Safka & Hadhuudhka',
    },
    'legumes, pulses & oilseeds': {
      'am': 'የአተር፣ ባቄላ እና የቅባት እህሎች ዘር',
      'om': 'Midhaan Dhedheeroo, Misira & Sanyii Zayiitaa',
      'so': 'Miro-digirta & Miraha Saliidda leh',
    },
    'horticultural & vegetable seeds': {
      'am': 'የአትክልት እና የሆርቲካልቸር ዘሮች',
      'om': 'Sanyii Kuduraalee & Hortikaalcharaa',
      'so': 'Abuurka Khudaarta & Beeraha Yar-yar',
    },
    'forage & pasture seeds': {
      'am': 'የእንስሳት መኖ እና ሳር ዘሮች',
      'om': 'Sanyiiwwan Nyaata Horii & Margaa',
      'so': 'Abuurka Daaqa & Cawska Xoolaha',
    },
    'seedlings, tubers & vegetative propagules': {
      'am': 'ቡቃያዎች፣ ችግኞች እና ስረ-ስሮች',
      'om': 'Biqiltuuwwan, Hundee & Dhaabbii',
      'so': 'Geed-abuurka, Baradhada & Qaybaha Beerista',
    },
    'seed treatments & inoculants': {
      'am': 'የዘር ማከሚያ እና መከላከያ መድኃኒቶች',
      'om': 'Qoricha Yaalii Sanyii',
      'so': 'Daawaynta Abuurka & Daryeelka',
    },
    'tractors & power units': {
      'am': 'ትራክተሮች እና የሞተር ኃይል ማመንጫዎች',
      'om': 'Tiraaktaroota & Yuunitoota Aangoo',
      'so': 'Tiriiktarrada & Qalabka Awoodda',
    },
    'primary & secondary tillage implements': {
      'am': 'የማረሻ እና የመሬት ማለስለሻ መሣሪያዎች',
      'om': 'Meeshaalee Qonnaa Biyyee Garagalchan',
      'so': 'Qalabka Qodista & Farsamaynta Ciidda',
    },
    'planting, seeding & fertilizing machinery': {
      'am': 'የመዝሪያ፣ የመትከያ እና ማዳበሪያ መበተኛ ማሽኖች',
      'om': 'Maashinoota Dhaabbii, Facaasaa & Xaa\'oo',
      'so': 'Mashiinnada Beerista & Bacriminta',
    },
    'crop maintenance & spraying machinery': {
      'am': 'የሰብል መንከባከቢያ እና መርጫ ማሽኖች',
      'om': 'Maashinoota Kunuunsa & Biifaa',
      'so': 'Mashiinnada Daryeelka Dalagga & Buufinta',
    },
    'harvesting, shelling & threshing equipment': {
      'am': 'የመሰብሰቢያ፣ የመውቂያ እና የመፈልፈያ መሣሪያዎች',
      'om': 'Meeshaalee Haamaa, Dhahuu & Qulqulleessuu',
      'so': 'Qalabka Goosashada & Tumista Dalagga',
    },
    'haulage & material handling': {
      'am': 'የእርሻ ምርት ማጓጓዣ እና ማንሻ መሣሪያዎች',
      'om': 'Meeshaalee Fe\'umsaa & Geejjibaa',
      'so': 'Qalabka Raridda & Gaadiidka Beeraha',
    },
    'surface & sub-surface drip irrigation': {
      'am': 'የጠብታ መስኖ ቱቦዎች እና ቴክኖሎጂ',
      'om': 'Jallisii Cobsaa Dirree & Biyyee Keessaa',
      'so': 'Waraabka Dhibcaha (Drip Irrigation)',
    },
    'sprinklers & overhead systems': {
      'am': 'የመርጫ ርጭት መስኖ ዘዴዎች (ስፕሪንክለር)',
      'om': 'Siisteemota Biifaa Jallisii (Isppiriinkiler)',
      'so': 'Waraabka Rusheynta (Sprinklers)',
    },
    'water pumps & pumping stations': {
      'am': 'የውሃ ፓምፖች እና መሳቢያዎች',
      'om': 'Pompoota Bishaanii & Buufataalee',
      'so': 'Matoorada Biyaha & Saldhigyada',
    },
    'solar energy systems for ag': {
      'am': 'የእርሻ የፀሐይ ኃይል ሥርዓቶች',
      'om': 'Siisteemii Aangoo Soolarii Qonnaaf',
      'so': 'Nidaamka Cadceedda (Solar) ee Beeraha',
    },
    'filtration, fertigation & flow control': {
      'am': 'የውሃ ማጣሪያ፣ ከውሃ ጋር ማዳበሪያ ማዋሃጃ',
      'om': 'Calaltuu, Fertigeeshinii & To\'annoo Ya\'aa',
      'so': 'Sifeeyayaasha Biyaha & Xakamaynta Socodka',
    },
    'water storage & containment': {
      'am': 'የውሃ ማጠራቀሚያ ገንዳዎች እና ሮቶዎች',
      'om': 'Kuusaa Bishaanii & Taankiiwwan',
      'so': 'Haamaha Biyaha & Kaydinta',
    },
    'hermetic & bulk storage': {
      'am': 'አየር የማያስገቡ ጆንያዎች እና ማከማቻ ጓዳዎች',
      'om': 'Kuusaa Hermetiikii & Boorsaa Qonnaa',
      'so': 'Kiishashka Hawada Celiya & Bakhaarrada',
    },
    'grain drying & moisture analysis': {
      'am': 'የእህል ማድረቂያ እና የእርጥበት መለኪያ',
      'om': 'Goggoogsituu Midhaanii & Safartuu Jiidhaa',
      'so': 'Qalajinta Hadhuudhka & Cabirka Qoyaanka',
    },
    'cleaning, grading & sorting machinery': {
      'am': 'የምርት ማበጠሪያ፣ ደረጃ መለያ እና ማጣሪያ ማሽኖች',
      'om': 'Maashinoota Qulqulleessuu, Sadarkeessuu & Filuu',
      'so': 'Mashiinnada Nadiifinta & Kala-soocidda',
    },
    'milling & value-addition equipment': {
      'am': 'የእህል ወፍጮዎች እና እሴት መጨመሪያ ማሽኖች',
      'om': 'Meeshaalee Daakuu & Mi\'eeffannaa Oomishaa',
      'so': 'Mashiinnada Ridada & Qiimo-ku-kordhinta',
    },
    'packaging & bag stitching': {
      'am': 'ማሸጊያ እና የጆንያ መስፊያ ማሽኖች',
      'om': 'Meeshaalee Saamsuu & Hodhaa Qoroceeti',
      'so': 'Xirmaynta & Tolidda Kiishashka',
    },
    'compound feeds & blends': {
      'am': 'የተመጣጠነ የእንስሳት መኖ ቅልቅሎች',
      'om': 'Nyaata Horii Walmakaa',
      'so': 'Calafka & Cuntada Xoolaha ee Isku-dhafan',
    },
    'feed additives, premixes & supplements': {
      'am': 'ተጨማሪ የመኖ ንጥረ-ነገሮች እና ቪታሚኖች',
      'om': 'Dabalata Nyaata Horii & Piriimiksii',
      'so': 'Nafaqooyinka Dheeraadka ah ee Xoolaha',
    },
    'veterinary pharmaceuticals & vaccines': {
      'am': 'የእንስሳት መድኃኒቶች እና ክትባቶች',
      'om': 'Qorichoota Fayyaa Horii & Talaalliiwwan',
      'so': 'Daawada Xoolaha & Tallaallada',
    },
    'livestock husbandry hardware': {
      'am': 'የእንስሳት ማደሪያ እና እርባታ መገልገያዎች',
      'om': 'Meeshaalee Qabiinsa Horii',
      'so': 'Qalabka Daryeelka & Xannaanada Xoolaha',
    },
    'identification, diagnostics & artificial insemination (a.i.)': {
      'am': 'የዝርያ ማሻሻያ (ሰው ሠራሽ ማዳቀል) እና መለያዎች',
      'om': 'Rimee Nam-tolchee (A.I.) & Adda Baafannaa Horii',
      'so': 'Taranka Xoolaha (Artificial Insemination) & Calaamadaha',
    },
    'greenhouses & protected cultivation': {
      'am': 'ግሪንሃውስ እና የተከለለ ዘመናዊ እርሻ',
      'om': 'Mana Qorannoo Biqiltootaa (Greenhouse)',
      'so': 'Guryaha Muraayadda & Beeraha Difaaca leh',
    },
    'small manual & mechanical hand tools': {
      'am': 'አነስተኛ የእጅ መሣሪያዎች (ዶማ፣ አካፋ፣ ማጭድ)',
      'om': 'Meeshaalee Harkaa (Gomaa, Akaafaa, Haamtuu)',
      'so': 'Qalabka Gacanta ee Beeraha (Suuf, Falaad, Goyn)',
    },
    'ag-sensing, soil testing & precision farming': {
      'am': 'የአፈር ምርመራ እና የዘመናዊ እርሻ ዳሳሾች',
      'om': 'Qorannoo Biyyee & Qonna Ammayyaa',
      'so': 'Tijaabada Ciidda & Beeraha Casriga ah ee Tiknoolajiyada',
    },
    'perimeter fencing & structural hardware': {
      'am': 'የእርሻ አጥር ሽቦዎች እና የግንባታ ዕቃዎች',
      'om': 'Dallaa Naannoo & Meeshaalee Ijaarsaa',
      'so': 'Siliga Deyrka & Qalabka Dhismaha Beerta',
    },
    'engine & transmission components': {
      'am': 'የሞተር እና የማስተላለፊያ (ትራንስሚሽን) እቃዎች',
      'om': 'Kutaalee Motoraa & Tiraansimishinii',
      'so': 'Qaybaha Matoorka & Gudbinta Awoodda',
    },
    'ground-engaging wear parts': {
      'am': 'የማረሻ ጫፎች እና ተተኪ ብረቶች',
      'om': 'Kutaalee Biyyee Qotan kan Jijjiirraman',
      'so': 'Qaybaha Qodista ee Dhulka Taabta',
    },
    'hydraulics & power take-off (pto)': {
      'am': 'የሃይድሮሊክ ቱቦዎች እና የትራክተር ኃይል ማስተላለፊያ',
      'om': 'Haydirooliksii & PTO Tiraaktaraa',
      'so': 'Qalabka Haydarooliga & Gudbinta PTO',
    },
    'tires, rims & traction hardware': {
      'am': 'የትራክተር ጎማዎች፣ ሪሞች እና መቆጣጠሪያዎች',
      'om': 'Gommaawwan Tiraaktaraa & Riimota',
      'so': 'Taayirrada & Rimmada Mashiinnada Beeraha',
    },
    'lubricants, greases & operational fluids': {
      'am': 'የሞተር ዘይቶች፣ ቅባቶች እና ግሪሶች',
      'om': 'Zayita Motoraa, Girisii & Dhangala\'oo Hojii',
      'so': 'Saliidaha Mashiinka, Giriiska & Dheecaannada',
    },

    // ==========================================
    // FILTER CHIPS & MISC
    // ==========================================
    'popular': {'am': 'ተወዳጅ', 'om': 'Beekkamaa', 'so': 'Caanka ah'},
    'top rated': {
      'am': 'ከፍተኛ ደረጃ',
      'om': 'Sadarkaa Olaanaa',
      'so': 'Heerka Sare',
    },
    'lowest price': {
      'am': 'ዝቅተኛ ዋጋ',
      'om': 'Gatii Gadi-aanaa',
      'so': 'Qiimaha ugu Hooseeya',
    },
    'highest price': {
      'am': 'ከፍተኛ ዋጋ',
      'om': 'Gatii Olaanaa',
      'so': 'Qiimaha ugu Sarreeya',
    },
    'newest': {'am': 'አዲስ', 'om': 'Haaraa', 'so': 'Kuwa Cusub'},
    'brand new': {'am': 'አዲስ', 'om': 'Haaraa', 'so': 'Cusub'},
    'brand new sealed': {
      'am': 'በካርቶን የታሸገ አዲስ',
      'om': 'Haaraa Saamsamaa',
      'so': 'Cusub oo Xiran',
    },
    'used (like new)': {
      'am': 'ያገለገለ (እንደ አዲስ)',
      'om': 'Kan Fayyadame (Akka Haaraa)',
      'so': 'La Isticmaalay (Sida Cusub)',
    },
    'foreign used (clean)': {
      'am': 'ከውጭ የገባ ንፁህ ያገለገለ',
      'om': 'Kan Alaa Dhufe Qulqulluu',
      'so': 'Dibadda Ka Yimid oo Nadiif ah',
    },
    'refurbished': {
      'am': 'የታደሰ',
      'om': 'Kan Haaromfame',
      'so': 'La Cusboonaysiiyay',
    },
    'a-z': {'am': 'ከሀ - ፐ', 'om': 'A-Z', 'so': 'A-Z'},
    'filter': {'am': 'አጣራ', 'om': 'Calali', 'so': 'Kala-sooc'},
    'organic': {'am': 'ኦርጋኒክ', 'om': 'Orgaanikii', 'so': 'Dabiici'},
    'seasonal': {'am': 'ወቅታዊ', 'om': 'Kan Yeroo', 'so': 'Xilliyeed'},
  };

  /// Translate a category or subcategory name into the target language code.
  /// If language is 'en' or no translation found, returns the original text.
  static String translate(String text, String langCode) {
    if (text.isEmpty || langCode == 'en') return text;

    final key = text.trim().toLowerCase();
    final entry = _translations[key];
    if (entry != null && entry.containsKey(langCode)) {
      return entry[langCode]!;
    }

    // Try partial match if not exact
    for (final mapEntry in _translations.entries) {
      if (key == mapEntry.key ||
          key.contains(mapEntry.key) ||
          mapEntry.key.contains(key)) {
        final localized = mapEntry.value[langCode];
        if (localized != null && localized.isNotEmpty) {
          return localized;
        }
      }
    }

    return text;
  }
}

/// Convenience extension on BuildContext to quickly localize categories & filters
extension CategoryLocalizationExtension on BuildContext {
  String trCategory(String text) {
    final currentLocale = Localizations.localeOf(this);
    return CategoryLocalizer.translate(text, currentLocale.languageCode);
  }

  String trFilter(String filter) {
    final currentLocale = Localizations.localeOf(this);
    return CategoryLocalizer.translate(filter, currentLocale.languageCode);
  }
}
