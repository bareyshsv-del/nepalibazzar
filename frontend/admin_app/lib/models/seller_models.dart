/// Message model for admin-seller communication
class Message {
  final String id;

  /// Admin ID
  final String senderId;

  /// Seller ID
  final String recipientId;

  final String senderName;
  final String message;
  final DateTime sentAt;
  final bool isRead;

  const Message({
    required this.id,
    required this.senderId,
    required this.recipientId,
    required this.senderName,
    required this.message,
    required this.sentAt,
    required this.isRead,
  });
}

/// Admin message in a conversation thread
class AdminMessage {
  final String id;
  final String sellerId;
  final String adminName;
  final String message;
  final DateTime sentAt;

  /// True if message is from admin, false if from seller
  final bool isFromAdmin;

  const AdminMessage({
    required this.id,
    required this.sellerId,
    required this.adminName,
    required this.message,
    required this.sentAt,
    required this.isFromAdmin,
  });
}

/// Review of a seller
class SellerReview {
  final String id;
  final String sellerId;
  final String reviewerName;

  /// Rating from 1-5
  final double rating;

  final String reviewText;
  final DateTime createdAt;

  const SellerReview({
    required this.id,
    required this.sellerId,
    required this.reviewerName,
    required this.rating,
    required this.reviewText,
    required this.createdAt,
  });
}

/// Activity log entry for a seller
class SellerActivity {
  final String id;
  final String sellerId;

  /// Activity type: 'product_upload', 'product_held', 'message_sent', etc.
  final String activityType;

  final String description;
  final DateTime timestamp;

  /// Additional metadata related to the activity
  final Map<String, dynamic>? metadata;

  const SellerActivity({
    required this.id,
    required this.sellerId,
    required this.activityType,
    required this.description,
    required this.timestamp,
    this.metadata,
  });
}

/// Payment request from seller
class PaymentRequest {
  final String id;
  final String sellerId;
  final String sellerName;

  /// Amount in USD
  final double amount;

  /// Status: 'initiated', 'pending', 'completed', 'rejected'
  final String status;

  /// Transfer type: 'automatic', 'manual'
  final String transferType;

  final String bankName;
  final String accountNumber;

  /// Creation timestamp
  final DateTime createdAt;

  /// Completion timestamp
  final DateTime? completedAt;

  /// Additional remarks
  final String? remarks;

  const PaymentRequest({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    required this.amount,
    required this.status,
    required this.transferType,
    required this.bankName,
    required this.accountNumber,
    required this.createdAt,
    this.completedAt,
    this.remarks,
  });

  /// Create a copy with modified fields
  PaymentRequest copyWith({
    String? id,
    String? sellerId,
    String? sellerName,
    double? amount,
    String? status,
    String? transferType,
    String? bankName,
    String? accountNumber,
    DateTime? createdAt,
    DateTime? completedAt,
    String? remarks,
  }) {
    return PaymentRequest(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      transferType: transferType ?? this.transferType,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      remarks: remarks ?? this.remarks,
    );
  }

  /// Format amount as USD
  String get formattedAmount =>
      '\$${amount.toStringAsFixed(2).replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), ',')}';

  /// Check if payment is completed
  bool get isCompleted => status == 'completed';

  @override
  String toString() =>
      'PaymentRequest(id: $id, sellerId: $sellerId, amount: $amount)';
}
