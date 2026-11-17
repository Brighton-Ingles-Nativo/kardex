import React from 'react';
import { Dialog } from '@base-ui/react/dialog';
import { mergeProps } from '@base-ui/react/merge-props';
import { useRender } from '@base-ui/react/use-render';
import { cva, type VariantProps } from 'class-variance-authority';
import { PanelLeft, X } from 'lucide-react';
import { useIsMobile } from '@/hooks/use-mobile';
import { cn } from '@/lib/utils';
import { Tooltip, TooltipContent, TooltipTrigger } from '@/components/ui/tooltip';

const SIDEBAR_WIDTH = '16rem';
const SIDEBAR_WIDTH_MOBILE = '18rem';
const SIDEBAR_WIDTH_ICON = '3.25rem';
const SIDEBAR_COOKIE_NAME = 'sidebar_state';
const SIDEBAR_COOKIE_MAX_AGE = 60 * 60 * 24 * 7;

type SidebarContextValue = {
  state: 'expanded' | 'collapsed';
  open: boolean;
  setOpen: (open: boolean) => void;
  openMobile: boolean;
  setOpenMobile: (open: boolean) => void;
  isMobile: boolean;
  toggleSidebar: () => void;
};

const SidebarContext = React.createContext<SidebarContextValue | null>(null);

export function useSidebar() {
  const context = React.useContext(SidebarContext);
  if (!context) throw new Error('useSidebar must be used within a SidebarProvider.');
  return context;
}

function readDefaultOpen(defaultOpen: boolean) {
  if (typeof document === 'undefined') return defaultOpen;
  const match = document.cookie.match(new RegExp(`(?:^|;\\s*)${SIDEBAR_COOKIE_NAME}=(true|false)`));
  return match ? match[1] === 'true' : defaultOpen;
}

export interface SidebarProviderProps extends React.HTMLAttributes<HTMLDivElement> {
  defaultOpen?: boolean;
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
}

