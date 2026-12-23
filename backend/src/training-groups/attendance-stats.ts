import { AttendanceStatus } from '../calendar-events/schemas/calendar-event.schema';

/** Absences in a row at which the club is told to follow up. */
export const FOLLOW_UP_ABSENCES = 3;

export interface AttendanceTally {
  present: number;
  late: number;
  excused: number;
  absent: number;
  /** Whole percent, or null when nothing counts towards it yet. */
  rate: number | null;
}

/**
 * Late counts as attended; an excused absence counts neither for nor
 * against.
 */
export function tally(statuses: AttendanceStatus[]): AttendanceTally {
  const count = (s: AttendanceStatus) => statuses.filter((x) => x === s).length;
  const present = count(AttendanceStatus.PRESENT);
  const late = count(AttendanceStatus.LATE);
  const absent = count(AttendanceStatus.ABSENT);
  const counted = present + late + absent;
  return {
    present,
    late,
    excused: count(AttendanceStatus.EXCUSED),
    absent,
    rate: counted ? Math.round(((present + late) / counted) * 100) : null,
  };
}

/**
 * Unexcused absences in a row, counting back from the latest session.
 * [statuses] is newest first. Excused and unmarked sessions are skipped:
 * they neither add to a run nor end it.
 */
export function absenceStreak(
  statuses: Array<AttendanceStatus | undefined>,
): number {
  let streak = 0;
  for (const status of statuses) {
    if (!status || status === AttendanceStatus.EXCUSED) continue;
    if (status !== AttendanceStatus.ABSENT) break;
    streak += 1;
  }
  return streak;
}
