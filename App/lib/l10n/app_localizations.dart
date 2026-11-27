import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';
import 'app_localizations_om.dart';
import 'app_localizations_so.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
    Locale('om'),
    Locale('so'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Green Africa Farm'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Organic Lifestyle'**
  String get tagline;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobile;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @verifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify Email'**
  String get verifyEmail;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'Enter the OTP sent to {email}'**
  String otpSentTo(String email);

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orContinueWith;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @freshMarket.
  ///
  /// In en, this message translates to:
  /// **'Fresh Market'**
  String get freshMarket;

  /// No description provided for @harvestCategories.
  ///
  /// In en, this message translates to:
  /// **'Harvest Categories'**
  String get harvestCategories;

  /// No description provided for @freshHarvest.
  ///
  /// In en, this message translates to:
  /// **'Fresh Harvest'**
  String get freshHarvest;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @noProductsYet.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get noProductsYet;

  /// No description provided for @noProductsDesc.
  ///
  /// In en, this message translates to:
  /// **'Products will appear here once they are approved.'**
  String get noProductsDesc;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'ADD TO CART'**
  String get addToCart;

  /// No description provided for @proceedToCheckout.
  ///
  /// In en, this message translates to:
  /// **'PROCEED TO CHECKOUT'**
  String get proceedToCheckout;

  /// No description provided for @myCart.
  ///
  /// In en, this message translates to:
  /// **'My Cart'**
  String get myCart;

  /// No description provided for @emptyCart.
  ///
  /// In en, this message translates to:
  /// **'Your basket is empty'**
  String get emptyCart;

  /// No description provided for @clearCart.
  ///
  /// In en, this message translates to:
  /// **'Clear Cart'**
  String get clearCart;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @deliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery Fee'**
  String get deliveryFee;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get free;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @savedHarvest.
  ///
  /// In en, this message translates to:
  /// **'Saved Harvest'**
  String get savedHarvest;

  /// No description provided for @noSavedItems.
  ///
  /// In en, this message translates to:
  /// **'No saved items yet'**
  String get noSavedItems;

  /// No description provided for @harvestProfile.
  ///
  /// In en, this message translates to:
  /// **'Harvest Profile'**
  String get harvestProfile;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My Harvest Orders'**
  String get myOrders;

  /// No description provided for @deliveryAddresses.
  ///
  /// In en, this message translates to:
  /// **'Delivery Addresses'**
  String get deliveryAddresses;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @aboutGreenAfrica.
  ///
  /// In en, this message translates to:
  /// **'About Green Africa Farm'**
  String get aboutGreenAfrica;

  /// No description provided for @noOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'No Orders Yet'**
  String get noOrdersYet;

  /// No description provided for @startShopping.
  ///
  /// In en, this message translates to:
  /// **'START SHOPPING'**
  String get startShopping;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @orderSummary.
  ///
  /// In en, this message translates to:
  /// **'Order Summary'**
  String get orderSummary;

  /// No description provided for @shippingInfo.
  ///
  /// In en, this message translates to:
  /// **'Shipping Information'**
  String get shippingInfo;

  /// No description provided for @payViaChapa.
  ///
  /// In en, this message translates to:
  /// **'PAY {amount} ETB via Chapa'**
  String payViaChapa(String amount);

  /// No description provided for @securePayment.
  ///
  /// In en, this message translates to:
  /// **'Secure payment powered by Chapa'**
  String get securePayment;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @saveLanguage.
  ///
  /// In en, this message translates to:
  /// **'Save Language'**
  String get saveLanguage;

  /// No description provided for @languageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Language updated'**
  String get languageUpdated;

  /// No description provided for @shippingAddress.
  ///
  /// In en, this message translates to:
  /// **'Shipping Address'**
  String get shippingAddress;

  /// No description provided for @saveAddress.
  ///
  /// In en, this message translates to:
  /// **'Save Address'**
  String get saveAddress;

  /// No description provided for @addressSaved.
  ///
  /// In en, this message translates to:
  /// **'Address saved!'**
  String get addressSaved;

  /// No description provided for @addressInfo.
  ///
  /// In en, this message translates to:
  /// **'This address will be used as your default shipping address for all orders.'**
  String get addressInfo;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @aboutThisHarvest.
  ///
  /// In en, this message translates to:
  /// **'About this Harvest'**
  String get aboutThisHarvest;

  /// No description provided for @moreFromFarm.
  ///
  /// In en, this message translates to:
  /// **'More from this Farm'**
  String get moreFromFarm;

  /// No description provided for @readyToOrder.
  ///
  /// In en, this message translates to:
  /// **'Ready to order?'**
  String get readyToOrder;

  /// No description provided for @signInToOrder.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your saved items and complete your farm-fresh order.'**
  String get signInToOrder;

  /// No description provided for @welcomeToGreenAfrica.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Green Africa Farm'**
  String get welcomeToGreenAfrica;

  /// No description provided for @signInToAccess.
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your account, orders, and addresses.'**
  String get signInToAccess;

  /// No description provided for @continueBrowsing.
  ///
  /// In en, this message translates to:
  /// **'Continue browsing as guest'**
  String get continueBrowsing;

  /// No description provided for @farmSupport.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get farmSupport;

  /// No description provided for @harvestPicks.
  ///
  /// In en, this message translates to:
  /// **'Harvest Picks!'**
  String get harvestPicks;

  /// No description provided for @surprisePicks.
  ///
  /// In en, this message translates to:
  /// **'Surprise Picks!'**
  String get surprisePicks;

  /// No description provided for @premiumQuality.
  ///
  /// In en, this message translates to:
  /// **'Premium quality produce selected for your lifestyle.'**
  String get premiumQuality;

  /// No description provided for @limitedOffers.
  ///
  /// In en, this message translates to:
  /// **'LIMITED OFFERS'**
  String get limitedOffers;

  /// No description provided for @weeklyHarvest.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY HARVEST'**
  String get weeklyHarvest;

  /// No description provided for @freshPicks.
  ///
  /// In en, this message translates to:
  /// **'Fresh Picks'**
  String get freshPicks;

  /// No description provided for @trending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get trending;

  /// No description provided for @newArrivals.
  ///
  /// In en, this message translates to:
  /// **'New Arrivals'**
  String get newArrivals;

  /// No description provided for @bestOffers.
  ///
  /// In en, this message translates to:
  /// **'Best Offers'**
  String get bestOffers;

  /// No description provided for @exploreMore.
  ///
  /// In en, this message translates to:
  /// **'Explore More'**
  String get exploreMore;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search fresh produce...'**
  String get searchHint;

  /// No description provided for @popular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get popular;

  /// No description provided for @topRated.
  ///
  /// In en, this message translates to:
  /// **'Top Rated'**
  String get topRated;

  /// No description provided for @lowestPrice.
  ///
  /// In en, this message translates to:
  /// **'Lowest Price'**
  String get lowestPrice;

  /// No description provided for @newest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get newest;

  /// No description provided for @addedToSaved.
  ///
  /// In en, this message translates to:
  /// **'Added to Saved'**
  String get addedToSaved;

  /// No description provided for @removedFromSaved.
  ///
  /// In en, this message translates to:
  /// **'Removed from Saved'**
  String get removedFromSaved;

  /// No description provided for @addedToCart.
  ///
  /// In en, this message translates to:
  /// **'Added to Cart!'**
  String get addedToCart;

  /// No description provided for @goToCart.
  ///
  /// In en, this message translates to:
  /// **'GO TO CART'**
  String get goToCart;

  /// No description provided for @continueShopping.
  ///
  /// In en, this message translates to:
  /// **'Continue Shopping'**
  String get continueShopping;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0 (Stable)'**
  String get version;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'items'**
  String get items;

  /// No description provided for @orderStatus.
  ///
  /// In en, this message translates to:
  /// **'Order Status'**
  String get orderStatus;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @assigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get assigned;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @delivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @professionalRole.
  ///
  /// In en, this message translates to:
  /// **'Professional Role'**
  String get professionalRole;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'SAVE CHANGES'**
  String get saveChanges;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile Updated Successfully!'**
  String get profileUpdated;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @clearList.
  ///
  /// In en, this message translates to:
  /// **'Clear List?'**
  String get clearList;

  /// No description provided for @clearListConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove all items from your saved harvest?'**
  String get clearListConfirm;

  /// No description provided for @removed.
  ///
  /// In en, this message translates to:
  /// **'removed'**
  String get removed;

  /// No description provided for @noProductsInCategory.
  ///
  /// In en, this message translates to:
  /// **'No products in this category'**
  String get noProductsInCategory;

  /// No description provided for @filterBy.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterBy;

  /// No description provided for @organic.
  ///
  /// In en, this message translates to:
  /// **'Organic'**
  String get organic;

  /// No description provided for @seasonal.
  ///
  /// In en, this message translates to:
  /// **'Seasonal'**
  String get seasonal;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get allCategories;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @filterAZ.
  ///
  /// In en, this message translates to:
  /// **'A-Z'**
  String get filterAZ;

  /// No description provided for @swipeCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe categories • Pull to refresh'**
  String get swipeCategoriesHint;

  /// No description provided for @noProductsMatchSearch.
  ///
  /// In en, this message translates to:
  /// **'No products match your search'**
  String get noProductsMatchSearch;

  /// No description provided for @tryAnotherCategory.
  ///
  /// In en, this message translates to:
  /// **'Try another category, subcategory, or filter.'**
  String get tryAnotherCategory;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @merchantDashboard.
  ///
  /// In en, this message translates to:
  /// **'Merchant Dashboard'**
  String get merchantDashboard;

  /// No description provided for @becomeMerchant.
  ///
  /// In en, this message translates to:
  /// **'Become a Merchant / Seller'**
  String get becomeMerchant;

  /// No description provided for @editProfileInfo.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile Information'**
  String get editProfileInfo;

  /// No description provided for @changeSecurityPin.
  ///
  /// In en, this message translates to:
  /// **'Change Security PIN / Password'**
  String get changeSecurityPin;

  /// No description provided for @merchantCustomerChats.
  ///
  /// In en, this message translates to:
  /// **'Merchant & Customer Chats'**
  String get merchantCustomerChats;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Out?'**
  String get signOutTitle;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out of your Green Africa Farm account?'**
  String get signOutConfirm;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @messageMerchant.
  ///
  /// In en, this message translates to:
  /// **'MESSAGE MERCHANT'**
  String get messageMerchant;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'CONNECTING...'**
  String get connecting;

  /// No description provided for @emailCannotBeChanged.
  ///
  /// In en, this message translates to:
  /// **'Email address is verified and cannot be changed.'**
  String get emailCannotBeChanged;

  /// No description provided for @orSellWithUs.
  ///
  /// In en, this message translates to:
  /// **'OR SELL WITH US'**
  String get orSellWithUs;

  /// No description provided for @merchantPortalBtn.
  ///
  /// In en, this message translates to:
  /// **'Merchant Portal (Sign In / Register)'**
  String get merchantPortalBtn;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @specifications.
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get specifications;

  /// No description provided for @relatedProducts.
  ///
  /// In en, this message translates to:
  /// **'Related Products'**
  String get relatedProducts;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @viewAllProducts.
  ///
  /// In en, this message translates to:
  /// **'View All Products'**
  String get viewAllProducts;

  /// No description provided for @noNewNotifications.
  ///
  /// In en, this message translates to:
  /// **'No new notifications'**
  String get noNewNotifications;

  /// No description provided for @searchProductsCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Search products, brands or categories...'**
  String get searchProductsCategoriesHint;

  /// No description provided for @searchProductsModelsHint.
  ///
  /// In en, this message translates to:
  /// **'Search products, brands, models...'**
  String get searchProductsModelsHint;

  /// No description provided for @popularProducts.
  ///
  /// In en, this message translates to:
  /// **'Popular Products'**
  String get popularProducts;

  /// No description provided for @moreToExplore.
  ///
  /// In en, this message translates to:
  /// **'More to Explore'**
  String get moreToExplore;

  /// No description provided for @shopNow.
  ///
  /// In en, this message translates to:
  /// **'Shop Now'**
  String get shopNow;

  /// No description provided for @heroSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'Fresh & Quality\nProducts'**
  String get heroSlide1Title;

  /// No description provided for @heroSlide1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'From Africa to Your Home'**
  String get heroSlide1Subtitle;

  /// No description provided for @heroSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'Find Your Next\nVehicle'**
  String get heroSlide2Title;

  /// No description provided for @heroSlide2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Cars, Trucks & Motorbikes'**
  String get heroSlide2Subtitle;

  /// No description provided for @heroSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'Technology Made\nAccessible'**
  String get heroSlide3Title;

  /// No description provided for @heroSlide3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Smartphones, Laptops & More'**
  String get heroSlide3Subtitle;

  /// No description provided for @heroSlide4Title.
  ///
  /// In en, this message translates to:
  /// **'Make Your Home\nBetter'**
  String get heroSlide4Title;

  /// No description provided for @heroSlide4Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Modern Furniture & Living'**
  String get heroSlide4Subtitle;

  /// No description provided for @heroSlide5Title.
  ///
  /// In en, this message translates to:
  /// **'Discover Your\nNext Property'**
  String get heroSlide5Title;

  /// No description provided for @heroSlide5Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Warehouses, Land & Homes'**
  String get heroSlide5Subtitle;

  /// No description provided for @whatAreYouLookingFor.
  ///
  /// In en, this message translates to:
  /// **'What are you looking for?'**
  String get whatAreYouLookingFor;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// No description provided for @priceRange.
  ///
  /// In en, this message translates to:
  /// **'Price range'**
  String get priceRange;

  /// No description provided for @choosePriceRangeDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose a range (ETB). Products update instantly.'**
  String get choosePriceRangeDesc;

  /// No description provided for @allPrices.
  ///
  /// In en, this message translates to:
  /// **'All prices'**
  String get allPrices;

  /// No description provided for @noPriceFilter.
  ///
  /// In en, this message translates to:
  /// **'No price filter'**
  String get noPriceFilter;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @priceBucket0To500.
  ///
  /// In en, this message translates to:
  /// **'0 – 500 ETB'**
  String get priceBucket0To500;

  /// No description provided for @priceBucket500To1K.
  ///
  /// In en, this message translates to:
  /// **'500 – 1,000 ETB'**
  String get priceBucket500To1K;

  /// No description provided for @priceBucket1KTo5K.
  ///
  /// In en, this message translates to:
  /// **'1,000 – 5,000 ETB'**
  String get priceBucket1KTo5K;

  /// No description provided for @priceBucket5KTo10K.
  ///
  /// In en, this message translates to:
  /// **'5,000 – 10,000 ETB'**
  String get priceBucket5KTo10K;

  /// No description provided for @priceBucket10KTo50K.
  ///
  /// In en, this message translates to:
  /// **'10,000 – 50,000 ETB'**
  String get priceBucket10KTo50K;

  /// No description provided for @priceBucket50KPlus.
  ///
  /// In en, this message translates to:
  /// **'50,000+ ETB'**
  String get priceBucket50KPlus;

  /// No description provided for @subcategories.
  ///
  /// In en, this message translates to:
  /// **'Subcategories'**
  String get subcategories;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Oops! Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Product link copied to clipboard!'**
  String get linkCopied;

  /// No description provided for @managingThisProduct.
  ///
  /// In en, this message translates to:
  /// **'You are managing this product'**
  String get managingThisProduct;

  /// No description provided for @couldNotStartChat.
  ///
  /// In en, this message translates to:
  /// **'Could not initiate chat with Marketplace Admin'**
  String get couldNotStartChat;

  /// No description provided for @perUnit.
  ///
  /// In en, this message translates to:
  /// **'/ per {unit}'**
  String perUnit(String unit);

  /// No description provided for @discountOff.
  ///
  /// In en, this message translates to:
  /// **'{percent} OFF'**
  String discountOff(String percent);

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get inStock;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get outOfStock;

  /// No description provided for @nAvailable.
  ///
  /// In en, this message translates to:
  /// **'• {count} available'**
  String nAvailable(int count);

  /// No description provided for @availableToOrder.
  ///
  /// In en, this message translates to:
  /// **'• Available to order'**
  String get availableToOrder;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'• Unavailable'**
  String get unavailable;

  /// No description provided for @moreFromThisSeller.
  ///
  /// In en, this message translates to:
  /// **'More from this Seller'**
  String get moreFromThisSeller;

  /// No description provided for @contactSeller.
  ///
  /// In en, this message translates to:
  /// **'Contact Seller'**
  String get contactSeller;

  /// No description provided for @vehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Details'**
  String get vehicleDetails;

  /// No description provided for @propertyDetails.
  ///
  /// In en, this message translates to:
  /// **'Property Details'**
  String get propertyDetails;

  /// No description provided for @deviceSpecifications.
  ///
  /// In en, this message translates to:
  /// **'Device Specifications'**
  String get deviceSpecifications;

  /// No description provided for @technicalSpecifications.
  ///
  /// In en, this message translates to:
  /// **'Technical Specifications'**
  String get technicalSpecifications;

  /// No description provided for @furnitureApplianceDetails.
  ///
  /// In en, this message translates to:
  /// **'Furniture & Appliance Details'**
  String get furnitureApplianceDetails;

  /// No description provided for @aboutThisFruit.
  ///
  /// In en, this message translates to:
  /// **'About this Fruit'**
  String get aboutThisFruit;

  /// No description provided for @productDetails.
  ///
  /// In en, this message translates to:
  /// **'Product Details'**
  String get productDetails;

  /// No description provided for @verifiedVehicle.
  ///
  /// In en, this message translates to:
  /// **'Verified Vehicle'**
  String get verifiedVehicle;

  /// No description provided for @realEstate.
  ///
  /// In en, this message translates to:
  /// **'Real Estate'**
  String get realEstate;

  /// No description provided for @mobileDevice.
  ///
  /// In en, this message translates to:
  /// **'Mobile Device'**
  String get mobileDevice;

  /// No description provided for @electronicsTech.
  ///
  /// In en, this message translates to:
  /// **'Electronics & Tech'**
  String get electronicsTech;

  /// No description provided for @furnitureLiving.
  ///
  /// In en, this message translates to:
  /// **'Furniture & Living'**
  String get furnitureLiving;

  /// No description provided for @freshHarvestPack.
  ///
  /// In en, this message translates to:
  /// **'Fresh Harvest Pack'**
  String get freshHarvestPack;

  /// No description provided for @verifiedListing.
  ///
  /// In en, this message translates to:
  /// **'Verified Listing'**
  String get verifiedListing;

  /// No description provided for @inspectedReady.
  ///
  /// In en, this message translates to:
  /// **'Inspected & Ready'**
  String get inspectedReady;

  /// No description provided for @primeLocation.
  ///
  /// In en, this message translates to:
  /// **'Prime Location'**
  String get primeLocation;

  /// No description provided for @originalTested.
  ///
  /// In en, this message translates to:
  /// **'Original Tested'**
  String get originalTested;

  /// No description provided for @qualityTested.
  ///
  /// In en, this message translates to:
  /// **'Quality Tested'**
  String get qualityTested;

  /// No description provided for @qualityCraftsmanship.
  ///
  /// In en, this message translates to:
  /// **'Quality Craftsmanship'**
  String get qualityCraftsmanship;

  /// No description provided for @readyForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Ready for delivery'**
  String get readyForDelivery;

  /// No description provided for @yearModel.
  ///
  /// In en, this message translates to:
  /// **'{year} Model'**
  String yearModel(String year);

  /// No description provided for @bedsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Beds'**
  String bedsCount(String count);

  /// No description provided for @batteryLabel.
  ///
  /// In en, this message translates to:
  /// **'Battery {health}'**
  String batteryLabel(String health);

  /// No description provided for @netWeightBracket.
  ///
  /// In en, this message translates to:
  /// **'({weight} net weight)'**
  String netWeightBracket(String weight);

  /// No description provided for @oneUnitNetWeight.
  ///
  /// In en, this message translates to:
  /// **'(1 {unit} net weight)'**
  String oneUnitNetWeight(String unit);

  /// No description provided for @defaultVehicleDesc.
  ///
  /// In en, this message translates to:
  /// **'Authentic, inspected vehicle in verified condition. Fully documented, maintained, and ready for immediate ownership transfer.'**
  String get defaultVehicleDesc;

  /// No description provided for @defaultPropertyDesc.
  ///
  /// In en, this message translates to:
  /// **'Prime property listing verified on Green Africa Farm marketplace. Inquire directly for scheduled viewings and deed documentation.'**
  String get defaultPropertyDesc;

  /// No description provided for @defaultPhoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Authentic and thoroughly inspected mobile device. Unlocked, verified hardware components, and backed by seller warranty.'**
  String get defaultPhoneDesc;

  /// No description provided for @defaultElectronicsDesc.
  ///
  /// In en, this message translates to:
  /// **'Tested electronic equipment in optimal working order, supplied with standard components and verified condition.'**
  String get defaultElectronicsDesc;

  /// No description provided for @defaultFurnitureDesc.
  ///
  /// In en, this message translates to:
  /// **'High-grade furniture crafted for elegance, comfort, and durability to enhance residential or office interiors.'**
  String get defaultFurnitureDesc;

  /// No description provided for @defaultFruitDesc.
  ///
  /// In en, this message translates to:
  /// **'Handpicked sweet and fresh {name} packaged under optimal temperature control for peak quality and flavor.'**
  String defaultFruitDesc(String name);

  /// No description provided for @defaultProductDesc.
  ///
  /// In en, this message translates to:
  /// **'Quality marketplace product inspected and verified for authenticity.'**
  String get defaultProductDesc;

  /// No description provided for @specBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get specBrand;

  /// No description provided for @specModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get specModel;

  /// No description provided for @specYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get specYear;

  /// No description provided for @specMileage.
  ///
  /// In en, this message translates to:
  /// **'Mileage'**
  String get specMileage;

  /// No description provided for @specFuelType.
  ///
  /// In en, this message translates to:
  /// **'Fuel Type'**
  String get specFuelType;

  /// No description provided for @specTransmission.
  ///
  /// In en, this message translates to:
  /// **'Transmission'**
  String get specTransmission;

  /// No description provided for @specEngine.
  ///
  /// In en, this message translates to:
  /// **'Engine'**
  String get specEngine;

  /// No description provided for @specCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get specCondition;

  /// No description provided for @specLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get specLocation;

  /// No description provided for @specFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get specFeatures;

  /// No description provided for @specLegalDetails.
  ///
  /// In en, this message translates to:
  /// **'Legal Details'**
  String get specLegalDetails;

  /// No description provided for @specWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get specWarranty;

  /// No description provided for @specPropertyType.
  ///
  /// In en, this message translates to:
  /// **'Property Type'**
  String get specPropertyType;

  /// No description provided for @specAreaSize.
  ///
  /// In en, this message translates to:
  /// **'Area / Size'**
  String get specAreaSize;

  /// No description provided for @specBedrooms.
  ///
  /// In en, this message translates to:
  /// **'Bedrooms'**
  String get specBedrooms;

  /// No description provided for @specBathrooms.
  ///
  /// In en, this message translates to:
  /// **'Bathrooms'**
  String get specBathrooms;

  /// No description provided for @specStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get specStorage;

  /// No description provided for @specRam.
  ///
  /// In en, this message translates to:
  /// **'RAM'**
  String get specRam;

  /// No description provided for @specBatteryHealth.
  ///
  /// In en, this message translates to:
  /// **'Battery Health'**
  String get specBatteryHealth;

  /// No description provided for @specType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get specType;

  /// No description provided for @specMaterial.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get specMaterial;

  /// No description provided for @specDimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get specDimensions;

  /// No description provided for @specFreshness.
  ///
  /// In en, this message translates to:
  /// **'Freshness'**
  String get specFreshness;

  /// No description provided for @specHarvestDate.
  ///
  /// In en, this message translates to:
  /// **'Harvest Date'**
  String get specHarvestDate;

  /// No description provided for @specOrigin.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get specOrigin;

  /// No description provided for @specPackaging.
  ///
  /// In en, this message translates to:
  /// **'Packaging'**
  String get specPackaging;

  /// No description provided for @specWeightUnit.
  ///
  /// In en, this message translates to:
  /// **'Weight / Unit'**
  String get specWeightUnit;

  /// No description provided for @specStorageInstructions.
  ///
  /// In en, this message translates to:
  /// **'Storage Instructions'**
  String get specStorageInstructions;

  /// No description provided for @nProductsAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} Products Available'**
  String nProductsAvailable(int count);

  /// No description provided for @sortPrefix.
  ///
  /// In en, this message translates to:
  /// **'Sort: {option}'**
  String sortPrefix(String option);

  /// No description provided for @noProductsFoundInCategory.
  ///
  /// In en, this message translates to:
  /// **'No products found in {category}'**
  String noProductsFoundInCategory(String category);

  /// No description provided for @tryAnotherSubcategoryOrFilter.
  ///
  /// In en, this message translates to:
  /// **'Try choosing another subcategory or filter.'**
  String get tryAnotherSubcategoryOrFilter;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset Filters'**
  String get resetFilters;

  /// No description provided for @showingOfScrollMore.
  ///
  /// In en, this message translates to:
  /// **'Showing {visible} of {total} • Scroll for more'**
  String showingOfScrollMore(int visible, int total);

  /// No description provided for @errorLoadingProducts.
  ///
  /// In en, this message translates to:
  /// **'Error loading products'**
  String get errorLoadingProducts;

  /// No description provided for @oneProductFound.
  ///
  /// In en, this message translates to:
  /// **'1 product found'**
  String get oneProductFound;

  /// No description provided for @nProductsFound.
  ///
  /// In en, this message translates to:
  /// **'{count} products found'**
  String nProductsFound(int count);

  /// No description provided for @mostRelevant.
  ///
  /// In en, this message translates to:
  /// **'Most Relevant'**
  String get mostRelevant;

  /// No description provided for @newestArrivals.
  ///
  /// In en, this message translates to:
  /// **'Newest Arrivals'**
  String get newestArrivals;

  /// No description provided for @priceLowToHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: Low to High'**
  String get priceLowToHigh;

  /// No description provided for @priceHighToLow.
  ///
  /// In en, this message translates to:
  /// **'Price: High to Low'**
  String get priceHighToLow;

  /// No description provided for @biggestDiscount.
  ///
  /// In en, this message translates to:
  /// **'Biggest Discount'**
  String get biggestDiscount;

  /// No description provided for @noProductsFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'No Products Found'**
  String get noProductsFoundTitle;

  /// No description provided for @noMatchForQuery.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find any match for \"{query}\"'**
  String noMatchForQuery(String query);

  /// No description provided for @noProductsMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No products match your selected filters'**
  String get noProductsMatchFilters;

  /// No description provided for @suggestionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggestions:'**
  String get suggestionsLabel;

  /// No description provided for @tipCheckSpelling.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling of your keywords'**
  String get tipCheckSpelling;

  /// No description provided for @tipGeneralKeywords.
  ///
  /// In en, this message translates to:
  /// **'Try more general keywords (e.g. \"Toyota\", \"Samsung\", \"Mango\")'**
  String get tipGeneralKeywords;

  /// No description provided for @tipSearchSpecs.
  ///
  /// In en, this message translates to:
  /// **'Search by category, model or specification'**
  String get tipSearchSpecs;

  /// No description provided for @tipRemoveFilters.
  ///
  /// In en, this message translates to:
  /// **'Remove some filters to expand your search'**
  String get tipRemoveFilters;

  /// No description provided for @resetSearch.
  ///
  /// In en, this message translates to:
  /// **'Reset Search'**
  String get resetSearch;

  /// No description provided for @filterProducts.
  ///
  /// In en, this message translates to:
  /// **'Filter Products'**
  String get filterProducts;

  /// No description provided for @resetAll.
  ///
  /// In en, this message translates to:
  /// **'Reset All'**
  String get resetAll;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @priceRangeEtb.
  ///
  /// In en, this message translates to:
  /// **'Price Range (ETB)'**
  String get priceRangeEtb;

  /// No description provided for @minPrice.
  ///
  /// In en, this message translates to:
  /// **'Min Price'**
  String get minPrice;

  /// No description provided for @maxPrice.
  ///
  /// In en, this message translates to:
  /// **'Max Price'**
  String get maxPrice;

  /// No description provided for @under5k.
  ///
  /// In en, this message translates to:
  /// **'Under 5K'**
  String get under5k;

  /// No description provided for @range5kTo50k.
  ///
  /// In en, this message translates to:
  /// **'5K - 50K'**
  String get range5kTo50k;

  /// No description provided for @range50kTo500k.
  ///
  /// In en, this message translates to:
  /// **'50K - 500K'**
  String get range50kTo500k;

  /// No description provided for @above500k.
  ///
  /// In en, this message translates to:
  /// **'500K+'**
  String get above500k;

  /// No description provided for @inStockOnly.
  ///
  /// In en, this message translates to:
  /// **'In Stock Only'**
  String get inStockOnly;

  /// No description provided for @inStockOnlyDesc.
  ///
  /// In en, this message translates to:
  /// **'Show only products ready for immediate dispatch'**
  String get inStockOnlyDesc;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFilters;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent Searches'**
  String get recentSearches;

  /// No description provided for @popularSearches.
  ///
  /// In en, this message translates to:
  /// **'Popular Searches'**
  String get popularSearches;

  /// No description provided for @exploreByCategory.
  ///
  /// In en, this message translates to:
  /// **'Explore by Category'**
  String get exploreByCategory;

  /// No description provided for @emptyCartExploreDesc.
  ///
  /// In en, this message translates to:
  /// **'Explore our farm-fresh agricultural produce and marketplace items.'**
  String get emptyCartExploreDesc;

  /// No description provided for @postalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal Code'**
  String get postalCode;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required field'**
  String get requiredField;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please login again.'**
  String get sessionExpired;

  /// No description provided for @waitingForPayment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Payment'**
  String get waitingForPayment;

  /// No description provided for @waitingForPaymentDesc.
  ///
  /// In en, this message translates to:
  /// **'Please complete the payment in your browser. We are waiting for confirmation...'**
  String get waitingForPaymentDesc;

  /// No description provided for @paymentSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Payment Successful!'**
  String get paymentSuccessful;

  /// No description provided for @paymentSuccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Your payment has been verified successfully. Your order has been placed.'**
  String get paymentSuccessDesc;

  /// No description provided for @refLabel.
  ///
  /// In en, this message translates to:
  /// **'Ref: {txRef}'**
  String refLabel(String txRef);

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'BACK TO HOME'**
  String get backToHome;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment Failed'**
  String get paymentFailed;

  /// No description provided for @paymentFailedDesc.
  ///
  /// In en, this message translates to:
  /// **'We could not verify your payment. Have you completed it in the browser?'**
  String get paymentFailedDesc;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'CHECK AGAIN'**
  String get checkAgain;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'GO BACK'**
  String get goBack;

  /// No description provided for @completePayment.
  ///
  /// In en, this message translates to:
  /// **'Complete Payment'**
  String get completePayment;

  /// No description provided for @completePaymentDesc.
  ///
  /// In en, this message translates to:
  /// **'Please complete your payment in the browser window we just opened. Return here once you are done.'**
  String get completePaymentDesc;

  /// No description provided for @iHavePaid.
  ///
  /// In en, this message translates to:
  /// **'I HAVE PAID'**
  String get iHavePaid;

  /// No description provided for @pleaseFillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all fields'**
  String get pleaseFillAllFields;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to shop fresh agricultural produce & track orders.'**
  String get loginSubtitle;

  /// No description provided for @enterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterYourPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing In...'**
  String get signingIn;

  /// No description provided for @newToGreenAfrica.
  ///
  /// In en, this message translates to:
  /// **'New to Green Africa Farm? '**
  String get newToGreenAfrica;

  /// No description provided for @createAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAnAccount;

  /// No description provided for @backToHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHomeTitle;

  /// No description provided for @farmToMarket.
  ///
  /// In en, this message translates to:
  /// **'FARM TO MARKET'**
  String get farmToMarket;

  /// No description provided for @signupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join the Green Africa Farm community today. Free & fast!'**
  String get signupSubtitle;

  /// No description provided for @creatingAccount.
  ///
  /// In en, this message translates to:
  /// **'Creating Account...'**
  String get creatingAccount;

  /// No description provided for @pleaseFillRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all required fields'**
  String get pleaseFillRequiredFields;

  /// No description provided for @accountRecovery.
  ///
  /// In en, this message translates to:
  /// **'Account Recovery'**
  String get accountRecovery;

  /// No description provided for @secureVerification.
  ///
  /// In en, this message translates to:
  /// **'SECURE VERIFICATION'**
  String get secureVerification;

  /// No description provided for @stepEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get stepEmail;

  /// No description provided for @stepCodeOtp.
  ///
  /// In en, this message translates to:
  /// **'Code (OTP)'**
  String get stepCodeOtp;

  /// No description provided for @stepNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get stepNewPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password 🔑'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered customer email to receive a 6-digit security code.'**
  String get forgotPasswordDesc;

  /// No description provided for @sendSixDigitCode.
  ///
  /// In en, this message translates to:
  /// **'Send 6-Digit Code'**
  String get sendSixDigitCode;

  /// No description provided for @enterVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter Verification Code 📩'**
  String get enterVerificationCode;

  /// No description provided for @otpSentDetailsBefore.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit verification code to '**
  String get otpSentDetailsBefore;

  /// No description provided for @otpSentDetailsAfter.
  ///
  /// In en, this message translates to:
  /// **'. Enter it below:'**
  String get otpSentDetailsAfter;

  /// No description provided for @sixDigitSecurityCode.
  ///
  /// In en, this message translates to:
  /// **'6-Digit Security Code'**
  String get sixDigitSecurityCode;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change Email'**
  String get changeEmail;

  /// No description provided for @resendInSeconds.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String resendInSeconds(int seconds);

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify Code'**
  String get verifyCode;

  /// No description provided for @createNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Create New Password 🔒'**
  String get createNewPassword;

  /// No description provided for @createNewPasswordDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter your new secure password or PIN. It must be at least 4 characters long.'**
  String get createNewPasswordDesc;

  /// No description provided for @newPasswordPin.
  ///
  /// In en, this message translates to:
  /// **'New Password / PIN'**
  String get newPasswordPin;

  /// No description provided for @enterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get enterNewPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPassword;

  /// No description provided for @reEnterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Re-enter new password'**
  String get reEnterNewPassword;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password Updated!'**
  String get passwordUpdated;

  /// No description provided for @passwordUpdatedDesc.
  ///
  /// In en, this message translates to:
  /// **'Your password has been reset successfully. You can now log in with your new credentials.'**
  String get passwordUpdatedDesc;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get backToLogin;

  /// No description provided for @rememberPassword.
  ///
  /// In en, this message translates to:
  /// **'Remember your password? '**
  String get rememberPassword;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get enterValidEmail;

  /// No description provided for @enterSixDigitCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter the full 6-digit code.'**
  String get enterSixDigitCode;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password or PIN must be at least 4 characters/digits.'**
  String get passwordMinLength;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match. Please re-enter.'**
  String get passwordsDoNotMatch;

  /// No description provided for @verificationCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent to {email}'**
  String verificationCodeSentTo(String email);

  /// No description provided for @codeVerifiedSetPassword.
  ///
  /// In en, this message translates to:
  /// **'Code verified successfully! Set your new password.'**
  String get codeVerifiedSetPassword;

  /// No description provided for @pleaseEnterOtp.
  ///
  /// In en, this message translates to:
  /// **'Please enter the OTP'**
  String get pleaseEnterOtp;

  /// No description provided for @emailVerifiedLogin.
  ///
  /// In en, this message translates to:
  /// **'Email verified! Please login.'**
  String get emailVerifiedLogin;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'SKIP'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'GET STARTED'**
  String get getStarted;

  /// No description provided for @onboarding1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'ETHIOPIAN ORGANICS'**
  String get onboarding1Subtitle;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Highland\nFreshness'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Desc.
  ///
  /// In en, this message translates to:
  /// **'Directly from the highlands to your kitchen. Fresh, organic, and chemical-free produce.'**
  String get onboarding1Desc;

  /// No description provided for @onboarding2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'FARM TO TABLE'**
  String get onboarding2Subtitle;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'24h Rapid\nSupply'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Desc.
  ///
  /// In en, this message translates to:
  /// **'Our efficient supply chain ensures your produce arrives within 24 hours of harvest.'**
  String get onboarding2Desc;

  /// No description provided for @personalTag.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get personalTag;

  /// No description provided for @securityTag.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securityTag;

  /// No description provided for @directTag.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get directTag;

  /// No description provided for @defaultUserName.
  ///
  /// In en, this message translates to:
  /// **'Green Africa Farm User'**
  String get defaultUserName;

  /// No description provided for @fieldIsRequired.
  ///
  /// In en, this message translates to:
  /// **'{field} is required'**
  String fieldIsRequired(String field);

  /// No description provided for @profileUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile. Please try again.'**
  String get profileUpdateFailed;

  /// No description provided for @noOrdersDesc.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t placed any orders yet. Start shopping to get fresh, organic produce delivered to your door.'**
  String get noOrdersDesc;

  /// No description provided for @addressHint.
  ///
  /// In en, this message translates to:
  /// **'Street address, apartment, suite, etc.'**
  String get addressHint;

  /// No description provided for @changePinPassword.
  ///
  /// In en, this message translates to:
  /// **'Change PIN & Password'**
  String get changePinPassword;

  /// No description provided for @customerAccountSecurity.
  ///
  /// In en, this message translates to:
  /// **'Customer Account Security'**
  String get customerAccountSecurity;

  /// No description provided for @accountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account: {email}'**
  String accountLabel(String email);

  /// No description provided for @secureOtpViaBrevo.
  ///
  /// In en, this message translates to:
  /// **'Secure OTP verification via Brevo'**
  String get secureOtpViaBrevo;

  /// No description provided for @stepVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'1. Verification Code (Brevo OTP)'**
  String get stepVerificationCode;

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get resend;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get sendCode;

  /// No description provided for @otpSentCheckInbox.
  ///
  /// In en, this message translates to:
  /// **'A 6-digit code has been sent to your email. Check your inbox or spam folder.'**
  String get otpSentCheckInbox;

  /// No description provided for @stepNewPinPassword.
  ///
  /// In en, this message translates to:
  /// **'2. New PIN / Password'**
  String get stepNewPinPassword;

  /// No description provided for @enterNewPinHint.
  ///
  /// In en, this message translates to:
  /// **'Enter new PIN or password (min 4 chars)'**
  String get enterNewPinHint;

  /// No description provided for @stepConfirmNewPinPassword.
  ///
  /// In en, this message translates to:
  /// **'3. Confirm New PIN / Password'**
  String get stepConfirmNewPinPassword;

  /// No description provided for @reEnterNewPinHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter new PIN or password'**
  String get reEnterNewPinHint;

  /// No description provided for @updatePinPassword.
  ///
  /// In en, this message translates to:
  /// **'Update PIN / Password'**
  String get updatePinPassword;

  /// No description provided for @securityPinUpdated.
  ///
  /// In en, this message translates to:
  /// **'Security PIN Updated!'**
  String get securityPinUpdated;

  /// No description provided for @securityPinUpdatedDesc.
  ///
  /// In en, this message translates to:
  /// **'Your security PIN / Password has been updated successfully via Brevo verification.'**
  String get securityPinUpdatedDesc;

  /// No description provided for @requestCodeFirst.
  ///
  /// In en, this message translates to:
  /// **'Please request a verification code first.'**
  String get requestCodeFirst;

  /// No description provided for @pinMinLength.
  ///
  /// In en, this message translates to:
  /// **'PIN / Password must be at least 4 digits or characters.'**
  String get pinMinLength;

  /// No description provided for @pinsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'New PINs do not match. Please re-enter.'**
  String get pinsDoNotMatch;

  /// No description provided for @connectOrderGrow.
  ///
  /// In en, this message translates to:
  /// **'Connect • Order • Grow'**
  String get connectOrderGrow;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get aboutUs;

  /// No description provided for @theProblemWeSaw.
  ///
  /// In en, this message translates to:
  /// **'The Problem We Saw'**
  String get theProblemWeSaw;

  /// No description provided for @ourMission.
  ///
  /// In en, this message translates to:
  /// **'Our Mission'**
  String get ourMission;

  /// No description provided for @whatWeOffer.
  ///
  /// In en, this message translates to:
  /// **'What We Offer Under One Digital Roof'**
  String get whatWeOffer;

  /// No description provided for @whyFarmersChoose.
  ///
  /// In en, this message translates to:
  /// **'Why Farmers Choose Green Africa Farm'**
  String get whyFarmersChoose;

  /// No description provided for @whoIsItFor.
  ///
  /// In en, this message translates to:
  /// **'Who Is Green Africa Farm For?'**
  String get whoIsItFor;

  /// No description provided for @ourCoreValues.
  ///
  /// In en, this message translates to:
  /// **'Our Core Values'**
  String get ourCoreValues;

  /// No description provided for @honestyTitle.
  ///
  /// In en, this message translates to:
  /// **'Honesty'**
  String get honestyTitle;

  /// No description provided for @honestyDesc.
  ///
  /// In en, this message translates to:
  /// **'Every product label, expiry date, and price is transparent.'**
  String get honestyDesc;

  /// No description provided for @reliabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Reliability'**
  String get reliabilityTitle;

  /// No description provided for @reliabilityDesc.
  ///
  /// In en, this message translates to:
  /// **'If we say \"delivery by Thursday,\" we deliver by Thursday.'**
  String get reliabilityDesc;

  /// No description provided for @inclusivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Inclusivity'**
  String get inclusivityTitle;

  /// No description provided for @inclusivityDesc.
  ///
  /// In en, this message translates to:
  /// **'We serve the one-acre farmer and the hundred-acre farmer equally.'**
  String get inclusivityDesc;

  /// No description provided for @innovationTitle.
  ///
  /// In en, this message translates to:
  /// **'Innovation'**
  String get innovationTitle;

  /// No description provided for @innovationDesc.
  ///
  /// In en, this message translates to:
  /// **'We constantly add features like planting calendars and livestock health reminders.'**
  String get innovationDesc;

  /// No description provided for @ourPromise.
  ///
  /// In en, this message translates to:
  /// **'Our Promise to You'**
  String get ourPromise;

  /// No description provided for @joinMovement.
  ///
  /// In en, this message translates to:
  /// **'Join the Green Africa Farm Movement'**
  String get joinMovement;

  /// No description provided for @followUs.
  ///
  /// In en, this message translates to:
  /// **'Follow Us'**
  String get followUs;

  /// No description provided for @legal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get legal;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @allRightsReserved.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Green Africa Farm. All rights reserved.'**
  String get allRightsReserved;

  /// No description provided for @chatWithMerchants.
  ///
  /// In en, this message translates to:
  /// **'Chat with Merchants'**
  String get chatWithMerchants;

  /// No description provided for @chatGatekeeperDesc.
  ///
  /// In en, this message translates to:
  /// **'Sign in to send inquiries, ask questions about agricultural inputs, and negotiate directly with verified suppliers.'**
  String get chatGatekeeperDesc;

  /// No description provided for @loginToStartChatting.
  ///
  /// In en, this message translates to:
  /// **'Login to Start Chatting'**
  String get loginToStartChatting;

  /// No description provided for @unableToLoadMessages.
  ///
  /// In en, this message translates to:
  /// **'Unable to load messages'**
  String get unableToLoadMessages;

  /// No description provided for @checkNetworkTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please check your network connection and try again.'**
  String get checkNetworkTryAgain;

  /// No description provided for @noConversationsYet.
  ///
  /// In en, this message translates to:
  /// **'No Conversations Yet'**
  String get noConversationsYet;

  /// No description provided for @noConversationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Browse verified agricultural suppliers and start a conversation from any product page to discuss pricing and orders.'**
  String get noConversationsDesc;

  /// No description provided for @exploreMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Explore Marketplace'**
  String get exploreMarketplace;

  /// No description provided for @nProductsDiscussed.
  ///
  /// In en, this message translates to:
  /// **'{count} products discussed'**
  String nProductsDiscussed(int count);

  /// No description provided for @moaVerified.
  ///
  /// In en, this message translates to:
  /// **'MoA Verified'**
  String get moaVerified;

  /// No description provided for @customerRole.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerRole;

  /// No description provided for @monitorMode.
  ///
  /// In en, this message translates to:
  /// **'Monitor'**
  String get monitorMode;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYet;

  /// No description provided for @startConversation.
  ///
  /// In en, this message translates to:
  /// **'Start the conversation!'**
  String get startConversation;

  /// No description provided for @typeMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessageHint;

  /// No description provided for @superAdminMonitorBanner.
  ///
  /// In en, this message translates to:
  /// **'SuperAdmin Read-Only Monitoring Mode • Customer (Right) • Merchant (Left)'**
  String get superAdminMonitorBanner;

  /// No description provided for @noProductsDiscussed.
  ///
  /// In en, this message translates to:
  /// **'No Products Discussed'**
  String get noProductsDiscussed;

  /// No description provided for @failedToLoadThreads.
  ///
  /// In en, this message translates to:
  /// **'Failed to load product threads'**
  String get failedToLoadThreads;

  /// No description provided for @startConversationHint.
  ///
  /// In en, this message translates to:
  /// **'Start conversation...'**
  String get startConversationHint;

  /// No description provided for @productFallback.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get productFallback;

  /// No description provided for @filtersLabel.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersLabel;

  /// No description provided for @sortByPrefix.
  ///
  /// In en, this message translates to:
  /// **'Sort by: '**
  String get sortByPrefix;

  /// No description provided for @lowHigh.
  ///
  /// In en, this message translates to:
  /// **'Low-High'**
  String get lowHigh;

  /// No description provided for @highLow.
  ///
  /// In en, this message translates to:
  /// **'High-Low'**
  String get highLow;

  /// No description provided for @chatNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Chat not available for this item'**
  String get chatNotAvailable;

  /// No description provided for @chatLabel.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatLabel;

  /// No description provided for @noProductsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No products available'**
  String get noProductsAvailable;

  /// No description provided for @noSurprisePicks.
  ///
  /// In en, this message translates to:
  /// **'No surprise picks available'**
  String get noSurprisePicks;

  /// No description provided for @surprisePicksLine1.
  ///
  /// In en, this message translates to:
  /// **'Surprise\n'**
  String get surprisePicksLine1;

  /// No description provided for @surprisePicksLine2.
  ///
  /// In en, this message translates to:
  /// **'Picks!'**
  String get surprisePicksLine2;

  /// No description provided for @surprisePicksDrawerDesc.
  ///
  /// In en, this message translates to:
  /// **'A curated set of products tagged as Surprise-pick.'**
  String get surprisePicksDrawerDesc;

  /// No description provided for @errorLoadingNewArrivals.
  ///
  /// In en, this message translates to:
  /// **'Error loading new arrivals'**
  String get errorLoadingNewArrivals;

  /// No description provided for @noNewArrivalsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No new arrivals available'**
  String get noNewArrivalsAvailable;

  /// No description provided for @nNewArrivals.
  ///
  /// In en, this message translates to:
  /// **'{count} New Arrivals'**
  String nNewArrivals(int count);

  /// No description provided for @noNewArrivals.
  ///
  /// In en, this message translates to:
  /// **'No New Arrivals'**
  String get noNewArrivals;

  /// No description provided for @checkBackSoon.
  ///
  /// In en, this message translates to:
  /// **'Check back soon for new products'**
  String get checkBackSoon;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String daysAgo(int count);

  /// No description provided for @adsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ads'**
  String get adsTitle;

  /// No description provided for @errorLoadingAds.
  ///
  /// In en, this message translates to:
  /// **'Error loading ads'**
  String get errorLoadingAds;

  /// No description provided for @noAdsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No ads available'**
  String get noAdsAvailable;

  /// No description provided for @adDetails.
  ///
  /// In en, this message translates to:
  /// **'Ad Details'**
  String get adDetails;

  /// No description provided for @addedToCartTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} added to cart'**
  String addedToCartTitle(String title);

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @relatedAds.
  ///
  /// In en, this message translates to:
  /// **'Related Ads'**
  String get relatedAds;

  /// No description provided for @errorWithMessage.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorWithMessage(String message);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en', 'om', 'so'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
    case 'om':
      return AppLocalizationsOm();
    case 'so':
      return AppLocalizationsSo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
