// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appName => 'ግሪን አፍሪካ ፋርም (Green Africa Farm)';

  @override
  String get tagline => 'የተፈጥሮ እና ኦርጋኒክ ምርቶች መገበያያ';

  @override
  String get signIn => 'ይግቡ';

  @override
  String get signUp => 'ይመዝገቡ';

  @override
  String get createAccount => 'አካውንት ይፍጠሩ';

  @override
  String get logout => 'ይውጡ';

  @override
  String get email => 'የኢሜይል አድራሻ';

  @override
  String get password => 'የይለፍ ቃል';

  @override
  String get forgotPassword => 'የይለፍ ቃል ረሱ?';

  @override
  String get firstName => 'ስም';

  @override
  String get lastName => 'የአባት ስም';

  @override
  String get mobile => 'ስልክ ቁጥር';

  @override
  String get sendResetLink => 'የማስተካከያ ማስፈንጠሪያ ላክ';

  @override
  String get resetPassword => 'የይለፍ ቃል ቀይር';

  @override
  String get verifyEmail => 'ኢሜይል ያረጋግጡ';

  @override
  String get verify => 'አረጋግጥ';

  @override
  String otpSentTo(String email) {
    return 'ወደ $email የተላከውን የማረጋገጫ ኮድ ያስገቡ';
  }

  @override
  String get alreadyHaveAccount => 'ቀደም ሲል አካውንት አለዎት?';

  @override
  String get dontHaveAccount => 'አካውንት የለዎትም?';

  @override
  String get login => 'ግባ';

  @override
  String get orContinueWith => 'ወይም';

  @override
  String get continueWithGoogle => 'በGoogle ይቀጥሉ';

  @override
  String get home => 'ዋና ገጽ';

  @override
  String get categories => 'ምድቦች';

  @override
  String get saved => 'የተወደዱ';

  @override
  String get cart => 'ቅርጫት';

  @override
  String get profile => 'መገለጫ';

  @override
  String get messages => 'መልእክቶች';

  @override
  String get freshMarket => 'ትኩስ ገበያ';

  @override
  String get harvestCategories => 'የምርት ምድቦች';

  @override
  String get freshHarvest => 'ትኩስ ምርት';

  @override
  String get seeAll => 'ሁሉንም ይመልከቱ';

  @override
  String get noProductsYet => 'እስካሁን ምንም ምርት የለም';

  @override
  String get noProductsDesc => 'ምርቶች ሲፈቀዱ እዚህ ይታያሉ።';

  @override
  String get retry => 'እንደገና ሞክር';

  @override
  String get addToCart => 'ወደ ቅርጫት ጨምር';

  @override
  String get proceedToCheckout => 'ወደ ክፍያ ሂድ';

  @override
  String get myCart => 'የእኔ ቅርጫት';

  @override
  String get emptyCart => 'ቅርጫትዎ ባዶ ነው';

  @override
  String get clearCart => 'ቅርጫቱን አጽዳ';

  @override
  String get totalAmount => 'ጠቅላላ ድምር';

  @override
  String get deliveryFee => 'የማድረሻ ክፍያ';

  @override
  String get free => 'ነጻ';

  @override
  String get subtotal => 'ንዑስ ድምር';

  @override
  String get savedHarvest => 'የተቀመጡ ምርቶች';

  @override
  String get noSavedItems => 'ምንም የተቀመጠ ምርት የለም';

  @override
  String get harvestProfile => 'የአባል መገለጫ';

  @override
  String get myOrders => 'የእኔ ትዕዛዞች';

  @override
  String get deliveryAddresses => 'የማድረሻ አድራሻዎች';

  @override
  String get appLanguage => 'የመተግበሪያ ቋንቋ';

  @override
  String get aboutGreenAfrica => 'ስለ ግሪን አፍሪካ ፋርም';

  @override
  String get noOrdersYet => 'እስካሁን ምንም ትዕዛዝ የለም';

  @override
  String get startShopping => 'ግዢ ይጀምሩ';

  @override
  String get checkout => 'ክፍያ ፈጽም';

  @override
  String get orderSummary => 'የትዕዛዝ ማጠቃለያ';

  @override
  String get shippingInfo => 'የማድረሻ መረጃ';

  @override
  String payViaChapa(String amount) {
    return '$amount ብር በቻፓ ይክፈሉ';
  }

  @override
  String get securePayment => 'በቻፓ የተጠበቀ አስተማማኝ ክፍያ';

  @override
  String get selectLanguage => 'ቋንቋ ይምረጡ';

  @override
  String get saveLanguage => 'ቋንቋ አስቀምጥ';

  @override
  String get languageUpdated => 'ቋንቋው ተቀይሯል';

  @override
  String get shippingAddress => 'የማድረሻ አድራሻ';

  @override
  String get saveAddress => 'አድራሻ መዝግብ';

  @override
  String get addressSaved => 'አድራሻው ተመዝግቧል!';

  @override
  String get addressInfo => 'ይህ አድራሻ ለሁሉም ትዕዛዞችዎ ነባሪ የማድረሻ አድራሻ ሆኖ ያገለግላል።';

  @override
  String get name => 'ስም';

  @override
  String get phone => 'ስልክ';

  @override
  String get address => 'አድራሻ';

  @override
  String get city => 'ከተማ';

  @override
  String get country => 'ሀገር';

  @override
  String get aboutThisHarvest => 'ስለዚህ ምርት ዝርዝር';

  @override
  String get moreFromFarm => 'ተጨማሪ ከዚህ እርሻ';

  @override
  String get readyToOrder => 'ለማዘዝ ተዘጋጅተዋል?';

  @override
  String get signInToOrder => 'የተቀመጡ እቃዎችን ለማየትና የእርሻ ትኩስ ምርቶችን ለማዘዝ ይግቡ።';

  @override
  String get welcomeToGreenAfrica => 'እንኳን ወደ ግሪን አፍሪካ ፋርም ገበያ በደህና መጡ';

  @override
  String get signInToAccess => 'አካውንትዎን፣ ትዕዛዞችዎን እና አድራሻዎችዎን ለማግኘት ይግቡ።';

  @override
  String get continueBrowsing => 'እንደ እንግዳ ይቀጥሉ';

  @override
  String get farmSupport => 'ውይይት';

  @override
  String get harvestPicks => 'ምርጥ ምርቶች!';

  @override
  String get surprisePicks => 'ልዩ ምርቶች!';

  @override
  String get premiumQuality => 'ለእርስዎ የተመረጡ ጥራት ያላቸው የግብርና ምርቶች።';

  @override
  String get limitedOffers => 'ልዩ ቅናሾች';

  @override
  String get weeklyHarvest => 'የሳምንቱ ትኩስ ምርቶች';

  @override
  String get freshPicks => 'ትኩስ ምርጫዎች';

  @override
  String get trending => 'ተወዳጅ';

  @override
  String get newArrivals => 'አዳዲስ የገቡ';

  @override
  String get bestOffers => 'ምርጥ ቅናሾች';

  @override
  String get exploreMore => 'ተጨማሪ ይመልከቱ';

  @override
  String get searchHint => 'ትኩስ ምርቶችን እዚህ ይፈልጉ...';

  @override
  String get popular => 'ተወዳጅ';

  @override
  String get topRated => 'ከፍተኛ ደረጃ';

  @override
  String get lowestPrice => 'ዝቅተኛ ዋጋ';

  @override
  String get newest => 'አዳዲስ';

  @override
  String get addedToSaved => 'ከተወደዱት ጋር ተካቷል';

  @override
  String get removedFromSaved => 'ከተወደዱት ተሰርዟል';

  @override
  String get addedToCart => 'ወደ ቅርጫት ገብቷል!';

  @override
  String get goToCart => 'ወደ ቅርጫት ሂድ';

  @override
  String get continueShopping => 'ግዢ ቀጥል';

  @override
  String get version => 'ስሪት 1.0.0 (የተረጋጋ)';

  @override
  String get order => 'ትዕዛዝ';

  @override
  String get items => 'እቃዎች';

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
  String get editProfile => 'መገለጫ አርትዕ';

  @override
  String get fullName => 'ሙሉ ስም';

  @override
  String get professionalRole => 'የስራ ዘርፍ / ሚና';

  @override
  String get saveChanges => 'ለውጦችን መዝግብ';

  @override
  String get profileUpdated => 'መገለጫዎ በትክክል ተሻሽሏል!';

  @override
  String get cancel => 'ይቅር';

  @override
  String get clearAll => 'ሁሉንም አጽዳ';

  @override
  String get clearList => 'ዝርዝሩ ይጥፋ?';

  @override
  String get clearListConfirm => 'ሁሉንም የተቀመጡ ምርቶች መሰረዝ እንደሚፈልጉ እርግጠኛ ነዎት?';

  @override
  String get removed => 'ተሰርዟል';

  @override
  String get noProductsInCategory => 'በዚህ ምድብ ውስጥ ምንም ምርት የለም';

  @override
  String get filterBy => 'አጣራ';

  @override
  String get organic => 'ተፈጥሯዊ (ኦርጋኒክ)';

  @override
  String get seasonal => 'ወቅታዊ';

  @override
  String get allCategories => 'ሁሉም ምድቦች';

  @override
  String get all => 'ሁሉም';

  @override
  String get filterAZ => 'ከሀ - ፐ';

  @override
  String get swipeCategoriesHint => 'ምድቦችን ወደ ጎን ያንሸራትቱ • ለማደስ ወደ ታች ይጎትቱ';

  @override
  String get noProductsMatchSearch => 'ከፍለጋዎ ጋር የሚዛመድ ምንም ምርት የለም';

  @override
  String get tryAnotherCategory => 'እባክዎን ሌላ ምድብ ወይም ፍለጋ ይሞክሩ።';

  @override
  String get clearFilters => 'ማጣሪያዎችን አጽዳ';

  @override
  String get merchantDashboard => 'የነጋዴ ዳሽቦርድ';

  @override
  String get becomeMerchant => 'ነጋዴ / ሻጭ ይሁኑ';

  @override
  String get editProfileInfo => 'የመገለጫ መረጃን ያርትዑ';

  @override
  String get changeSecurityPin => 'የደህንነት ፒን / የይለፍ ቃል ቀይር';

  @override
  String get merchantCustomerChats => 'የነጋዴ እና የደንበኛ ውይይቶች';

  @override
  String get signOutTitle => 'መውጣት ይፈልጋሉ?';

  @override
  String get signOutConfirm => 'ከግሪን አፍሪካ ፋርም መለያዎ መውጣት እንደሚፈልጉ እርግጠኛ ነዎት?';

  @override
  String get signOut => 'ውጣ';

  @override
  String get messageMerchant => 'ነጋዴውን ያነጋግሩ';

  @override
  String get connecting => 'በመገናኘት ላይ...';

  @override
  String get emailCannotBeChanged => 'የኢሜይል አድራሻ የተረጋገጠ በመሆኑ መቀየር አይቻልም።';

  @override
  String get orSellWithUs => 'ወይም ከእኛ ጋር ይሽጡ';

  @override
  String get merchantPortalBtn => 'የነጋዴ ፖርታል (ይግቡ / ይመዝገቡ)';

  @override
  String get description => 'መግለጫ';

  @override
  String get specifications => 'ዝርዝር መግለጫዎች';

  @override
  String get relatedProducts => 'ተመሳሳይ ምርቶች';

  @override
  String get unit => 'መለኪያ';

  @override
  String get stock => 'ክምችት';

  @override
  String get quantity => 'ብዛት';
}
