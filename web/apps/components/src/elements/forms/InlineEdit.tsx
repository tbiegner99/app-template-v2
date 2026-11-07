import React, { useEffect, useRef, useState } from 'react';
import Box from '@mui/material/Box';
import InputBase from '@mui/material/InputBase';
import { EditIcon } from '../icons/Icons';
import { IconButton } from '../buttons/Button';

export interface InlineEditProps {
  value: string;
  onChange: (value: string) => void;
  /** Shown (muted) in place of an empty value, and as the input's placeholder while editing. */
  placeholder?: string;
  /** Accessible name for the edit control and the input. */
  'aria-label'?: string;
  /** Render the read-only text with this node (e.g. a heading); receives the text to show. */
  renderText?: (text: string, isPlaceholder: boolean) => React.ReactNode;
  'data-id'?: string;
}

/**
 * Text that turns into an input when clicked. Enter or blur commits, Escape cancels.
 * `data-id` is on the wrapper; the pieces are `<id>-edit` (the trigger) and `<id>-input`.
 */
export const InlineEdit: React.FC<InlineEditProps> = ({
  value,
  onChange,
  placeholder = '',
  'aria-label': ariaLabel,
  renderText,
  'data-id': dataId,
}) => {
  const [editing, setEditing] = useState(false);
  const [draft, setDraft] = useState(value);
  const cancelled = useRef(false);

  useEffect(() => {
    if (!editing) setDraft(value);
  }, [value, editing]);

  const start = () => {
    cancelled.current = false;
    setDraft(value);
    setEditing(true);
  };
  const finish = () => {
    setEditing(false);
    if (!cancelled.current && draft !== value) onChange(draft);
  };

  if (editing) {
    return (
      <Box data-id={dataId} sx={{ flex: 1, minWidth: 0 }}>
        <InputBase
          autoFocus
          fullWidth
          value={draft}
          placeholder={placeholder}
          inputProps={{ 'aria-label': ariaLabel, 'data-id': dataId ? `${dataId}-input` : undefined }}
          onChange={(e) => setDraft(e.target.value)}
          onBlur={finish}
          onKeyDown={(e) => {
            if (e.key === 'Enter') {
              e.preventDefault();
              (e.target as HTMLInputElement).blur();
            } else if (e.key === 'Escape') {
              cancelled.current = true;
              (e.target as HTMLInputElement).blur();
            }
          }}
          sx={{ font: 'inherit', borderBottom: '1px solid currentColor' }}
        />
      </Box>
    );
  }

  const isPlaceholder = value.length === 0;
  const text = isPlaceholder ? placeholder : value;
  return (
    <Box data-id={dataId} sx={{ display: 'flex', alignItems: 'center', gap: 0.5, minWidth: 0 }}>
      <Box
        component="span"
        sx={{ minWidth: 0, overflow: 'hidden', textOverflow: 'ellipsis', opacity: isPlaceholder ? 0.6 : 1 }}
      >
        {renderText ? renderText(text, isPlaceholder) : text}
      </Box>
      <IconButton data-id={dataId ? `${dataId}-edit` : undefined} size="small" aria-label={ariaLabel} onClick={start}>
        <EditIcon fontSize="small" />
      </IconButton>
    </Box>
  );
};

export default InlineEdit;
