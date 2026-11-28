import { useEffect, useState } from 'react';
import { Loader2, Pencil, Power, Trash2 } from 'lucide-react';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import { useConfirmDialog } from '@/hooks/use-confirm-dialog';

export interface ProductCodeBase {
  id: number;
  codigo: string;
  nombre: string;
  descripcion: string | null;
  estado: boolean;
  es_activo: boolean;
}

export interface ProductCodeBaseInput {
  codigo: string;
  nombre: string;
  descripcion: string;
  es_activo: boolean;
}

interface ManageProductCodesModalProps {
  isOpen: boolean;
  items: ProductCodeBase[];
  onClose: () => void;
  onSave: (data: ProductCodeBaseInput, id?: number) => Promise<void>;
  onDelete: (id: number) => Promise<void>;
  onToggleActive: (id: number, estado: boolean) => Promise<void>;
}

const emptyForm: ProductCodeBaseInput = { codigo: '', nombre: '', descripcion: '', es_activo: false };

export default function ManageProductCodesModal({
  isOpen,
  items,
  onClose,
  onSave,
  onDelete,
  onToggleActive,
}: ManageProductCodesModalProps) {
  const [form, setForm] = useState(emptyForm);
  const [editingId, setEditingId] = useState<number | null>(null);
  const [saving, setSaving] = useState(false);
  const [actionId, setActionId] = useState<number | null>(null);
  const [error, setError] = useState('');
  const { confirm, confirmDialog } = useConfirmDialog();

  useEffect(() => {
    if (isOpen) {
      setForm(emptyForm);
      setEditingId(null);
      setError('');
    }
  }, [isOpen]);

  const resetForm = () => {
    setForm(emptyForm);
    setEditingId(null);
    setError('');
  };

  const handleSave = async (event: React.FormEvent) => {
    event.preventDefault();
    if (saving) return;
    setError('');
    setSaving(true);
    try {
      await onSave(form, editingId ?? undefined);
      resetForm();
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : 'No se pudo guardar el código base.');
    } finally {
      setSaving(false);
    }
  };

  const startEditing = (item: ProductCodeBase) => {
    setEditingId(item.id);
    setForm({ codigo: item.codigo, nombre: item.nombre, descripcion: item.descripcion ?? '', es_activo: item.es_activo });
    setError('');
  };

  const handleDeactivate = async (item: ProductCodeBase) => {
    const confirmed = await confirm({
      title: 'Desactivar código base',
      description: `“${item.codigo} — ${item.nombre}” dejará de estar disponible, pero se conservará en el catálogo.`,
      confirmLabel: 'Desactivar',
      destructive: true,
    });
    if (!confirmed) return;
    setActionId(item.id);
    setError('');
    try {
      await onDelete(item.id);
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : 'No se pudo desactivar el código base.');
    } finally {
      setActionId(null);
    }
  };

  const handleToggleActive = async (item: ProductCodeBase) => {
    setActionId(item.id);
    setError('');
    try {
      await onToggleActive(item.id, true);
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : 'No se pudo activar el código base.');
    } finally {
      setActionId(null);
    }
  };

  return (
    <>
      <Dialog open={isOpen} onOpenChange={(open) => { if (!open) onClose(); }}>
        <DialogContent className="max-h-[90vh] max-w-5xl overflow-y-auto p-0">
          <DialogHeader className="border-b border-gray-100 px-6 py-5">
            <DialogTitle>Códigos base de productos</DialogTitle>
            <DialogDescription>Administra los prefijos y su descripción para organizar los códigos de producto.</DialogDescription>
          </DialogHeader>

          <div className="space-y-5 p-6">
            {error && <p role="alert" className="rounded-lg bg-red-50 px-3 py-2.5 text-sm text-red-700">{error}</p>}

            <form onSubmit={handleSave} className="grid gap-3 rounded-xl border border-gray-200 bg-gray-50/70 p-4 md:grid-cols-12">
              <div className="md:col-span-2">
                <label htmlFor="product-code-base-code" className="mb-1 block text-xs font-semibold text-gray-600">Código</label>
                <input
                  id="product-code-base-code"
                  required
                  value={form.codigo}
                  onChange={(event) => setForm((current) => ({ ...current, codigo: event.target.value }))}
                  className="w-full rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm uppercase outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                  placeholder="ACT"
                />
              </div>
              <div className="md:col-span-3">
                <label htmlFor="product-code-base-name" className="mb-1 block text-xs font-semibold text-gray-600">Nombre</label>
                <input
                  id="product-code-base-name"
                  required
                  value={form.nombre}
                  onChange={(event) => setForm((current) => ({ ...current, nombre: event.target.value }))}
                  className="w-full rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                  placeholder="Activos"
                />
              </div>
              <div className="md:col-span-3">
                <label htmlFor="product-code-base-description" className="mb-1 block text-xs font-semibold text-gray-600">Descripción</label>
                <input
                  id="product-code-base-description"
                  value={form.descripcion}
                  onChange={(event) => setForm((current) => ({ ...current, descripcion: event.target.value }))}
                  className="w-full rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                  placeholder="Opcional"
                />
              </div>
              <div className=" md:col-span-1">
                <span className="text-xs font-semibold text-gray-600">Es activo</span>
                <br/>
                <button
                  type="button"
                  role="switch"
                  aria-checked={form.es_activo}
                  aria-label="El código base corresponde a activos"
                  onClick={() => setForm((current) => ({ ...current, es_activo: !current.es_activo }))}
                  className={`relative inline-flex h-6 w-11 shrink-0 items-center rounded-full transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2 ${form.es_activo ? 'bg-indigo-600' : 'bg-gray-300'}`}
                >
                  <span className={`inline-block size-5 rounded-full bg-white shadow transition-transform ${form.es_activo ? 'translate-x-5' : 'translate-x-0.5'}`} />
                </button>
              </div>
              <div className="flex items-end gap-2 md:col-span-2">
                <button
                  type="submit"
                  disabled={saving || !form.codigo.trim() || !form.nombre.trim()}
                  className="inline-flex min-h-10 flex-1 items-center justify-center gap-2 rounded-lg bg-indigo-600 px-3 text-sm font-medium text-white transition-colors hover:bg-indigo-700 disabled:cursor-wait disabled:opacity-50"
                >
                  {saving ? <Loader2 className="size-4 animate-spin" /> : null}
                  {editingId ? 'Guardar' : 'Agregar'}
                </button>
                {editingId && (
                  <button type="button" onClick={resetForm} className="min-h-10 rounded-lg border border-gray-300 bg-white px-3 text-sm text-gray-700 hover:bg-gray-100">
                    Cancelar
                  </button>
                )}
              </div>
            </form>

            <div className="overflow-x-auto rounded-xl border border-gray-200">
              <table className="w-full min-w-[720px] text-left text-sm">
                <thead className="bg-gray-50 text-xs uppercase tracking-wide text-gray-600">
                  <tr>
                    {/*<th className="px-4 py-3">ID</th>*/}
                    <th className="px-4 py-3">Código</th>
                    <th className="px-4 py-3">Nombre</th>
                    <th className="px-4 py-3">Descripción</th>
                    <th className="px-4 py-3">Estado</th>
                    <th className="px-4 py-3 text-right">Acciones</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-gray-100">
                  {items.map((item) => (
                    <tr key={item.id} className={!item.estado ? 'bg-gray-50/70 text-gray-500' : 'bg-white'}>
                      {/*<td className="px-4 py-3 tabular-nums">{item.id}</td>*/}
                      <td className="px-4 py-3 font-mono font-semibold text-gray-900">{item.codigo}</td>
                      <td className="px-4 py-3 font-medium text-gray-800">{item.nombre}</td>
                      <td className="max-w-xs truncate px-4 py-3" title={item.descripcion ?? ''}>{item.descripcion || '—'}</td>
                      <td className="px-4 py-3">
                        <span className={`rounded-full px-2.5 py-1 text-xs font-medium ${item.estado ? 'bg-green-50 text-green-700' : 'bg-gray-200 text-gray-600'}`}>
                          {item.estado ? 'Activo' : 'Inactivo'}
                        </span>
                      </td>
                      <td className="px-4 py-3">
                        <div className="flex justify-end gap-1">
                          <button
                            type="button"
                            onClick={() => startEditing(item)}
                            disabled={actionId === item.id}
                            aria-label={`Editar ${item.codigo}`}
                            className="inline-flex size-8 items-center justify-center rounded-md text-indigo-600 hover:bg-indigo-50 disabled:opacity-50"
                          >
                            <Pencil className="size-4" />
                          </button>
                          {item.estado ? (
                            <button
                              type="button"
                              onClick={() => void handleDeactivate(item)}
                              disabled={actionId === item.id}
                              aria-label={`Desactivar ${item.codigo}`}
                              className="inline-flex size-8 items-center justify-center rounded-md text-red-600 hover:bg-red-50 disabled:opacity-50"
                            >
                              {actionId === item.id ? <Loader2 className="size-4 animate-spin" /> : <Trash2 className="size-4" />}
                            </button>
                          ) : (
                            <button
                              type="button"
                              onClick={() => void handleToggleActive(item)}
                              disabled={actionId === item.id}
                              aria-label={`Activar ${item.codigo}`}
                              className="inline-flex size-8 items-center justify-center rounded-md text-green-700 hover:bg-green-50 disabled:opacity-50"
                            >
                              {actionId === item.id ? <Loader2 className="size-4 animate-spin" /> : <Power className="size-4" />}
                            </button>
                          )}
                        </div>
                      </td>
                    </tr>
                  ))}
                  {items.length === 0 && (
                    <tr><td colSpan={6} className="px-4 py-10 text-center text-sm text-gray-500">No hay códigos base registrados.</td></tr>
                  )}
                </tbody>
              </table>
            </div>
          </div>

          <DialogFooter className="border-t border-gray-100 bg-gray-50/70 px-6 py-4">
            <button type="button" onClick={onClose} className="min-h-10 rounded-md border border-gray-300 bg-white px-4 text-sm font-medium text-gray-700 hover:bg-gray-50">
              Cerrar
            </button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
      {confirmDialog}
    </>
  );
}
