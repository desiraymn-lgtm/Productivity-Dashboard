const HABIT_COLOR_VARS = ['--burgundy', '--caramel', '--taupe', '--sage', '--brass'];

/** Cycles habits through a few palette colors so each gets a stable, distinct accent. */
export function habitColorVar(index: number): string {
  return `var(${HABIT_COLOR_VARS[index % HABIT_COLOR_VARS.length]})`;
}
