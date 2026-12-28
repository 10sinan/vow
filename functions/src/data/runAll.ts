/**
 * Runs every step, also after one has failed, and reports the errors at the
 * end: a trigger has to fail to be tried again.
 */
export async function runAll(what: string, steps: readonly (() => Promise<unknown>)[]): Promise<void> {
  const errors: unknown[] = [];
  for (const step of steps) {
    try {
      await step();
    } catch (error) {
      errors.push(error);
    }
  }
  if (errors.length > 0) throw new AggregateError(errors, `${what}: ${errors.map(String).join("; ")}`);
}
