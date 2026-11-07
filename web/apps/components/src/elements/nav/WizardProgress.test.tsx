import { fireEvent, render } from '@testing-library/react';
import '@testing-library/jest-dom';
import { describe, it, expect, vi } from 'vitest';
import { WizardProgress } from './WizardProgress';

const steps = [
  { key: 'a', labelKey: 'First' },
  { key: 'b', labelKey: 'Second' },
  { key: 'c', labelKey: 'Third' },
];
const q = (id: string) => document.querySelector(`[data-id="${id}"]`) as HTMLElement;

describe('WizardProgress', () => {
  it('shows labels, checks done steps and marks the current one', () => {
    render(<WizardProgress steps={steps} currentIndex={1} onStepClick={vi.fn()} />);
    expect(q('wizard-progress-step-a')).toHaveTextContent('✓');
    expect(q('wizard-progress-step-b')).toHaveAttribute('aria-current', 'step');
    expect(q('wizard-progress-step-c')).not.toHaveAttribute('aria-current');
    expect(q('wizard-progress')).toHaveTextContent('Third');
  });

  it('reports the tapped step index', () => {
    const onStepClick = vi.fn();
    render(<WizardProgress steps={steps} currentIndex={0} onStepClick={onStepClick} />);
    fireEvent.click(q('wizard-progress-step-c'));
    expect(onStepClick).toHaveBeenCalledWith(2);
  });
});
