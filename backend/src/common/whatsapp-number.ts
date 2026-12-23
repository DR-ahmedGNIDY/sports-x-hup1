/**
 * The number WhatsApp needs: international, digits only. A local number
 * ("010…") is completed with [dialCode], or Egypt's.
 */
export function toWhatsAppNumber(
  raw: string | undefined | null,
  dialCode?: string,
): string | null {
  const trimmed = (raw ?? '').trim();
  if (!trimmed) return null;
  if (trimmed.startsWith('+')) return trimmed.replace(/\D/g, '');
  const digits = trimmed.replace(/\D/g, '');
  if (digits.startsWith('00')) return digits.slice(2);
  if (digits.startsWith('0')) {
    const code = (dialCode || '+20').replace(/\D/g, '');
    return code + digits.slice(1);
  }
  return digits;
}
