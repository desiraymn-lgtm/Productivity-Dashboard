import { toggleHabitLogDate, deleteHabit } from '@/app/actions';
import AddHabitForm from './AddHabitForm';
import { SparkIcon } from './icons';
import { currentWeekDays } from '@/lib/dates';
import { habitColorVar } from '@/lib/habitColors';
import type { HabitWithStreak } from '@/lib/types';

export default function HabitTracker({
  habits,
  logsByHabit,
}: {
  habits: HabitWithStreak[];
  logsByHabit: Record<number, string[]>;
}) {
  const doneToday = habits.filter((h) => h.doneToday).length;
  const days = currentWeekDays();

  return (
    <section className="card">
      <div className="card-head">
        <span className="card-head-label">
          <span className="card-icon">
            <SparkIcon />
          </span>
          <h2>Habits</h2>
        </span>
        <span className="tally">
          {doneToday}/{habits.length} today
        </span>
      </div>

      <AddHabitForm />

      {habits.length === 0 && <p className="empty">No habits yet. Add one to start a streak.</p>}

      {habits.length > 0 && (
        <div className="habit-table-wrap">
          <table className="habit-table">
            <thead>
              <tr>
                <th className="habit-table-name-col">Habit</th>
                {days.map((day) => (
                  <th key={day.key} className={day.isToday ? 'is-today' : ''}>
                    {day.label}
                  </th>
                ))}
                <th>Streak</th>
                <th aria-hidden="true" />
              </tr>
            </thead>
            <tbody>
              {habits.map((habit, i) => {
                const color = habitColorVar(i);
                const logged = logsByHabit[habit.id] ?? [];
                const deleteWithId = deleteHabit.bind(null, habit.id);

                return (
                  <tr key={habit.id}>
                    <td className="habit-table-name-col">
                      <span className="habit-dot" style={{ background: color }} aria-hidden="true" />
                      {habit.name}
                    </td>
                    {days.map((day) => {
                      const done = logged.includes(day.key);
                      const toggleWithDate = toggleHabitLogDate.bind(null, habit.id, day.key, done);
                      return (
                        <td key={day.key}>
                          <form action={toggleWithDate}>
                            <button
                              type="submit"
                              className={`habit-week-dot${done ? ' is-done' : ''}${day.isToday ? ' is-today' : ''}`}
                              style={done ? { background: color, borderColor: color } : undefined}
                              aria-label={`${habit.name} — ${day.label}`}
                            />
                          </form>
                        </td>
                      );
                    })}
                    <td className="habit-table-streak">{habit.streak > 0 ? `${habit.streak}d` : '—'}</td>
                    <td>
                      <form action={deleteWithId}>
                        <button type="submit" className="row-delete" aria-label="Delete habit">
                          ×
                        </button>
                      </form>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      )}
    </section>
  );
}
