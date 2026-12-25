/// Mirrors `toPaymentView` and `/club-payments` on the backend
/// (`backend/src/player-subscriptions/`).
library;

import 'dart:math';

import 'subscription.dart';

/// Identifies one attempt to record money, so a retry is not a second one.
String newRequestId() => List.generate(
  32,
  (_) => Random.secure().nextInt(16).toRadixString(16),
).join();

enum PaymentMethod {
  cash('CASH'),
  instapay('INSTAPAY'),
  vodafoneCash('VODAFONE_CASH'),
  bankTransfer('BANK_TRANSFER');

  const PaymentMethod(this.wireValue);
  final String wireValue;

  static PaymentMethod fromWire(String? value) => values.firstWhere(
    (method) => method.wireValue == value,
    orElse: () => cash,
  );
}

enum PaymentCancelReason {
  duplicate('DUPLICATE'),
  wrongAmount('WRONG_AMOUNT'),
  refunded('REFUNDED'),
  other('OTHER');

  const PaymentCancelReason(this.wireValue);
  final String wireValue;

  static PaymentCancelReason fromWire(String? value) => values.firstWhere(
    (reason) => reason.wireValue == value,
    orElse: () => other,
  );
}

class SubscriptionPayment {
  const SubscriptionPayment({
    required this.id,
    required this.amountMinor,
    required this.method,
    required this.paidOn,
    required this.receiptNumber,
    this.note,
    this.receivedByName,
    this.cancelReason,
  });

  final String id;
  final int amountMinor;
  final PaymentMethod method;
  final String paidOn;
  final int receiptNumber;
  final String? note;
  final String? receivedByName;

  /// Set only on a cancelled payment.
  final PaymentCancelReason? cancelReason;

  bool get cancelled => cancelReason != null;

  static SubscriptionPayment fromJson(Map<String, dynamic> json) =>
      SubscriptionPayment(
        id: json['id'] as String,
        amountMinor: (json['amountMinor'] as num).toInt(),
        method: PaymentMethod.fromWire(json['method'] as String?),
        paidOn: json['paidOn'] as String,
        receiptNumber: (json['receiptNumber'] as num).toInt(),
        note: json['note'] as String?,
        receivedByName: json['receivedByName'] as String?,
        cancelReason: json['cancelled'] == true
            ? PaymentCancelReason.fromWire(json['cancelReason'] as String?)
            : null,
      );
}

class ReceiptClub {
  const ReceiptClub({required this.name, this.logoUrl});

  final String name;
  final String? logoUrl;

  static ReceiptClub fromJson(Object? json) => json is Map<String, dynamic>
      ? ReceiptClub(
          name: json['name'] as String? ?? '',
          logoUrl: json['logoUrl'] as String?,
        )
      : const ReceiptClub(name: '');
}

/// One unsettled subscription.
class PaymentDue {
  const PaymentDue({
    required this.subscriptionId,
    required this.playerUserId,
    required this.name,
    required this.status,
    required this.endDate,
    required this.remainingMinor,
    this.photoUrl,
    this.whatsAppPhone,
  });

  final String subscriptionId;
  final String playerUserId;
  final String name;
  final String? photoUrl;

  /// Null without a number on file, or without permission to see it.
  final String? whatsAppPhone;
  final SubscriptionStatus status;
  final String endDate;
  final int remainingMinor;

  static PaymentDue fromJson(Map<String, dynamic> json) => PaymentDue(
    subscriptionId: json['subscriptionId'] as String,
    playerUserId: json['playerUserId'] as String,
    name: joinName(json['firstName'] as String?, json['lastName'] as String?),
    photoUrl: json['photoUrl'] as String?,
    whatsAppPhone: json['whatsAppPhone'] as String?,
    status: SubscriptionStatus.fromWire(json['status'] as String?),
    endDate: json['endDate'] as String,
    remainingMinor: (json['remainingMinor'] as num).toInt(),
  );
}

class CollectedMoney {
  const CollectedMoney({required this.totalMinor, required this.byMethod});

  final int totalMinor;
  final Map<PaymentMethod, int> byMethod;
}

/// The collection page.
class ClubPayments {
  const ClubPayments({
    required this.dues,
    required this.club,
    this.collected,
    this.recordingAs,
  });

  final List<PaymentDue> dues;
  final ReceiptClub club;

  /// Null for a coach: the takings are the club's to see.
  final CollectedMoney? collected;

  /// The name the next receipt will carry.
  final String? recordingAs;

  int get remainingMinor =>
      dues.fold(0, (sum, due) => sum + due.remainingMinor);

  static ClubPayments fromJson(Map<String, dynamic> json) {
    final collected = json['collected'] as Map<String, dynamic>?;
    final byMethod =
        collected?['byMethod'] as Map<String, dynamic>? ?? const {};
    return ClubPayments(
      dues: [
        for (final row in json['dues'] as List<dynamic>? ?? const [])
          PaymentDue.fromJson(row as Map<String, dynamic>),
      ],
      club: ReceiptClub.fromJson(json['club']),
      recordingAs: json['recordingAs'] as String?,
      collected: collected == null
          ? null
          : CollectedMoney(
              totalMinor: (collected['totalMinor'] as num?)?.toInt() ?? 0,
              byMethod: {
                for (final method in PaymentMethod.values)
                  method: (byMethod[method.wireValue] as num?)?.toInt() ?? 0,
              },
            ),
    );
  }
}

/// One player's periods and payments.
class PlayerPayments {
  const PlayerPayments({
    required this.detail,
    required this.club,
    this.recordingAs,
    this.canCancel = false,
  });

  final PlayerSubscriptionDetail detail;
  final ReceiptClub club;
  final String? recordingAs;
  final bool canCancel;

  static PlayerPayments fromJson(Map<String, dynamic> json) => PlayerPayments(
    detail: PlayerSubscriptionDetail.fromJson(json),
    club: ReceiptClub.fromJson(json['club']),
    recordingAs: json['recordingAs'] as String?,
    canCancel: json['canCancel'] == true,
  );
}

/// A payment and its subscription as they stand after it.
class RecordedPayment {
  const RecordedPayment({required this.subscription, required this.payment});

  final PlayerSubscription subscription;
  final SubscriptionPayment payment;

  static RecordedPayment fromJson(Map<String, dynamic> json) => RecordedPayment(
    subscription: PlayerSubscription.fromJson(
      json['subscription'] as Map<String, dynamic>,
    ),
    payment: SubscriptionPayment.fromJson(
      json['payment'] as Map<String, dynamic>,
    ),
  );
}
