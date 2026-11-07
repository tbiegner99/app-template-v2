import React from 'react';
import { act, fireEvent, render, screen } from '@testing-library/react';
import '@testing-library/jest-dom';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import {
  ADDRESS_SEARCH_DEBOUNCE_MS,
  AddressSearchBox,
  AddressSearchError,
  AddressSearchFailure,
  AddressSuggestion,
} from './AddressSearchBox';

const texts = {
  label: 'Search for an address',
  loading: 'Searching…',
  noMatches: 'No matches',
  offline: 'You are offline',
  unavailable: 'Search unavailable',
  rateLimited: 'Too fast',
  noLocation: 'No location',
};

const whiteHouse: AddressSuggestion = {
  id: 'a1', label: '1600 Pennsylvania Avenue NW', detail: 'Washington, DC', latitude: 38.8977, longitude: -77.0365,
};
const second: AddressSuggestion = { id: 'a2', label: '1 Infinite Loop', detail: 'Cupertino, CA', latitude: 37.33, longitude: -122.03 };

function setup(search = vi.fn().mockResolvedValue([whiteHouse, second]), extra: { isOnline?: () => boolean } = {}) {
  const onSelect = vi.fn();
  render(<AddressSearchBox search={search} onSelect={onSelect} texts={texts} {...extra} />);
  const input = screen.getByRole('combobox');
  const type = (value: string) => fireEvent.change(input, { target: { value } });
  const pause = async (ms = ADDRESS_SEARCH_DEBOUNCE_MS) => {
    await act(async () => {
      await vi.advanceTimersByTimeAsync(ms);
    });
  };
  return { search, onSelect, input, type, pause };
}

describe('AddressSearchBox', () => {
  beforeEach(() => vi.useFakeTimers());
  afterEach(() => vi.useRealTimers());

  it('waits for a 500 ms pause before looking anything up', async () => {
    const { search, type, pause } = setup();
    type('1600 penn');
    await pause(499);
    expect(search).not.toHaveBeenCalled();
    await pause(1);
    expect(search).toHaveBeenCalledTimes(1);
    expect(search).toHaveBeenCalledWith('1600 penn');
  });

  it('makes one lookup for fast typing, with only the final text', async () => {
    const { search, type, pause } = setup();
    for (const v of ['1', '16', '160', '1600', '1600 p', '1600 pe']) {
      type(v);
      await pause(200);
    }
    await pause(500);
    expect(search).toHaveBeenCalledTimes(1);
    expect(search).toHaveBeenCalledWith('1600 pe');
  });

  it('does not search under three characters', async () => {
    const { search, type, pause } = setup();
    type('16');
    await pause(1000);
    expect(search).not.toHaveBeenCalled();
    type('  16  ');
    await pause(1000);
    expect(search).not.toHaveBeenCalled();
  });

  it('shows the suggestions with their detail and reports the chosen one without saving anything', async () => {
    const { onSelect, input, type, pause } = setup();
    type('1600 penn');
    await pause();
    fireEvent.keyDown(input, { key: 'ArrowDown' });
    const option = screen.getByText('1600 Pennsylvania Avenue NW, Washington, DC');
    fireEvent.click(option);
    expect(onSelect).toHaveBeenCalledTimes(1);
    expect(onSelect).toHaveBeenCalledWith(whiteHouse);
    expect(input).toHaveValue('1600 Pennsylvania Avenue NW, Washington, DC');
  });

  it('does not search again for the text of the address it just filled in', async () => {
    const { search, input, type, pause } = setup();
    type('1600 penn');
    await pause();
    fireEvent.keyDown(input, { key: 'ArrowDown' });
    fireEvent.click(screen.getByText('1600 Pennsylvania Avenue NW, Washington, DC'));
    await pause(1000);
    expect(search).toHaveBeenCalledTimes(1);
  });

  it('ignores a slow answer for older text', async () => {
    let resolveFirst: (v: AddressSuggestion[]) => void = () => undefined;
    const search = vi
      .fn()
      .mockImplementationOnce(() => new Promise<AddressSuggestion[]>((r) => (resolveFirst = r)))
      .mockResolvedValueOnce([second]);
    const { input, type, pause } = setup(search);
    type('first query');
    await pause();
    type('second query');
    await pause();
    await act(async () => resolveFirst([whiteHouse]));
    fireEvent.keyDown(input, { key: 'ArrowDown' });
    expect(screen.getByText('1 Infinite Loop, Cupertino, CA')).toBeInTheDocument();
    expect(screen.queryByText(/Pennsylvania/)).not.toBeInTheDocument();
  });

  it('clearing the text closes the list and shows nothing', async () => {
    const { input, type, pause } = setup();
    type('1600 penn');
    await pause();
    type('');
    await pause(1000);
    fireEvent.keyDown(input, { key: 'ArrowDown' });
    expect(screen.queryByText(/Pennsylvania/)).not.toBeInTheDocument();
    expect(screen.queryByTestId('address-search-message')).not.toBeInTheDocument();
  });

  it('says so while searching', async () => {
    const search = vi.fn().mockReturnValue(new Promise(() => undefined));
    const { type, pause } = setup(search);
    type('1600 penn');
    await pause();
    expect(screen.getByTestId('address-search-message')).toHaveTextContent('Searching…');
  });

  it('says there are no matches', async () => {
    const { type, pause } = setup(vi.fn().mockResolvedValue([]));
    type('zzzzzz');
    await pause();
    expect(screen.getByTestId('address-search-message')).toHaveTextContent('No matches');
  });

  it('says it is offline and makes no request', async () => {
    const { search, type, pause } = setup(undefined, { isOnline: () => false });
    type('1600 penn');
    await pause();
    expect(search).not.toHaveBeenCalled();
    expect(screen.getByTestId('address-search-message')).toHaveTextContent('You are offline');
  });

  it('explains an unavailable provider, including an unknown failure', async () => {
    const { type, pause } = setup(vi.fn().mockRejectedValue(new AddressSearchError(AddressSearchFailure.Unavailable)));
    type('1600 penn');
    await pause();
    expect(screen.getByTestId('address-search-message')).toHaveTextContent('Search unavailable');
  });

  it('treats an unexpected error as unavailable', async () => {
    const { type, pause } = setup(vi.fn().mockRejectedValue(new Error('network')));
    type('1600 penn');
    await pause();
    expect(screen.getByTestId('address-search-message')).toHaveTextContent('Search unavailable');
  });

  it('explains a rate limit', async () => {
    const { type, pause } = setup(vi.fn().mockRejectedValue(new AddressSearchError(AddressSearchFailure.RateLimited)));
    type('1600 penn');
    await pause();
    expect(screen.getByTestId('address-search-message')).toHaveTextContent('Too fast');
  });

  it('refuses a suggestion with no usable location and keeps the screen as it was', async () => {
    const bad = { ...whiteHouse, id: 'bad', latitude: Number.NaN };
    const { onSelect, input, type, pause } = setup(vi.fn().mockResolvedValue([bad]));
    type('1600 penn');
    await pause();
    fireEvent.keyDown(input, { key: 'ArrowDown' });
    fireEvent.click(screen.getByText(/1600 Pennsylvania/));
    expect(onSelect).not.toHaveBeenCalled();
    expect(screen.getByTestId('address-search-message')).toHaveTextContent('No location');
  });
});
