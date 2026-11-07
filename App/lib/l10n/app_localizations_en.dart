// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Green Africa Farm';

  @override
  String get tagline => 'Organic Lifestyle';

  @override
  String get signIn => 'Sign In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get createAccount => 'Create Account';

  @override
  String get logout => 'Logout';

  @override
  String get email => 'Email Address';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get mobile => 'Mobile Number';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get verifyEmail => 'Verify Email';

  @override
  String get verify => 'Verify';

  @override
  String otpSentTo(String email) {
    return 'Enter the OTP sent to $email';
  }

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get login => 'Login';

  @override
  String get orContinueWith => 'OR';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get home => 'Home';

  @override
  String get categories => 'Categories';

  @override
  String get saved => 'Saved';

  @override
  String get cart => 'Cart';

  @override
  String get profile => 'Profile';

  @override
  String get messages => 'Messages';

  @override
  String get freshMarket => 'Fresh Market';

  @override
  String get harvestCategories => 'Harvest Categories';

  @override
  String get freshHarvest => 'Fresh Harvest';

  @override
  String get seeAll => 'See All';

  @override
  String get noProductsYet => 'No products yet';

  @override
  String get noProductsDesc =>
      'Products will appear here once they are approved.';

  @override
  String get retry => 'Retry';

  @override
  String get addToCart => 'ADD TO CART';

  @override
  String get proceedToCheckout => 'PROCEED TO CHECKOUT';

  @override
  String get myCart => 'My Cart';

  @override
  String get emptyCart => 'Your basket is empty';

  @override
  String get clearCart => 'Clear Cart';

  @override
  String get totalAmount => 'Total Amount';

  @override
  String get deliveryFee => 'Delivery Fee';

  @override
  String get free => 'FREE';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get savedHarvest => 'Saved Harvest';

  @override
  String get noSavedItems => 'No saved items yet';

  @override
  String get harvestProfile => 'Harvest Profile';

  @override
  String get myOrders => 'My Harvest Orders';

  @override
  String get deliveryAddresses => 'Delivery Addresses';

  @override
  String get appLanguage => 'App Language';

  @override
  String get aboutGreenAfrica => 'About Green Africa Farm';

  @override
  String get noOrdersYet => 'No Orders Yet';

  @override
  String get startShopping => 'START SHOPPING';

  @override
  String get checkout => 'Checkout';

  @override
  String get orderSummary => 'Order Summary';

  @override
  String get shippingInfo => 'Shipping Information';

  @override
  String payViaChapa(String amount) {
    return 'PAY $amount ETB via Chapa';
  }

  @override
  String get securePayment => 'Secure payment powered by Chapa';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get saveLanguage => 'Save Language';

  @override
  String get languageUpdated => 'Language updated';

  @override
  String get shippingAddress => 'Shipping Address';

  @override
  String get saveAddress => 'Save Address';

  @override
  String get addressSaved => 'Address saved!';

  @override
  String get addressInfo =>
      'This address will be used as your default shipping address for all orders.';

  @override
  String get name => 'Name';

  @override
  String get phone => 'Phone';

  @override
  String get address => 'Address';

  @override
  String get city => 'City';

  @override
  String get country => 'Country';

  @override
  String get aboutThisHarvest => 'About this Harvest';

  @override
  String get moreFromFarm => 'More from this Farm';

  @override
  String get readyToOrder => 'Ready to order?';

  @override
  String get signInToOrder =>
      'Sign in to see your saved items and complete your farm-fresh order.';

  @override
  String get welcomeToGreenAfrica => 'Welcome to Green Africa Farm';

  @override
  String get signInToAccess =>
      'Sign in to access your account, orders, and addresses.';

  @override
  String get continueBrowsing => 'Continue browsing as guest';

  @override
  String get farmSupport => 'Chat';

  @override
  String get harvestPicks => 'Harvest Picks!';

  @override
  String get surprisePicks => 'Surprise Picks!';

  @override
  String get premiumQuality =>
      'Premium quality produce selected for your lifestyle.';

  @override
  String get limitedOffers => 'LIMITED OFFERS';

  @override
  String get weeklyHarvest => 'WEEKLY HARVEST';

  @override
  String get freshPicks => 'Fresh Picks';

  @override
  String get trending => 'Trending';

  @override
  String get newArrivals => 'New Arrivals';

  @override
  String get bestOffers => 'Best Offers';

  @override
  String get exploreMore => 'Explore More';

  @override
  String get searchHint => 'Search fresh produce...';

  @override
  String get popular => 'Popular';

  @override
  String get topRated => 'Top Rated';

  @override
  String get lowestPrice => 'Lowest Price';

  @override
  String get newest => 'Newest';

  @override
  String get addedToSaved => 'Added to Saved';

  @override
  String get removedFromSaved => 'Removed from Saved';

  @override
  String get addedToCart => 'Added to Cart!';

  @override
  String get goToCart => 'GO TO CART';

  @override
  String get continueShopping => 'Continue Shopping';

  @override
  String get version => 'Version 1.0.0 (Stable)';

  @override
  String get order => 'Order';

  @override
  String get items => 'items';

  @override
  String get orderStatus => 'Order Status';

  @override
  String get pending => 'Pending';

  @override
  String get assigned => 'Assigned';

  @override
  String get active => 'Active';

  @override
  String get delivered => 'Delivered';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get fullName => 'Full Name';

  @override
  String get professionalRole => 'Professional Role';

  @override
  String get saveChanges => 'SAVE CHANGES';

  @override
  String get profileUpdated => 'Profile Updated Successfully!';

  @override
  String get cancel => 'Cancel';

  @override
  String get clearAll => 'Clear All';

  @override
  String get clearList => 'Clear List?';

  @override
  String get clearListConfirm =>
      'Are you sure you want to remove all items from your saved harvest?';

  @override
  String get removed => 'removed';

  @override
  String get noProductsInCategory => 'No products in this category';

  @override
  String get filterBy => 'Filter';

  @override
  String get organic => 'Organic';

  @override
  String get seasonal => 'Seasonal';

  @override
  String get allCategories => 'All Categories';

  @override
  String get all => 'All';

  @override
  String get filterAZ => 'A-Z';

  @override
  String get swipeCategoriesHint => 'Swipe categories • Pull to refresh';

  @override
  String get noProductsMatchSearch => 'No products match your search';

  @override
  String get tryAnotherCategory =>
      'Try another category, subcategory, or filter.';

  @override
  String get clearFilters => 'Clear Filters';

  @override
  String get merchantDashboard => 'Merchant Dashboard';

  @override
  String get becomeMerchant => 'Become a Merchant / Seller';

  @override
  String get editProfileInfo => 'Edit Profile Information';

  @override
  String get changeSecurityPin => 'Change Security PIN / Password';

  @override
  String get merchantCustomerChats => 'Merchant & Customer Chats';

  @override
  String get signOutTitle => 'Sign Out?';

  @override
  String get signOutConfirm =>
      'Are you sure you want to sign out of your Green Africa Farm account?';

  @override
  String get signOut => 'Sign Out';

  @override
  String get messageMerchant => 'MESSAGE MERCHANT';

  @override
  String get connecting => 'CONNECTING...';

  @override
  String get emailCannotBeChanged =>
      'Email address is verified and cannot be changed.';

  @override
  String get orSellWithUs => 'OR SELL WITH US';

  @override
  String get merchantPortalBtn => 'Merchant Portal (Sign In / Register)';

  @override
  String get description => 'Description';

  @override
  String get specifications => 'Specifications';

  @override
  String get relatedProducts => 'Related Products';

  @override
  String get unit => 'Unit';

  @override
  String get stock => 'Stock';

  @override
  String get quantity => 'Quantity';
}
