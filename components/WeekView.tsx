'use client';

import { useState } from 'react';
import { toggleHabitLogDate } from '@/app/actions';
import { currentWeekDays } from '@/lib/dates';
import { habitColorVar } from '@/lib/habitColors';
import type { HabitWithStreak } from '@/lib/types';

export default function WeekView({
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

  if (habits.length === 0) {
    return <p className="empty">No daily tasks yet.</p>;
  }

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
    <div className="week-grid-wrap">
      <table className="week-grid">
        <thead>
          <tr>
            <th className="week-grid-habit-col">Task</th>
            {days.map((day) => (
              <th key={day.key} className={day.isToday ? 'is-today' : ''}>
                {day.label}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {habits.map((habit, i) => {
            const color = habitColorVar(i);
            return (
              <tr key={habit.id}>
                <td className="week-grid-habit-col">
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
              </tr>
            );
          })}
        </tbody>
      </table>
    </div>
  );
}
