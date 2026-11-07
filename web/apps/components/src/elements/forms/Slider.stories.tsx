import React, { useState } from 'react';
import { Meta } from '@storybook/react';
import Slider from './Slider';

const meta: Meta = {
  title: 'elements/forms/Slider',
  tags: ['autodocs'],
};
export default meta;

export const Radius = () => {
  const [value, setValue] = useState(250);
  return (
    <div style={{ maxWidth: 360 }}>
      <Slider value={value} onChange={setValue} min={100} max={5000} step={50} label="Radius" valueText={(v) => `${v} m`} />
      <div>{value} m</div>
    </div>
  );
};
