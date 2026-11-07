import React from 'react';
import { Box } from '@mui/material';

export interface ChartDataColumn {
  id: string;
  label: string;
  values: (number | null)[];
}

export interface ChartDataTableProps {
  firstColumnLabel: string;
  rows: string[];
  columns: ChartDataColumn[];
  'data-id'?: string;
}

/**
 * The chart's exact values as a real table, visually hidden. Screen readers and keyboard users get
 * every number without hovering a mark, so values are never carried by position or color alone
 * (FR-013).
 */
export const ChartDataTable: React.FC<ChartDataTableProps> = ({
  firstColumnLabel,
  rows,
  columns,
  'data-id': dataId = 'chart-data-table',
}) => (
  // The hiding styles go on a div: a <table> ignores width/height/overflow, so its wide content
  // would still stretch the page's scroll area even though it is clipped from view.
  <Box
    data-id={dataId}
    sx={{
      position: 'absolute',
      width: '1px',
      height: '1px',
      overflow: 'hidden',
      clip: 'rect(0 0 0 0)',
      whiteSpace: 'nowrap',
      border: 0,
      p: 0,
      m: '-1px',
    }}
  >
    <table>
      <thead>
        <tr>
          <th scope="col">{firstColumnLabel}</th>
          {columns.map((c) => (
            <th scope="col" key={c.id}>
              {c.label}
            </th>
          ))}
        </tr>
      </thead>
      <tbody>
        {rows.map((row, i) => (
          <tr key={row}>
            <th scope="row">{row}</th>
            {columns.map((c) => (
              <td key={c.id}>{c.values[i] ?? ''}</td>
            ))}
          </tr>
        ))}
      </tbody>
    </table>
  </Box>
);
