import React from 'react';
import { Meta } from '@storybook/react';
import { HoldToConfirmButton } from './HoldToConfirmButton';
import { WarningIcon, CheckCircleOutlineIcon } from '../icons/Icons';

const meta: Meta = {
  title: 'elements/buttons/HoldToConfirmButton',
  tags: ['autodocs'],
};

export default meta;

const frame = (child: React.ReactNode) => <div style={{ padding: 16, maxWidth: 420 }}>{child}</div>;

export const Danger = () =>
  frame(
    <HoldToConfirmButton
      tone="danger"
      icon={<WarningIcon />}
      hint="Press and hold for two seconds to confirm"
      onConfirmed={() => undefined}
    >
      Hold to confirm
    </HoldToConfirmButton>,
  );

export const Success = () =>
  frame(
    <HoldToConfirmButton
      tone="success"
      icon={<CheckCircleOutlineIcon />}
      hint="Press and hold for two seconds to say you are safe"
      onConfirmed={() => undefined}
    >
      Hold if you are safe
    </HoldToConfirmButton>,
  );

export const DisabledNoSignal = () =>
  frame(
    <HoldToConfirmButton
      disabled
      disabledMessage="No signal. Connect to the internet to continue."
      hint="Not available without a connection"
      onConfirmed={() => undefined}
    >
      Hold to confirm
    </HoldToConfirmButton>,
  );
