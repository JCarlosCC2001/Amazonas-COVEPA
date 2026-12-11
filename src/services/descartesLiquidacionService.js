// Servicio para el Informe de Descartes para Liquidación (.xlsx con 3 pestañas, Tablas Excel nativas y conteos por fórmula)
import { supabase, supabaseExt } from '../lib/supabase.js'
import { fetchSitios, ASIGNACIONES_BASE } from './sitiosService.js'
import { esAmpliacionObs } from '../shared/reportesCore.js'

const COLOR_AZUL_CORP = 'FF003060'
const COLOR_AZUL_SUB = 'FF1E4E79'
const COLOR_AZUL_SUAVE = 'FFEFF6FF'
const COLOR_AZUL_TOTAL = 'FFDBEAFE'
const COLOR_ZEBRA = 'FFF8FAFC'
const COLOR_BLANCO = 'FFFFFFFF'
const COLOR_BORDE = 'FFCBD5E1'
const COLOR_BORDE_AZUL = 'FF93C5FD'
const COLOR_TEXTO = 'FF0F172A'
const COLOR_TEXTO_SEC = 'FF475569'

/**
 * Formatea una fecha ISO a YYYY-MM-DD en zona horaria de Perú (America/Lima).
 */
export function formatearFechaSubsanacionPeru(isoStr) {
  if (!isoStr) return '—'
  const raw = String(isoStr).trim()
  if (!raw) return '—'
  if (/^\d{4}-\d{2}-\d{2}$/.test(raw)) return raw
  try {
    const d = new Date(raw)
    if (Number.isNaN(d.getTime())) return raw.slice(0, 10)
    const parts = new Intl.DateTimeFormat('en-CA', {
      timeZone: 'America/Lima',
      year: 'numeric',
      month: '2-digit',
      day: '2-digit'
    }).formatToParts(d)
    const y = parts.find(p => p.type === 'year')?.value
    const m = parts.find(p => p.type === 'month')?.value
    const day = parts.find(p => p.type === 'day')?.value
    if (y && m && day) return `${y}-${m}-${day}`
  } catch {
    // Fallback
  }
  return raw.slice(0, 10)
}

/**
 * Obtiene todas las observaciones con estado Descartado paginando de 1000 en 1000
 * y las enriquece con Provincia, Distrito, Localidad y Zona del catálogo oficial de sitios.
 */
