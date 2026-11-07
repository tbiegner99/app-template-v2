import React, { useMemo } from 'react';
import { Box, useTheme } from '@mui/material';
import { BarChart as MuiBarChart } from '@mui/x-charts/BarChart';
import { chartPalette, paletteColor } from './chartPalette';
import { ChartDataTable } from './ChartDataTable';

export interface BarSeries {
  id: string;
  label: string;
  data: number[];
}

export interface GroupedBarChartProps {
  /** One group per entry (for example a month), in order. */
  groups: string[];
  /** One bar per series within each group. Zero values still get a (zero-height) slot. */
  series: BarSeries[];
  groupAxisLabel: string;
  height?: number;
  /** Show every group label, turned to fit, instead of letting the chart skip some on a narrow chart. */
  showAllGroupLabels?: boolean;
  'data-id'?: string;
}

export const GroupedBarChart: React.FC<GroupedBarChartProps> = ({
  groups,
  series,
  groupAxisLabel,
  height = 300,
  showAllGroupLabels = false,
  'data-id': dataId = 'grouped-bar-chart',
}) => {
  const theme = useTheme();
  const palette = useMemo(() => chartPalette(theme), [theme]);
  return (
    <Box data-id={dataId}>
      <MuiBarChart
        height={height}
        colors={series.map((_, i) => paletteColor(palette, i))}
        xAxis={[
          showAllGroupLabels
            ? {
                scaleType: 'band',
                data: groups,
                tickLabelInterval: () => true,
                tickLabelStyle: { angle: -45, textAnchor: 'end' },
                height: 64,
              }
            : { scaleType: 'band', data: groups },
        ]}
        yAxis={[{ min: 0 }]}
        series={series.map((s) => ({ id: s.id, label: s.label, data: s.data }))}
      />
      <ChartDataTable
        data-id={`${dataId}-table`}
        firstColumnLabel={groupAxisLabel}
        rows={groups}
        columns={series.map((s) => ({ id: s.id, label: s.label, values: s.data }))}
      />
    </Box>
  );
};
