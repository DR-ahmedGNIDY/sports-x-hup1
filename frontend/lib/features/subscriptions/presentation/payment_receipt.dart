import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/theme/app_radius.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/amount_in_words.dart';
import '../domain/payment.dart';
import '../domain/subscription.dart';
import 'payment_widgets.dart';
import 'subscription_widgets.dart';

class ReceiptData {
  const ReceiptData({
    required this.club,
    required this.playerName,
    required this.subscription,
    required this.payment,
    this.whatsAppPhone,
  });

  final ReceiptClub club;
  final String playerName;
  final PlayerSubscription subscription;
  final SubscriptionPayment payment;

  /// Where to send it; null hides the WhatsApp button.
  final String? whatsAppPhone;
}

Future<void> showReceipt(BuildContext context, ReceiptData data) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ReceiptSheet(data: data),
    );

/// The receipt as a one-page A5 PDF. It is a picture of what is on screen:
/// the PDF library cannot shape Arabic the way Flutter does.
Future<Uint8List> receiptPdf(ui.Image image) async {
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  final document = pw.Document()
    ..addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(24),
        build: (_) => pw.Align(
          alignment: pw.Alignment.topCenter,
          child: pw.Image(pw.MemoryImage(png!.buffer.asUint8List())),
        ),
      ),
    );
  return document.save();
}

class ReceiptSheet extends StatefulWidget {
  const ReceiptSheet({super.key, required this.data});

  final ReceiptData data;

  @override
  State<ReceiptSheet> createState() => _ReceiptSheetState();
}

class _ReceiptSheetState extends State<ReceiptSheet> {
  final _paper = GlobalKey();
  bool _busy = false;

  Future<void> _pdf(AppLocalizations l10n) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final boundary =
          _paper.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await receiptPdf(image);
      image.dispose();
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'receipt-${widget.data.payment.receiptNumber}.pdf',
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.receiptPdfFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _whatsApp(AppLocalizations l10n, String phone) {
    final ReceiptData(:payment, :subscription, :club, :playerName) =
        widget.data;
    openWhatsApp(
      phone,
      l10n.receiptWhatsAppMessage(
        playerName,
        paymentMoney(l10n, payment.amountMinor),
        paymentMethodLabel(l10n, payment.method),
        displayDate(payment.paidOn),
        payment.receiptNumber,
        paymentMoney(l10n, subscription.remainingMinor),
        club.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final phone = widget.data.whatsAppPhone;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RepaintBoundary(
            key: _paper,
            child: ReceiptPaper(data: widget.data),
          ),
          const SizedBox(height: 16),
          if (phone != null && !widget.data.payment.cancelled) ...[
            FilledButton.icon(
              onPressed: () => _whatsApp(l10n, phone),
              icon: const Icon(Icons.chat_outlined),
              label: Text(l10n.receiptWhatsApp),
            ),
            const SizedBox(height: 8),
          ],
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _pdf(l10n),
            icon: _busy
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            label: Text(
              kIsWeb ? l10n.receiptPdfDownload : l10n.receiptPdfShare,
            ),
          ),
        ],
      ),
    );
  }
}

const _ink = Color(0xFF0A0A0A);
const _faint = Color(0xFF52525B);
const _tint = Color(0xFFE2F3EF);
const _deep = Color(0xFF12463C);
const _cancelled = Color(0xFFB91C1C);

/// White paper whatever the app's theme: it is what gets printed.
class ReceiptPaper extends StatelessWidget {
  const ReceiptPaper({super.key, required this.data});

  final ReceiptData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final ReceiptData(:club, :payment, :subscription) = data;
    final logo = club.logoUrl;
    final receiver = payment.receivedByName;
    const small = TextStyle(color: _faint, fontSize: 13);

    Widget line(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: small)),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: const Color(0xFFE4E4E7)),
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: _ink, fontSize: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (logo != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: Image.network(
                        logo,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          club.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(l10n.receiptTitle, style: small),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    children: [
                      Text(l10n.receiptNumber, style: small),
                      Text(
                        '${payment.receiptNumber}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (payment.cancelled)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: _cancelled, width: 2),
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: Text(
                    l10n.receiptCancelled,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _cancelled,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _tint,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: DefaultTextStyle.merge(
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _deep),
                  child: Column(
                    children: [
                      Text(l10n.receiptReceived),
                      Text(
                        paymentMoney(l10n, payment.amountMinor),
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          decoration: payment.cancelled
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      Text(amountInWords(payment.amountMinor, arabic: arabic)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              line(l10n.receiptFrom, data.playerName),
              line(
                l10n.receiptFor,
                l10n.receiptForPlan(
                  subscriptionPlanLabel(l10n, subscription.plan),
                ),
              ),
              line(
                l10n.receiptPeriod,
                l10n.subscriptionPeriod(
                  displayDate(subscription.startDate),
                  displayDate(subscription.endDate),
                ),
              ),
              line(
                l10n.paymentMethodLabel,
                paymentMethodLabel(l10n, payment.method),
              ),
              line(l10n.receiptDate, displayDate(payment.paidOn)),
              if (receiver != null) line(l10n.receiptReceiver, receiver),
              const Divider(height: 24, color: Color(0xFFD4D4D8)),
              line(
                l10n.receiptTotal,
                paymentMoney(l10n, subscription.amountMinor),
              ),
              line(
                l10n.receiptPaidSoFar,
                paymentMoney(l10n, subscription.paidMinor),
              ),
              line(
                l10n.paymentsLeft,
                paymentMoney(l10n, subscription.remainingMinor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
