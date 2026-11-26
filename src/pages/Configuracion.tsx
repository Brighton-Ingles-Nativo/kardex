import { useEffect, useState } from 'react';
import { Navigate } from 'react-router-dom';
import { ArrowRightLeft, Boxes, Package, Settings, Users } from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import { useAuth, authFetch } from '@/contexts/AuthContext';
import ManageOptionsModal from '@/components/ManageOptionsModal';
import ManageProductCodesModal, { type ProductCodeBase, type ProductCodeBaseInput } from '@/components/ManageProductCodesModal';
import {
  canAccessConfiguration,
  canManageConfigurationSection,
} from '@/lib/configuration-permissions';

type ConfigurationKey =
  | 'unidades'
  | 'tiposExistencia'
  | 'tiposOperacion'
  | 'codigosProducto'
  | 'tiposTercero'
  | 'tiposComprobante'
  | 'areas'
  | 'proyectos';

type ConfigurationModule = 'productos' | 'terceros' | 'movimientos';

interface ConfigurationOption {
  key: ConfigurationKey;
  title: string;
  endpoint: string;
  placeholder: string;
  description: string;
  codeLabel?: string;
  typeMovementLabel?: string;
  includeInactive?: boolean;
}

interface ConfigurationSection {
  module: ConfigurationModule;
  title: string;
  description: string;
  icon: LucideIcon;
  options: ConfigurationOption[];
}

const sections: ConfigurationSection[] = [
  {
    module: 'productos',
    title: 'Productos',
    description: 'Opciones disponibles al registrar y clasificar productos.',
    icon: Package,
    options: [
      {
        key: 'unidades',
        title: 'Unidades de medida',
        endpoint: '/api/unidades',
        includeInactive: true,
        placeholder: 'Ej. MILLAR, PAQUETE...',
        description: 'Unidades que se muestran en los formularios de productos.',
      },
      {
        key: 'tiposExistencia',
        title: 'Tipos de existencia',
        endpoint: '/api/tipos-existencia',
        includeInactive: true,
        placeholder: 'Nombre del tipo...',
        description: 'Clasificación SUNAT usada por los productos.',
        codeLabel: 'Código SUNAT',
      },
      {
        key: 'codigosProducto',
        title: 'Códigos base de productos',
        endpoint: '/api/codigos-producto',
        placeholder: 'Prefijos para clasificar productos.',
        description: 'Prefijos base utilizados para organizar los códigos de productos.',
      },
    ],
  },
  {
    module: 'terceros',
    title: 'Directorio',
    description: 'Tipos disponibles para clientes, proveedores y otros terceros.',
    icon: Users,
    options: [
      {
        key: 'tiposTercero',
        title: 'Tipos de tercero',
        endpoint: '/api/tipos-tercero',
        placeholder: 'Ej. TRANSPORTISTA, SOCIO...',
        description: 'Clasificaciones disponibles en el formulario del directorio.',
      },
    ],
  },
  {
    module: 'movimientos',
    title: 'Movimientos',
    description: 'Catálogos que se usan al registrar movimientos de inventario.',
    icon: ArrowRightLeft,
    options: [
      {
        key: 'tiposOperacion',
        title: 'Tipos de operación',
        endpoint: '/api/tipos-operacion',
        includeInactive: true,
        placeholder: 'Nombre de la operación...',
        description: 'Operaciones SUNAT disponibles para registrar movimientos.',
        codeLabel: 'Código SUNAT',
        typeMovementLabel: 'Clasificación',
      },
      {
        key: 'tiposComprobante',
        title: 'Tipos de comprobante',
        endpoint: '/api/tipos-comprobante',
        includeInactive: true,
        placeholder: 'Ej. GUÍA DE REMISIÓN...',
        description: 'Documentos disponibles como respaldo del movimiento.',
      },
      {
        key: 'areas',
        title: 'Áreas',
        endpoint: '/api/areas',
        placeholder: 'Nombre del área...',
        description: 'Áreas que se pueden asignar a un movimiento.',
      },
      {
        key: 'proyectos',
        title: 'Proyectos',
        endpoint: '/api/proyectos',
        placeholder: 'Nombre del proyecto...',
        description: 'Proyectos que se pueden asociar a un movimiento.',
      },
    ],
  },
];

