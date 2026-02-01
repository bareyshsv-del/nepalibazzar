/// Onboarding email model for seller onboarding
class OnboardingEmail {
  final String id;
  final String sellerId;
  final String sellerEmail;
  final String sellerName;
  final String username;
  final String temporaryPassword;
  final String subject;
  final String body;
  final DateTime sentAt;
  final bool isRead;

  const OnboardingEmail({
    required this.id,
    required this.sellerId,
    required this.sellerEmail,
    required this.sellerName,
    required this.username,
    required this.temporaryPassword,
    required this.subject,
    required this.body,
    required this.sentAt,
    required this.isRead,
  });

  /// Generate email body with sign-in instructions
  static String generateEmailBody(
    String businessName,
    String temporaryPassword,
  ) {
    return '''
Dear $businessName,

Congratulations! Your account on nepalibazzar-yorleek has been verified and is now ready for posting products.

================================================================================
GETTING STARTED
================================================================================

Your temporary password: $temporaryPassword

STEPS TO GET STARTED:

1. Visit: https://seller.nepalibazzar-yorleek.com/login
2. Enter your email address: [your registered email]
3. Enter your temporary password: $temporaryPassword
4. Click "Sign In"
5. Create your unique username (choose a memorable name for your shop)
6. Create a strong password (you must change the temporary password on first login)

IMPORTANT: Keep your credentials secure. Choose a unique username that represents your business well, as this will be visible to customers.

================================================================================
YOUR SELLER DETAILS
================================================================================

Your account has been created with the following information:
• Seller ID: [provided separately to admin]
• Email: [your registered email]
• Status: Verified and Active

You can now access the complete seller dashboard!

================================================================================
NEXT STEPS
================================================================================

After signing in and creating your credentials, you will access the Seller Dashboard where you can:

✓ Complete the "First Product Setup Tutorial" 
✓ Upload your first product
✓ Configure shipping and pricing
✓ Set up payment methods

The tutorial will guide you through the entire process of creating your first product and starting to sell on nepalibazzar-yorleek.

================================================================================
NEED HELP?
================================================================================

If you have any issues logging in or need support, please contact:
• Email: seller-support@nepalibazzar-yorleek.com
• Phone: +977-1-4123456
• Live Chat: https://nepalibazzar-yorleek.com/seller-support

We're here to help you succeed!

Best regards,
The nepalibazzar-yorleek Team
https://nepalibazzar-yorleek.com
''';
  }
}