export async function fetchDatosDescartesLiquidacion() {
  // 1. Descargar todas las observaciones Descartadas (paginado completo)
  const allObs = []
  const pageSize = 1000
  let from = 0

  while (true) {
    const { data, error } = await supabase
      .from('observaciones')
      .select('id_obs, id_sitio, estado_covepa, revisor, fecha_subsanacion, comentario_covepa')
      .in('estado_covepa', ['Descartado', 'Descartada', 'DESCARTADO', 'descartado'])
      .order('id_sitio', { ascending: true })
      .order('id_obs', { ascending: true })
      .range(from, from + pageSize - 1)

    if (error) throw new Error(`Error al consultar observaciones descartadas: ${error.message}`)
    if (!data || data.length === 0) break
    allObs.push(...data)
    if (data.length < pageSize) break
    from += pageSize
  }

  // 2. Construir mapa maestro de sitios (Provincia, Distrito, Localidad, Zona)
  const siteMap = new Map()
  const baseAsigMap = new Map()
  ASIGNACIONES_BASE.forEach(a => {
    baseAsigMap.set(String(a.id_site).trim().toUpperCase(), a)
  })

  try {
    const sitiosAsignados = await fetchSitios({ soloAsignados: true })
    ;(sitiosAsignados || []).forEach(s => {
      const key = String(s.id_site || '').trim().toUpperCase()
      if (key) siteMap.set(key, s)
    })
  } catch (err) {
    console.warn('[DescartesLiquidacion] Aviso al cargar sitios asignados, usando consulta directa:', err)
  }

  // Verificar si algún sitio presente en descartes falta en siteMap (ej. fuera de lote o paginación >1000)
  const distinctSiteIds = Array.from(
    new Set(allObs.map(o => String(o.id_sitio || '').trim().toUpperCase()).filter(Boolean))
  )
  const missingIds = distinctSiteIds.filter(id => !siteMap.has(id))

  if (missingIds.length > 0) {
    for (let i = 0; i < missingIds.length; i += 200) {
      const chunk = missingIds.slice(i, i + 200)
      const { data: extraSitios, error: errExtra } = await supabaseExt
        .from('sitios')
        .select('id_site, provincia, distrito, localidad, nombre_nodo')
        .in('id_site', chunk)

      if (!errExtra && Array.isArray(extraSitios)) {
        extraSitios.forEach(s => {
          const key = String(s.id_site || '').trim().toUpperCase()
          const asig = baseAsigMap.get(key)
          siteMap.set(key, {
            ...s,
            zona: asig?.zona || 'Sin Zona'
          })
        })
      }
    }
  }

  // Índice auxiliar por prefijo (ej: AM-0229) por si algún código varía en sufijo (-A01 / -IE01)
  const prefixMap = new Map()
  siteMap.forEach((val, key) => {
    const parts = key.split('-')
    if (parts.length >= 2) {
      const prefix = `${parts[0]}-${parts[1]}`
      if (!prefixMap.has(prefix)) prefixMap.set(prefix, val)
    }
  })

  const resolveSiteMeta = (rawSiteId) => {
    const key = String(rawSiteId || '').trim().toUpperCase()
    const exact = siteMap.get(key)
    const asig = baseAsigMap.get(key)
    if (exact) {
      return {
        provincia: String(exact.provincia || '—').trim().toUpperCase(),
        distrito: String(exact.distrito || '—').trim().toUpperCase(),
        localidad: String(exact.localidad || exact.nombre_nodo || asig?.localidad || '—').trim().toUpperCase(),
        zona: String(exact.zona || asig?.zona || 'SIN ZONA').trim().toUpperCase()
      }
    }
    const parts = key.split('-')
    const byPrefix = parts.length >= 2 ? prefixMap.get(`${parts[0]}-${parts[1]}`) : null
    if (byPrefix || asig) {
      return {
        provincia: String(byPrefix?.provincia || '—').trim().toUpperCase(),
        distrito: String(byPrefix?.distrito || '—').trim().toUpperCase(),
        localidad: String(byPrefix?.localidad || byPrefix?.nombre_nodo || asig?.localidad || '—').trim().toUpperCase(),
        zona: String(asig?.zona || byPrefix?.zona || 'SIN ZONA').trim().toUpperCase()
      }
    }
    return {
      provincia: '—',
      distrito: '—',
      localidad: '—',
      zona: 'SIN ZONA'
    }
  }

  // 3. Normalizar, separar en Original vs Ampliación y ordenar determinísticamente
  const rawOriginal = []
  const rawAmpliacion = []

  allObs.forEach(obs => {
    const idSitio = String(obs.id_sitio || '').trim().toUpperCase()
    const idObs = String(obs.id_obs || '').trim()
    const meta = resolveSiteMeta(idSitio)
    const revisorClean = String(obs.revisor || '').trim() || 'Sin Revisor'
    const fechaClean = formatearFechaSubsanacionPeru(obs.fecha_subsanacion)
    const esAmp = esAmpliacionObs(idSitio, idObs)

    const item = {
      id_sitio: idSitio || '—',
      provincia: meta.provincia,
      distrito: meta.distrito,
      localidad: meta.localidad,
      zona: meta.zona,
      id_obs: idObs,
      estado_covepa: 'Descartado',
      revisor: revisorClean,
      fecha_subsanacion: fechaClean,
      ambito: esAmp ? 'Amazonas Ampliación' : 'Amazonas Original'
    }

    if (esAmp) rawAmpliacion.push(item)
    else rawOriginal.push(item)
  })

  const sortRows = (a, b) => {
    const cmpSite = a.id_sitio.localeCompare(b.id_sitio, undefined, { numeric: true })
    if (cmpSite !== 0) return cmpSite
    return a.id_obs.localeCompare(b.id_obs, undefined, { numeric: true })
  }

  rawOriginal.sort(sortRows)
  rawAmpliacion.sort(sortRows)

  const original = rawOriginal.map((r, idx) => ({ numero: idx + 1, ...r }))
  const ampliacion = rawAmpliacion.map((r, idx) => ({ numero: idx + 1, ...r }))

  // 4. Calcular agregados de referencia para vista previa y pre-cálculo de resultados de fórmulas Excel
  const zonasSet = new Set()
  const revisoresMap = new Map()
  const sitiosResumenMap = new Map()

  const registrarAgregados = (lista, tipo) => {
    lista.forEach(r => {
      zonasSet.add(r.zona)

      const prevRev = revisoresMap.get(r.revisor) || { revisor: r.revisor, original: 0, ampliacion: 0, total: 0 }
      if (tipo === 'ORIG') prevRev.original += 1
      else prevRev.ampliacion += 1
      prevRev.total += 1
      revisoresMap.set(r.revisor, prevRev)

      const siteKey = `${tipo}::${r.id_sitio}`
      const prevSite = sitiosResumenMap.get(siteKey) || {
        id_sitio: r.id_sitio,
        provincia: r.provincia,
        distrito: r.distrito,
        localidad: r.localidad,
        zona: r.zona,
        ambito: tipo === 'ORIG' ? 'Amazonas Original' : 'Amazonas Ampliación',
        esAmpliacion: tipo === 'AMP',
        cantidad: 0
      }
      prevSite.cantidad += 1
      sitiosResumenMap.set(siteKey, prevSite)
    })
  }

  registrarAgregados(original, 'ORIG')
  registrarAgregados(ampliacion, 'AMP')

  const zonasOrdenadas = Array.from(zonasSet).sort((a, b) => a.localeCompare(b, undefined, { numeric: true }))
  const resumenZonas = zonasOrdenadas.map(z => {
    const cOrig = original.filter(r => r.zona === z).length
    const cAmp = ampliacion.filter(r => r.zona === z).length
    return {
      zona: z,
      original: cOrig,
      ampliacion: cAmp,
      total: cOrig + cAmp
    }
  })

  const resumenRevisores = Array.from(revisoresMap.values()).sort((a, b) => {
    if (b.total !== a.total) return b.total - a.total
    return a.revisor.localeCompare(b.revisor)
  })

  const resumenSitios = Array.from(sitiosResumenMap.values()).sort((a, b) => {
    if (a.esAmpliacion !== b.esAmpliacion) return a.esAmpliacion ? 1 : -1
    return a.id_sitio.localeCompare(b.id_sitio, undefined, { numeric: true })
  })

  const sitiosOriginalCount = resumenSitios.filter(s => !s.esAmpliacion).length
  const sitiosAmpliacionCount = resumenSitios.filter(s => s.esAmpliacion).length

  return {
    original,
    ampliacion,
    totalOriginal: original.length,
    totalAmpliacion: ampliacion.length,
    totalGeneral: original.length + ampliacion.length,
    sitiosOriginalCount,
    sitiosAmpliacionCount,
    totalSitiosConDescartes: resumenSitios.length,
    resumenZonas,
    resumenRevisores,
    resumenSitios,
    generadoEn: new Date().toISOString()
  }
}

