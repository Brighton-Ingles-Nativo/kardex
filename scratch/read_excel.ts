import * as XLSX from 'xlsx';
import * as path from 'path';

const filePath = path.join(__dirname, '..', 'FORMATO_PLANO DE KARDEX.xlsx');
console.log('Reading file:', filePath);
const workbook = XLSX.readFile(filePath);
const sheetName = workbook.SheetNames[0];
const worksheet = workbook.Sheets[sheetName];
const json = XLSX.utils.sheet_to_json(worksheet, { header: 1 });

console.log('Sheet Name:', sheetName);
console.log('First 15 rows:');
json.slice(0, 15).forEach((row, i) => {
  console.log(`Row ${i + 1}:`, row);
});
