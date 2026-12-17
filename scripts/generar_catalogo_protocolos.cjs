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
 *   },
 *   "HITO 3": { ... }
 * }
 *
 * Soporta múltiples pestañas (Hito 1, Hito 3, etc.), múltiples protocolos,
 * unificación de variantes (ENLACE MICROONDA -> ENLACE MICROONDAS,
 * sub-etapas de SEGURIDAD FISICA -> SEGURIDAD FISICA) y detección automática
 * de esquemas decimales (2 dígitos ej. 3.01..3.10 vs 1 dígito ej. 3.1..3.12).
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

function limpiarTextoMultilinea(val) {
  if (val === null || val === undefined) return ''
  return String(val)
    .replace(/\u00A0/g, ' ')
    .replace(/\r\n/g, '\n')
    .replace(/\r/g, '\n')
    .split('\n')
    .map(line => line.replace(/[ \t]+/g, ' ').trim())
    .join('\n')
    .replace(/\n{3,}/g, '\n\n')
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

function normalizarProtocoloCatalogo(rawProtocolo) {
  const sinTildes = limpiarTexto(rawProtocolo)
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toUpperCase()

  if (sinTildes === 'ENLACE MICROONDA' || sinTildes === 'ENLACE MICROONDAS') {
    return { protoKey: 'ENLACE MICROONDAS', prefijoEtapa: '' }
  }
  if (sinTildes === 'SEGURIDAD FISICA-INSTALACION') {
    return { protoKey: 'SEGURIDAD FISICA', prefijoEtapa: 'Instalación' }
  }
  if (sinTildes === 'SEGURIDAD FISICA-FUNCIONAL EN SITIO') {
    return { protoKey: 'SEGURIDAD FISICA', prefijoEtapa: 'Funcional en sitio' }
  }
  if (sinTildes === 'SEGURIDAD FISICA-INTEGRACION') {
    return { protoKey: 'SEGURIDAD FISICA', prefijoEtapa: 'Integración' }
  }
  if (sinTildes === 'OBRAS CIVILES' || sinTildes === 'OBRA CIVIL') {
    return { protoKey: 'OBRA CIVIL', prefijoEtapa: '' }
  }
  return { protoKey: sinTildes, prefijoEtapa: '' }
}

function extraerTextoCelda(cell, multiline = false) {
  if (!cell || cell.value === null || cell.value === undefined) return ''
  const val = cell.value
  let raw = ''
  if (typeof val === 'object' && val.richText) {
    raw = val.richText.map(t => t.text).join('')
  } else {
    raw = String(cell.text ?? val)
  }
  return multiline ? limpiarTextoMultilinea(raw) : limpiarTexto(raw)
}

function extraerSubItemRaw(cell) {
  if (!cell || cell.value === null || cell.value === undefined) {
    return { rawNum: null, rawStr: '', numFmt: '' }
  }
  const val = cell.value
  if (typeof val === 'number') {
    return {
      rawNum: val,
      rawStr: String(val),
      numFmt: String(cell.numFmt || '')
    }
  }
  if (typeof val === 'object' && val.richText) {
    return {
      rawNum: null,
      rawStr: limpiarTexto(val.richText.map(t => t.text).join('')).toUpperCase(),
      numFmt: ''
    }
  }
  return {
    rawNum: null,
    rawStr: limpiarTexto(cell.text ?? val).toUpperCase(),
    numFmt: String(cell.numFmt || '')
  }
}

function tieneCentenaCero(subInfo) {
  if (subInfo.rawNum !== null) {
    const dec = Math.round((Math.abs(subInfo.rawNum) % 1) * 100)
    return dec >= 1 && dec <= 9
  }
  return /\.\d?0[1-9]$/.test(subInfo.rawStr) || /\.0[1-9](?:\.|$)/.test(subInfo.rawStr)
}

function formatearSubItemConEsquema(subInfo, usaDosDigitos) {
  if (subInfo.rawNum === null) return subInfo.rawStr
  const n = subInfo.rawNum
  if (usaDosDigitos) {
    // Evitar convertir un entero sin decimales en X.00 salvo si el formato explícitamente tenía decimales y no es un entero puro sin relación
    if (Number.isInteger(n)) return String(n)
    return n.toFixed(2)
  }
  return String(n)
}

async function main() {
  const excelPath = path.join(process.cwd(), 'Lista de Protocolos.xlsx')
  if (!fs.existsSync(excelPath)) {
    throw new Error(`No se encontró el archivo Excel en: ${excelPath}`)
  }

  const wb = new ExcelJS.Workbook()
  await wb.xlsx.readFile(excelPath)

  // Paso 1: leer filas válidas y detectar qué grupos (hito + protocolo + item) usan formato de 2 dígitos (.01..09 -> .10, .20)
  const registros = []
  const gruposDosDigitos = new Set()

  for (const ws of wb.worksheets) {
    if (ws.rowCount < 2) continue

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
      const protocoloRaw = extraerTextoCelda(row.getCell(colProtocolo))
      const itemRaw = extraerTextoCelda(row.getCell(colItem)).toUpperCase()
      const subInfo = extraerSubItemRaw(row.getCell(colSubItem))
      const descripcion = extraerTextoCelda(row.getCell(colDescripcion), true)
      const detalle = extraerTextoCelda(row.getCell(colDetalle), true)

      if (!protocoloRaw || (!itemRaw && !subInfo.rawStr)) continue
      if (!descripcion && !detalle) continue

      const hitoKey = normalizarNombreHito(ws.name, hitoRaw)
      const { protoKey, prefijoEtapa } = normalizarProtocoloCatalogo(protocoloRaw)
      const itemBase = itemRaw || (subInfo.rawStr.includes('.') ? subInfo.rawStr.split('.')[0] : subInfo.rawStr)
      if (!protoKey || !itemBase) continue

      if (tieneCentenaCero(subInfo)) {
        gruposDosDigitos.add(`${hitoKey}::${protoKey}::${itemBase}`)
        gruposDosDigitos.add(`${hitoKey}::${protoKey}`)
      }

      const descripcionFinal = prefijoEtapa && descripcion
        ? `${prefijoEtapa} — ${descripcion}`
        : descripcion

      registros.push({
        hitoKey,
        protoKey,
        itemKey: itemBase,
        subInfo,
        descripcion: descripcionFinal,
        detalle
      })
    }
  }

  // Paso 2: construir JSON aplicando exactamente el esquema decimal correcto por grupo
  const catalogo = {}
  let totalPartidas = 0
  const resumenPorHito = {}

  for (const reg of registros) {
    const usaDosDigitos =
      gruposDosDigitos.has(`${reg.hitoKey}::${reg.protoKey}::${reg.itemKey}`) ||
      gruposDosDigitos.has(`${reg.hitoKey}::${reg.protoKey}`)

    const subItem = formatearSubItemConEsquema(reg.subInfo, usaDosDigitos).toUpperCase()

    if (!catalogo[reg.hitoKey]) catalogo[reg.hitoKey] = {}
    if (!catalogo[reg.hitoKey][reg.protoKey]) catalogo[reg.hitoKey][reg.protoKey] = {}
    if (!catalogo[reg.hitoKey][reg.protoKey][reg.itemKey]) {
      catalogo[reg.hitoKey][reg.protoKey][reg.itemKey] = {
        descripcion: reg.descripcion || '',
        sub_items: {}
      }
    } else if (!catalogo[reg.hitoKey][reg.protoKey][reg.itemKey].descripcion && reg.descripcion) {
      catalogo[reg.hitoKey][reg.protoKey][reg.itemKey].descripcion = reg.descripcion
    }

    if (subItem && reg.detalle) {
      catalogo[reg.hitoKey][reg.protoKey][reg.itemKey].sub_items[subItem] = reg.detalle
      totalPartidas++
      resumenPorHito[reg.hitoKey] = (resumenPorHito[reg.hitoKey] || 0) + 1
    }
  }

  const outDir = path.join(process.cwd(), 'src', 'data')
  if (!fs.existsSync(outDir)) {
    fs.mkdirSync(outDir, { recursive: true })
  }

  const outPath = path.join(outDir, 'catalogo_protocolos.json')
  fs.writeFileSync(outPath, JSON.stringify(catalogo, null, 2) + '\n', 'utf8')
  console.log(`✅ Catálogo generado exitosamente en ${outPath} (${totalPartidas} sub-ítems totales):`, resumenPorHito)
}

main().catch(err => {
  console.error('❌ Error generando catálogo de protocolos:', err)
  process.exit(1)
})