/**
 * Construye una pestaña de detalle ('Amazonas Original' o 'Amazonas Ampliacion')
 * con formato de Tabla nativa de Excel conservando el azul corporativo #003060.
 */
function poblarHojaTablaDescartes(wb, sheetName, tableName, filas) {
  const ws = wb.addWorksheet(sheetName, {
    views: [{ state: 'frozen', ySplit: 1, showGridLines: true }]
  })

  ws.columns = [
    { width: 8 },  // A: #
    { width: 19 }, // B: CÓDIGO DE SITIO
    { width: 18 }, // C: PROVINCIA
    { width: 22 }, // D: DISTRITO
    { width: 28 }, // E: LOCALIDAD
    { width: 14 }, // F: ZONA
    { width: 24 }, // G: CÓDIGO DE OBSERVACIÓN
    { width: 17 }, // H: ESTADO COVEPA
    { width: 22 }, // I: REVISOR
    { width: 21 }  // J: FECHA DE SUBSANACIÓN
  ]

  const tableRows = filas.length > 0
    ? filas.map(r => [
        r.numero,
        r.id_sitio,
        r.provincia,
        r.distrito,
        r.localidad,
        r.zona,
        r.id_obs,
        r.estado_covepa,
        r.revisor,
        r.fecha_subsanacion
      ])
    : [['—', '—', '—', '—', '—', '—', '—', '—', '—', '—']]

  ws.addTable({
    name: tableName,
    ref: 'A1',
    headerRow: true,
    totalsRow: false,
    style: {
      theme: 'TableStyleMedium9',
      showRowStripes: true,
      showColumnStripes: false
    },
    columns: [
      { name: '#', filterButton: true },
      { name: 'CÓDIGO DE SITIO', filterButton: true },
      { name: 'PROVINCIA', filterButton: true },
      { name: 'DISTRITO', filterButton: true },
      { name: 'LOCALIDAD', filterButton: true },
      { name: 'ZONA', filterButton: true },
      { name: 'CÓDIGO DE OBSERVACIÓN', filterButton: true },
      { name: 'ESTADO COVEPA', filterButton: true },
      { name: 'REVISOR', filterButton: true },
      { name: 'FECHA DE SUBSANACIÓN', filterButton: true }
    ],
    rows: tableRows
  })

  // Estilizar encabezado con el azul corporativo COVEPA (#003060)
  const headerRow = ws.getRow(1)
  headerRow.height = 28
  headerRow.eachCell((cell) => {
    cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: COLOR_AZUL_CORP } }
    cell.font = { name: 'Inter', size: 10, bold: true, color: { argb: COLOR_BLANCO } }
    cell.alignment = { vertical: 'middle', horizontal: 'center', wrapText: true }
    cell.border = {
      top: { style: 'thin', color: { argb: COLOR_AZUL_CORP } },
      bottom: { style: 'medium', color: { argb: COLOR_AZUL_CORP } },
      left: { style: 'thin', color: { argb: COLOR_AZUL_SUB } },
      right: { style: 'thin', color: { argb: COLOR_AZUL_SUB } }
    }
  })

  // Estilizar filas de datos conservando estética azul limpia
  const totalRows = tableRows.length
  for (let i = 0; i < totalRows; i++) {
    const rowNum = i + 2
    const row = ws.getRow(rowNum)
    row.height = 21
    const isEven = i % 2 === 1

    row.eachCell((cell, colNum) => {
      const isCodeCol = colNum === 2 || colNum === 7
      const isStatusCol = colNum === 8
      cell.font = {
        name: 'Inter',
        size: 10,
        bold: isCodeCol || isStatusCol,
        color: { argb: isCodeCol ? COLOR_AZUL_CORP : COLOR_TEXTO }
      }
      cell.fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: isEven ? COLOR_AZUL_SUAVE : COLOR_BLANCO }
      }
      cell.alignment = {
        vertical: 'middle',
        horizontal: (colNum === 1 || colNum === 2 || colNum === 6 || colNum === 7 || colNum === 8 || colNum === 10)
          ? 'center'
          : 'left'
      }
      cell.border = {
        top: { style: 'thin', color: { argb: COLOR_BORDE } },
        bottom: { style: 'thin', color: { argb: COLOR_BORDE } },
        left: { style: 'thin', color: { argb: COLOR_BORDE } },
        right: { style: 'thin', color: { argb: COLOR_BORDE } }
      }
    })
  }

  return ws
}

/**
 * Helper para aplicar bordes uniformes a una fila de tabla en Conteo General.
 */
function estilizarCeldaResumen(cell, {
  bg = COLOR_BLANCO,
  color = COLOR_TEXTO,
  bold = false,
  align = 'center',
  size = 10,
  numFmt = null,
  borderColor = COLOR_BORDE
} = {}) {
  cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: bg } }
  cell.font = { name: 'Inter', size, bold, color: { argb: color } }
  cell.alignment = { vertical: 'middle', horizontal: align, wrapText: true }
  if (numFmt) cell.numFmt = numFmt
  cell.border = {
    top: { style: 'thin', color: { argb: borderColor } },
    bottom: { style: 'thin', color: { argb: borderColor } },
    left: { style: 'thin', color: { argb: borderColor } },
    right: { style: 'thin', color: { argb: borderColor } }
  }
}

