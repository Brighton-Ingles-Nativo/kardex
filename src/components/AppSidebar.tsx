import React from 'react';
import { Link, useLocation } from 'react-router-dom';
import {
  ArrowRightLeft,
  Building2,
  Check,
  ChevronsUpDown,
  Coins,
  FileSpreadsheet,
  LayoutDashboard,
  LogOut,
  Package,
  Shield,
  Settings,
  User,
  Users,
} from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import { useAuth } from '@/contexts/AuthContext';
import { canAccessConfiguration } from '@/lib/configuration-permissions';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';
import {
  Sidebar,
  SidebarContent,
  SidebarFooter,
  SidebarGroup,
  SidebarGroupContent,
  SidebarGroupLabel,
  SidebarHeader,
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem,
  SidebarSeparator,
  SidebarRail,
  useSidebar,
} from '@/components/ui/sidebar';

type NavItem = {
  to: string;
  label: string;
  modulo?: string;
  icon: LucideIcon;
  canView?: (hasPermiso: (modulo: string, accion: string) => boolean) => boolean;
};

function TeamSwitcher() {
  const { isMobile } = useSidebar();
  const { usuario, cambiarEmpresa } = useAuth();
  const companies = usuario?.empresas ?? [];
  const activeWorkspace = companies.find(({ id }) => id === usuario?.empresaActivaId) ?? companies[0];
  if (!activeWorkspace) return null;

  return (
    <DropdownMenu>
      <DropdownMenuTrigger
        render={
          <SidebarMenuButton
            size="lg"
            aria-label={`Cambiar empresa. Actual: ${activeWorkspace.nombre}`}
            className="h-14 gap-3 rounded-lg pr-2 aria-expanded:bg-sidebar-accent max-md:pr-10"
          />
        }
      >
        <span className="flex size-9 shrink-0 items-center justify-center rounded-lg bg-indigo-600 text-white shadow-sm">
          <Package className="size-[18px]" aria-hidden="true" />
        </span>
        <span className="grid min-w-0 flex-1 text-left group-data-[collapsible=icon]/sidebar:hidden">
          <span className="truncate text-sm font-semibold leading-5">{activeWorkspace.nombre}</span>
          <span className="truncate text-xs leading-4 text-gray-500">Kardex · Inventario</span>
        </span>
        <ChevronsUpDown className="ml-auto size-4 shrink-0 text-gray-500 group-data-[collapsible=icon]/sidebar:hidden" aria-hidden="true" />
      </DropdownMenuTrigger>
      <DropdownMenuContent className="w-64" align="start" side={isMobile ? 'bottom' : 'right'} sideOffset={4}>
        <DropdownMenuLabel>Empresas</DropdownMenuLabel>
        {companies.map(workspace => (
          <DropdownMenuItem
            key={workspace.id}
            onClick={() => cambiarEmpresa(workspace.id)}
            className="min-h-12"
          >
            <span className="flex size-8 shrink-0 items-center justify-center rounded-md bg-indigo-600 text-white">
              <Package className="size-4" aria-hidden="true" />
            </span>
            <span className="grid min-w-0 flex-1">
              <span className="truncate font-medium">{workspace.nombre}</span>
              <span className="truncate text-xs text-gray-500">Kardex · Inventario</span>
            </span>
            {workspace.id === activeWorkspace.id && <Check className="size-4 text-indigo-600" aria-hidden="true" />}
          </DropdownMenuItem>
        ))}
      </DropdownMenuContent>
    </DropdownMenu>
  );
}

