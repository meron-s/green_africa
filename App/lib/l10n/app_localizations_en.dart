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

  @override
  String get viewAllProducts => 'View All Products';

  @override
  String get noNewNotifications => 'No new notifications';

  @override
  String get searchProductsCategoriesHint =>
      'Search products, brands or categories...';

  @override
  String get searchProductsModelsHint => 'Search products, brands, models...';

  @override
  String get popularProducts => 'Popular Products';

  @override
  String get moreToExplore => 'More to Explore';

  @override
  String get shopNow => 'Shop Now';

  @override
  String get heroSlide1Title => 'Fresh & Quality\nProducts';

  @override
  String get heroSlide1Subtitle => 'From Africa to Your Home';

  @override
  String get heroSlide2Title => 'Find Your Next\nVehicle';

  @override
  String get heroSlide2Subtitle => 'Cars, Trucks & Motorbikes';

  @override
  String get heroSlide3Title => 'Technology Made\nAccessible';

  @override
  String get heroSlide3Subtitle => 'Smartphones, Laptops & More';

  @override
  String get heroSlide4Title => 'Make Your Home\nBetter';

  @override
  String get heroSlide4Subtitle => 'Modern Furniture & Living';

  @override
  String get heroSlide5Title => 'Discover Your\nNext Property';

  @override
  String get heroSlide5Subtitle => 'Warehouses, Land & Homes';

  @override
  String get whatAreYouLookingFor => 'What are you looking for?';

  @override
  String get clear => 'Clear';

  @override
  String get priceLabel => 'Price';

  @override
  String get priceRange => 'Price range';

  @override
  String get choosePriceRangeDesc =>
      'Choose a range (ETB). Products update instantly.';

  @override
  String get allPrices => 'All prices';

  @override
  String get noPriceFilter => 'No price filter';

  @override
  String get done => 'Done';

  @override
  String get priceBucket0To500 => '0 – 500 ETB';

  @override
  String get priceBucket500To1K => '500 – 1,000 ETB';

  @override
  String get priceBucket1KTo5K => '1,000 – 5,000 ETB';

  @override
  String get priceBucket5KTo10K => '5,000 – 10,000 ETB';

  @override
  String get priceBucket10KTo50K => '10,000 – 50,000 ETB';

  @override
  String get priceBucket50KPlus => '50,000+ ETB';

  @override
  String get subcategories => 'Subcategories';

  @override
  String get somethingWentWrong => 'Oops! Something went wrong';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get linkCopied => 'Product link copied to clipboard!';

  @override
  String get managingThisProduct => 'You are managing this product';

  @override
  String get couldNotStartChat =>
      'Could not initiate chat with Marketplace Admin';

  @override
  String perUnit(String unit) {
    return '/ per $unit';
  }

  @override
  String discountOff(String percent) {
    return '$percent OFF';
  }

  @override
  String get inStock => 'In Stock';

  @override
  String get outOfStock => 'Out of Stock';

  @override
  String nAvailable(int count) {
    return '• $count available';
  }

  @override
  String get availableToOrder => '• Available to order';

  @override
  String get unavailable => '• Unavailable';

  @override
  String get moreFromThisSeller => 'More from this Seller';

  @override
  String get contactSeller => 'Contact Seller';

  @override
  String get vehicleDetails => 'Vehicle Details';

  @override
  String get propertyDetails => 'Property Details';

  @override
  String get deviceSpecifications => 'Device Specifications';

  @override
  String get technicalSpecifications => 'Technical Specifications';

  @override
  String get furnitureApplianceDetails => 'Furniture & Appliance Details';

  @override
  String get aboutThisFruit => 'About this Fruit';

  @override
  String get productDetails => 'Product Details';

  @override
  String get verifiedVehicle => 'Verified Vehicle';

  @override
  String get realEstate => 'Real Estate';

  @override
  String get mobileDevice => 'Mobile Device';

  @override
  String get electronicsTech => 'Electronics & Tech';

  @override
  String get furnitureLiving => 'Furniture & Living';

  @override
  String get freshHarvestPack => 'Fresh Harvest Pack';

  @override
  String get verifiedListing => 'Verified Listing';

  @override
  String get inspectedReady => 'Inspected & Ready';

  @override
  String get primeLocation => 'Prime Location';

  @override
  String get originalTested => 'Original Tested';

  @override
  String get qualityTested => 'Quality Tested';

  @override
  String get qualityCraftsmanship => 'Quality Craftsmanship';

  @override
  String get readyForDelivery => 'Ready for delivery';

  @override
  String yearModel(String year) {
    return '$year Model';
  }

  @override
  String bedsCount(String count) {
    return '$count Beds';
  }

  @override
  String batteryLabel(String health) {
    return 'Battery $health';
  }

  @override
  String netWeightBracket(String weight) {
    return '($weight net weight)';
  }

  @override
  String oneUnitNetWeight(String unit) {
    return '(1 $unit net weight)';
  }

  @override
  String get defaultVehicleDesc =>
      'Authentic, inspected vehicle in verified condition. Fully documented, maintained, and ready for immediate ownership transfer.';

  @override
  String get defaultPropertyDesc =>
      'Prime property listing verified on Green Africa Farm marketplace. Inquire directly for scheduled viewings and deed documentation.';

  @override
  String get defaultPhoneDesc =>
      'Authentic and thoroughly inspected mobile device. Unlocked, verified hardware components, and backed by seller warranty.';

  @override
  String get defaultElectronicsDesc =>
      'Tested electronic equipment in optimal working order, supplied with standard components and verified condition.';

  @override
  String get defaultFurnitureDesc =>
      'High-grade furniture crafted for elegance, comfort, and durability to enhance residential or office interiors.';

  @override
  String defaultFruitDesc(String name) {
    return 'Handpicked sweet and fresh $name packaged under optimal temperature control for peak quality and flavor.';
  }

  @override
  String get defaultProductDesc =>
      'Quality marketplace product inspected and verified for authenticity.';

  @override
  String get specBrand => 'Brand';

  @override
  String get specModel => 'Model';

  @override
  String get specYear => 'Year';

  @override
  String get specMileage => 'Mileage';

  @override
  String get specFuelType => 'Fuel Type';

  @override
  String get specTransmission => 'Transmission';

  @override
  String get specEngine => 'Engine';

  @override
  String get specCondition => 'Condition';

  @override
  String get specLocation => 'Location';

  @override
  String get specFeatures => 'Features';

  @override
  String get specLegalDetails => 'Legal Details';

  @override
  String get specWarranty => 'Warranty';

  @override
  String get specPropertyType => 'Property Type';

  @override
  String get specAreaSize => 'Area / Size';

  @override
  String get specBedrooms => 'Bedrooms';

  @override
  String get specBathrooms => 'Bathrooms';

  @override
  String get specStorage => 'Storage';

  @override
  String get specRam => 'RAM';

  @override
  String get specBatteryHealth => 'Battery Health';

  @override
  String get specType => 'Type';

  @override
  String get specMaterial => 'Material';

  @override
  String get specDimensions => 'Dimensions';

  @override
  String get specFreshness => 'Freshness';

  @override
  String get specHarvestDate => 'Harvest Date';

  @override
  String get specOrigin => 'Origin';

  @override
  String get specPackaging => 'Packaging';

  @override
  String get specWeightUnit => 'Weight / Unit';

  @override
  String get specStorageInstructions => 'Storage Instructions';

  @override
  String nProductsAvailable(int count) {
    return '$count Products Available';
  }

  @override
  String sortPrefix(String option) {
    return 'Sort: $option';
  }

  @override
  String noProductsFoundInCategory(String category) {
    return 'No products found in $category';
  }

  @override
  String get tryAnotherSubcategoryOrFilter =>
      'Try choosing another subcategory or filter.';

  @override
  String get resetFilters => 'Reset Filters';

  @override
  String showingOfScrollMore(int visible, int total) {
    return 'Showing $visible of $total • Scroll for more';
  }

  @override
  String get errorLoadingProducts => 'Error loading products';

  @override
  String get oneProductFound => '1 product found';

  @override
  String nProductsFound(int count) {
    return '$count products found';
  }

  @override
  String get mostRelevant => 'Most Relevant';

  @override
  String get newestArrivals => 'Newest Arrivals';

  @override
  String get priceLowToHigh => 'Price: Low to High';

  @override
  String get priceHighToLow => 'Price: High to Low';

  @override
  String get biggestDiscount => 'Biggest Discount';

  @override
  String get noProductsFoundTitle => 'No Products Found';

  @override
  String noMatchForQuery(String query) {
    return 'We couldn\'t find any match for \"$query\"';
  }

  @override
  String get noProductsMatchFilters =>
      'No products match your selected filters';

  @override
  String get suggestionsLabel => 'Suggestions:';

  @override
  String get tipCheckSpelling => 'Check the spelling of your keywords';

  @override
  String get tipGeneralKeywords =>
      'Try more general keywords (e.g. \"Toyota\", \"Samsung\", \"Mango\")';

  @override
  String get tipSearchSpecs => 'Search by category, model or specification';

  @override
  String get tipRemoveFilters => 'Remove some filters to expand your search';

  @override
  String get resetSearch => 'Reset Search';

  @override
  String get filterProducts => 'Filter Products';

  @override
  String get resetAll => 'Reset All';

  @override
  String get categoryLabel => 'Category';

  @override
  String get priceRangeEtb => 'Price Range (ETB)';

  @override
  String get minPrice => 'Min Price';

  @override
  String get maxPrice => 'Max Price';

  @override
  String get under5k => 'Under 5K';

  @override
  String get range5kTo50k => '5K - 50K';

  @override
  String get range50kTo500k => '50K - 500K';

  @override
  String get above500k => '500K+';

  @override
  String get inStockOnly => 'In Stock Only';

  @override
  String get inStockOnlyDesc =>
      'Show only products ready for immediate dispatch';

  @override
  String get applyFilters => 'Apply Filters';

  @override
  String get recentSearches => 'Recent Searches';

  @override
  String get popularSearches => 'Popular Searches';

  @override
  String get exploreByCategory => 'Explore by Category';

  @override
  String get emptyCartExploreDesc =>
      'Explore our farm-fresh agricultural produce and marketplace items.';

  @override
  String get postalCode => 'Postal Code';

  @override
  String get requiredField => 'Required field';

  @override
  String get sessionExpired => 'Your session has expired. Please login again.';

  @override
  String get waitingForPayment => 'Waiting for Payment';

  @override
  String get waitingForPaymentDesc =>
      'Please complete the payment in your browser. We are waiting for confirmation...';

  @override
  String get paymentSuccessful => 'Payment Successful!';

  @override
  String get paymentSuccessDesc =>
      'Your payment has been verified successfully. Your order has been placed.';

  @override
  String refLabel(String txRef) {
    return 'Ref: $txRef';
  }

  @override
  String get backToHome => 'BACK TO HOME';

  @override
  String get paymentFailed => 'Payment Failed';

  @override
  String get paymentFailedDesc =>
      'We could not verify your payment. Have you completed it in the browser?';

  @override
  String get checkAgain => 'CHECK AGAIN';

  @override
  String get goBack => 'GO BACK';

  @override
  String get completePayment => 'Complete Payment';

  @override
  String get completePaymentDesc =>
      'Please complete your payment in the browser window we just opened. Return here once you are done.';

  @override
  String get iHavePaid => 'I HAVE PAID';

  @override
  String get pleaseFillAllFields => 'Please fill in all fields';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get loginSubtitle =>
      'Log in to shop fresh agricultural produce & track orders.';

  @override
  String get enterYourPassword => 'Enter your password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get showPassword => 'Show password';

  @override
  String get signingIn => 'Signing In...';

  @override
  String get newToGreenAfrica => 'New to Green Africa Farm? ';

  @override
  String get createAnAccount => 'Create an account';

  @override
  String get backToHomeTitle => 'Back to Home';

  @override
  String get farmToMarket => 'FARM TO MARKET';

  @override
  String get signupSubtitle =>
      'Join the Green Africa Farm community today. Free & fast!';

  @override
  String get creatingAccount => 'Creating Account...';

  @override
  String get pleaseFillRequiredFields => 'Please fill in all required fields';

  @override
  String get accountRecovery => 'Account Recovery';

  @override
  String get secureVerification => 'SECURE VERIFICATION';

  @override
  String get stepEmail => 'Email';

  @override
  String get stepCodeOtp => 'Code (OTP)';

  @override
  String get stepNewPassword => 'New Password';

  @override
  String get forgotPasswordTitle => 'Forgot Password 🔑';

  @override
  String get forgotPasswordDesc =>
      'Enter your registered customer email to receive a 6-digit security code.';

  @override
  String get sendSixDigitCode => 'Send 6-Digit Code';

  @override
  String get enterVerificationCode => 'Enter Verification Code 📩';

  @override
  String get otpSentDetailsBefore => 'We sent a 6-digit verification code to ';

  @override
  String get otpSentDetailsAfter => '. Enter it below:';

  @override
  String get sixDigitSecurityCode => '6-Digit Security Code';

  @override
  String get changeEmail => 'Change Email';

  @override
  String resendInSeconds(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get resendCode => 'Resend Code';

  @override
  String get verifyCode => 'Verify Code';

  @override
  String get createNewPassword => 'Create New Password 🔒';

  @override
  String get createNewPasswordDesc =>
      'Please enter your new secure password or PIN. It must be at least 4 characters long.';

  @override
  String get newPasswordPin => 'New Password / PIN';

  @override
  String get enterNewPassword => 'Enter new password';

  @override
  String get confirmNewPassword => 'Confirm New Password';

  @override
  String get reEnterNewPassword => 'Re-enter new password';

  @override
  String get passwordUpdated => 'Password Updated!';

  @override
  String get passwordUpdatedDesc =>
      'Your password has been reset successfully. You can now log in with your new credentials.';

  @override
  String get backToLogin => 'Back to Login';

  @override
  String get rememberPassword => 'Remember your password? ';

  @override
  String get enterValidEmail => 'Please enter a valid email address.';

  @override
  String get enterSixDigitCode => 'Please enter the full 6-digit code.';

  @override
  String get passwordMinLength =>
      'Password or PIN must be at least 4 characters/digits.';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match. Please re-enter.';

  @override
  String verificationCodeSentTo(String email) {
    return 'Verification code sent to $email';
  }

  @override
  String get codeVerifiedSetPassword =>
      'Code verified successfully! Set your new password.';

  @override
  String get pleaseEnterOtp => 'Please enter the OTP';

  @override
  String get emailVerifiedLogin => 'Email verified! Please login.';

  @override
  String get skip => 'SKIP';

  @override
  String get next => 'NEXT';

  @override
  String get getStarted => 'GET STARTED';

  @override
  String get onboarding1Subtitle => 'ETHIOPIAN ORGANICS';

  @override
  String get onboarding1Title => 'Highland\nFreshness';

  @override
  String get onboarding1Desc =>
      'Directly from the highlands to your kitchen. Fresh, organic, and chemical-free produce.';

  @override
  String get onboarding2Subtitle => 'FARM TO TABLE';

  @override
  String get onboarding2Title => '24h Rapid\nSupply';

  @override
  String get onboarding2Desc =>
      'Our efficient supply chain ensures your produce arrives within 24 hours of harvest.';

  @override
  String get personalTag => 'Personal';

  @override
  String get securityTag => 'Security';

  @override
  String get directTag => 'Direct';

  @override
  String get defaultUserName => 'Green Africa Farm User';

  @override
  String fieldIsRequired(String field) {
    return '$field is required';
  }

  @override
  String get profileUpdateFailed =>
      'Failed to update profile. Please try again.';

  @override
  String get noOrdersDesc =>
      'You haven\'t placed any orders yet. Start shopping to get fresh, organic produce delivered to your door.';

  @override
  String get addressHint => 'Street address, apartment, suite, etc.';

  @override
  String get changePinPassword => 'Change PIN & Password';

  @override
  String get customerAccountSecurity => 'Customer Account Security';

  @override
  String accountLabel(String email) {
    return 'Account: $email';
  }

  @override
  String get secureOtpViaBrevo => 'Secure OTP verification via Brevo';

  @override
  String get stepVerificationCode => '1. Verification Code (Brevo OTP)';

  @override
  String get resend => 'Resend';

  @override
  String get sendCode => 'Send Code';

  @override
  String get otpSentCheckInbox =>
      'A 6-digit code has been sent to your email. Check your inbox or spam folder.';

  @override
  String get stepNewPinPassword => '2. New PIN / Password';

  @override
  String get enterNewPinHint => 'Enter new PIN or password (min 4 chars)';

  @override
  String get stepConfirmNewPinPassword => '3. Confirm New PIN / Password';

  @override
  String get reEnterNewPinHint => 'Re-enter new PIN or password';

  @override
  String get updatePinPassword => 'Update PIN / Password';

  @override
  String get securityPinUpdated => 'Security PIN Updated!';

  @override
  String get securityPinUpdatedDesc =>
      'Your security PIN / Password has been updated successfully via Brevo verification.';

  @override
  String get requestCodeFirst => 'Please request a verification code first.';

  @override
  String get pinMinLength =>
      'PIN / Password must be at least 4 digits or characters.';

  @override
  String get pinsDoNotMatch => 'New PINs do not match. Please re-enter.';

  @override
  String get connectOrderGrow => 'Connect • Order • Grow';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutUs => 'About Us';

  @override
  String get theProblemWeSaw => 'The Problem We Saw';

  @override
  String get ourMission => 'Our Mission';

  @override
  String get whatWeOffer => 'What We Offer Under One Digital Roof';

  @override
  String get whyFarmersChoose => 'Why Farmers Choose Green Africa Farm';

  @override
  String get whoIsItFor => 'Who Is Green Africa Farm For?';

  @override
  String get ourCoreValues => 'Our Core Values';

  @override
  String get honestyTitle => 'Honesty';

  @override
  String get honestyDesc =>
      'Every product label, expiry date, and price is transparent.';

  @override
  String get reliabilityTitle => 'Reliability';

  @override
  String get reliabilityDesc =>
      'If we say \"delivery by Thursday,\" we deliver by Thursday.';

  @override
  String get inclusivityTitle => 'Inclusivity';

  @override
  String get inclusivityDesc =>
      'We serve the one-acre farmer and the hundred-acre farmer equally.';

  @override
  String get innovationTitle => 'Innovation';

  @override
  String get innovationDesc =>
      'We constantly add features like planting calendars and livestock health reminders.';

  @override
  String get ourPromise => 'Our Promise to You';

  @override
  String get joinMovement => 'Join the Green Africa Farm Movement';

  @override
  String get followUs => 'Follow Us';

  @override
  String get legal => 'Legal';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get allRightsReserved =>
      '© 2026 Green Africa Farm. All rights reserved.';

  @override
  String get chatWithMerchants => 'Chat with Merchants';

  @override
  String get chatGatekeeperDesc =>
      'Sign in to send inquiries, ask questions about agricultural inputs, and negotiate directly with verified suppliers.';

  @override
  String get loginToStartChatting => 'Login to Start Chatting';

  @override
  String get unableToLoadMessages => 'Unable to load messages';

  @override
  String get checkNetworkTryAgain =>
      'Please check your network connection and try again.';

  @override
  String get noConversationsYet => 'No Conversations Yet';

  @override
  String get noConversationsDesc =>
      'Browse verified agricultural suppliers and start a conversation from any product page to discuss pricing and orders.';

  @override
  String get exploreMarketplace => 'Explore Marketplace';

  @override
  String nProductsDiscussed(int count) {
    return '$count products discussed';
  }

  @override
  String get moaVerified => 'MoA Verified';

  @override
  String get customerRole => 'Customer';

  @override
  String get monitorMode => 'Monitor';

  @override
  String get noMessagesYet => 'No messages yet';

  @override
  String get startConversation => 'Start the conversation!';

  @override
  String get typeMessageHint => 'Type a message...';

  @override
  String get superAdminMonitorBanner =>
      'SuperAdmin Read-Only Monitoring Mode • Customer (Right) • Merchant (Left)';

  @override
  String get noProductsDiscussed => 'No Products Discussed';

  @override
  String get failedToLoadThreads => 'Failed to load product threads';

  @override
  String get startConversationHint => 'Start conversation...';

  @override
  String get productFallback => 'Product';

  @override
  String get filtersLabel => 'Filters';

  @override
  String get sortByPrefix => 'Sort by: ';

  @override
  String get lowHigh => 'Low-High';

  @override
  String get highLow => 'High-Low';

  @override
  String get chatNotAvailable => 'Chat not available for this item';

  @override
  String get chatLabel => 'Chat';

  @override
  String get noProductsAvailable => 'No products available';

  @override
  String get noSurprisePicks => 'No surprise picks available';

  @override
  String get surprisePicksLine1 => 'Surprise\n';

  @override
  String get surprisePicksLine2 => 'Picks!';

  @override
  String get surprisePicksDrawerDesc =>
      'A curated set of products tagged as Surprise-pick.';

  @override
  String get errorLoadingNewArrivals => 'Error loading new arrivals';

  @override
  String get noNewArrivalsAvailable => 'No new arrivals available';

  @override
  String nNewArrivals(int count) {
    return '$count New Arrivals';
  }

  @override
  String get noNewArrivals => 'No New Arrivals';

  @override
  String get checkBackSoon => 'Check back soon for new products';

  @override
  String get yesterday => 'Yesterday';

  @override
  String minutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String hoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String daysAgo(int count) {
    return '${count}d ago';
  }

  @override
  String get adsTitle => 'Ads';

  @override
  String get errorLoadingAds => 'Error loading ads';

  @override
  String get noAdsAvailable => 'No ads available';

  @override
  String get adDetails => 'Ad Details';

  @override
  String addedToCartTitle(String title) {
    return '$title added to cart';
  }

  @override
  String get gallery => 'Gallery';

  @override
  String get relatedAds => 'Related Ads';

  @override
  String errorWithMessage(String message) {
    return 'Error: $message';
  }
}
