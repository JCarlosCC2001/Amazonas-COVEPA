/**
 * Convierte "Lista de Protocolos.xlsx" en el catálogo estructurado JSON:
 *   src/data/catalogo_protocolos.json
 *
 * Estructura generada:
 * {
 *   "HITO 1": {
 *     "OBRA CIVIL": {
 *       "1": {
 *         "descripcion": "DOCUMENTACIÓN DE OBRA",
 *         "sub_items": {
 *           "1.01": "Planos Asbuilt"
 *         }
 *       }
 *     }
 *   }
 * }
 *
 * Soporta múltiples pestañas (Hito 1, Hito 2, Hito 3, etc.) y múltiples protocolos.
 */

const ExcelJS = require('exceljs')
const fs = require('fs')
const path = require('path')

function limpiarTexto(val) {
  if (val === null || val === undefined) return ''
  return String(val)
    .replace(/\u00A0/g, ' ')
    .replace(/\s+/g, ' ')
    .trim()
}

function normalizarNombreHito(sheetName, cellHitoVal) {
  const s = limpiarTexto(sheetName).toUpperCase()
  const mSheet = s.match(/HITO\s*(\d+)/i)
  if (mSheet) return `HITO ${mSheet[1]}`

  const c = limpiarTexto(cellHitoVal).toUpperCase()
  const mCell = c.match(/^HITO\s*(\d+)$/i)
  if (mCell) return `HITO ${mCell[1]}`

  return s || 'HITO 1'
}

function extraerCodigoSubItem(cell) {
  if (!cell || cell.value === null || cell.value === undefined) return ''
  const val = cell.value
  if (typeof val === 'number') {
    const fmt = String(cell.numFmt || '')
    if (fmt.includes('0.00')) {
      return val.toFixed(2)
    }
    return String(val)
  }
  if (typeof val === 'object' && val.richText) {
    return limpiarTexto(val.richText.map(t => t.text).join(''))
  }
  return limpiarTexto(cell.text || val)
}

function extraerTextoCelda(cell) {
  if (!cell || cell.value === null || cell.value === undefined) return ''
  const val = cell.value
  if (typeof val === 'object' && val.richText) {
    return limpiarTexto(val.richText.map(t => t.text).join(''))
  }
  return limpiarTexto(cell.text || val)
}

async function main() {
  const excelPath = path.join(process.cwd(), 'Lista de Protocolos.xlsx')
  if (!fs.existsSync(excelPath)) {
    throw new Error(`No se encontró el archivo Excel en: ${excelPath}`)
  }

  const wb = new ExcelJS.Workbook()
  await wb.xlsx.readFile(excelPath)

  const catalogo = {}
  let totalPartidas = 0

  for (const ws of wb.worksheets) {
    if (ws.rowCount < 2) continue

    // Detectar índices de columnas en la fila 1
    const headerRow = ws.getRow(1)
    let colHito = 1
    let colProtocolo = 2
    let colItem = 3
    let colSubItem = 4
    let colDescripcion = 5
    let colDetalle = 6

    for (let c = 1; c <= Math.min(ws.columnCount, 15); c++) {
      const h = extraerTextoCelda(headerRow.getCell(c))
        .normalize('NFD')
        .replace(/[\u0300-\u036f]/g, '')
        .toUpperCase()
      if (h === 'HITO') colHito = c
      else if (h === 'PROTOCOLO') colProtocolo = c
      else if (h === 'ITEM') colItem = c
      else if (h === 'SUB ITEM' || h === 'SUBITEM' || h === 'SUB-ITEM') colSubItem = c
      else if (h === 'DESCRIPCION') colDescripcion = c
      else if (h === 'DETALLE') colDetalle = c
    }

    for (let r = 2; r <= ws.rowCount; r++) {
      const row = ws.getRow(r)
      const hitoRaw = extraerTextoCelda(row.getCell(colHito))
      const protocolo = extraerTextoCelda(row.getCell(colProtocolo)).toUpperCase()
      const item = extraerTextoCelda(row.getCell(colItem)).toUpperCase()
      const subItem = extraerCodigoSubItem(row.getCell(colSubItem)).toUpperCase()
      const descripcion = extraerTextoCelda(row.getCell(colDescripcion))
      const detalle = extraerTextoCelda(row.getCell(colDetalle))

      if (!protocolo || (!item && !subItem)) continue

      const hitoKey = normalizarNombreHito(ws.name, hitoRaw)
      const itemKey = item || (subItem.includes('.') ? subItem.split('.')[0] : subItem)

      if (!catalogo[hitoKey]) catalogo[hitoKey] = {}
      if (!catalogo[hitoKey][protocolo]) catalogo[hitoKey][protocolo] = {}
      if (!catalogo[hitoKey][protocolo][itemKey]) {
        catalogo[hitoKey][protocolo][itemKey] = {
          descripcion: descripcion || '',
          sub_items: {}
        }
      } else if (!catalogo[hitoKey][protocolo][itemKey].descripcion && descripcion) {
        catalogo[hitoKey][protocolo][itemKey].descripcion = descripcion
      }

      if (subItem && detalle) {
        catalogo[hitoKey][protocolo][itemKey].sub_items[subItem] = detalle
        totalPartidas++
      }
    }
  }

  const outDir = path.join(process.cwd(), 'src', 'data')
  if (!fs.existsSync(outDir)) {
    fs.mkdirSync(outDir, { recursive: true })
  }

  const outPath = path.join(outDir, 'catalogo_protocolos.json')
  fs.writeFileSync(outPath, JSON.stringify(catalogo, null, 2) + '\n', 'utf8')
  console.log(`✅ Catálogo generado exitosamente en ${outPath} (${totalPartidas} sub-ítems registrados).`)
}

main().catch(err => {
  console.error('❌ Error generando catálogo de protocolos:', err)
  process.exit(1)
})
