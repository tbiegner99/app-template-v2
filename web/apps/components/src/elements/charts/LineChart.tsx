import React, { useMemo } from 'react';
import { Box, useTheme } from '@mui/material';
import { LineChart as MuiLineChart } from '@mui/x-charts/LineChart';
import { chartPalette, paletteColor } from './chartPalette';
import { ChartDataTable } from './ChartDataTable';

export interface LineSeries {
  id: string;
  label: string;
  /** One value per x label; null leaves a gap rather than drawing a zero. */
  data: (number | null)[];
}

export interface LineChartProps {
  /** X axis categories, in order (for example dates as YYYY-MM-DD). */
  xLabels: string[];
  series: LineSeries[];
  /** Name of the x axis, used as the first column header of the accessible table. */
  xAxisLabel: string;
  height?: number;
  /** Show every x label, turned to fit, instead of letting the chart skip some on a narrow chart. */
  showAllXLabels?: boolean;
  'data-id'?: string;
}

/** One line per series. Points are plotted only where data exists: a gap in the data is not a zero. */
export const LineChart: React.FC<LineChartProps> = ({
  xLabels,
  series,
  xAxisLabel,
  height = 300,
  showAllXLabels = false,
  'data-id': dataId = 'line-chart',
}) => {
  const theme = useTheme();
  const palette = useMemo(() => chartPalette(theme), [theme]);
  return (
    <Box data-id={dataId}>
      <MuiLineChart
        height={height}
        colors={series.map((_, i) => paletteColor(palette, i))}
        xAxis={[
          showAllXLabels
            ? {
                scaleType: 'point',
                data: xLabels,
                tickLabelInterval: () => true,
                tickLabelStyle: { angle: -45, textAnchor: 'end' },
                height: 64,
              }
            : { scaleType: 'point', data: xLabels },
        ]}
        series={series.map((s) => ({
          id: s.id,
          label: s.label,
          data: s.data,
          showMark: xLabels.length <= 31,
          connectNulls: false,
        }))}
        hideLegend={false}
      />
      <ChartDataTable
        data-id={`${dataId}-table`}
        firstColumnLabel={xAxisLabel}
        rows={xLabels}
        columns={series.map((s) => ({ id: s.id, label: s.label, values: s.data }))}
      />
    </Box>
  );
};
