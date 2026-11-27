// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appName => 'Green Africa Farm';

  @override
  String get tagline => 'የተፈጥሮ አኗኗር';

  @override
  String get signIn => 'ይግቡ';

  @override
  String get signUp => 'ይመዝገቡ';

  @override
  String get createAccount => 'መለያ ይፍጠሩ';

  @override
  String get logout => 'ውጣ';

  @override
  String get email => 'የኢሜይል አድራሻ';

  @override
  String get password => 'የይለፍ ቃል';

  @override
  String get forgotPassword => 'የይለፍ ቃልዎን ረሱ?';

  @override
  String get firstName => 'ስም';

  @override
  String get lastName => 'የአባት ስም';

  @override
  String get mobile => 'የሞባይል ስልክ ቁጥር';

  @override
  String get sendResetLink => 'የማስመለሻ ሊንክ ይላኩ';

  @override
  String get resetPassword => 'የይለፍ ቃል ይቀይሩ';

  @override
  String get verifyEmail => 'ኢሜይልዎን ያረጋግጡ';

  @override
  String get verify => 'ያረጋግጡ';

  @override
  String otpSentTo(String email) {
    return 'ወደ $email የተላከውን የማረጋገጫ ቁጥር ያስገቡ';
  }

  @override
  String get alreadyHaveAccount => 'አስቀድመው መለያ አለዎት?';

  @override
  String get dontHaveAccount => 'መለያ የለዎትም?';

  @override
  String get login => 'ግባ';

  @override
  String get orContinueWith => 'ወይም';

  @override
  String get continueWithGoogle => 'በGoogle ይቀጥሉ';

  @override
  String get home => 'መነሻ';

  @override
  String get categories => 'ምድቦች';

  @override
  String get saved => 'የተቀመጡ';

  @override
  String get cart => 'የግዢ ቅርጫት';

  @override
  String get profile => 'የግል መረጃ';

  @override
  String get messages => 'መልዕክቶች';

  @override
  String get freshMarket => 'ትኩስ የገበያ ምርቶች';

  @override
  String get harvestCategories => 'የምርት ምድቦች';

  @override
  String get freshHarvest => 'ትኩስ የእርሻ ምርቶች';

  @override
  String get seeAll => 'ሁሉንም ይመልከቱ';

  @override
  String get noProductsYet => 'እስካሁን ምርቶች የሉም';

  @override
  String get noProductsDesc => 'ምርቶች ከተፈቀደላቸው በኋላ እዚህ ይታያሉ።';

  @override
  String get retry => 'እንደገና ይሞክሩ';

  @override
  String get addToCart => 'ወደ ቅርጫት ጨምር';

  @override
  String get proceedToCheckout => 'ወደ ክፍያ ይቀጥሉ';

  @override
  String get myCart => 'የእኔ ቅርጫት';

  @override
  String get emptyCart => 'የግዢ ቅርጫትዎ ባዶ ነው';

  @override
  String get clearCart => 'ቅርጫቱን ባዶ አድርግ';

  @override
  String get totalAmount => 'ጠቅላላ ድምር';

  @override
  String get deliveryFee => 'የማድረሻ ክፍያ';

  @override
  String get free => 'ነፃ';

  @override
  String get subtotal => 'ንዑስ ድምር';

  @override
  String get savedHarvest => 'የተቀመጡ ምርቶች';

  @override
  String get noSavedItems => 'እስካሁን የተቀመጡ ምርቶች የሉም';

  @override
  String get harvestProfile => 'የግል መረጃ';

  @override
  String get myOrders => 'የእኔ ትዕዛዞች';

  @override
  String get deliveryAddresses => 'የማድረሻ አድራሻዎች';

  @override
  String get appLanguage => 'የመተግበሪያው ቋንቋ';

  @override
  String get aboutGreenAfrica => 'ስለ Green Africa Farm';

  @override
  String get noOrdersYet => 'እስካሁን ትዕዛዞች የሉም';

  @override
  String get startShopping => 'ግዢ ይጀምሩ';

  @override
  String get checkout => 'ክፍያ';

  @override
  String get orderSummary => 'የትዕዛዝ ማጠቃለያ';

  @override
  String get shippingInfo => 'የማድረሻ መረጃ';

  @override
  String payViaChapa(String amount) {
    return '$amount ብር በChapa ይክፈሉ';
  }

  @override
  String get securePayment => 'ክፍያዎ በChapa ደህንነቱ ተጠብቆ ይከናወናል';

  @override
  String get selectLanguage => 'ቋንቋ ይምረጡ';

  @override
  String get saveLanguage => 'ቋንቋውን ያስቀምጡ';

  @override
  String get languageUpdated => 'ቋንቋው ተቀይሯል';

  @override
  String get shippingAddress => 'የማድረሻ አድራሻ';

  @override
  String get saveAddress => 'አድራሻውን ያስቀምጡ';

  @override
  String get addressSaved => 'አድራሻው ተቀምጧል!';

  @override
  String get addressInfo => 'ይህ አድራሻ ለሁሉም ትዕዛዞችዎ እንደ ነባሪ የማድረሻ አድራሻ ይጠቀማል።';

  @override
  String get name => 'ስም';

  @override
  String get phone => 'ስልክ ቁጥር';

  @override
  String get address => 'አድራሻ';

  @override
  String get city => 'ከተማ';

  @override
  String get country => 'አገር';

  @override
  String get aboutThisHarvest => 'ስለዚህ ምርት';

  @override
  String get moreFromFarm => 'ከዚህ እርሻ የበለጠ ይመልከቱ';

  @override
  String get readyToOrder => 'ትዕዛዝዎን ለመስጠት ዝግጁ ነዎት?';

  @override
  String get signInToOrder => 'የተቀመጡ ምርቶችዎን ለማየትና ትዕዛዝዎን ለማጠናቀቅ ይግቡ።';

  @override
  String get welcomeToGreenAfrica => 'ወደ Green Africa Farm እንኳን በደህና መጡ';

  @override
  String get signInToAccess => 'መለያዎን፣ ትዕዛዞችዎንና አድራሻዎችዎን ለማየት ይግቡ።';

  @override
  String get continueBrowsing => 'ሳይገቡ ማሰስ ይቀጥሉ';

  @override
  String get farmSupport => 'ውይይት';

  @override
  String get harvestPicks => 'የተመረጡ የእርሻ ምርቶች!';

  @override
  String get surprisePicks => 'የሚያስደስቱ ምርጥ ምርቶች!';

  @override
  String get premiumQuality => 'ለአኗኗርዎ የተመረጡ ከፍተኛ ጥራት ያላቸው የእርሻ ምርቶች።';

  @override
  String get limitedOffers => 'የተወሰነ ጊዜ ቅናሾች';

  @override
  String get weeklyHarvest => 'የሳምንቱ ምርቶች';

  @override
  String get freshPicks => 'ትኩስ ምርቶች';

  @override
  String get trending => 'በብዛት የሚፈለጉ';

  @override
  String get newArrivals => 'አዲስ የገቡ';

  @override
  String get bestOffers => 'ምርጥ ቅናሾች';

  @override
  String get exploreMore => 'ተጨማሪ ይመልከቱ';

  @override
  String get searchHint => 'ትኩስ የእርሻ ምርቶችን ይፈልጉ...';

  @override
  String get popular => 'ተወዳጅ';

  @override
  String get topRated => 'ከፍተኛ ደረጃ የተሰጣቸው';

  @override
  String get lowestPrice => 'ዝቅተኛ ዋጋ';

  @override
  String get newest => 'አዲስ';

  @override
  String get addedToSaved => 'ወደ ተቀመጡ ምርቶች ተጨምሯል';

  @override
  String get removedFromSaved => 'ከተቀመጡ ምርቶች ተወግዷል';

  @override
  String get addedToCart => 'ወደ ቅርጫት ተጨምሯል!';

  @override
  String get goToCart => 'ወደ ቅርጫት ይሂዱ';

  @override
  String get continueShopping => 'ግዢዎን ይቀጥሉ';

  @override
  String get version => 'ስሪት 1.0.0 (የተረጋጋ)';

  @override
  String get order => 'ትዕዛዝ';

  @override
  String get items => 'ዕቃዎች';

  @override
  String get orderStatus => 'የትዕዛዝ ሁኔታ';

  @override
  String get pending => 'በመጠባበቅ ላይ';

  @override
  String get assigned => 'ተመድቧል';

  @override
  String get active => 'በሂደት ላይ';

  @override
  String get delivered => 'ደርሷል';

  @override
  String get editProfile => 'የግል መረጃን ያስተካክሉ';

  @override
  String get fullName => 'ሙሉ ስም';

  @override
  String get professionalRole => 'የሥራ ድርሻ';

  @override
  String get saveChanges => 'ለውጦቹን ያስቀምጡ';

  @override
  String get profileUpdated => 'የግል መረጃዎ በተሳካ ሁኔታ ተዘምኗል!';

  @override
  String get cancel => 'ሰርዝ';

  @override
  String get clearAll => 'ሁሉንም አስወግድ';

  @override
  String get clearList => 'ዝርዝሩን ያጽዱ?';

  @override
  String get clearListConfirm => 'ከተቀመጡ ምርቶችዎ ሁሉንም ዕቃዎች ማስወገድ ይፈልጋሉ?';

  @override
  String get removed => 'ተወግዷል';

  @override
  String get noProductsInCategory => 'በዚህ ምድብ ውስጥ ምርቶች የሉም';

  @override
  String get filterBy => 'አጣራ';

  @override
  String get organic => 'በተፈጥሮ የተመረተ';

  @override
  String get seasonal => 'የወቅቱ';

  @override
  String get allCategories => 'ሁሉም ምድቦች';

  @override
  String get all => 'ሁሉም';

  @override
  String get filterAZ => 'ከሀ እስከ ፐ';

  @override
  String get swipeCategoriesHint => 'ምድቦቹን ያንሸራትቱ • ዝርዝሩን ለማደስ ወደ ታች ይጎትቱ';

  @override
  String get noProductsMatchSearch => 'ከፍለጋዎ ጋር የሚዛመድ ምርት አልተገኘም';

  @override
  String get tryAnotherCategory => 'ሌላ ምድብ፣ ንዑስ ምድብ ወይም ማጣሪያ ይሞክሩ።';

  @override
  String get clearFilters => 'ማጣሪያዎችን አጽዳ';

  @override
  String get merchantDashboard => 'የነጋዴ መቆጣጠሪያ ገጽ';

  @override
  String get becomeMerchant => 'ነጋዴ / ሻጭ ይሁኑ';

  @override
  String get editProfileInfo => 'የግል መረጃን ያስተካክሉ';

  @override
  String get changeSecurityPin => 'የደህንነት ፒን / የይለፍ ቃል ይቀይሩ';

  @override
  String get merchantCustomerChats => 'የነጋዴና የደንበኛ ውይይቶች';

  @override
  String get signOutTitle => 'ከመለያዎ መውጣት ይፈልጋሉ?';

  @override
  String get signOutConfirm => 'ከGreen Africa Farm መለያዎ መውጣት እርግጠኛ ነዎት?';

  @override
  String get signOut => 'ውጣ';

  @override
  String get messageMerchant => 'ነጋዴውን ያነጋግሩ';

  @override
  String get connecting => 'በመገናኘት ላይ...';

  @override
  String get emailCannotBeChanged => 'የኢሜይል አድራሻው ተረጋግጧል፤ ሊቀየር አይችልም።';

  @override
  String get orSellWithUs => 'ወይም ከእኛ ጋር ይሽጡ';

  @override
  String get merchantPortalBtn => 'የነጋዴ መግቢያ (ይግቡ / ይመዝገቡ)';

  @override
  String get description => 'መግለጫ';

  @override
  String get specifications => 'ዝርዝር መግለጫዎች';

  @override
  String get relatedProducts => 'ተዛማጅ ምርቶች';

  @override
  String get unit => 'መለኪያ';

  @override
  String get stock => 'በመጋዘን ያለ ክምችት';

  @override
  String get quantity => 'ብዛት';

  @override
  String get viewAllProducts => 'ሁሉንም ምርቶች ይመልከቱ';

  @override
  String get noNewNotifications => 'አዲስ ማሳወቂያ የለም';

  @override
  String get searchProductsCategoriesHint => 'ምርቶችን፣ ብራንዶችን ወይም ምድቦችን ይፈልጉ...';

  @override
  String get searchProductsModelsHint => 'ምርቶችን፣ ብራንዶችን፣ ሞዴሎችን ይፈልጉ...';

  @override
  String get popularProducts => 'ተወዳጅ ምርቶች';

  @override
  String get moreToExplore => 'ተጨማሪ ይመልከቱ';

  @override
  String get shopNow => 'አሁን ይግዙ';

  @override
  String get heroSlide1Title => 'ትኩስ እና ጥራት ያላቸው\nምርቶች';

  @override
  String get heroSlide1Subtitle => 'ከአፍሪካ እስከ ቤትዎ';

  @override
  String get heroSlide2Title => 'ቀጣዩን ተሽከርካሪዎን\nያግኙ';

  @override
  String get heroSlide2Subtitle => 'መኪኖች፣ የጭነት መኪኖች እና ሞተር ሳይክሎች';

  @override
  String get heroSlide3Title => 'ቴክኖሎጂ በቀላሉ\nለሁሉም';

  @override
  String get heroSlide3Subtitle => 'ስማርት ስልኮች፣ ላፕቶፖች እና ሌሎችም';

  @override
  String get heroSlide4Title => 'ቤትዎን የበለጠ\nውብ ያድርጉ';

  @override
  String get heroSlide4Subtitle => 'ዘመናዊ ፈርኒቸር እና የቤት ዕቃዎች';

  @override
  String get heroSlide5Title => 'ቀጣዩን ንብረትዎን\nያግኙ';

  @override
  String get heroSlide5Subtitle => 'መጋዘኖች፣ መሬት እና መኖሪያ ቤቶች';

  @override
  String get whatAreYouLookingFor => 'ምን እየፈለጉ ነው?';

  @override
  String get clear => 'አጽዳ';

  @override
  String get priceLabel => 'ዋጋ';

  @override
  String get priceRange => 'የዋጋ ክልል';

  @override
  String get choosePriceRangeDesc => 'የዋጋ ክልል (ብር) ይምረጡ። ምርቶች ወዲያውኑ ይታደሳሉ።';

  @override
  String get allPrices => 'ሁሉም ዋጋዎች';

  @override
  String get noPriceFilter => 'ያለ ዋጋ ማጣሪያ';

  @override
  String get done => 'ተጠናቋል';

  @override
  String get priceBucket0To500 => '0 – 500 ብር';

  @override
  String get priceBucket500To1K => '500 – 1,000 ብር';

  @override
  String get priceBucket1KTo5K => '1,000 – 5,000 ብር';

  @override
  String get priceBucket5KTo10K => '5,000 – 10,000 ብር';

  @override
  String get priceBucket10KTo50K => '10,000 – 50,000 ብር';

  @override
  String get priceBucket50KPlus => '50,000+ ብር';

  @override
  String get subcategories => 'ንዑስ ምድቦች';

  @override
  String get somethingWentWrong => 'ይቅርታ! የሆነ ስህተት ተፈጥሯል';

  @override
  String get tryAgain => 'እንደገና ይሞክሩ';

  @override
  String get linkCopied => 'የምርቱ ሊንክ ተቀድቷል!';

  @override
  String get managingThisProduct => 'ይህን ምርት እያስተዳደሩት ነው';

  @override
  String get couldNotStartChat => 'ከገበያ አስተዳዳሪ ጋር ውይይት መጀመር አልተቻለም';

  @override
  String perUnit(String unit) {
    return '/ በ$unit';
  }

  @override
  String discountOff(String percent) {
    return '$percent ቅናሽ';
  }

  @override
  String get inStock => 'በመጋዘን አለ';

  @override
  String get outOfStock => 'ክምችት አልቋል';

  @override
  String nAvailable(int count) {
    return '• $count ይገኛሉ';
  }

  @override
  String get availableToOrder => '• ለማዘዝ ዝግጁ ነው';

  @override
  String get unavailable => '• አይገኝም';

  @override
  String get moreFromThisSeller => 'ከዚህ ሻጭ ተጨማሪ ምርቶች';

  @override
  String get contactSeller => 'ሻጩን ያነጋግሩ';

  @override
  String get vehicleDetails => 'የተሽከርካሪ ዝርዝር';

  @override
  String get propertyDetails => 'የንብረት ዝርዝር';

  @override
  String get deviceSpecifications => 'የመሣሪያ ዝርዝር መግለጫ';

  @override
  String get technicalSpecifications => 'ቴክኒካዊ ዝርዝሮች';

  @override
  String get furnitureApplianceDetails => 'የፈርኒቸርና የቤት ዕቃ ዝርዝር';

  @override
  String get aboutThisFruit => 'ስለዚህ ፍራፍሬ';

  @override
  String get productDetails => 'የምርት ዝርዝር';

  @override
  String get verifiedVehicle => 'የተረጋገጠ ተሽከርካሪ';

  @override
  String get realEstate => 'ሪል እስቴት';

  @override
  String get mobileDevice => 'የሞባይል መሣሪያ';

  @override
  String get electronicsTech => 'ኤሌክትሮኒክስና ቴክኖሎጂ';

  @override
  String get furnitureLiving => 'ፈርኒቸርና የቤት ዕቃ';

  @override
  String get freshHarvestPack => 'ትኩስ የምርት ጥቅል';

  @override
  String get verifiedListing => 'የተረጋገጠ ምርት';

  @override
  String get inspectedReady => 'ተፈትሾ የተዘጋጀ';

  @override
  String get primeLocation => 'ምርጥ አካባቢ';

  @override
  String get originalTested => 'ኦሪጅናል የተፈተሸ';

  @override
  String get qualityTested => 'ጥራቱ የተረጋገጠ';

  @override
  String get qualityCraftsmanship => 'ጥራት ያለው ሥራ';

  @override
  String get readyForDelivery => 'ለማድረስ ዝግጁ';

  @override
  String yearModel(String year) {
    return 'የ$year ሞዴል';
  }

  @override
  String bedsCount(String count) {
    return '$count መኝታ';
  }

  @override
  String batteryLabel(String health) {
    return 'ባትሪ $health';
  }

  @override
  String netWeightBracket(String weight) {
    return '($weight የተጣራ ክብደት)';
  }

  @override
  String oneUnitNetWeight(String unit) {
    return '(1 $unit የተጣራ ክብደት)';
  }

  @override
  String get defaultVehicleDesc =>
      'በጥራት የተፈተሸ እና የተረጋገጠ ተሽከርካሪ። ሙሉ ሰነድ ያለው እና ለዝውውር ዝግጁ የሆነ።';

  @override
  String get defaultPropertyDesc =>
      'በGreen Africa Farm ገበያ የተረጋገጠ ምርጥ ንብረት። ለጉብኝት እና ለሰነድ ማረጋገጫ በቀጥታ ይጠይቁ።';

  @override
  String get defaultPhoneDesc =>
      'ኦሪጅናል እና በሚገባ የተፈተሸ የሞባይል ስልክ። የተረጋገጠ አካል እና የሻጭ ዋስትና ያለው።';

  @override
  String get defaultElectronicsDesc =>
      'በጥሩ የሥራ ሁኔታ ላይ ያለ የተፈተሸ የኤሌክትሮኒክስ መሣሪያ።';

  @override
  String get defaultFurnitureDesc =>
      'ለቤት እና ለቢሮ ውበት፣ ምቾት እና ዘላቂነት የተሠራ ከፍተኛ ጥራት ያለው ፈርኒቸር።';

  @override
  String defaultFruitDesc(String name) {
    return 'ከፍተኛ ጥራትና ጣዕም እንዲኖረው በጥንቃቄ ተለቅሞ የታሸገ ትኩስ $name።';
  }

  @override
  String get defaultProductDesc => 'ትክክለኛነቱ ተፈትሾ የተረጋገጠ ጥራት ያለው የገበያ ምርት።';

  @override
  String get specBrand => 'ብራንድ';

  @override
  String get specModel => 'ሞዴል';

  @override
  String get specYear => 'ዓመት';

  @override
  String get specMileage => 'የተጓዘው ርቀት';

  @override
  String get specFuelType => 'የነዳጅ ዓይነት';

  @override
  String get specTransmission => 'ማርሽ (ትራንስሚሽን)';

  @override
  String get specEngine => 'ሞተር';

  @override
  String get specCondition => 'ሁኔታ';

  @override
  String get specLocation => 'ቦታ';

  @override
  String get specFeatures => 'ባህሪያት';

  @override
  String get specLegalDetails => 'ህጋዊ መረጃ';

  @override
  String get specWarranty => 'ዋስትና';

  @override
  String get specPropertyType => 'የንብረት ዓይነት';

  @override
  String get specAreaSize => 'ስፋት / መጠን';

  @override
  String get specBedrooms => 'መኝታ ቤቶች';

  @override
  String get specBathrooms => 'መታጠቢያ ቤቶች';

  @override
  String get specStorage => 'ማከማቻ (Storage)';

  @override
  String get specRam => 'ራም (RAM)';

  @override
  String get specBatteryHealth => 'የባትሪ ጤና';

  @override
  String get specType => 'ዓይነት';

  @override
  String get specMaterial => 'ቁሳቁስ';

  @override
  String get specDimensions => 'መጠኖች';

  @override
  String get specFreshness => 'ትኩስነት';

  @override
  String get specHarvestDate => 'የምርት ቀን';

  @override
  String get specOrigin => 'መነሻ ቦታ';

  @override
  String get specPackaging => 'ማሸጊያ';

  @override
  String get specWeightUnit => 'ክብደት / መለኪያ';

  @override
  String get specStorageInstructions => 'የማከማቻ መመሪያ';

  @override
  String nProductsAvailable(int count) {
    return '$count ምርቶች ይገኛሉ';
  }

  @override
  String sortPrefix(String option) {
    return 'ቅደም ተከተል: $option';
  }

  @override
  String noProductsFoundInCategory(String category) {
    return 'በ$category ውስጥ ምርቶች አልተገኙም';
  }

  @override
  String get tryAnotherSubcategoryOrFilter => 'ሌላ ንዑስ ምድብ ወይም ማጣሪያ ይምረጡ።';

  @override
  String get resetFilters => 'ማጣሪያዎችን ዳግም አስጀምር';

  @override
  String showingOfScrollMore(int visible, int total) {
    return 'ከ$total ውስጥ $visible እየታዩ ነው • ተጨማሪ ለማየት ወደ ታች ይሸብልሉ';
  }

  @override
  String get errorLoadingProducts => 'ምርቶችን መጫን አልተቻለም';

  @override
  String get oneProductFound => '1 ምርት ተገኝቷል';

  @override
  String nProductsFound(int count) {
    return '$count ምርቶች ተገኝተዋል';
  }

  @override
  String get mostRelevant => 'በጣም ተዛማጅ';

  @override
  String get newestArrivals => 'አዳዲስ የገቡ';

  @override
  String get priceLowToHigh => 'ዋጋ: ከዝቅተኛ ወደ ከፍተኛ';

  @override
  String get priceHighToLow => 'ዋጋ: ከከፍተኛ ወደ ዝቅተኛ';

  @override
  String get biggestDiscount => 'ትልቁ ቅናሽ';

  @override
  String get noProductsFoundTitle => 'ምንም ምርት አልተገኘም';

  @override
  String noMatchForQuery(String query) {
    return 'ለ\"$query\" የሚዛመድ ምርት ማግኘት አልተቻለም';
  }

  @override
  String get noProductsMatchFilters => 'ከመረጧቸው ማጣሪያዎች ጋር የሚዛመድ ምርት የለም';

  @override
  String get suggestionsLabel => 'ምክሮች:';

  @override
  String get tipCheckSpelling => 'የቃላት አጻጻፍዎን ያረጋግጡ';

  @override
  String get tipGeneralKeywords =>
      'አጠቃላይ ቃላትን ይሞክሩ (ለምሳሌ \"Toyota\"፣ \"Samsung\"፣ \"Mango\")';

  @override
  String get tipSearchSpecs => 'በምድብ፣ በሞዴል ወይም በዝርዝር መግለጫ ይፈልጉ';

  @override
  String get tipRemoveFilters => 'ፍለጋዎን ለማስፋት አንዳንድ ማጣሪያዎችን ያስወግዱ';

  @override
  String get resetSearch => 'ፍለጋውን አጽዳ';

  @override
  String get filterProducts => 'ምርቶችን አጣራ';

  @override
  String get resetAll => 'ሁሉንም አጽዳ';

  @override
  String get categoryLabel => 'ምድብ';

  @override
  String get priceRangeEtb => 'የዋጋ ክልል (ብር)';

  @override
  String get minPrice => 'ዝቅተኛ ዋጋ';

  @override
  String get maxPrice => 'ከፍተኛ ዋጋ';

  @override
  String get under5k => 'ከ5ሺ በታች';

  @override
  String get range5kTo50k => '5ሺ - 50ሺ';

  @override
  String get range50kTo500k => '50ሺ - 500ሺ';

  @override
  String get above500k => '500ሺ+';

  @override
  String get inStockOnly => 'በመጋዘን ያሉ ብቻ';

  @override
  String get inStockOnlyDesc => 'ወዲያውኑ ለመላክ ዝግጁ የሆኑ ምርቶችን ብቻ አሳይ';

  @override
  String get applyFilters => 'ማጣሪያዎችን ተግብር';

  @override
  String get recentSearches => 'የቅርብ ጊዜ ፍለጋዎች';

  @override
  String get popularSearches => 'ተወዳጅ ፍለጋዎች';

  @override
  String get exploreByCategory => 'በምድብ ይመልከቱ';

  @override
  String get emptyCartExploreDesc => 'ትኩስ የእርሻ ምርቶቻችንን እና የገበያ ዕቃዎችን ይመልከቱ።';

  @override
  String get postalCode => 'የፖስታ ሳጥን ቁጥር';

  @override
  String get requiredField => 'ይህ መስክ አስፈላጊ ነው';

  @override
  String get sessionExpired => 'የመግቢያ ጊዜዎ አልቋል። እባክዎ እንደገና ይግቡ።';

  @override
  String get waitingForPayment => 'ክፍያ በመጠባበቅ ላይ';

  @override
  String get waitingForPaymentDesc =>
      'እባክዎ ክፍያውን በአሳሽዎ ውስጥ ያጠናቅቁ። ማረጋገጫ በመጠባበቅ ላይ ነን...';

  @override
  String get paymentSuccessful => 'ክፍያው ተሳክቷል!';

  @override
  String get paymentSuccessDesc => 'ክፍያዎ በተሳካ ሁኔታ ተረጋግጧል። ትዕዛዝዎ ተመዝግቧል።';

  @override
  String refLabel(String txRef) {
    return 'መለያ: $txRef';
  }

  @override
  String get backToHome => 'ወደ መነሻ ተመለስ';

  @override
  String get paymentFailed => 'ክፍያው አልተሳካም';

  @override
  String get paymentFailedDesc => 'ክፍያዎን ማረጋገጥ አልቻልንም። በአሳሹ ውስጥ ክፍያውን አጠናቀዋል?';

  @override
  String get checkAgain => 'እንደገና አረጋግጥ';

  @override
  String get goBack => 'ተመለስ';

  @override
  String get completePayment => 'ክፍያውን ያጠናቅቁ';

  @override
  String get completePaymentDesc =>
      'እባክዎ አሁን በተከፈተው የአሳሽ መስኮት ውስጥ ክፍያውን ያጠናቅቁና ወደዚህ ይመለሱ።';

  @override
  String get iHavePaid => 'ከፍያለሁ';

  @override
  String get pleaseFillAllFields => 'እባክዎ ሁሉንም መስኮች ይሙሉ';

  @override
  String get welcomeBack => 'እንኳን በደህና ተመለሱ';

  @override
  String get loginSubtitle => 'ትኩስ የግብርና ምርቶችን ለመግዛትና ትዕዛዞችዎን ለመከታተል ይግቡ።';

  @override
  String get enterYourPassword => 'የይለፍ ቃልዎን ያስገቡ';

  @override
  String get hidePassword => 'የይለፍ ቃል ደብቅ';

  @override
  String get showPassword => 'የይለፍ ቃል አሳይ';

  @override
  String get signingIn => 'በመግባት ላይ...';

  @override
  String get newToGreenAfrica => 'ለGreen Africa Farm አዲስ ነዎት? ';

  @override
  String get createAnAccount => 'መለያ ይፍጠሩ';

  @override
  String get backToHomeTitle => 'ወደ መነሻ ተመለስ';

  @override
  String get farmToMarket => 'ከእርሻ ወደ ገበያ';

  @override
  String get signupSubtitle =>
      'ዛሬውኑ የGreen Africa Farm ማህበረሰብን ይቀላቀሉ። ነፃና ፈጣን ነው!';

  @override
  String get creatingAccount => 'መለያ በመፍጠር ላይ...';

  @override
  String get pleaseFillRequiredFields => 'እባክዎ ሁሉንም አስፈላጊ መስኮች ይሙሉ';

  @override
  String get accountRecovery => 'መለያ መመለስ';

  @override
  String get secureVerification => 'ደህንነቱ የተጠበቀ ማረጋገጫ';

  @override
  String get stepEmail => 'ኢሜይል';

  @override
  String get stepCodeOtp => 'ኮድ (OTP)';

  @override
  String get stepNewPassword => 'አዲስ የይለፍ ቃል';

  @override
  String get forgotPasswordTitle => 'የይለፍ ቃል ረሱ 🔑';

  @override
  String get forgotPasswordDesc =>
      'ባለ 6-አሃዝ የደህንነት ኮድ ለመቀበል የተመዘገበውን ኢሜይልዎን ያስገቡ።';

  @override
  String get sendSixDigitCode => 'ባለ 6-አሃዝ ኮድ ላክ';

  @override
  String get enterVerificationCode => 'የማረጋገጫ ኮድ ያስገቡ 📩';

  @override
  String get otpSentDetailsBefore => 'ባለ 6-አሃዝ የማረጋገጫ ኮድ ወደ ';

  @override
  String get otpSentDetailsAfter => ' ልከናል። ከታች ያስገቡት:';

  @override
  String get sixDigitSecurityCode => 'ባለ 6-አሃዝ የደህንነት ኮድ';

  @override
  String get changeEmail => 'ኢሜይል ቀይር';

  @override
  String resendInSeconds(int seconds) {
    return 'በ$seconds ሰከንድ እንደገና ላክ';
  }

  @override
  String get resendCode => 'ኮዱን እንደገና ላክ';

  @override
  String get verifyCode => 'ኮዱን አረጋግጥ';

  @override
  String get createNewPassword => 'አዲስ የይለፍ ቃል ይፍጠሩ 🔒';

  @override
  String get createNewPasswordDesc =>
      'እባክዎ አዲሱን ደህንነቱ የተጠበቀ የይለፍ ቃል ወይም ፒን ያስገቡ። ቢያንስ 4 ቁምፊዎች መሆን አለበት።';

  @override
  String get newPasswordPin => 'አዲስ የይለፍ ቃል / ፒን';

  @override
  String get enterNewPassword => 'አዲስ የይለፍ ቃል ያስገቡ';

  @override
  String get confirmNewPassword => 'አዲሱን የይለፍ ቃል ያረጋግጡ';

  @override
  String get reEnterNewPassword => 'አዲሱን የይለፍ ቃል በድጋሚ ያስገቡ';

  @override
  String get passwordUpdated => 'የይለፍ ቃሉ ተዘምኗል!';

  @override
  String get passwordUpdatedDesc =>
      'የይለፍ ቃልዎ በተሳካ ሁኔታ ተቀይሯል። አሁን በአዲሱ መረጃ መግባት ይችላሉ።';

  @override
  String get backToLogin => 'ወደ መግቢያ ተመለስ';

  @override
  String get rememberPassword => 'የይለፍ ቃልዎን አስታወሱ? ';

  @override
  String get enterValidEmail => 'እባክዎ ትክክለኛ የኢሜይል አድራሻ ያስገቡ።';

  @override
  String get enterSixDigitCode => 'እባክዎ ሙሉውን ባለ 6-አሃዝ ኮድ ያስገቡ።';

  @override
  String get passwordMinLength => 'የይለፍ ቃል ወይም ፒን ቢያንስ 4 ቁምፊዎች መሆን አለበት።';

  @override
  String get passwordsDoNotMatch => 'የይለፍ ቃሎቹ አይዛመዱም። እባክዎ እንደገና ያስገቡ።';

  @override
  String verificationCodeSentTo(String email) {
    return 'የማረጋገጫ ኮድ ወደ $email ተልኳል';
  }

  @override
  String get codeVerifiedSetPassword =>
      'ኮዱ በተሳካ ሁኔታ ተረጋግጧል! አዲስ የይለፍ ቃልዎን ያዘጋጁ።';

  @override
  String get pleaseEnterOtp => 'እባክዎ የማረጋገጫ ቁጥሩን (OTP) ያስገቡ';

  @override
  String get emailVerifiedLogin => 'ኢሜይሉ ተረጋግጧል! እባክዎ ይግቡ።';

  @override
  String get skip => 'ዝለል';

  @override
  String get next => 'ቀጣይ';

  @override
  String get getStarted => 'ይጀምሩ';

  @override
  String get onboarding1Subtitle => 'የኢትዮጵያ ተፈጥሯዊ ምርቶች';

  @override
  String get onboarding1Title => 'ከደጋው\nትኩስ ምርት';

  @override
  String get onboarding1Desc =>
      'በቀጥታ ከከፍተኛ ቦታዎች ወደ ኩሽናዎ። ትኩስ፣ ተፈጥሯዊ እና ከኬሚካል ነፃ የሆነ ምርት።';

  @override
  String get onboarding2Subtitle => 'ከእርሻ ወደ ገበታ';

  @override
  String get onboarding2Title => 'በ24 ሰዓት\nፈጣን አቅርቦት';

  @override
  String get onboarding2Desc =>
      'ቀልጣፋ የአቅርቦት ሰንሰለታችን ምርትዎ በ24 ሰዓት ውስጥ እንዲደርስዎት ያደርጋል።';

  @override
  String get personalTag => 'የግል';

  @override
  String get securityTag => 'ደህንነት';

  @override
  String get directTag => 'ቀጥታ';

  @override
  String get defaultUserName => 'የGreen Africa Farm ተጠቃሚ';

  @override
  String fieldIsRequired(String field) {
    return '$field ያስፈልጋል';
  }

  @override
  String get profileUpdateFailed => 'መገለጫውን ማዘመን አልተቻለም። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get noOrdersDesc =>
      'እስካሁን ምንም ትዕዛዝ አልሰጡም። ትኩስና ተፈጥሯዊ ምርቶች ወደ በርዎ እንዲደርሱ ግዢ ይጀምሩ።';

  @override
  String get addressHint => 'የመንገድ አድራሻ፣ አፓርታማ፣ ቤት ቁጥር ወዘተ.';

  @override
  String get changePinPassword => 'ፒን እና የይለፍ ቃል ይቀይሩ';

  @override
  String get customerAccountSecurity => 'የደንበኛ መለያ ደህንነት';

  @override
  String accountLabel(String email) {
    return 'መለያ: $email';
  }

  @override
  String get secureOtpViaBrevo => 'በBrevo ደህንነቱ የተጠበቀ የOTP ማረጋገጫ';

  @override
  String get stepVerificationCode => '1. የማረጋገጫ ኮድ (OTP)';

  @override
  String get resend => 'እንደገና ላክ';

  @override
  String get sendCode => 'ኮድ ላክ';

  @override
  String get otpSentCheckInbox =>
      'ባለ 6-አሃዝ ኮድ ወደ ኢሜይልዎ ተልኳል። የገቢ መልዕክት ሳጥንዎን ወይም ስፓም ይፈትሹ።';

  @override
  String get stepNewPinPassword => '2. አዲስ ፒን / የይለፍ ቃል';

  @override
  String get enterNewPinHint => 'አዲስ ፒን ወይም የይለፍ ቃል ያስገቡ (ቢያንስ 4 ቁምፊ)';

  @override
  String get stepConfirmNewPinPassword => '3. አዲሱን ፒን / የይለፍ ቃል ያረጋግጡ';

  @override
  String get reEnterNewPinHint => 'አዲሱን ፒን ወይም የይለፍ ቃል በድጋሚ ያስገቡ';

  @override
  String get updatePinPassword => 'ፒን / የይለፍ ቃል ያዘምኑ';

  @override
  String get securityPinUpdated => 'የደህንነት ፒን ተዘምኗል!';

  @override
  String get securityPinUpdatedDesc => 'የደህንነት ፒንዎ / የይለፍ ቃልዎ በተሳካ ሁኔታ ተዘምኗል።';

  @override
  String get requestCodeFirst => 'እባክዎ መጀመሪያ የማረጋገጫ ኮድ ይጠይቁ።';

  @override
  String get pinMinLength => 'ፒን / የይለፍ ቃል ቢያንስ 4 አሃዞች ወይም ቁምፊዎች መሆን አለበት።';

  @override
  String get pinsDoNotMatch => 'አዲሶቹ ፒኖች አይዛመዱም። እባክዎ እንደገና ያስገቡ።';

  @override
  String get connectOrderGrow => 'ይገናኙ • ይዘዙ • ያሳድጉ';

  @override
  String get aboutTitle => 'ስለ እኛ';

  @override
  String get aboutUs => 'ስለ እኛ';

  @override
  String get theProblemWeSaw => 'ያየነው ችግር';

  @override
  String get ourMission => 'ተልዕኳችን';

  @override
  String get whatWeOffer => 'በአንድ ዲጂታል ጣሪያ ሥር የምናቀርበው';

  @override
  String get whyFarmersChoose => 'ገበሬዎች ለምን Green Africa Farmን ይመርጣሉ';

  @override
  String get whoIsItFor => 'Green Africa Farm ለማን ነው?';

  @override
  String get ourCoreValues => 'ዋና እሴቶቻችን';

  @override
  String get honestyTitle => 'ታማኝነት';

  @override
  String get honestyDesc => 'እያንዳንዱ የምርት መለያ፣ የአገልግሎት ጊዜ እና ዋጋ ግልጽ ነው።';

  @override
  String get reliabilityTitle => 'አስተማማኝነት';

  @override
  String get reliabilityDesc => '«ሐሙስ እናደርሳለን» ካልን በተባለው ቀን እናደርሳለን።';

  @override
  String get inclusivityTitle => 'አካታችነት';

  @override
  String get inclusivityDesc =>
      'አንድ ኤከር ያለውንም ሆነ መቶ ኤከር ያለውን ገበሬ በእኩልነት እናገለግላለን።';

  @override
  String get innovationTitle => 'ፈጠራ';

  @override
  String get innovationDesc =>
      'የዘር መዝሪያ ቀን መቁጠሪያዎችንና የእንስሳት ጤና ማስታወሻዎችን በቋሚነት እንጨምራለን።';

  @override
  String get ourPromise => 'ለእርስዎ የምንገባው ቃል';

  @override
  String get joinMovement => 'የGreen Africa Farm ንቅናቄን ይቀላቀሉ';

  @override
  String get followUs => 'ይከተሉን';

  @override
  String get legal => 'ህጋዊ መረጃ';

  @override
  String get termsOfService => 'የአገልግሎት ውሎች';

  @override
  String get privacyPolicy => 'የግላዊነት ፖሊሲ';

  @override
  String get allRightsReserved => '© 2026 Green Africa Farm። መብቱ በህግ የተጠበቀ ነው።';

  @override
  String get chatWithMerchants => 'ከነጋዴዎች ጋር ይወያዩ';

  @override
  String get chatGatekeeperDesc =>
      'ጥያቄዎችን ለመላክ፣ ስለ ግብርና ግብዓቶች ለመጠየቅና ከተረጋገጡ አቅራቢዎች ጋር በቀጥታ ለመደራደር ይግቡ።';

  @override
  String get loginToStartChatting => 'ውይይት ለመጀመር ይግቡ';

  @override
  String get unableToLoadMessages => 'መልዕክቶችን መጫን አልተቻለም';

  @override
  String get checkNetworkTryAgain => 'እባክዎ የኢንተርኔት ግንኙነትዎን ያረጋግጡና እንደገና ይሞክሩ።';

  @override
  String get noConversationsYet => 'እስካሁን ምንም ውይይቶች የሉም';

  @override
  String get noConversationsDesc =>
      'የተረጋገጡ የግብርና አቅራቢዎችን ይመልከቱና ስለ ዋጋ እና ትዕዛዝ ለመነጋገር ከማንኛውም ምርት ገጽ ውይይት ይጀምሩ።';

  @override
  String get exploreMarketplace => 'ገበያውን ያስሱ';

  @override
  String nProductsDiscussed(int count) {
    return '$count ምርቶች ተወያይተዋል';
  }

  @override
  String get moaVerified => 'በግብርና ሚኒስቴር የተረጋገጠ';

  @override
  String get customerRole => 'ደንበኛ';

  @override
  String get monitorMode => 'ክትትል';

  @override
  String get noMessagesYet => 'እስካሁን መልዕክቶች የሉም';

  @override
  String get startConversation => 'ውይይቱን ይጀምሩ!';

  @override
  String get typeMessageHint => 'መልዕክት ይጻፉ...';

  @override
  String get superAdminMonitorBanner =>
      'የሱፐር አድሚን የንባብ ብቻ ክትትል ሁነታ • ደንበኛ (ቀኝ) • ነጋዴ (ግራ)';

  @override
  String get noProductsDiscussed => 'ውይይት የተደረገበት ምርት የለም';

  @override
  String get failedToLoadThreads => 'የምርት ውይይቶችን መጫን አልተቻለም';

  @override
  String get startConversationHint => 'ውይይት ይጀምሩ...';

  @override
  String get productFallback => 'ምርት';

  @override
  String get filtersLabel => 'ማጣሪያዎች';

  @override
  String get sortByPrefix => 'ደርድር: ';

  @override
  String get lowHigh => 'ዝቅተኛ-ከፍተኛ';

  @override
  String get highLow => 'ከፍተኛ-ዝቅተኛ';

  @override
  String get chatNotAvailable => 'ለዚህ ምርት ውይይት አይገኝም';

  @override
  String get chatLabel => 'ውይይት';

  @override
  String get noProductsAvailable => 'ምንም ምርቶች አይገኙም';

  @override
  String get noSurprisePicks => 'ምንም ልዩ ምርጫዎች የሉም';

  @override
  String get surprisePicksLine1 => 'ልዩ\n';

  @override
  String get surprisePicksLine2 => 'ምርጫዎች!';

  @override
  String get surprisePicksDrawerDesc => 'በልዩ ምርጫነት የተመረጡ ምርጥ ምርቶች ስብስብ።';

  @override
  String get errorLoadingNewArrivals => 'አዳዲስ የገቡ ምርቶችን መጫን አልተቻለም';

  @override
  String get noNewArrivalsAvailable => 'አዲስ የገቡ ምርቶች የሉም';

  @override
  String nNewArrivals(int count) {
    return '$count አዳዲስ የገቡ';
  }

  @override
  String get noNewArrivals => 'አዳዲስ ምርቶች የሉም';

  @override
  String get checkBackSoon => 'ለአዳዲስ ምርቶች በቅርቡ ይመለሱ';

  @override
  String get yesterday => 'ትላንት';

  @override
  String minutesAgo(int count) {
    return 'ከ$count ደቂቃ በፊት';
  }

  @override
  String hoursAgo(int count) {
    return 'ከ$count ሰዓት በፊት';
  }

  @override
  String daysAgo(int count) {
    return 'ከ$count ቀን በፊት';
  }

  @override
  String get adsTitle => 'ማስታወቂያዎች';

  @override
  String get errorLoadingAds => 'ማስታወቂያዎችን መጫን አልተቻለም';

  @override
  String get noAdsAvailable => 'ምንም ማስታወቂያዎች የሉም';

  @override
  String get adDetails => 'የማስታወቂያ ዝርዝር';

  @override
  String addedToCartTitle(String title) {
    return '$title ወደ ቅርጫት ታክሏል';
  }

  @override
  String get gallery => 'ጋለሪ';

  @override
  String get relatedAds => 'ተዛማጅ ማስታወቂያዎች';

  @override
  String errorWithMessage(String message) {
    return 'ስህተት: $message';
  }
}
