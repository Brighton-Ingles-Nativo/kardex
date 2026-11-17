fetch('http://localhost:3001/api/productos/bulk', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    productos: [
      {
        codigo: 'EJEMPLO-001',
        nombre: 'Producto de Ejemplo',
        unidad_medida: 'UNIDAD',
        tipo_mercaderia: 'MERCADERIA',
        stock_minimo: 5,
        codigo_existencia_sunat: '01'
      }
    ]
  })
}).then(res => res.text().then(text => console.log(res.status, text))).catch(console.error);
