import React from 'react';
import MuiAutocomplete from '@mui/material/Autocomplete';
import TextField from '@mui/material/TextField';
import { FormElementProps } from './Form';
import { useFormElement } from './useFormElement';

export interface AutocompleteProps extends FormElementProps<Option | Option[] | null> {
  options: Option[];
  value?: Option | Option[] | null;
  multiple?: boolean;
  label?: string;
  disabled?: boolean;
  placeholder?: string;
  isLoading?: boolean;
  /** size controls the input height — 'small' or 'medium' */
  size?: 'small' | 'medium';
  onChange?: (value: Option | Option[] | null) => void;
  /** Allow typing text that is not one of the options. Typed text arrives via `onInputChange`; `onChange` gets null for it. */
  freeSolo?: boolean;
  /** Controlled text of the input box. */
  inputValue?: string;
  onInputChange?: (text: string) => void;
  /** The options already match what was typed (a server search): show them all instead of filtering by the text. */
  serverFiltered?: boolean;
  /** Text shown when there are no options. */
  noOptionsText?: string;
  /** Text shown while `isLoading`. */
  loadingText?: string;
}
export interface Option {
  label: string;
  value: string;
}

export const Autocomplete: React.FC<AutocompleteProps> = (props: AutocompleteProps) => {
  const { options = [], multiple = false, label, disabled = false, placeholder, isLoading, size = 'medium' } = props;
  const { value, onChange, errorMessage, shouldShowError } = useFormElement<
    Option | Option[] | null
  >({
    ...props,
    mapValue: (val) => {
      if (!val) {
        return null;
      }
      if (Array.isArray(val)) {
        return val.map((v) => v.value);
      }
      return (val as Option).value;
    },
  });
  const isOptionEqualToValue = (option: Option, valueProp: Option) => {
    return option === valueProp || option?.value === valueProp?.value;
  };

  return (
    <MuiAutocomplete
      size={size}
      options={options}
      getOptionLabel={(opt: Option | string) => (typeof opt === 'string' ? opt : opt.label)}
      isOptionEqualToValue={isOptionEqualToValue}
      multiple={multiple}
      disableCloseOnSelect={multiple}
      freeSolo={props.freeSolo ?? false}
      inputValue={props.inputValue}
      onInputChange={props.onInputChange ? (_e, text) => props.onInputChange?.(text) : undefined}
      loading={isLoading}
      filterOptions={props.serverFiltered ? (opts) => opts : undefined}
      noOptionsText={props.noOptionsText}
      loadingText={props.loadingText}
      value={value}
      onChange={(_e, v) => onChange(typeof v === 'string' ? null : (v as Option | Option[] | null))}
      disabled={disabled}
      renderInput={(params) => (
        <TextField
          {...params}
          size={size}
          label={label}
          placeholder={placeholder}
          helperText={shouldShowError ? errorMessage : undefined}
          error={shouldShowError}
        />
      )}
    />
  );
};

export default Autocomplete;
