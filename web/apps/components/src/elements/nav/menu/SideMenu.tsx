import React from 'react';
import Drawer from '@mui/material/Drawer';
import Box from '@mui/material/Box';
import Toolbar from '@mui/material/Toolbar';
import useMediaQuery from '@mui/material/useMediaQuery';
import { useTheme } from '@mui/material/styles';
import { H6 } from '../../typography';

export interface SideMenuProps {
  width?: number;
  open?: boolean;
  children?: React.ReactNode;
  title?: React.ReactNode;
  /** Content pinned to the bottom of the drawer (e.g. a user avatar menu). */
  footer?: React.ReactNode;
  /**
   * When true, SideMenu becomes responsive: it renders as a permanent drawer
   * at desktop/tablet widths, and as a toggleable temporary drawer (controlled
   * by `open`/`onClose`) at phone width. When omitted/false, behavior is
   * unchanged from before (always `variant="permanent"`).
   */
  responsive?: boolean;
  /** Called when the temporary (phone-width) drawer requests to close. */
  onClose?: () => void;
}

export const SideMenu: React.FC<SideMenuProps> = ({
  width = 240,
  open = true,
  children,
  title,
  footer,
  responsive = false,
  onClose,
}) => {
  const theme = useTheme();
  const isPhone = useMediaQuery(theme.breakpoints.down('sm'));
  const isTemporary = responsive && isPhone;
  const drawerOpen = isTemporary ? open : true;

  return (
    <Drawer
      variant={isTemporary ? 'temporary' : 'permanent'}
      open={drawerOpen}
      onClose={isTemporary ? onClose : undefined}
      ModalProps={isTemporary ? { keepMounted: true } : undefined}
      slotProps={{
        paper: {
          sx: (t) => ({
            width,
            backgroundColor: t.palette.primary.main,
            color: t.palette.secondary.main,
            borderRight: 'none',
            display: 'flex',
            flexDirection: 'column',
          }),
        },
      }}
    >
      <Toolbar sx={{ px: 0 }}>
        <Box>{title ? typeof title === 'string' ? <H6 style={{ color: 'inherit' }}>{title}</H6> : title : null}</Box>
      </Toolbar>
      <Box sx={{ overflow: 'auto', flex: 1 }}>{children}</Box>
      {footer ? <Box sx={{ p: 1 }}>{footer}</Box> : null}
    </Drawer>
  );
};

export default SideMenu;
