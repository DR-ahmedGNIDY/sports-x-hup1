import {
  PlayerSubscriptionDocument,
  SubscriptionPayment,
} from './schemas/player-subscription.schema';

export function toPaymentView(payment: SubscriptionPayment) {
  return {
    id: payment._id.toString(),
    amountMinor: payment.amountMinor,
    method: payment.method,
    paidOn: payment.paidOn,
    note: payment.note,
    receiptNumber: payment.receiptNumber,
    receivedByName: payment.receivedByName,
    cancelled: Boolean(payment.cancelledAt),
    cancelReason: payment.cancelReason,
  };
}

export function toSubscriptionView(subscription: PlayerSubscriptionDocument) {
  const payments = subscription.payments ?? [];
  const recorded = payments.reduce(
    (sum, p) => (p.cancelledAt ? sum : sum + p.amountMinor),
    0,
  );
  return {
    id: subscription._id.toString(),
    playerUserId: subscription.playerUserId.toString(),
    plan: subscription.plan,
    startDate: subscription.startDate,
    endDate: subscription.endDate,
    amountMinor: subscription.amountMinor,
    paidMinor: subscription.paidMinor,
    // Paid before payments were recorded one by one: no date, no receipt.
    openingMinor: subscription.paidMinor - recorded,
    // Newest first.
    payments: [...payments]
      .sort(
        (a, b) =>
          b.paidOn.localeCompare(a.paidOn) || b.receiptNumber - a.receiptNumber,
      )
      .map(toPaymentView),
    notes: subscription.notes,
    lastReminderAt: subscription.lastReminderAt,
  };
}

export function toSubscriptionViewOrNull(
  subscription: PlayerSubscriptionDocument | null,
) {
  return subscription ? toSubscriptionView(subscription) : null;
}

/** The player's own copy: without what the club noted on each payment. */
export function toOwnSubscriptionViewOrNull(
  subscription: PlayerSubscriptionDocument | null,
) {
  if (!subscription) return null;
  const view = toSubscriptionView(subscription);
  return {
    ...view,
    payments: view.payments.map((p) => ({ ...p, note: undefined })),
  };
}
