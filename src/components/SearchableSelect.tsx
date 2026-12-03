import React, { useState, useRef, useEffect } from 'react';
import { Search, ChevronDown, X } from 'lucide-react';

interface Option {
  value: string | number;
  label: string;
  sublabel?: string;
}

interface SearchableSelectProps {
  options: Option[];
  value: string | number;
  onChange: (value: string) => void;
  placeholder?: string;
  className?: string;
  disabled?: boolean;
  required?: boolean;
  onCreateOption?: (searchTerm: string) => void;
  initialOptionsLimit?: number;
}

export default function SearchableSelect({
  options,
  value,
  onChange,
  placeholder = 'Seleccione...',
  className = '',
  disabled = false,
  required = false,
  onCreateOption,
  initialOptionsLimit,
}: SearchableSelectProps) {
  const [isOpen, setIsOpen] = useState(false);
  const [searchTerm, setSearchTerm] = useState('');
  const wrapperRef = useRef<HTMLDivElement>(null);
  const inputRef = useRef<HTMLInputElement>(null);

  const selectedOption = options.find(opt => opt.value.toString() === value?.toString());

  useEffect(() => {
    function handleClickOutside(event: MouseEvent) {
      if (wrapperRef.current && !wrapperRef.current.contains(event.target as Node)) {
        setIsOpen(false);
      }
    }
    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  const matchingOptions = options.filter(opt =>
    opt.label.toLowerCase().includes(searchTerm.toLowerCase()) ||
    (opt.sublabel && opt.sublabel.toLowerCase().includes(searchTerm.toLowerCase()))
  );
  const filteredOptions = !searchTerm.trim() && initialOptionsLimit !== undefined
    ? matchingOptions.slice(0, initialOptionsLimit)
    : matchingOptions;

  const handleSelect = (val: string | number) => {
    onChange(val.toString());
    setIsOpen(false);
    setSearchTerm('');
  };

  const handleCreateOption = () => {
    const name = searchTerm.trim();
    if (!name || !onCreateOption) return;
    setIsOpen(false);
    setSearchTerm('');
    onCreateOption(name);
  };

  useEffect(() => {
    if (isOpen && inputRef.current) {
      inputRef.current.focus();
    }
  }, [isOpen]);

  return (
    <div className={`relative ${className}`} ref={wrapperRef}>
      <div
        tabIndex={disabled ? -1 : 0}
        onClick={() => !disabled && setIsOpen(!isOpen)}
        onKeyDown={(e) => {
          if (disabled) return;
          if (e.key === 'Enter' || e.key === ' ') {
            e.preventDefault();
            setIsOpen(!isOpen);
          }
        }}
        role="combobox"
        aria-expanded={isOpen}
        aria-haspopup="listbox"
        className={`w-full px-3 py-2 border rounded-lg cursor-pointer flex justify-between items-center bg-white transition-all outline-none focus:ring-2 focus:ring-blue-500/50 ${
          disabled ? 'bg-gray-100 cursor-not-allowed' : 'hover:border-gray-400'
        } ${isOpen ? 'ring-2 ring-blue-500 border-blue-500' : 'border-gray-300'}`}
      >
        <span className={`block truncate ${!selectedOption ? 'text-gray-400' : 'text-gray-900'}`}>
          {selectedOption ? selectedOption.label : placeholder}
        </span>
        <ChevronDown className={`w-4 h-4 text-gray-400 transition-transform ${isOpen ? 'rotate-180' : ''}`} />
      </div>

      {isOpen && (
        <div className="absolute z-50 w-full mt-1 bg-white border border-gray-200 rounded-lg shadow-lg">
          <div className="p-2 border-b border-gray-100 flex items-center">
            <Search className="w-4 h-4 text-gray-400 mr-2" />
            <input
              ref={inputRef}
              type="text"
              className="w-full text-sm outline-none"
              placeholder="Buscar..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              onKeyDown={(e) => {
                if (e.key === 'Escape') setIsOpen(false);
                if (e.key === 'Enter' && filteredOptions.length > 0) {
                   handleSelect(filteredOptions[0].value);
                }
              }}
            />
            {searchTerm && (
              <X
                className="w-4 h-4 text-gray-400 cursor-pointer hover:text-gray-600"
                onClick={() => setSearchTerm('')}
              />
            )}
          </div>
          <div className="max-h-60 overflow-y-auto">
            {filteredOptions.length > 0 ? (
              filteredOptions.map((opt) => (
                <div
                  key={opt.value}
                  onClick={() => handleSelect(opt.value)}
                  className={`px-3 py-2 text-sm cursor-pointer hover:bg-blue-50 flex flex-col ${
                    opt.value.toString() === value?.toString() ? 'bg-blue-50 text-blue-700' : 'text-gray-700'
                  }`}
                >
                  <span className="font-medium">{opt.label}</span>
                  {opt.sublabel && <span className="text-xs text-gray-500">{opt.sublabel}</span>}
                </div>
              ))
            ) : (
              <div className="px-3 py-2 text-sm text-gray-500 text-center">No se encontraron resultados</div>
            )}
            {onCreateOption && searchTerm.trim() && (
              <button
                type="button"
                onMouseDown={(event) => event.preventDefault()}
                onClick={handleCreateOption}
                className="block w-full border-t border-gray-100 px-3 py-2 text-left text-sm font-medium text-indigo-700 hover:bg-indigo-50"
              >
                Crear producto «{searchTerm.trim()}»
              </button>
            )}
          </div>
        </div>
      )}
      {required && !value && <input tabIndex={-1} autoComplete="off" style={{ opacity: 0, height: 0, width: 0, position: 'absolute' }} required value="" onChange={() => {}} />}
    </div>
  );
}
