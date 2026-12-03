import React from 'react';
import { Popover as BasePopover } from '@base-ui/react/popover';
import { cn } from '@/lib/utils';

export const Popover = BasePopover.Root;
export const PopoverTrigger = BasePopover.Trigger;
type ContentProps = React.ComponentProps<typeof BasePopover.Popup> & {
  align?: React.ComponentProps<typeof BasePopover.Positioner>['align'];
};
export function PopoverContent({ align = 'end', className, children, ...props }: ContentProps) {
  return <BasePopover.Portal>
    <BasePopover.Positioner align={align} sideOffset={8} className="z-50">
      <BasePopover.Popup className={cn('rounded-lg border border-gray-200 bg-white text-gray-900 shadow-lg outline-none', className)} {...props}>
        {children}
      </BasePopover.Popup>
    </BasePopover.Positioner>
  </BasePopover.Portal>;
}