export function SidebarProvider({
  defaultOpen = true,
  open: openProp,
  onOpenChange,
  className,
  style,
  children,
  ...props
}: SidebarProviderProps) {
  const isMobile = useIsMobile();
  const [openMobile, setOpenMobile] = React.useState(false);
  const [_open, _setOpen] = React.useState(() => readDefaultOpen(defaultOpen));
  const open = openProp ?? _open;

  const setOpen = React.useCallback((value: boolean) => {
    onOpenChange?.(value);
    if (!onOpenChange) _setOpen(value);
    document.cookie = `${SIDEBAR_COOKIE_NAME}=${value}; path=/; max-age=${SIDEBAR_COOKIE_MAX_AGE}; samesite=lax`;
  }, [onOpenChange]);

  const toggleSidebar = React.useCallback(() => {
    if (isMobile) setOpenMobile(value => !value);
    else setOpen(!open);
  }, [isMobile, open, setOpen]);

  React.useEffect(() => {
    const handleKeyDown = (event: KeyboardEvent) => {
      const target = event.target as HTMLElement | null;
      const isEditing = target?.isContentEditable || ['INPUT', 'TEXTAREA', 'SELECT'].includes(target?.tagName ?? '');
      if (!isEditing && event.key.toLowerCase() === 'b' && (event.metaKey || event.ctrlKey)) {
        event.preventDefault();
        toggleSidebar();
      }
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [toggleSidebar]);

  const contextValue = React.useMemo<SidebarContextValue>(() => ({
    state: open ? 'expanded' : 'collapsed',
    open,
    setOpen,
    openMobile,
    setOpenMobile,
    isMobile,
    toggleSidebar,
  }), [isMobile, open, openMobile, setOpen, toggleSidebar]);

  return (
    <SidebarContext.Provider value={contextValue}>
      <div
        data-slot="sidebar-wrapper"
        className={cn('group/sidebar-wrapper flex min-h-svh w-full', className)}
        style={{
          '--sidebar-width': SIDEBAR_WIDTH,
          '--sidebar-width-icon': SIDEBAR_WIDTH_ICON,
          '--sidebar-width-mobile': SIDEBAR_WIDTH_MOBILE,
          ...style,
        } as React.CSSProperties}
        {...props}
      >
        {children}
      </div>
    </SidebarContext.Provider>
  );
}

export interface SidebarProps extends React.HTMLAttributes<HTMLDivElement> {
  side?: 'left' | 'right';
  variant?: 'sidebar' | 'floating' | 'inset';
  collapsible?: 'offcanvas' | 'icon' | 'none';
}

export function Sidebar({
  side = 'left',
  variant = 'sidebar',
  collapsible = 'offcanvas',
  className,
  children,
  ...props
}: SidebarProps) {
  const { isMobile, state, openMobile, setOpenMobile } = useSidebar();

  if (collapsible === 'none') {
    return (
      <aside
        data-slot="sidebar"
        className={cn('flex h-full w-(--sidebar-width) shrink-0 flex-col bg-sidebar text-sidebar-foreground', className)}
        aria-label="Navegación principal"
        {...props}
      >
        {children}
      </aside>
    );
  }

  if (isMobile) {
    return (
      <Dialog.Root open={openMobile} onOpenChange={setOpenMobile}>
        <Dialog.Portal>
          <Dialog.Backdrop className="fixed inset-0 z-40 bg-black/40 transition-opacity data-open:opacity-100 data-closed:opacity-0" />
          <Dialog.Popup
            data-slot="sidebar"
            data-mobile="true"
            dir={props.dir}
            aria-label="Navegación principal"
            className={cn(
              'fixed inset-y-0 z-50 flex w-(--sidebar-width-mobile) flex-col bg-sidebar text-sidebar-foreground shadow-xl outline-none transition-transform data-open:translate-x-0 data-closed:translate-x-[-100%]',
              side === 'right' && 'right-0 data-closed:translate-x-full',
              className,
            )}
            style={{ '--sidebar-width-mobile': SIDEBAR_WIDTH_MOBILE } as React.CSSProperties}
            {...props}
          >
            <Dialog.Title className="sr-only">Menú de navegación</Dialog.Title>
            <Dialog.Description className="sr-only">Secciones del sistema Kardex.</Dialog.Description>
            <Dialog.Close
              aria-label="Cerrar menú"
              className="absolute right-3 top-3 z-10 inline-flex size-8 items-center justify-center rounded-md text-gray-500 transition-colors hover:bg-gray-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-sidebar-ring"
            >
              <X className="size-4" />
            </Dialog.Close>
            <div className="flex h-full w-full min-h-0 flex-col">{children}</div>
          </Dialog.Popup>
        </Dialog.Portal>
      </Dialog.Root>
    );
  }

  const collapsed = state === 'collapsed';
  const gapWidth = collapsed
    ? collapsible === 'icon'
      ? variant === 'floating' || variant === 'inset'
        ? 'w-[calc(var(--sidebar-width-icon)+1rem)]'
        : 'w-(--sidebar-width-icon)'
      : 'w-0'
    : 'w-(--sidebar-width)';
  const panelWidth = collapsed && collapsible === 'icon'
    ? variant === 'floating' || variant === 'inset'
      ? 'w-[calc(var(--sidebar-width-icon)+1rem+2px)]'
      : 'w-(--sidebar-width-icon)'
    : 'w-(--sidebar-width)';
  const panelPosition = collapsed && collapsible === 'offcanvas'
    ? side === 'left' ? 'left-[calc(var(--sidebar-width)*-1)]' : 'right-[calc(var(--sidebar-width)*-1)]'
    : side === 'left' ? 'left-0' : 'right-0';

  return (
    <div
      data-slot="sidebar"
      data-state={state}
      data-collapsible={collapsed ? collapsible : ''}
      data-variant={variant}
      data-side={side}
      className="group/sidebar peer/sidebar relative hidden text-sidebar-foreground md:block"
    >
      <div
        data-slot="sidebar-gap"
        className={cn('relative h-svh shrink-0 bg-transparent transition-[width] duration-200 ease-linear', gapWidth)}
      />
      <div
        data-slot="sidebar-container"
        className={cn(
          'fixed inset-y-0 z-20 hidden h-svh transition-[left,right,width] duration-200 ease-linear md:flex',
          panelPosition,
          panelWidth,
          (variant === 'floating' || variant === 'inset') && 'p-2',
          (variant === 'floating' || variant === 'inset') && collapsed && collapsible === 'icon' && 'w-[calc(var(--sidebar-width-icon)+1rem+2px)]',
          className,
        )}
        {...props}
      >
        <aside
          data-sidebar="sidebar"
          className={cn(
            'flex size-full min-h-0 flex-col bg-sidebar text-sidebar-foreground',
            variant === 'floating' && 'rounded-xl border border-sidebar-border shadow-lg',
            variant === 'inset' && 'rounded-xl border border-sidebar-border',
            variant === 'sidebar' && side === 'left' && 'border-r border-sidebar-border',
            variant === 'sidebar' && side === 'right' && 'border-l border-sidebar-border',
          )}
          aria-label="Navegación principal"
        >
          {children}
        </aside>
      </div>
    </div>
  );
}

export function SidebarTrigger({ className, onClick, ...props }: React.ButtonHTMLAttributes<HTMLButtonElement>) {
  const { toggleSidebar } = useSidebar();
  return (
    <button
      type="button"
      data-slot="sidebar-trigger"
      aria-label="Alternar menú lateral"
      title="Alternar menú lateral (⌘/Ctrl+B)"
      className={cn('inline-flex size-9 shrink-0 items-center justify-center rounded-md text-gray-600 transition-colors hover:bg-gray-100 hover:text-gray-900 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-sidebar-ring', className)}
      onClick={event => {
        onClick?.(event);
        toggleSidebar();
      }}
      {...props}
    >
      <PanelLeft className="size-4 rtl:rotate-180" aria-hidden="true" />
    </button>
  );
}

export function SidebarRail({ className, ...props }: React.ButtonHTMLAttributes<HTMLButtonElement>) {
  const { toggleSidebar } = useSidebar();
  return (
    <button
      type="button"
      data-slot="sidebar-rail"
      aria-label="Alternar menú lateral"
      title="Alternar menú lateral"
      className={cn('absolute inset-y-0 right-0 z-30 hidden w-4 translate-x-1/2 cursor-ew-resize bg-transparent outline-none after:absolute after:inset-y-0 after:left-1/2 after:w-px after:bg-transparent after:transition-colors hover:after:bg-sidebar-border focus-visible:after:bg-sidebar-ring md:block', className)}
      onClick={toggleSidebar}
      {...props}
    />
  );
}

export function SidebarInset({ className, ...props }: React.HTMLAttributes<HTMLElement>) {
  return (
    <main
      data-slot="sidebar-inset"
      className={cn('relative flex min-h-svh min-w-0 flex-1 flex-col bg-gray-50', className)}
      {...props}
    />
  );
}

export function SidebarHeader({ className, ...props }: React.HTMLAttributes<HTMLDivElement>) {
  return <div data-slot="sidebar-header" className={cn('flex shrink-0 flex-col gap-2 p-2', className)} {...props} />;
}

export function SidebarFooter({ className, ...props }: React.HTMLAttributes<HTMLDivElement>) {
  return <div data-slot="sidebar-footer" className={cn('flex shrink-0 flex-col gap-2 p-2', className)} {...props} />;
}

export function SidebarContent({ className, ...props }: React.HTMLAttributes<HTMLDivElement>) {
  return <div data-slot="sidebar-content" className={cn('flex min-h-0 flex-1 flex-col gap-2 overflow-auto group-data-[collapsible=icon]/sidebar:overflow-hidden', className)} {...props} />;
}

export function SidebarGroup({ className, ...props }: React.HTMLAttributes<HTMLDivElement>) {
  return <div data-slot="sidebar-group" className={cn('relative flex w-full min-w-0 flex-col px-2 py-1', className)} {...props} />;
}

export function SidebarGroupLabel({ className, ...props }: React.HTMLAttributes<HTMLDivElement>) {
  return <div data-slot="sidebar-group-label" className={cn('flex h-8 shrink-0 items-center px-2 text-xs font-medium text-gray-500 transition-[margin,opacity] duration-200 group-data-[collapsible=icon]/sidebar:-mt-8 group-data-[collapsible=icon]/sidebar:opacity-0', className)} {...props} />;
}

export function SidebarGroupContent({ className, ...props }: React.HTMLAttributes<HTMLDivElement>) {
  return <div data-slot="sidebar-group-content" className={cn('w-full', className)} {...props} />;
}

export function SidebarGroupAction({ className, ...props }: React.ButtonHTMLAttributes<HTMLButtonElement>) {
  return <button type="button" data-slot="sidebar-group-action" className={cn('absolute right-3 top-3 inline-flex size-5 items-center justify-center rounded-md text-gray-500 hover:bg-gray-100 hover:text-gray-900 group-data-[collapsible=icon]/sidebar:hidden', className)} {...props} />;
}

export function SidebarMenu({ className, ...props }: React.HTMLAttributes<HTMLUListElement>) {
  return <ul data-slot="sidebar-menu" className={cn('flex w-full min-w-0 flex-col gap-1', className)} {...props} />;
}

export function SidebarMenuItem({ className, ...props }: React.LiHTMLAttributes<HTMLLIElement>) {
  return <li data-slot="sidebar-menu-item" className={cn('group/menu-item relative min-w-0', className)} {...props} />;
}

const sidebarMenuButtonVariants = cva(
  'peer/menu-button group/menu-button flex min-h-9 w-full min-w-0 items-center gap-2 overflow-hidden rounded-md px-2 text-left text-sm text-sidebar-foreground outline-none ring-sidebar-ring transition-colors hover:bg-sidebar-accent hover:text-sidebar-accent-foreground focus-visible:ring-2 active:bg-sidebar-accent disabled:pointer-events-none disabled:opacity-50 aria-disabled:pointer-events-none aria-disabled:opacity-50 data-active:bg-sidebar-accent data-active:font-medium data-active:text-sidebar-accent-foreground group-data-[collapsible=icon]/sidebar:size-9! group-data-[collapsible=icon]/sidebar:justify-center group-data-[collapsible=icon]/sidebar:px-0 [&>svg]:size-4 [&>svg]:shrink-0 [&>span:last-child]:truncate',
  {
    variants: {
      size: {
        default: 'text-sm',
        sm: 'min-h-8 text-xs',
        lg: 'min-h-12 text-sm',
      },
    },
    defaultVariants: { size: 'default' },
  },
);

type SidebarMenuButtonProps = useRender.ComponentProps<'button'> & React.ButtonHTMLAttributes<HTMLButtonElement> & {
  isActive?: boolean;
  size?: VariantProps<typeof sidebarMenuButtonVariants>['size'];
  tooltip?: string;
};

export function SidebarMenuButton({
  render,
  isActive = false,
  size = 'default',
  tooltip,
  className,
  onClick,
  ...props
}: SidebarMenuButtonProps) {
  const { isMobile, state, setOpenMobile } = useSidebar();
  const button = useRender({
    defaultTagName: 'button',
    props: mergeProps<'button'>(
      {
        type: render ? undefined : 'button',
        className: cn(sidebarMenuButtonVariants({ size }), className),
        'aria-current': isActive ? 'page' : undefined,
        'aria-label': tooltip,
        onClick: (event: React.MouseEvent<HTMLButtonElement>) => {
          onClick?.(event);
          if (isMobile) setOpenMobile(false);
        },
      },
      props,
    ),
    render,
    state: { slot: 'sidebar-menu-button', sidebar: 'menu-button', size, active: isActive },
  });

  if (!tooltip) return button;

  return (
    <Tooltip>
      <TooltipTrigger render={button} />
      <TooltipContent side="right" align="center" hidden={state !== 'collapsed' || isMobile}>
        {tooltip}
      </TooltipContent>
    </Tooltip>
  );
}

export function SidebarMenuAction({ className, ...props }: React.ButtonHTMLAttributes<HTMLButtonElement>) {
  return <button type="button" data-slot="sidebar-menu-action" className={cn('absolute right-1 top-1.5 inline-flex size-6 items-center justify-center rounded-md text-gray-500 hover:bg-gray-100 hover:text-gray-900 group-data-[collapsible=icon]/sidebar:hidden', className)} {...props} />;
}

export function SidebarMenuBadge({ className, ...props }: React.HTMLAttributes<HTMLDivElement>) {
  return <div data-slot="sidebar-menu-badge" className={cn('absolute right-2 flex h-5 min-w-5 items-center justify-center rounded-md px-1 text-xs font-medium tabular-nums text-gray-500 group-data-[collapsible=icon]/sidebar:hidden', className)} {...props} />;
}

export function SidebarMenuSub({ className, ...props }: React.HTMLAttributes<HTMLUListElement>) {
  return <ul data-slot="sidebar-menu-sub" className={cn('mx-3.5 flex min-w-0 flex-col gap-1 border-l border-sidebar-border px-2.5 py-1 group-data-[collapsible=icon]/sidebar:hidden', className)} {...props} />;
}

export function SidebarMenuSubItem({ className, ...props }: React.LiHTMLAttributes<HTMLLIElement>) {
  return <li data-slot="sidebar-menu-sub-item" className={cn('group/menu-sub-item relative min-w-0', className)} {...props} />;
}

type SidebarMenuSubButtonProps = React.AnchorHTMLAttributes<HTMLAnchorElement> & { isActive?: boolean; size?: 'sm' | 'md' };

export function SidebarMenuSubButton({ className, isActive = false, size = 'md', ...props }: SidebarMenuSubButtonProps) {
  return (
    <a
      data-slot="sidebar-menu-sub-button"
      data-active={isActive || undefined}
      aria-current={isActive ? 'page' : undefined}
      className={cn(
        'flex min-w-0 items-center gap-2 truncate rounded-md px-2 text-sidebar-foreground outline-none ring-sidebar-ring transition-colors hover:bg-sidebar-accent hover:text-sidebar-accent-foreground focus-visible:ring-2 data-active:bg-sidebar-accent data-active:text-sidebar-accent-foreground',
        size === 'sm' ? 'h-7 text-xs' : 'h-8 text-sm',
        className,
      )}
      {...props}
    />
  );
}

export function SidebarSeparator({ className, ...props }: React.HTMLAttributes<HTMLDivElement>) {
  return <div role="separator" data-slot="sidebar-separator" className={cn('mx-2 h-px bg-sidebar-border', className)} {...props} />;
}
