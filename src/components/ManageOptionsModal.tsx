import React, { useId, useState } from 'react';
import { Loader2, Plus, Power, Trash2 } from 'lucide-react';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import { useConfirmDialog } from '@/hooks/use-confirm-dialog';

interface ManageOptionsModalProps {
  isOpen: boolean;
  onClose: () => void;
  title: string;
  items: any[];
  onAdd: (name: string, code?: string, typeMovement?: string) => Promise<void>;
  onDelete: (id: number) => Promise<void>;
  onToggleActive?: (id: number, activo: boolean) => Promise<void>;
  placeholder?: string;
  labelField?: string;
  codeLabel?: string;
  typeMovementLabel?: string;
  deleteDescription?: string;
}

export default function ManageOptionsModal({
  isOpen,
  onClose,
  title,
  items,
  onAdd,
  onDelete,
  onToggleActive,
  placeholder = 'Nuevo nombre...',
  labelField = 'nombre',
  codeLabel,
  typeMovementLabel,
  deleteDescription,
}: ManageOptionsModalProps) {
  const inputId = useId();
  const codeInputId = useId();
  const [newValue, setNewValue] = useState('');
  const [newCode, setNewCode] = useState('');
  const [newMovementType, setNewMovementType] = useState('ENTRADA');
  const [loading, setLoading] = useState(false);
  const [actionId, setActionId] = useState<number | null>(null);
  const [actionError, setActionError] = useState('');
  const { confirm, confirmDialog } = useConfirmDialog();

  const handleAdd = async (event: React.FormEvent) => {
    event.preventDefault();
    if (!newValue.trim() || (codeLabel && !newCode.trim()) || loading) return;

    setActionError('');
    setLoading(true);
    try {
      await onAdd(newValue.trim(), codeLabel ? newCode.trim() : undefined, typeMovementLabel ? newMovementType : undefined);
      setNewValue('');
      setNewCode('');
    } catch (error) {
      console.error(error);
      setActionError(error instanceof Error ? error.message : 'No se pudo agregar la opción. Inténtalo de nuevo.');
    } finally {
      setLoading(false);
    }
  };

  const handleDelete = async (id: number) => {
    const confirmed = await confirm({
      title: deleteDescription ? 'Desactivar opción' : 'Eliminar opción',
      description: deleteDescription ?? '¿Estás seguro de eliminar este elemento? Si está en uso, no podrá eliminarse.',
      confirmLabel: deleteDescription ? 'Desactivar' : 'Eliminar',
      destructive: true,
    });
    if (!confirmed) return;

    setActionError('');
    setActionId(id);
    try {
      await onDelete(id);
    } catch (error) {
      console.error(error);
      setActionError(deleteDescription ? 'No se pudo desactivar la opción.' : 'No se pudo eliminar. Es posible que la opción esté en uso.');
    } finally {
      setActionId(null);
    }
  };

  return (
    <>
      <Dialog open={isOpen} onOpenChange={(open) => { if (!open) onClose(); }}>
        <DialogContent className="max-w-md p-0">
          <DialogHeader className="border-b border-gray-100 px-6 py-5">
            <DialogTitle>{title}</DialogTitle>
            <DialogDescription className="sr-only">Administra las opciones disponibles.</DialogDescription>
          </DialogHeader>

          <div className="p-6">
            {actionError && (
              <p role="alert" className="mb-4 rounded-lg bg-red-50 px-3 py-2.5 text-sm text-red-700">
                {actionError}
              </p>
            )}

            <form onSubmit={handleAdd} className="mb-6 flex gap-2">
              {codeLabel && (
                <>
                  <label className="sr-only" htmlFor={codeInputId}>{codeLabel}</label>
                  <input
                    id={codeInputId}
                    type="text"
                    value={newCode}
                    onChange={(event) => setNewCode(event.target.value)}
                    placeholder={codeLabel}
                    required
                    className="w-28 shrink-0 rounded-lg border border-gray-300 px-3 py-2 text-sm outline-none transition-colors placeholder:text-gray-500 focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                  />
                </>
              )}
              {typeMovementLabel && (
                <>
                  <label className="sr-only" htmlFor={`${inputId}-movement`}>{typeMovementLabel}</label>
                  <select
                    id={`${inputId}-movement`}
                    value={newMovementType}
                    onChange={(event) => setNewMovementType(event.target.value)}
                    className="w-32 shrink-0 rounded-lg border border-gray-300 bg-white px-2 py-2 text-sm outline-none transition-colors focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                  >
                    <option value="ENTRADA">ENTRADA</option>
                    <option value="SALIDA">SALIDA</option>
                    <option value="AJUSTE">AJUSTE</option>
                  </select>
                </>
              )}
              <label className="sr-only" htmlFor={inputId}>Nueva opción</label>
              <input
                id={inputId}
                type="text"
                value={newValue}
                onChange={(event) => setNewValue(event.target.value)}
                placeholder={placeholder}
                autoFocus
                className="min-w-0 flex-1 rounded-lg border border-gray-300 px-3.5 py-2 text-sm outline-none transition-colors placeholder:text-gray-500 focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
              />
              <button
                type="submit"
                disabled={loading || !newValue.trim() || Boolean(codeLabel && !newCode.trim())}
                aria-label="Agregar opción"
                className="inline-flex size-10 shrink-0 items-center justify-center rounded-lg bg-indigo-600 text-white shadow-sm transition-colors hover:bg-indigo-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-50"
              >
                {loading ? <Loader2 className="size-4 animate-spin" /> : <Plus className="size-4" />}
              </button>
            </form>

            <div className="max-h-[300px] space-y-2 overflow-y-auto pr-1">
              {items.length === 0 ? (
                <p className="py-6 text-center text-sm text-gray-500">No hay elementos registrados</p>
              ) : (
                items.map((item) => (
                  <div
                    key={item.id}
                    className="group flex min-h-11 items-center justify-between gap-3 rounded-lg border border-gray-200 px-3.5 py-2 transition-colors hover:bg-gray-50"
                  >
                    <div className="flex min-w-0 items-center gap-3">
                      <span className="min-w-0 truncate text-sm font-medium text-gray-800">{item[labelField]}</span>
                      {onToggleActive && (
                        <span className={`shrink-0 rounded-full px-2 py-0.5 text-xs font-medium ${item.activo ? 'bg-green-50 text-green-700' : 'bg-gray-100 text-gray-500'}`}>
                          {item.activo ? 'Activo' : 'Inactivo'}
                        </span>
                      )}
                    </div>
                    {onToggleActive ? (
                      <button
                        type="button"
                        onClick={async () => {
                          setActionError('');
                          setActionId(item.id);
                          try {
                            await onToggleActive(item.id, !item.activo);
                          } catch (error) {
                            setActionError(error instanceof Error ? error.message : 'No se pudo actualizar el estado.');
                          } finally {
                            setActionId(null);
                          }
                        }}
                        disabled={actionId === item.id}
                        aria-label={`${item.activo ? 'Desactivar' : 'Activar'} ${item[labelField]}`}
                        className={`inline-flex min-h-8 shrink-0 items-center gap-1.5 rounded-md px-2 text-xs font-medium transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2 disabled:cursor-wait disabled:opacity-50 ${item.activo ? 'text-gray-500 hover:bg-gray-100' : 'text-green-700 hover:bg-green-50'}`}
                      >
                        {actionId === item.id ? <Loader2 className="size-4 animate-spin" /> : <Power className="size-4" />}
                        {item.activo ? 'Desactivar' : 'Activar'}
                      </button>
                    ) : (
                      <button
                        type="button"
                        onClick={() => void handleDelete(item.id)}
                        disabled={actionId === item.id}
                        aria-label={`Eliminar ${item[labelField]}`}
                        className="inline-flex size-8 shrink-0 items-center justify-center rounded-md text-red-600 transition-colors hover:bg-red-50 hover:text-red-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-red-500 focus-visible:ring-offset-2 disabled:cursor-wait disabled:opacity-50"
                      >
                        {actionId === item.id ? <Loader2 className="size-4 animate-spin" /> : <Trash2 className="size-4" />}
                      </button>
                    )}
                  </div>
                ))
              )}
            </div>
          </div>

          <DialogFooter className="mt-0 border-t border-gray-100 bg-gray-50/70 px-6 py-4">
            <button
              type="button"
              onClick={onClose}
              className="inline-flex min-h-10 items-center justify-center rounded-md border border-gray-300 bg-white px-4 text-sm font-medium text-gray-700 transition-colors hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500 focus-visible:ring-offset-2"
            >
              Cerrar
            </button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
      {confirmDialog}
    </>
  );
}