function UserMenu() {
  const { usuario, logout } = useAuth();
  const { isMobile } = useSidebar();
  if (!usuario) return null;

  const initials = usuario.nombre
    .trim()
    .split(/\s+/)
    .slice(0, 2)
    .map(part => part.charAt(0).toUpperCase())
    .join('');

  return (
    <DropdownMenu>
      <DropdownMenuTrigger
        render={
          <SidebarMenuButton
            size="lg"
            aria-label={`Menú de usuario: ${usuario.nombre}, ${usuario.email}`}
            className="h-14 gap-3 rounded-lg aria-expanded:bg-sidebar-accent"
          />
        }
      >
        <span className="flex size-9 shrink-0 items-center justify-center rounded-full bg-indigo-100 text-sm font-semibold text-indigo-700">
          {initials || <User className="size-4" aria-hidden="true" />}
        </span>
        <span className="grid min-w-0 flex-1 text-left group-data-[collapsible=icon]/sidebar:hidden">
          <span className="truncate text-sm font-medium leading-5">{usuario.nombre}</span>
          <span className="truncate text-xs leading-4 text-gray-500">{usuario.email}</span>
        </span>
        <ChevronsUpDown className="ml-auto size-4 shrink-0 text-gray-500 group-data-[collapsible=icon]/sidebar:hidden" aria-hidden="true" />
      </DropdownMenuTrigger>
      <DropdownMenuContent className="w-60" align="end" side={isMobile ? 'bottom' : 'right'} sideOffset={4}>
        <DropdownMenuLabel className="font-normal">
          <span className="grid min-w-0 gap-1">
            <span className="truncate font-medium text-gray-900">{usuario.nombre}</span>
            <span className="truncate text-xs text-gray-500">{usuario.email}</span>
          </span>
        </DropdownMenuLabel>
        <DropdownMenuSeparator />
        <DropdownMenuItem render={<Link to="/perfil" />}>
          <User aria-hidden="true" />
          Mi perfil
        </DropdownMenuItem>
        <DropdownMenuSeparator />
        <DropdownMenuItem onClick={() => void logout()} className="text-red-600 data-highlighted:text-red-700">
          <LogOut aria-hidden="true" />
          Cerrar sesión
        </DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  );
}

export default function AppSidebar() {
  const { hasPermiso } = useAuth();
  const { pathname } = useLocation();
  const navItems: NavItem[] = [
    { to: '/', icon: LayoutDashboard, label: 'Dashboard', modulo: 'dashboard' },
    { to: '/productos', icon: Package, label: 'Productos', modulo: 'productos' },
    { to: '/terceros', icon: Users, label: 'Directorio', modulo: 'terceros' },
    { to: '/movimientos', icon: ArrowRightLeft, label: 'Movimientos', modulo: 'movimientos' },
    { to: '/kardex', icon: FileSpreadsheet, label: 'Kardex', modulo: 'kardex' },
    { to: '/centros-costo', icon: Coins, label: 'Centro de Costo', modulo: 'centros_costo' },
  ];
  const adminItems: NavItem[] = [
    { to: '/admin/empresas', icon: Building2, label: 'Empresas', modulo: 'empresas' },
    { to: '/admin/usuarios', icon: User, label: 'Usuarios', modulo: 'usuarios' },
    { to: '/admin/roles', icon: Shield, label: 'Roles y Permisos', modulo: 'roles' },
    { to: '/configuracion', icon: Settings, label: 'Configuración', canView: canAccessConfiguration },
  ];

  const renderItems = (items: NavItem[]) => (
    <SidebarMenu>
      {items.map(item => {
        const isActive = item.to === '/' ? pathname === '/' : pathname.startsWith(item.to);
        const Icon = item.icon;
        return (
          <SidebarMenuItem key={item.to}>
            <SidebarMenuButton
              render={<Link to={item.to} />}
              isActive={isActive}
              tooltip={item.label}
            >
              <Icon aria-hidden="true" />
              <span>{item.label}</span>
            </SidebarMenuButton>
          </SidebarMenuItem>
        );
      })}
    </SidebarMenu>
  );

  const canViewItem = (item: NavItem) => item.canView
    ? item.canView(hasPermiso)
    : Boolean(item.modulo && hasPermiso(item.modulo, 'ver'));
  const visibleNavItems = navItems.filter(canViewItem);
  const visibleAdminItems = adminItems.filter(canViewItem);

  return (
    <Sidebar collapsible="icon">
      <SidebarHeader>
        <SidebarMenu>
          <SidebarMenuItem>
            <TeamSwitcher />
          </SidebarMenuItem>
        </SidebarMenu>
      </SidebarHeader>
      <SidebarContent>
        <nav aria-label="Navegación del sistema">
          {visibleNavItems.length > 0 && (
            <SidebarGroup>
              <SidebarGroupLabel>Módulos</SidebarGroupLabel>
              <SidebarGroupContent>{renderItems(visibleNavItems)}</SidebarGroupContent>
            </SidebarGroup>
          )}
          {visibleAdminItems.length > 0 && (
            <SidebarGroup>
              <SidebarGroupLabel>Administración</SidebarGroupLabel>
              <SidebarGroupContent>{renderItems(visibleAdminItems)}</SidebarGroupContent>
            </SidebarGroup>
          )}
        </nav>
      </SidebarContent>
      <SidebarFooter>
        <SidebarSeparator />
        <SidebarMenu>
          <SidebarMenuItem>
            <UserMenu />
          </SidebarMenuItem>
        </SidebarMenu>
      </SidebarFooter>
      <SidebarRail />
    </Sidebar>
  );
}
