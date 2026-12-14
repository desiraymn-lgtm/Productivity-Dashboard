'use client';

import { useState } from 'react';
import { toggleHabitLogDate, deleteHabit } from '@/app/actions';
import AddHabitForm from './AddHabitForm';
import { currentWeekDays } from '@/lib/dates';
import { habitColorVar } from '@/lib/habitColors';
import type { HabitWithStreak } from '@/lib/types';

export default function DailyChecklist({
  habits,
  logsByHabit,
}: {
  habits: HabitWithStreak[];
  logsByHabit: Record<number, string[]>;
}) {
  const days = currentWeekDays();
  const [localLogs, setLocalLogs] = useState<Record<number, Set<string>>>(() =>
    Object.fromEntries(habits.map((h) => [h.id, new Set(logsByHabit[h.id] ?? [])]))
  );

  const todayKey = days.find((d) => d.isToday)?.key ?? '';
  const doneToday = habits.filter((h) => localLogs[h.id]?.has(todayKey)).length;

  function isDone(habitId: number, dayKey: string) {
    return localLogs[habitId]?.has(dayKey) ?? false;
  }

  function handleToggle(habitId: number, dayKey: string) {
    const wasDone = isDone(habitId, dayKey);
    setLocalLogs((prev) => {
      const next = new Set(prev[habitId]);
      if (wasDone) next.delete(dayKey);
      else next.add(dayKey);
      return { ...prev, [habitId]: next };
    });
    toggleHabitLogDate(habitId, dayKey, wasDone);
  }

  return (
    <>
      <div className="daily-summary">
        <h2>Today</h2>
        <span className="tally">
          {doneToday}/{habits.length} done
        </span>
      </div>

      <AddHabitForm />

      {habits.length === 0 && <p className="empty">No daily tasks yet. Add one above.</p>}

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
                const deleteWithId = deleteHabit.bind(null, habit.id);

                return (
                  <tr key={habit.id}>
                    <td className="habit-table-name-col">
                      <span className="habit-dot" style={{ background: color }} aria-hidden="true" />
                      {habit.name}
                    </td>
                    {days.map((day) => {
                      const done = isDone(habit.id, day.key);
                      return (
                        <td key={day.key}>
                          <button
                            type="button"
                            className={`habit-week-dot${done ? ' is-done' : ''}${day.isToday ? ' is-today' : ''}`}
                            style={done ? { background: color, borderColor: color } : undefined}
                            aria-label={`${habit.name} — ${day.label}`}
                            onClick={() => handleToggle(habit.id, day.key)}
                          />
                        </td>
                      );
                    })}
                    <td className="habit-table-streak">
                      {habit.streak > 0 ? `${habit.streak}d` : '—'}
                    </td>
                    <td>
                      <form action={deleteWithId}>
                        <button type="submit" className="row-delete" aria-label="Delete daily task">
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
    </>
  );
}
