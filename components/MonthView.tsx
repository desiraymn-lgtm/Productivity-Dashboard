'use client';

import { useState } from 'react';
import { toggleHabitLogDate } from '@/app/actions';
import { currentDateKey, currentLocalDate, toDateKey } from '@/lib/dates';
import { habitColorVar } from '@/lib/habitColors';
import type { HabitWithStreak } from '@/lib/types';

const WEEKDAY_LABELS = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

export default function MonthView({
  habits,
  logsByHabit,
}: {
  habits: HabitWithStreak[];
  logsByHabit: Record<number, string[]>;
}) {
  const [monthOffset, setMonthOffset] = useState(0);
  const [localLogs, setLocalLogs] = useState<Record<number, Set<string>>>(() =>
    Object.fromEntries(habits.map((h) => [h.id, new Set(logsByHabit[h.id] ?? [])]))
  );

  const base = currentLocalDate();
  base.setDate(1);
  base.setMonth(base.getMonth() + monthOffset);
  const year = base.getFullYear();
  const month = base.getMonth();

  const monthLabel = base.toLocaleDateString('en-US', { month: 'long', year: 'numeric' });
  const firstWeekday = new Date(year, month, 1).getDay();
  const daysInMonth = new Date(year, month + 1, 0).getDate();
  const todayKey = currentDateKey();
  const today = currentLocalDate();
  const isCurrentMonth = today.getFullYear() === year && today.getMonth() === month;
  const relevantDays = isCurrentMonth ? today.getDate() : daysInMonth;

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
    <div className="month-view">
      <div className="month-nav">
        <button type="button" onClick={() => setMonthOffset((o) => o - 1)} aria-label="Previous month">
          ‹
        </button>
        <span>{monthLabel}</span>
        <button type="button" onClick={() => setMonthOffset((o) => o + 1)} aria-label="Next month">
          ›
        </button>
      </div>

      {habits.length === 0 ? (
        <p className="empty">No daily tasks yet.</p>
      ) : (
        <div className="habit-month-grid">
          {habits.map((habit, i) => {
            const color = habitColorVar(i);
            let doneCount = 0;
            const cells: { key: string | null; day: number | null; done: boolean }[] = [];
            for (let k = 0; k < firstWeekday; k++) cells.push({ key: null, day: null, done: false });
            for (let day = 1; day <= daysInMonth; day++) {
              const key = toDateKey(new Date(year, month, day));
              const done = isDone(habit.id, key);
              if (done) doneCount++;
              cells.push({ key, day, done });
            }
            const pct = relevantDays > 0 ? Math.round((doneCount / relevantDays) * 100) : 0;

            return (
              <div key={habit.id} className="habit-month-card">
                <div className="habit-month-card-head">
                  <span className="habit-dot" style={{ background: color }} aria-hidden="true" />
                  <span>{habit.name}</span>
                </div>

                <div className="month-grid month-grid-labels">
                  {WEEKDAY_LABELS.map((label, idx) => (
                    <span key={idx}>{label}</span>
                  ))}
                </div>
                <div className="month-grid">
                  {cells.map((cell, idx) =>
                    cell.day == null ? (
                      <span key={idx} className="month-cell is-empty" />
                    ) : (
                      <button
                        key={idx}
                        type="button"
                        className={`month-cell${cell.key === todayKey ? ' is-today' : ''}${cell.done ? ' is-done' : ''}`}
                        style={cell.done ? { background: color } : undefined}
                        aria-label={`${habit.name} — day ${cell.day}`}
                        onClick={() => handleToggle(habit.id, cell.key!)}
                      >
                        {cell.day}
                      </button>
                    )
                  )}
                </div>

                <div className="habit-month-stats">
                  <span>{habit.streak > 0 ? `${habit.streak} day streak` : 'No streak yet'}</span>
                  <span>{pct}%</span>
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
