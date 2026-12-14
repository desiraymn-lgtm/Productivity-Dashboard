import { toggleHabitToday, deleteHabit } from '@/app/actions';
import AddHabitForm from './AddHabitForm';
import { SparkIcon } from './icons';
import type { HabitWithStreak } from '@/lib/types';

const STREAK_GOAL = 30;

export default function HabitTracker({ habits }: { habits: HabitWithStreak[] }) {
  const doneToday = habits.filter((h) => h.doneToday).length;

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

      <ul className="habit-list">
        {habits.map((habit) => {
          const toggleWithId = toggleHabitToday.bind(null, habit.id, habit.doneToday);
          const deleteWithId = deleteHabit.bind(null, habit.id);

          return (
            <li key={habit.id} className="habit-row">
              <form action={toggleWithId}>
                <button
                  type="submit"
                  className={`checkbox${habit.doneToday ? ' is-checked' : ''}`}
                  aria-label={habit.doneToday ? 'Mark as not done today' : 'Mark as done today'}
                >
                  {habit.doneToday ? '✓' : ''}
                </button>
              </form>

              <div className="habit-body">
                <span className="habit-name">{habit.name}</span>
                <span className="habit-progress">
                  <span className="habit-progress-bar">
                    <span style={{ width: `${Math.min(habit.streak, STREAK_GOAL) / STREAK_GOAL * 100}%` }} />
                  </span>
                  <span className="habit-progress-label">
                    {habit.streak > 0 ? `${habit.streak} day streak` : 'no streak yet'}
                  </span>
                </span>
              </div>

              <form action={deleteWithId}>
                <button type="submit" className="row-delete" aria-label="Delete habit">
                  ×
                </button>
              </form>
            </li>
          );
        })}
      </ul>
    </section>
  );
}
