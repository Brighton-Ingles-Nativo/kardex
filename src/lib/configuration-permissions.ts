type PermissionCheck = (modulo: string, accion: string) => boolean;

export function canManageConfigurationSection(hasPermiso: PermissionCheck, modulo: string): boolean {
  return hasPermiso(modulo, 'crear') || hasPermiso(modulo, 'editar');
}

export function canAccessConfiguration(hasPermiso: PermissionCheck): boolean {
  return ['productos', 'terceros', 'movimientos'].some((modulo) =>
    canManageConfigurationSection(hasPermiso, modulo),
  );
}