/**
 * Genera el objeto ExcelJS.Workbook completo con las 3 pestañas:
 * 1. Conteo General (100% impulsado por fórmulas dinámicas de Excel)
 * 2. Amazonas Original (Tabla nativa azul)
 * 3. Amazonas Ampliacion (Tabla nativa azul)
 */
export async function generarWorkbookDescartesLiquidacion(datosInput = null) {
  const datos = datosInput || (await fetchDatosDescartesLiquidacion())
  const ExcelJSModule = await import('exceljs')
  const ExcelJS = ExcelJSModule.default || ExcelJSModule

  const wb = new ExcelJS.Workbook()
  wb.creator = 'Amazonas-COVEPA'
  wb.created = new Date()
  wb.calcProperties.fullCalcOnLoad = true

  // 1. Crear primero la Pestaña 1 ('Conteo General') para garantizar el orden exacto de pestañas 1, 2 y 3
  const wsConteo = wb.addWorksheet('Conteo General', {
    views: [{ state: 'frozen', ySplit: 3, showGridLines: true }]
  })

  // 2. Crear Pestaña 2 ('Amazonas Original') y Pestaña 3 ('Amazonas Ampliacion')
  poblarHojaTablaDescartes(wb, 'Amazonas Original', 'Tabla_Amazonas_Original', datos.original)
  poblarHojaTablaDescartes(wb, 'Amazonas Ampliacion', 'Tabla_Amazonas_Ampliacion', datos.ampliacion)

  // Rango final de filas en cada pestaña para las fórmulas COUNTIF
  const lastOrig = Math.max(datos.original.length + 1, 2)
  const lastAmp = Math.max(datos.ampliacion.length + 1, 2)

  // Configurar anchos de columnas de 'Conteo General' (Columnas A..H)
  wsConteo.columns = [
    { width: 8 },  // A: # / Margen
    { width: 26 }, // B: Concepto / Zona / Revisor / Código de Sitio
    { width: 20 }, // C: Sitios / Original / Provincia
    { width: 22 }, // D: Total / Ampliación / Distrito
    { width: 28 }, // E: % / Total / Localidad
    { width: 15 }, // F: % / Zona
    { width: 22 }, // G: Ámbito
    { width: 20 }  // H: Cant. Descartes
  ]

  // ── BANNER EJECUTIVO SUPERIOR ──
  wsConteo.mergeCells('A1:H1')
  const titleCell = wsConteo.getCell('A1')
  titleCell.value = 'INFORME DE DESCARTES PARA LIQUIDACIÓN — PROYECTO AMAZONAS COVEPA'
  titleCell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: COLOR_AZUL_CORP } }
  titleCell.font = { name: 'Inter', size: 13, bold: true, color: { argb: COLOR_BLANCO } }
  titleCell.alignment = { vertical: 'middle', horizontal: 'left', indent: 1 }
  wsConteo.getRow(1).height = 34

  const fechaGenPeru = new Date().toLocaleString('es-PE', {
    timeZone: 'America/Lima',
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  })

  wsConteo.mergeCells('A2:H2')
  const subCell = wsConteo.getCell('A2')
  subCell.value = `Consolidado oficial de observaciones descartadas (Original y Ampliación) · Conteos dinámicos por fórmula · Corte: ${fechaGenPeru}`
  subCell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: COLOR_AZUL_SUB } }
  subCell.font = { name: 'Inter', size: 9.5, italic: false, color: { argb: COLOR_BLANCO } }
  subCell.alignment = { vertical: 'middle', horizontal: 'left', indent: 1 }
  wsConteo.getRow(2).height = 22

  wsConteo.getRow(3).height = 10

  // Calculamos de antemano las coordenadas del Bloque 4 (Detalle por Sitio) para referenciar Sitios con Descartes vía fórmula COUNTIFS
  const cantZonas = Math.max(datos.resumenZonas.length, 1)
  const cantRevisores = Math.max(datos.resumenRevisores.length, 1)
  const cantSitios = Math.max(datos.resumenSitios.length, 1)

  // Mapa exacto de filas:
  // Bloque 1 (Resumen General): Título fila 4, Header fila 5, Original fila 6, Ampliación fila 7, Total fila 8
  // Espacio: fila 9
  // Bloque 2 (Por Zona): Título fila 10, Header fila 11, Datos filas 12..(11+cantZonas), Total fila (12+cantZonas)
  // Espacio: fila (13+cantZonas)
  // Bloque 3 (Por Revisor): Título fila (14+cantZonas), Header fila (15+cantZonas), Datos filas (16+cantZonas)..(15+cantZonas+cantRevisores), Total fila (16+cantZonas+cantRevisores)
  // Espacio: fila (17+cantZonas+cantRevisores)
  // Bloque 4 (Por Sitio): Título fila (18+cantZonas+cantRevisores), Header fila (19+cantZonas+cantRevisores), Datos filas (20+cantZonas+cantRevisores)..(19+cantZonas+cantRevisores+cantSitios)
  const startSiteDataRow = 20 + cantZonas + cantRevisores
  const endSiteDataRow = startSiteDataRow + cantSitios - 1

  // ══════════════════════════════════════════════════════════════════════════
  // BLOQUE 1: RESUMEN GENERAL POR ÁMBITO DE LIQUIDACIÓN (FÓRMULAS)
  // ══════════════════════════════════════════════════════════════════════════
  wsConteo.mergeCells('A4:E4')
  const b1Title = wsConteo.getCell('A4')
  b1Title.value = '1. RESUMEN GENERAL DE DESCARTES POR ÁMBITO'
  b1Title.font = { name: 'Inter', size: 11, bold: true, color: { argb: COLOR_AZUL_CORP } }
  b1Title.alignment = { vertical: 'middle', horizontal: 'left' }
  wsConteo.getRow(4).height = 24

  const b1Headers = ['#', 'ÁMBITO / PESTAÑA', 'SITIOS CON DESCARTES', 'TOTAL DESCARTES', '% PARTICIPACIÓN']
  const r5 = wsConteo.getRow(5)
  r5.height = 26
  b1Headers.forEach((h, idx) => {
    const c = r5.getCell(idx + 1)
    c.value = h
    estilizarCeldaResumen(c, { bg: COLOR_AZUL_CORP, color: COLOR_BLANCO, bold: true, borderColor: COLOR_AZUL_CORP })
  })

  // Fila 6: Amazonas Original
  const r6 = wsConteo.getRow(6)
  r6.height = 23
  r6.getCell(1).value = 1
  r6.getCell(2).value = 'Amazonas Original'
  r6.getCell(3).value = datos.resumenSitios.length > 0
    ? {
        formula: `COUNTIFS($G$${startSiteDataRow}:$G$${endSiteDataRow},"Amazonas Original",$H$${startSiteDataRow}:$H$${endSiteDataRow},">0")`,
        result: datos.sitiosOriginalCount
      }
    : { formula: '0', result: 0 }
  r6.getCell(4).value = {
    formula: `COUNTIF('Amazonas Original'!$H$2:$H$${lastOrig},"Descartado")`,
    result: datos.totalOriginal
  }
  r6.getCell(5).value = {
    formula: 'IFERROR(D6/$D$8,0)',
    result: datos.totalGeneral > 0 ? datos.totalOriginal / datos.totalGeneral : 0
  }
  estilizarCeldaResumen(r6.getCell(1), { bg: COLOR_BLANCO })
  estilizarCeldaResumen(r6.getCell(2), { bg: COLOR_BLANCO, align: 'left', bold: true, color: COLOR_AZUL_CORP })
  estilizarCeldaResumen(r6.getCell(3), { bg: COLOR_BLANCO, numFmt: '#,##0' })
  estilizarCeldaResumen(r6.getCell(4), { bg: COLOR_BLANCO, bold: true, numFmt: '#,##0' })
  estilizarCeldaResumen(r6.getCell(5), { bg: COLOR_BLANCO, numFmt: '0.0%' })

  // Fila 7: Amazonas Ampliación
  const r7 = wsConteo.getRow(7)
  r7.height = 23
  r7.getCell(1).value = 2
  r7.getCell(2).value = 'Amazonas Ampliación'
  r7.getCell(3).value = datos.resumenSitios.length > 0
    ? {
        formula: `COUNTIFS($G$${startSiteDataRow}:$G$${endSiteDataRow},"Amazonas Ampliación",$H$${startSiteDataRow}:$H$${endSiteDataRow},">0")`,
        result: datos.sitiosAmpliacionCount
      }
    : { formula: '0', result: 0 }
  r7.getCell(4).value = {
    formula: `COUNTIF('Amazonas Ampliacion'!$H$2:$H$${lastAmp},"Descartado")`,
    result: datos.totalAmpliacion
  }
  r7.getCell(5).value = {
    formula: 'IFERROR(D7/$D$8,0)',
    result: datos.totalGeneral > 0 ? datos.totalAmpliacion / datos.totalGeneral : 0
  }
  estilizarCeldaResumen(r7.getCell(1), { bg: COLOR_ZEBRA })
  estilizarCeldaResumen(r7.getCell(2), { bg: COLOR_ZEBRA, align: 'left', bold: true, color: COLOR_AZUL_CORP })
  estilizarCeldaResumen(r7.getCell(3), { bg: COLOR_ZEBRA, numFmt: '#,##0' })
  estilizarCeldaResumen(r7.getCell(4), { bg: COLOR_ZEBRA, bold: true, numFmt: '#,##0' })
  estilizarCeldaResumen(r7.getCell(5), { bg: COLOR_ZEBRA, numFmt: '0.0%' })

  // Fila 8: Total General
  const r8 = wsConteo.getRow(8)
  r8.height = 25
  r8.getCell(1).value = ''
  r8.getCell(2).value = 'TOTAL GENERAL LIQUIDACIÓN'
  r8.getCell(3).value = { formula: 'SUM(C6:C7)', result: datos.totalSitiosConDescartes }
  r8.getCell(4).value = { formula: 'SUM(D6:D7)', result: datos.totalGeneral }
  r8.getCell(5).value = { formula: 'SUM(E6:E7)', result: datos.totalGeneral > 0 ? 1 : 0 }
  estilizarCeldaResumen(r8.getCell(1), { bg: COLOR_AZUL_TOTAL, bold: true, borderColor: COLOR_BORDE_AZUL })
  estilizarCeldaResumen(r8.getCell(2), { bg: COLOR_AZUL_TOTAL, align: 'left', bold: true, color: COLOR_AZUL_CORP, borderColor: COLOR_BORDE_AZUL })
  estilizarCeldaResumen(r8.getCell(3), { bg: COLOR_AZUL_TOTAL, bold: true, color: COLOR_AZUL_CORP, numFmt: '#,##0', borderColor: COLOR_BORDE_AZUL })
  estilizarCeldaResumen(r8.getCell(4), { bg: COLOR_AZUL_TOTAL, bold: true, color: COLOR_AZUL_CORP, numFmt: '#,##0', borderColor: COLOR_BORDE_AZUL })
  estilizarCeldaResumen(r8.getCell(5), { bg: COLOR_AZUL_TOTAL, bold: true, color: COLOR_AZUL_CORP, numFmt: '0.0%', borderColor: COLOR_BORDE_AZUL })

  wsConteo.getRow(9).height = 14

  // ══════════════════════════════════════════════════════════════════════════
  // BLOQUE 2: CONTEO POR ZONA (FÓRMULAS COUNTIF + SUM)
  // ══════════════════════════════════════════════════════════════════════════
  let curRow = 10
  wsConteo.mergeCells(`A${curRow}:F${curRow}`)
  const b2Title = wsConteo.getCell(`A${curRow}`)
  b2Title.value = '2. CONTEO DE DESCARTES POR ZONA'
  b2Title.font = { name: 'Inter', size: 11, bold: true, color: { argb: COLOR_AZUL_CORP } }
  b2Title.alignment = { vertical: 'middle', horizontal: 'left' }
  wsConteo.getRow(curRow).height = 24
  curRow++

  const b2Headers = ['#', 'ZONA', 'AMAZONAS ORIGINAL', 'AMAZONAS AMPLIACIÓN', 'TOTAL DESCARTES', '% DEL TOTAL']
  const rB2Head = wsConteo.getRow(curRow)
  rB2Head.height = 26
  b2Headers.forEach((h, idx) => {
    const c = rB2Head.getCell(idx + 1)
    c.value = h
    estilizarCeldaResumen(c, { bg: COLOR_AZUL_CORP, color: COLOR_BLANCO, bold: true, borderColor: COLOR_AZUL_CORP })
  })
  curRow++

  const startZonaRow = curRow
  const zonasRender = datos.resumenZonas.length > 0
    ? datos.resumenZonas
    : [{ zona: 'SIN ZONA', original: 0, ampliacion: 0, total: 0 }]
  const totalZonaRow = startZonaRow + zonasRender.length

  zonasRender.forEach((z, idx) => {
    const r = wsConteo.getRow(curRow)
    r.height = 22
    const bg = idx % 2 === 1 ? COLOR_ZEBRA : COLOR_BLANCO

    r.getCell(1).value = idx + 1
    r.getCell(2).value = z.zona
    r.getCell(3).value = {
      formula: `COUNTIF('Amazonas Original'!$F$2:$F$${lastOrig},B${curRow})`,
      result: z.original
    }
    r.getCell(4).value = {
      formula: `COUNTIF('Amazonas Ampliacion'!$F$2:$F$${lastAmp},B${curRow})`,
      result: z.ampliacion
    }
    r.getCell(5).value = {
      formula: `SUM(C${curRow}:D${curRow})`,
      result: z.total
    }
    r.getCell(6).value = {
      formula: `IFERROR(E${curRow}/$E$${totalZonaRow},0)`,
      result: datos.totalGeneral > 0 ? z.total / datos.totalGeneral : 0
    }

    estilizarCeldaResumen(r.getCell(1), { bg })
    estilizarCeldaResumen(r.getCell(2), { bg, align: 'left', bold: true, color: COLOR_AZUL_CORP })
    estilizarCeldaResumen(r.getCell(3), { bg, numFmt: '#,##0' })
    estilizarCeldaResumen(r.getCell(4), { bg, numFmt: '#,##0' })
    estilizarCeldaResumen(r.getCell(5), { bg, bold: true, numFmt: '#,##0' })
    estilizarCeldaResumen(r.getCell(6), { bg, numFmt: '0.0%' })
    curRow++
  })

  const endZonaRow = curRow - 1
  const rZonaTotal = wsConteo.getRow(curRow)
  rZonaTotal.height = 25
  rZonaTotal.getCell(1).value = ''
  rZonaTotal.getCell(2).value = 'TOTAL POR ZONA'
  rZonaTotal.getCell(3).value = { formula: `SUM(C${startZonaRow}:C${endZonaRow})`, result: datos.totalOriginal }
  rZonaTotal.getCell(4).value = { formula: `SUM(D${startZonaRow}:D${endZonaRow})`, result: datos.totalAmpliacion }
  rZonaTotal.getCell(5).value = { formula: `SUM(E${startZonaRow}:E${endZonaRow})`, result: datos.totalGeneral }
  rZonaTotal.getCell(6).value = { formula: `SUM(F${startZonaRow}:F${endZonaRow})`, result: datos.totalGeneral > 0 ? 1 : 0 }

  estilizarCeldaResumen(rZonaTotal.getCell(1), { bg: COLOR_AZUL_TOTAL, bold: true, borderColor: COLOR_BORDE_AZUL })
  estilizarCeldaResumen(rZonaTotal.getCell(2), { bg: COLOR_AZUL_TOTAL, align: 'left', bold: true, color: COLOR_AZUL_CORP, borderColor: COLOR_BORDE_AZUL })
  estilizarCeldaResumen(rZonaTotal.getCell(3), { bg: COLOR_AZUL_TOTAL, bold: true, color: COLOR_AZUL_CORP, numFmt: '#,##0', borderColor: COLOR_BORDE_AZUL })
  estilizarCeldaResumen(rZonaTotal.getCell(4), { bg: COLOR_AZUL_TOTAL, bold: true, color: COLOR_AZUL_CORP, numFmt: '#,##0', borderColor: COLOR_BORDE_AZUL })
  estilizarCeldaResumen(rZonaTotal.getCell(5), { bg: COLOR_AZUL_TOTAL, bold: true, color: COLOR_AZUL_CORP, numFmt: '#,##0', borderColor: COLOR_BORDE_AZUL })
  estilizarCeldaResumen(rZonaTotal.getCell(6), { bg: COLOR_AZUL_TOTAL, bold: true, color: COLOR_AZUL_CORP, numFmt: '0.0%', borderColor: COLOR_BORDE_AZUL })
  curRow++

  wsConteo.getRow(curRow).height = 14
  curRow++

  // ══════════════════════════════════════════════════════════════════════════
  // BLOQUE 3: CONTEO POR REVISOR (FÓRMULAS COUNTIF + SUM)
  // ══════════════════════════════════════════════════════════════════════════
  wsConteo.mergeCells(`A${curRow}:F${curRow}`)
  const b3Title = wsConteo.getCell(`A${curRow}`)
  b3Title.value = '3. CONTEO DE DESCARTES POR REVISOR'
  b3Title.font = { name: 'Inter', size: 11, bold: true, color: { argb: COLOR_AZUL_CORP } }
  b3Title.alignment = { vertical: 'middle', horizontal: 'left' }
  wsConteo.getRow(curRow).height = 24
  curRow++

  const b3Headers = ['#', 'REVISOR', 'AMAZONAS ORIGINAL', 'AMAZONAS AMPLIACIÓN', 'TOTAL DESCARTES', '% DEL TOTAL']
  const rB3Head = wsConteo.getRow(curRow)
  rB3Head.height = 26
  b3Headers.forEach((h, idx) => {
    const c = rB3Head.getCell(idx + 1)
    c.value = h
    estilizarCeldaResumen(c, { bg: COLOR_AZUL_CORP, color: COLOR_BLANCO, bold: true, borderColor: COLOR_AZUL_CORP })
  })
  curRow++

  const startRevRow = curRow
  const revRender = datos.resumenRevisores.length > 0
    ? datos.resumenRevisores
    : [{ revisor: 'Sin Revisor', original: 0, ampliacion: 0, total: 0 }]
  const totalRevRow = startRevRow + revRender.length

  revRender.forEach((rev, idx) => {
    const r = wsConteo.getRow(curRow)
    r.height = 22
    const bg = idx % 2 === 1 ? COLOR_ZEBRA : COLOR_BLANCO

    r.getCell(1).value = idx + 1
    r.getCell(2).value = rev.revisor
    r.getCell(3).value = {
      formula: `COUNTIF('Amazonas Original'!$I$2:$I$${lastOrig},B${curRow})`,
      result: rev.original
    }
    r.getCell(4).value = {
      formula: `COUNTIF('Amazonas Ampliacion'!$I$2:$I$${lastAmp},B${curRow})`,
      result: rev.ampliacion
    }
    r.getCell(5).value = {
      formula: `SUM(C${curRow}:D${curRow})`,
      result: rev.total
    }
    r.getCell(6).value = {
      formula: `IFERROR(E${curRow}/$E$${totalRevRow},0)`,
      result: datos.totalGeneral > 0 ? rev.total / datos.totalGeneral : 0
    }

    estilizarCeldaResumen(r.getCell(1), { bg })
    estilizarCeldaResumen(r.getCell(2), { bg, align: 'left', bold: true, color: COLOR_TEXTO })
    estilizarCeldaResumen(r.getCell(3), { bg, numFmt: '#,##0' })
    estilizarCeldaResumen(r.getCell(4), { bg, numFmt: '#,##0' })
    estilizarCeldaResumen(r.getCell(5), { bg, bold: true, numFmt: '#,##0' })
    estilizarCeldaResumen(r.getCell(6), { bg, numFmt: '0.0%' })
    curRow++
  })

  const endRevRow = curRow - 1
  const rRevTotal = wsConteo.getRow(curRow)
  rRevTotal.height = 25
  rRevTotal.getCell(1).value = ''
  rRevTotal.getCell(2).value = 'TOTAL POR REVISOR'
  rRevTotal.getCell(3).value = { formula: `SUM(C${startRevRow}:C${endRevRow})`, result: datos.totalOriginal }
  rRevTotal.getCell(4).value = { formula: `SUM(D${startRevRow}:D${endRevRow})`, result: datos.totalAmpliacion }
  rRevTotal.getCell(5).value = { formula: `SUM(E${startRevRow}:E${endRevRow})`, result: datos.totalGeneral }
  rRevTotal.getCell(6).value = { formula: `SUM(F${startRevRow}:F${endRevRow})`, result: datos.totalGeneral > 0 ? 1 : 0 }

  estilizarCeldaResumen(rRevTotal.getCell(1), { bg: COLOR_AZUL_TOTAL, bold: true, borderColor: COLOR_BORDE_AZUL })
  estilizarCeldaResumen(rRevTotal.getCell(2), { bg: COLOR_AZUL_TOTAL, align: 'left', bold: true, color: COLOR_AZUL_CORP, borderColor: COLOR_BORDE_AZUL })
  estilizarCeldaResumen(rRevTotal.getCell(3), { bg: COLOR_AZUL_TOTAL, bold: true, color: COLOR_AZUL_CORP, numFmt: '#,##0', borderColor: COLOR_BORDE_AZUL })
  estilizarCeldaResumen(rRevTotal.getCell(4), { bg: COLOR_AZUL_TOTAL, bold: true, color: COLOR_AZUL_CORP, numFmt: '#,##0', borderColor: COLOR_BORDE_AZUL })
  estilizarCeldaResumen(rRevTotal.getCell(5), { bg: COLOR_AZUL_TOTAL, bold: true, color: COLOR_AZUL_CORP, numFmt: '#,##0', borderColor: COLOR_BORDE_AZUL })
  estilizarCeldaResumen(rRevTotal.getCell(6), { bg: COLOR_AZUL_TOTAL, bold: true, color: COLOR_AZUL_CORP, numFmt: '0.0%', borderColor: COLOR_BORDE_AZUL })
  curRow++

  wsConteo.getRow(curRow).height = 14
  curRow++

  // ══════════════════════════════════════════════════════════════════════════
  // BLOQUE 4: DETALLE DE DESCARTES POR SITIO PARA LIQUIDACIÓN (FÓRMULAS COUNTIF)
  // ══════════════════════════════════════════════════════════════════════════
  wsConteo.mergeCells(`A${curRow}:H${curRow}`)
  const b4Title = wsConteo.getCell(`A${curRow}`)
  b4Title.value = '4. CONTEO DETALLADO POR SITIO PARA LIQUIDACIÓN'
  b4Title.font = { name: 'Inter', size: 11, bold: true, color: { argb: COLOR_AZUL_CORP } }
  b4Title.alignment = { vertical: 'middle', horizontal: 'left' }
  wsConteo.getRow(curRow).height = 24
  curRow++

  const b4Headers = ['#', 'CÓDIGO DE SITIO', 'PROVINCIA', 'DISTRITO', 'LOCALIDAD', 'ZONA', 'ÁMBITO', 'CANT. DESCARTES']
  const rB4Head = wsConteo.getRow(curRow)
  rB4Head.height = 26
  b4Headers.forEach((h, idx) => {
    const c = rB4Head.getCell(idx + 1)
    c.value = h
    estilizarCeldaResumen(c, { bg: COLOR_AZUL_CORP, color: COLOR_BLANCO, bold: true, borderColor: COLOR_AZUL_CORP })
  })
  curRow++

  const sitiosRender = datos.resumenSitios.length > 0
    ? datos.resumenSitios
    : [{ id_sitio: '—', provincia: '—', distrito: '—', localidad: '—', zona: '—', ambito: '—', esAmpliacion: false, cantidad: 0 }]

  const startSitiosActual = curRow
  sitiosRender.forEach((s, idx) => {
    const r = wsConteo.getRow(curRow)
    r.height = 21
    const bg = idx % 2 === 1 ? COLOR_ZEBRA : COLOR_BLANCO

    r.getCell(1).value = idx + 1
    r.getCell(2).value = s.id_sitio
    r.getCell(3).value = s.provincia
    r.getCell(4).value = s.distrito
    r.getCell(5).value = s.localidad
    r.getCell(6).value = s.zona
    r.getCell(7).value = s.ambito
    r.getCell(8).value = s.esAmpliacion
      ? {
          formula: `COUNTIF('Amazonas Ampliacion'!$B$2:$B$${lastAmp},B${curRow})`,
          result: s.cantidad
        }
      : {
          formula: `COUNTIF('Amazonas Original'!$B$2:$B$${lastOrig},B${curRow})`,
          result: s.cantidad
        }

    estilizarCeldaResumen(r.getCell(1), { bg })
    estilizarCeldaResumen(r.getCell(2), { bg, bold: true, color: COLOR_AZUL_CORP })
    estilizarCeldaResumen(r.getCell(3), { bg, align: 'left' })
    estilizarCeldaResumen(r.getCell(4), { bg, align: 'left' })
    estilizarCeldaResumen(r.getCell(5), { bg, align: 'left' })
    estilizarCeldaResumen(r.getCell(6), { bg })
    estilizarCeldaResumen(r.getCell(7), { bg, color: COLOR_TEXTO_SEC })
    estilizarCeldaResumen(r.getCell(8), { bg, bold: true, color: COLOR_AZUL_CORP, numFmt: '#,##0' })
    curRow++
  })

  const endSitiosActual = curRow - 1
  const rSitiosTotal = wsConteo.getRow(curRow)
  rSitiosTotal.height = 25
  rSitiosTotal.getCell(1).value = ''
  rSitiosTotal.getCell(2).value = 'TOTAL GENERAL POR SITIOS'
  rSitiosTotal.getCell(3).value = ''
  rSitiosTotal.getCell(4).value = ''
  rSitiosTotal.getCell(5).value = ''
  rSitiosTotal.getCell(6).value = ''
  rSitiosTotal.getCell(7).value = `${datos.totalSitiosConDescartes} sitios`
  rSitiosTotal.getCell(8).value = {
    formula: `SUM(H${startSitiosActual}:H${endSitiosActual})`,
    result: datos.totalGeneral
  }

  for (let col = 1; col <= 8; col++) {
    estilizarCeldaResumen(rSitiosTotal.getCell(col), {
      bg: COLOR_AZUL_TOTAL,
      bold: true,
      color: COLOR_AZUL_CORP,
      align: col === 2 ? 'left' : 'center',
      numFmt: col === 8 ? '#,##0' : null,
      borderColor: COLOR_BORDE_AZUL
    })
  }

  return { wb, datos }
}

/**
 * Genera y descarga en el navegador el archivo Excel (.xlsx) del Informe de Descartes para Liquidación.
 */
export async function exportarExcelDescartesLiquidacion(datosPreCargados = null) {
  const { wb, datos } = await generarWorkbookDescartesLiquidacion(datosPreCargados)
  const buffer = await wb.xlsx.writeBuffer()
  const blob = new Blob([buffer], {
    type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
  })

  const hoyPeru = formatearFechaSubsanacionPeru(new Date().toISOString())
  const filename = `Informe_Descartes_Liquidacion_COVEPA_${hoyPeru}.xlsx`

  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = filename
  document.body.appendChild(a)
  a.click()
  document.body.removeChild(a)
  URL.revokeObjectURL(url)

  return { filename, totalGeneral: datos.totalGeneral }
}
