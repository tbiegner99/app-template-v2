import React from 'react';
import { BodySmall } from '../typography';
import { useI18n } from '../../context';

export interface WizardProgressStep {
  key: string;
  /** i18n key of the step's label. */
  labelKey: string;
}

export interface WizardProgressProps {
  steps: WizardProgressStep[];
  currentIndex: number;
  /** Called with the tapped step's index; the owner decides whether the jump is allowed. */
  onStepClick: (index: number) => void;
}

const DOT = 24;

/**
 * Step indicator for multi-step flows, mirroring mobile's wizard: a dot per step joined by lines,
 * a check on completed steps, the current step highlighted, and every step tappable.
 */
export const WizardProgress: React.FC<WizardProgressProps> = ({
  steps,
  currentIndex,
  onStepClick,
}) => {
  const i18n = useI18n();
  return (
    <ol
      data-id="wizard-progress"
      style={{
        display: 'flex',
        alignItems: 'flex-start',
        listStyle: 'none',
        margin: 0,
        padding: 0,
      }}
    >
      {steps.map((step, i) => {
        const done = i < currentIndex;
        const active = i === currentIndex;
        const color = done || active ? 'var(--Colors-primary, #1a3a5c)' : 'rgba(0,0,0,0.38)';
        return (
          <React.Fragment key={step.key}>
            {i > 0 ? (
              <li
                aria-hidden
                style={{ flex: 1, height: DOT, display: 'flex', alignItems: 'center', minWidth: 8 }}
              >
                <div
                  style={{
                    height: 2,
                    width: '100%',
                    background: i <= currentIndex ? color : 'rgba(0,0,0,0.12)',
                  }}
                />
              </li>
            ) : null}
            <li style={{ listStyle: 'none' }}>
              <button
                type="button"
                data-id={`wizard-progress-step-${step.key}`}
                aria-current={active ? 'step' : undefined}
                onClick={() => onStepClick(i)}
                style={{
                  background: 'none',
                  border: 0,
                  padding: 0,
                  cursor: 'pointer',
                  display: 'flex',
                  flexDirection: 'column',
                  alignItems: 'center',
                  gap: 4,
                }}
              >
                <span
                  style={{
                    width: DOT,
                    height: DOT,
                    borderRadius: '50%',
                    background: done ? color : active ? color : 'transparent',
                    border: `2px solid ${color}`,
                    color: '#fff',
                    fontSize: 12,
                    lineHeight: `${DOT - 4}px`,
                    textAlign: 'center',
                    boxSizing: 'border-box',
                  }}
                >
                  {done ? '✓' : active ? i + 1 : ''}
                </span>
                <BodySmall sx={{ color, fontWeight: active ? 600 : 400 }}>
                  {i18n ? i18n.dictionary.translate(step.labelKey) : step.labelKey}
                </BodySmall>
              </button>
            </li>
          </React.Fragment>
        );
      })}
    </ol>
  );
};

export default WizardProgress;