const emptyItems: Record<ConfigurationKey, any[]> = {
  unidades: [],
  tiposExistencia: [],
  tiposOperacion: [],
  codigosProducto: [],
  tiposTercero: [],
  tiposComprobante: [],
  areas: [],
  proyectos: [],
};

async function fetchConfigurationItems(endpoint: string, includeInactive = false): Promise<any[]> {
  const url = includeInactive ? `${endpoint}?incluir_inactivos=true` : endpoint;
  const response = await authFetch(url);
  if (!response.ok) throw new Error('No se pudo cargar el catálogo.');
  return response.json();
}

async function responseError(response: Response): Promise<string> {
  try {
    const data = await response.json();
    return data.error || 'No se pudo completar la operación.';
  } catch {
    return 'No se pudo completar la operación.';
  }
}

export default function Configuracion() {
  const { hasPermiso } = useAuth();
  const [itemsByKey, setItemsByKey] = useState(emptyItems);
  const [loading, setLoading] = useState(true);
  const [loadError, setLoadError] = useState('');
  const [activeKey, setActiveKey] = useState<ConfigurationKey | null>(null);

  const canManageProducts = canManageConfigurationSection(hasPermiso, 'productos');
  const canManageThirdParties = canManageConfigurationSection(hasPermiso, 'terceros');
  const canManageMovements = canManageConfigurationSection(hasPermiso, 'movimientos');
  const allowedSections = sections.filter((section) => {
    if (section.module === 'productos') return canManageProducts;
    if (section.module === 'terceros') return canManageThirdParties;
    return canManageMovements;
  });
  const activeOption = sections.flatMap((section) => section.options).find((option) => option.key === activeKey);

  useEffect(() => {
    let cancelled = false;
    const options = allowedSections.flatMap((section) => section.options);
    setLoading(true);
    setLoadError('');

    Promise.all(options.map(async (option) => [option.key, await fetchConfigurationItems(option.endpoint, option.includeInactive)] as const))
      .then((entries) => {
        if (cancelled) return;
        setItemsByKey((current) => ({ ...current, ...Object.fromEntries(entries) }));
      })
      .catch((error) => {
        if (!cancelled) setLoadError(error instanceof Error ? error.message : 'No se pudieron cargar las opciones.');
      })
      .finally(() => {
        if (!cancelled) setLoading(false);
      });

    return () => { cancelled = true; };
  }, [canManageProducts, canManageThirdParties, canManageMovements]);

  if (!canAccessConfiguration(hasPermiso)) return <Navigate to="/" replace />;

  const refreshOption = async (option: ConfigurationOption) => {
    const items = await fetchConfigurationItems(option.endpoint, option.includeInactive);
    setItemsByKey((current) => ({ ...current, [option.key]: items }));
  };

  const handleAdd = async (name: string, code?: string, typeMovement?: string) => {
    if (!activeOption) return;
    const body: Record<string, string> = { nombre: name };
    if (activeOption.codeLabel) body.codigo_sunat = code?.trim() || '';
    if (activeOption.typeMovementLabel) body.tipo_movimiento = typeMovement || 'ENTRADA';

    const response = await authFetch(activeOption.endpoint, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    });
    if (!response.ok) throw new Error(await responseError(response));

    const result = await response.json();
    if (result.success && !result.id) throw new Error('Ese elemento ya existe.');
    await refreshOption(activeOption);
  };

  const handleDelete = async (id: number) => {
    if (!activeOption) return;
    const response = await authFetch(`${activeOption.endpoint}/${id}`, { method: 'DELETE' });
    if (!response.ok) throw new Error(await responseError(response));
    await refreshOption(activeOption);
  };

  const handleToggleActive = async (id: number, activo: boolean) => {
    if (!activeOption) return;
    const response = await authFetch(`${activeOption.endpoint}/${id}/estado`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ activo }),
    });
    if (!response.ok) throw new Error(await responseError(response));
    await refreshOption(activeOption);
  };

  const handleSaveProductCode = async (data: ProductCodeBaseInput, id?: number) => {
    const endpoint = `/api/codigos-producto${id ? `/${id}` : ''}`;
    const response = await authFetch(endpoint, {
      method: id ? 'PUT' : 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data),
    });
    if (!response.ok) throw new Error(await responseError(response));
    if (activeOption) await refreshOption(activeOption);
  };

  const handleDeleteProductCode = async (id: number) => {
    const response = await authFetch(`/api/codigos-producto/${id}`, { method: 'DELETE' });
    if (!response.ok) throw new Error(await responseError(response));
    if (activeOption) await refreshOption(activeOption);
  };

  const handleToggleProductCode = async (id: number, activo: boolean) => {
    const response = await authFetch(`/api/codigos-producto/${id}/estado`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ activo }),
    });
    if (!response.ok) throw new Error(await responseError(response));
    if (activeOption) await refreshOption(activeOption);
  };

  return (
    <div className="mx-auto max-w-6xl space-y-8">
      <header className="space-y-2">
        <div className="flex items-center gap-3">
          <span className="flex size-11 items-center justify-center rounded-xl bg-indigo-50 text-indigo-700">
            <Settings className="size-5" aria-hidden="true" />
          </span>
          <div>
            <h1 className="text-2xl font-semibold tracking-tight text-gray-900">Configuración</h1>
            <p className="text-sm text-gray-500">Administra los catálogos que alimentan los formularios del sistema.</p>
          </div>
        </div>
        <p className="max-w-3xl text-sm leading-6 text-gray-600">
          Estos mismos catálogos también se pueden gestionar desde sus pantallas actuales. Los cambios se reflejan en ambos lugares.
        </p>
      </header>

      {loadError && (
        <div role="alert" className="rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
          {loadError}
        </div>
      )}

      <div className="space-y-7">
        {allowedSections.map((section) => {
          const SectionIcon = section.icon;
          return (
            <section key={section.module} className="space-y-3">
              <div className="flex items-center gap-2">
                <SectionIcon className="size-4 text-gray-500" aria-hidden="true" />
                <h2 className="text-base font-semibold text-gray-900">{section.title}</h2>
                <span className="text-sm text-gray-500">{section.description}</span>
              </div>

              <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
                {section.options.map((option) => (
                  <article key={option.key} className="flex min-h-44 flex-col rounded-xl border border-gray-200 bg-white p-5 shadow-sm">
                    <div className="flex items-start justify-between gap-3">
                      <div className="flex size-9 shrink-0 items-center justify-center rounded-lg bg-gray-100 text-gray-600">
                        <Boxes className="size-4" aria-hidden="true" />
                      </div>
                      <span className="rounded-full bg-gray-100 px-2.5 py-1 text-xs font-medium text-gray-600">
                        {loading ? 'Cargando…' : `${itemsByKey[option.key].length} opciones`}
                      </span>
                    </div>
                    <h3 className="mt-4 font-medium text-gray-900">{option.title}</h3>
                    <p className="mt-1 flex-1 text-sm leading-5 text-gray-500">{option.description}</p>
                    <button
                      type="button"
                      onClick={() => setActiveKey(option.key)}
                      disabled={loading}
                      className="mt-4 inline-flex min-h-9 items-center justify-center self-start rounded-md border border-gray-300 bg-white px-3 text-sm font-medium text-gray-700 transition-colors hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 disabled:cursor-wait disabled:opacity-50"
                    >
                      Gestionar
                    </button>
                  </article>
                ))}
              </div>
            </section>
          );
        })}
      </div>

      {activeOption && activeOption.key !== 'codigosProducto' && (
        <ManageOptionsModal
          isOpen
          onClose={() => setActiveKey(null)}
          title={`Gestionar ${activeOption.title}`}
          items={itemsByKey[activeOption.key]}
          onAdd={handleAdd}
          onDelete={handleDelete}
          onToggleActive={activeOption.includeInactive ? handleToggleActive : undefined}
          placeholder={activeOption.placeholder}
          codeLabel={activeOption.codeLabel}
          typeMovementLabel={activeOption.typeMovementLabel}
        />
      )}
      {activeOption?.key === 'codigosProducto' && (
        <ManageProductCodesModal
          isOpen
          onClose={() => setActiveKey(null)}
          items={itemsByKey.codigosProducto as ProductCodeBase[]}
          onSave={handleSaveProductCode}
          onDelete={handleDeleteProductCode}
          onToggleActive={handleToggleProductCode}
        />
      )}
    </div>
  );
}
