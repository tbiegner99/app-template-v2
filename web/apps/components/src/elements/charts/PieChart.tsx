import React, { useMemo } from 'react';
import { Box, ButtonBase, Typography, useTheme } from '@mui/material';
import { PieChart as MuiPieChart } from '@mui/x-charts/PieChart';
import { ArrowBackIcon } from '../icons/Icons';
import { ChartSlice, chartPalette, groupSmallSlices, OTHER_SLICE_ID, paletteColor } from './chartPalette';

export interface PieChartProps {
  slices: ChartSlice[];
  /** Called with the slice id when a slice (or its legend row) is chosen. "Other" is never drillable. */
  onSliceClick?: (id: string) => void;
  /** When set, a back control is shown above the chart (used after drilling into a slice). */
  onBack?: () => void;
  backLabel?: string;
  /** Caption shown beside the back control, e.g. the slice that was drilled into. */
  caption?: React.ReactNode;
  /** Label for the folded-up remainder when there are more than `maxSlices` slices. */
  otherLabel: string;
  maxSlices?: number;
  height?: number;
  'data-id'?: string;
}

const percent = (value: number, total: number) =>
  total === 0 ? '0%' : `${Math.round((value / total) * 1000) / 10}%`;

/**
 * A pie with a text legend that doubles as the accessible data table: every slice's exact count and
 * share is readable text, and the legend rows are real buttons, so a drill-down never depends on
 * hitting a small arc with a pointer or telling colors apart (FR-013).
 */
export const PieChart: React.FC<PieChartProps> = ({
  slices,
  onSliceClick,
  onBack,
  backLabel,
  caption,
  otherLabel,
  maxSlices = 8,
  height = 260,
  'data-id': dataId = 'pie-chart',
}) => {
  const theme = useTheme();
  const palette = useMemo(() => chartPalette(theme), [theme]);
  const shown = useMemo(() => groupSmallSlices(slices, maxSlices, otherLabel), [slices, maxSlices, otherLabel]);
  const total = shown.reduce((sum, s) => sum + s.value, 0);
  const drillable = (id: string) => Boolean(onSliceClick) && id !== OTHER_SLICE_ID;

  return (
    <Box data-id={dataId} sx={{ display: 'flex', flexDirection: 'column', gap: 1.5 }}>
      {onBack ? (
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
          <ButtonBase
            onClick={onBack}
            data-id={`${dataId}-back`}
            sx={{ display: 'inline-flex', alignItems: 'center', gap: 0.5, color: 'primary.main', borderRadius: 1, px: 0.5 }}
          >
            <ArrowBackIcon fontSize="small" />
            <Typography variant="body2">{backLabel}</Typography>
          </ButtonBase>
          {caption ? (
            <Typography variant="subtitle2" component="span" data-id={`${dataId}-caption`}>
              {caption}
            </Typography>
          ) : null}
        </Box>
      ) : null}
      <MuiPieChart
        height={height}
        hideLegend
        series={[
          {
            innerRadius: 40,
            paddingAngle: 1,
            cornerRadius: 3,
            data: shown.map((s, i) => ({ id: s.id, label: s.label, value: s.value, color: paletteColor(palette, i) })),
          },
        ]}
        onItemClick={(_event, identifier) => {
          const slice = shown[identifier.dataIndex];
          if (slice && drillable(slice.id)) {
            onSliceClick?.(slice.id);
          }
        }}
      />
      <Box component="ul" data-id={`${dataId}-legend`} sx={{ listStyle: 'none', m: 0, p: 0, display: 'flex', flexDirection: 'column', gap: 0.5 }}>
        {shown.map((s, i) => {
          const content = (
            <>
              <Box aria-hidden sx={{ width: 12, height: 12, borderRadius: '50%', flexShrink: 0, backgroundColor: paletteColor(palette, i) }} />
              <Typography variant="body2" sx={{ flex: 1, textAlign: 'left' }}>
                {s.label}
              </Typography>
              <Typography variant="body2" data-id={`${dataId}-value-${s.id}`} sx={{ fontVariantNumeric: 'tabular-nums' }}>
                {s.value} ({percent(s.value, total)})
              </Typography>
            </>
          );
          return (
            <li key={s.id} data-id={`${dataId}-row-${s.id}`}>
              {drillable(s.id) ? (
                <ButtonBase
                  onClick={() => onSliceClick?.(s.id)}
                  data-id={`${dataId}-slice-${s.id}`}
                  sx={{ width: '100%', display: 'flex', alignItems: 'center', gap: 1, borderRadius: 1, px: 0.5, py: 0.25 }}
                >
                  {content}
                </ButtonBase>
              ) : (
                <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, px: 0.5, py: 0.25 }}>{content}</Box>
              )}
            </li>
          );
        })}
      </Box>
    </Box>
  );
};
