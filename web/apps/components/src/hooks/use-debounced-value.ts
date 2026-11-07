import { useEffect, useState } from 'react';

/**
 * The value, but only after it has stopped changing for `delayMs`. Used to wait for a pause in typing before a search
 * (e.g. a search box waiting 500 ms).
 */
export function useDebouncedValue<T>(value: T, delayMs: number): T {
  const [debounced, setDebounced] = useState(value);
  useEffect(() => {
    const timer = setTimeout(() => setDebounced(value), delayMs);
    return () => clearTimeout(timer);
  }, [value, delayMs]);
  return debounced;
}
