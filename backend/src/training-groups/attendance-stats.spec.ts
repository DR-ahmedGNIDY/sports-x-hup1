import { AttendanceStatus } from '../calendar-events/schemas/calendar-event.schema';
import { absenceStreak, tally } from './attendance-stats';

const { PRESENT, LATE, EXCUSED, ABSENT } = AttendanceStatus;

describe('attendance stats', () => {
  it('counts late as attended and leaves excused out of the rate', () => {
    expect(tally([PRESENT, LATE, EXCUSED, ABSENT])).toEqual({
      present: 1,
      late: 1,
      excused: 1,
      absent: 1,
      rate: 67,
    });
  });

  it('has no rate when nothing counts towards it', () => {
    expect(tally([]).rate).toBeNull();
    expect(tally([EXCUSED]).rate).toBeNull();
  });

  it('counts absences back from the latest session until one attended', () => {
    expect(absenceStreak([ABSENT, ABSENT, LATE, ABSENT])).toBe(2);
    expect(absenceStreak([PRESENT, ABSENT, ABSENT])).toBe(0);
  });

  it('skips excused and unmarked sessions inside a run', () => {
    expect(absenceStreak([ABSENT, EXCUSED, ABSENT, undefined, ABSENT])).toBe(3);
  });
});
