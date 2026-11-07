import React, { useEffect, useMemo, useRef, useState } from 'react';
import Autocomplete, { Option } from './Autocomplete';
import { useDebouncedValue } from '../../hooks/use-debounced-value';

/** An address the user can pick: where it is and how to show it.. */
export interface AddressSuggestion {
  id: string;
  label: string;
  /** Secondary text such as city and region; may be empty. */
  detail: string;
  latitude: number;
  longitude: number;
}

/** Why a search could not give results. */
export enum AddressSearchFailure {
  Unavailable = 'unavailable',
  RateLimited = 'rateLimited',
}

/** Thrown by the `search` function when the lookup fails for a reason the box should explain. */
export class AddressSearchError extends Error {
  constructor(public readonly failure: AddressSearchFailure) {
    super(failure);
    this.name = 'AddressSearchError';
  }
}

/** Waiting for a pause in typing, in milliseconds. */
export const ADDRESS_SEARCH_DEBOUNCE_MS = 500;
/** Fewest characters that are searched. */
export const ADDRESS_SEARCH_MIN_LENGTH = 3;

export interface AddressSearchBoxTexts {
  label: string;
  placeholder?: string;
  loading: string;
  noMatches: string;
  offline: string;
  unavailable: string;
  rateLimited: string;
  noLocation: string;
}

export interface AddressSearchBoxProps {
  /** Looks addresses up; rejects with `AddressSearchError` for a failure the box should explain. */
  search: (text: string) => Promise<AddressSuggestion[]>;
  /** Called with the chosen address. The box saves nothing. */
  onSelect: (suggestion: AddressSuggestion) => void;
  texts: AddressSearchBoxTexts;
  disabled?: boolean;
  /** Overridable for tests. */
  debounceMs?: number;
  /** Overridable for tests; defaults to the browser's online state. */
  isOnline?: () => boolean;
}

type Status = 'idle' | 'loading' | 'results' | 'empty' | 'offline' | AddressSearchFailure;

const hasLocation = (s: AddressSuggestion) =>
  Number.isFinite(s.latitude) && Number.isFinite(s.longitude) && Math.abs(s.latitude) <= 90 && Math.abs(s.longitude) <= 180;

const optionLabel = (s: AddressSuggestion) => (s.detail ? `${s.label}, ${s.detail}` : s.label);

/**
 * An address box: the user types, and after a 500 ms pause a short list of matching addresses appears. Only the latest
 * text's answer is shown; under three characters, or offline, nothing is requested. Choosing an address calls
 * `onSelect` and nothing else. Failures are explained in text and never block the rest of the screen.
 */
export const AddressSearchBox: React.FC<AddressSearchBoxProps> = ({
  search,
  onSelect,
  texts,
  disabled,
  debounceMs = ADDRESS_SEARCH_DEBOUNCE_MS,
  isOnline = () => typeof navigator === 'undefined' || navigator.onLine,
}) => {
  const [text, setText] = useState('');
  const [suggestions, setSuggestions] = useState<AddressSuggestion[]>([]);
  const [status, setStatus] = useState<Status>('idle');
  const [pickProblem, setPickProblem] = useState(false);
  const debounced = useDebouncedValue(text, debounceMs);
  // The text of a chosen address is not searched again, and a response for older text is dropped.
  const chosenText = useRef<string | null>(null);
  const latestRequest = useRef(0);

  const trimmedLive = text.trim();
  const tooShort = trimmedLive.length < ADDRESS_SEARCH_MIN_LENGTH;

  useEffect(() => {
    const query = debounced.trim();
    const requestId = ++latestRequest.current;
    if (query.length < ADDRESS_SEARCH_MIN_LENGTH || debounced === chosenText.current) {
      setStatus('idle');
      setSuggestions([]);
      return;
    }
    if (!isOnline()) {
      setStatus('offline');
      setSuggestions([]);
      return;
    }
    setStatus('loading');
    search(query).then(
      (found) => {
        if (requestId !== latestRequest.current) return;
        setSuggestions(found);
        setStatus(found.length > 0 ? 'results' : 'empty');
      },
      (err: unknown) => {
        if (requestId !== latestRequest.current) return;
        setSuggestions([]);
        setStatus(err instanceof AddressSearchError ? err.failure : AddressSearchFailure.Unavailable);
      },
    );
    // `search` and `isOnline` are stable for a screen's life; the debounced text is the trigger.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [debounced]);

  const options: Option[] = useMemo(
    () => (tooShort ? [] : suggestions.map((s) => ({ label: optionLabel(s), value: s.id }))),
    [suggestions, tooShort],
  );

  const message = (() => {
    if (tooShort) return undefined;
    switch (status) {
      case 'loading':
        return texts.loading;
      case 'empty':
        return texts.noMatches;
      case 'offline':
        return texts.offline;
      case AddressSearchFailure.Unavailable:
        return texts.unavailable;
      case AddressSearchFailure.RateLimited:
        return texts.rateLimited;
      default:
        return pickProblem ? texts.noLocation : undefined;
    }
  })();

  const handleChange = (value: Option | Option[] | null) => {
    if (!value || Array.isArray(value)) return;
    const picked = suggestions.find((s) => s.id === value.value);
    if (!picked) return;
    if (!hasLocation(picked)) {
      setPickProblem(true);
      return;
    }
    setPickProblem(false);
    chosenText.current = optionLabel(picked);
    setText(optionLabel(picked));
    setSuggestions([]);
    setStatus('idle');
    onSelect(picked);
  };

  return (
    <div data-testid="address-search-box">
      <Autocomplete
        label={texts.label}
        placeholder={texts.placeholder}
        options={options}
        value={null}
        freeSolo
        serverFiltered
        disabled={disabled}
        isLoading={status === 'loading' && !tooShort}
        loadingText={texts.loading}
        noOptionsText={message ?? ''}
        inputValue={text}
        onInputChange={(next) => {
          setPickProblem(false);
          setText(next);
        }}
        onChange={handleChange}
      />
      {message ? (
        <div role="status" data-testid="address-search-message" style={{ fontSize: 13, marginTop: 4 }}>
          {message}
        </div>
      ) : null}
    </div>
  );
};

export default AddressSearchBox;
