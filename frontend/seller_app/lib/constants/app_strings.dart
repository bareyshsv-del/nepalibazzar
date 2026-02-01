/// Centralized strings for seller app - all user-facing text
/// Change here for language translation support
class AppStrings {
  // ============================================================================
  // APP LABELS
  // ============================================================================

  static const String appName = 'Nepali Bazzar';
  static const String appTitle = 'Nepali Bazzar - Seller';
  static const String sellerPortal = 'Seller Portal';

  // ============================================================================
  // AUTHENTICATION
  // ============================================================================

  static const String sellerLogin = 'Seller Login';
  static const String login = 'Login';
  static const String logout = 'Logout';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String register = 'Register';
  static const String registerAsArtisan = 'Sell Your Handmade Crafts';
  static const String applyNow = 'Apply Now';

  // ============================================================================
  // NAVIGATION
  // ============================================================================

  static const String dashboard = 'Dashboard';
  static const String myProducts = 'My Products';
  static const String products = 'Products';
  static const String customRequests = 'Custom Requests';
  static const String earnings = 'Earnings';
  static const String onboarding = 'Onboarding';
  static const String settings = 'Settings';
  static const String profile = 'Profile';

  // ============================================================================
  // DASHBOARD
  // ============================================================================

  static const String welcomeBack = 'Welcome Back';
  static const String dashboardOverview = 'Dashboard Overview';
  static const String totalProducts = 'Total Products';
  static const String totalOrders = 'Total Orders';
  static const String pendingBids = 'Pending Bids';
  static const String totalEarnings = 'Total Earnings';
  static const String recentOrders = 'Recent Orders';
  static const String noOrdersYet = 'No orders yet';

  // ============================================================================
  // PRODUCTS MANAGEMENT
  // ============================================================================

  static const String addProduct = 'Add Product';
  static const String editProduct = 'Edit Product';
  static const String deleteProduct = 'Delete Product';
  static const String productName = 'Product Name';
  static const String productDescription = 'Description';
  static const String price = 'Price (NPL)';
  static const String quantity = 'Quantity';
  static const String category = 'Category';
  static const String images = 'Product Images';
  static const String uploadImages = 'Upload Images';
  static const String stock = 'Stock';
  static const String inStock = 'In Stock';
  static const String outOfStock = 'Out of Stock';
  static const String productAdded = 'Product added successfully';
  static const String productUpdated = 'Product updated successfully';
  static const String productDeleted = 'Product deleted successfully';

  // ============================================================================
  // CUSTOM REQUESTS
  // ============================================================================

  static const String viewRequests = 'View Requests';
  static const String placeBid = 'Place Bid';
  static const String submitBid = 'Submit Bid';
  static const String bidAmount = 'Bid Amount (NPL)';
  static const String bidNote = 'Bid Note (optional)';
  static const String deliveryDays = 'Delivery Days';
  static const String bidSubmitted = 'Bid submitted successfully';
  static const String noBidsPlaced = 'You haven\'t placed any bids yet';
  static const String requestDetails = 'Request Details';
  static const String budget = 'Budget (NPL)';
  static const String deadline = 'Deadline';
  static const String viewAllRequests = 'View All Requests';

  // ============================================================================
  // EARNINGS & PAYOUTS
  // ============================================================================

  static const String totalEarningsNPL = 'Total Earnings (NPL)';
  static const String monthlyEarnings = 'Monthly Earnings';
  static const String pendingPayouts = 'Pending Payouts';
  static const String payoutAccount = 'Payout Account';
  static const String bankName = 'Bank Name';
  static const String accountNumber = 'Account Number';
  static const String setupPayout = 'Setup Payout Account';
  static const String updatePayout = 'Update Payout Details';
  static const String transactionHistory = 'Transaction History';
  static const String paymentReceived = 'Payment Received';
  static const String noTransactions = 'No transactions yet';
  static const String earnedNPL = 'Earned NPL';

  // ============================================================================
  // ONBOARDING
  // ============================================================================

  static const String onboardingProgress = 'Onboarding Progress';
  static const String milestone = 'Milestone';
  static const String stepXOfY = 'Step';
  static const String milestone1 = 'Account Created';
  static const String milestone2 = 'Profile Setup';
  static const String milestone3 = 'Documents Uploaded';
  static const String milestone4 = 'Product Proof';
  static const String milestone5 = 'Provisional Approval';
  static const String milestone6 = 'Payout Setup';
  static const String milestone7 = 'Field Verification';
  static const String milestone8 = 'Fully Verified';
  static const String completed = 'Completed';
  static const String pending = 'Pending';
  static const String nextStep = 'Next Step';
  static const String viewGuidance = 'View Guidance';

  // ============================================================================
  // DOCUMENTS
  // ============================================================================

  static const String documents = 'Documents';
  static const String identityProof = 'Identity Proof';
  static const String businessRegistration = 'Business Registration';
  static const String uploadDocument = 'Upload Document';
  static const String documentUploaded = 'Document uploaded successfully';
  static const String verificationPending = 'Verification Pending';
  static const String approved = 'Approved';
  static const String rejected = 'Rejected';
  static const String reupload = 'Reupload';

  // ============================================================================
  // ORDERS
  // ============================================================================

  static const String orderStatus = 'Order Status';
  static const String orderDate = 'Order Date';
  static const String deliveryDate = 'Delivery Date';
  static const String buyer = 'Buyer';
  static const String amount = 'Amount';
  static const String processing = 'Processing';
  static const String shipped = 'Shipped';
  static const String delivered = 'Delivered';
  static const String cancelled = 'Cancelled';
  static const String markAsShipped = 'Mark as Shipped';
  static const String markAsDelivered = 'Mark as Delivered';

  // ============================================================================
  // COMMON ACTIONS
  // ============================================================================

  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String add = 'Add';
  static const String update = 'Update';
  static const String submit = 'Submit';
  static const String apply = 'Apply';
  static const String clear = 'Clear';
  static const String refresh = 'Refresh';
  static const String loading = 'Loading...';
  static const String noData = 'No data found';
  static const String error = 'Error';
  static const String success = 'Success';
  static const String warning = 'Warning';
  static const String info = 'Information';

  // ============================================================================
  // ERROR MESSAGES
  // ============================================================================

  static const String fieldRequired = 'This field is required';
  static const String invalidEmail = 'Invalid email address';
  static const String passwordTooShort =
      'Password must be at least 6 characters';
  static const String passwordMismatch = 'Passwords do not match';
  static const String errorOccurred = 'An error occurred. Please try again.';
  static const String networkError =
      'Network error. Please check your connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String failedToLoadData = 'Failed to load data';

  // ============================================================================
  // USER ROLES
  // ============================================================================

  static const String seller = 'Seller';
  static const String artisan = 'Artisan';
  static const String craftspeople = 'Craftspeople';

  // ============================================================================
  // STATS
  // ============================================================================

  static const String averageRating = 'Average Rating';
  static const String responseTime = 'Response Time';
  static const String completionRate = 'Completion Rate';
  static const String totalSales = 'Total Sales';
  static const String newOrders = 'New Orders';
}
