import { supabase } from '../lib/supabase'
import {
  sincronizarAuditoriaObservacion,
  sincronizarComentarioObservacion,
  sincronizarJustificacionDemora,
  sincronizarTiemposEjecucion,
  enviarTiemposYDemoras,
  normalizarEstadoOficial,
  resolverNombreAuditor,
  sincronizarEstadoConControlFotos,
  fetchHistorialObservacion,
  fetchUltimoCambioObservacion,
  registrarHistorialEstado,
  esRevisorGilat
} from './auditoriaSyncService'
import { asegurarProgramacionSitio } from './programacionService'
import { ASIGNACIONES_BASE } from './sitiosService'
import { getPeruDateStr, getPeruISOString } from '../utils/helpers'
import { TECNICO_POR_ID_PERSONAL, normalizarEstadoObservacion } from '../shared/reportesCore'

export {
  sincronizarAuditoriaObservacion,
  sincronizarComentarioObservacion,
  sincronizarJustificacionDemora,
  sincronizarTiemposEjecucion,
  enviarTiemposYDemoras,
  normalizarEstadoOficial,
  resolverNombreAuditor,
  sincronizarEstadoConControlFotos,
  fetchHistorialObservacion,
  fetchUltimoCambioObservacion,
  registrarHistorialEstado,
  esRevisorGilat
}

const PAGE_SIZE_MAX = 1000

// Helper para construir la expresión de búsqueda flexible
// Soporta singular/plural, normalización de acentos, búsqueda multicampo y resolución por localidad/sitio/técnico
function buildSearchOr(search, searchSitios = null, searchTecnicos = null) {
  if (!search) {
    if (Array.isArray(searchSitios) && searchSitios.length > 0) {
      const validSites = searchSitios.slice(0, 40)
      return validSites.length === 1 ? `id_sitio.eq.${validSites[0]}` : `id_sitio.in.(${validSites.join(',')})`
    }
    return null
  }
  const clean = search.trim()
  if (!clean) return null

  // Normalizar acentos sobre la frase completa (sin partir palabras cortas en OR global para evitar falsos positivos como "San" -> "subsanación")
  const cleanSinTildes = clean.normalize('NFD').replace(/[\u0300-\u036f]/g, '')
  const terms = new Set([clean, cleanSinTildes])

  const isSingleWord = !/\s/.test(clean)
  if (isSingleWord) {
    if (clean.endsWith('es') && clean.length > 4) {
      terms.add(clean.slice(0, -2))
    } else if (clean.endsWith('s') && clean.length > 3) {
      terms.add(clean.slice(0, -1))
    }
  }

  const columns = ['id_obs', 'id_sitio', 'detalle', 'subsistema', 'protocolo', 'item', 'sub_item', 'justificacion_demora', 'revisor', 'comentario_covepa']
  const parts = []
  for (const t of terms) {
    const sanitized = t.replace(/[,()]/g, '').trim()
    if (!sanitized) continue
    for (const col of columns) {
      parts.push(`${col}.ilike.%${sanitized}%`)
    }
  }

  // Sitios coincidentes por nombre de localidad o nodo (usar .eq. individual en PostgREST .or())
  if (Array.isArray(searchSitios) && searchSitios.length > 0) {
    const validSites = searchSitios.slice(0, 40)
    for (const s of validSites) {
      parts.push(`id_sitio.eq.${s}`)
    }
  }

  // Técnicos ejecutores coincidentes por nombre (UUIDs en tecnico_ejecutor)
  if (cleanSinTildes.length >= 2) {
    const needle = cleanSinTildes.toLowerCase()
    const matchedTechIds = new Set(Array.isArray(searchTecnicos) ? searchTecnicos : [])
    for (const [uuid, nombre] of Object.entries(TECNICO_POR_ID_PERSONAL || {})) {
      const nomNorm = String(nombre || '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase()
      if (nomNorm.includes(needle)) matchedTechIds.add(uuid)
    }
    for (const tid of Array.from(matchedTechIds).slice(0, 25)) {
      const cleanTid = String(tid).replace(/[,()]/g, '').trim()
      if (cleanTid) parts.push(`tecnico_ejecutor.eq.${cleanTid}`)
    }
  }

  return parts.length > 0 ? parts.join(',') : null
}

const VALIDADO_OR_EXPR = 'estado_covepa.eq.Validado,estado_covepa.eq.Enviado,and(fecha_subsanacion.not.is.null,estado_covepa.neq.Pendiente,estado_covepa.neq.Descartado,estado_covepa.neq.Crítico,estado_covepa.neq.Critico,estado_covepa.neq.En Revision,estado_covepa.neq.En Revisión,estado_covepa.neq.Solicitando Revision,estado_covepa.neq.Solicitando Revisión,estado_covepa.neq.Rechazado,estado_covepa.neq.Documentación,estado_covepa.neq.Documentacion,estado_covepa.neq.Pre-validado,estado_covepa.neq.Pre-Validado,estado_covepa.neq.Prevalidado)'

// Aplica los filtros activos a una consulta de Supabase (exclusivo para COVEPA)
function applyQueryFilters(query, {
  search = '',
  protocolo = '',
  estadoCovepa = '',
  idSitio = '',
  idSitios = null,
  searchSitios = null,
  searchTecnicos = null,
  filtroDemora = '',
  proyecto = 'todos'
} = {}) {
  const searchOr = buildSearchOr(search, searchSitios, searchTecnicos)
  if (searchOr) query = query.or(searchOr)
  if (protocolo) {
    const pNorm = protocolo.trim().toUpperCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '')
    if (pNorm === 'OBRA CIVIL' || pNorm === 'OBRAS CIVILES') {
      query = query.in('protocolo', ['OBRA CIVIL', 'OBRAS CIVILES', 'Obra Civil', 'Obras Civiles'])
    } else if (pNorm === 'SEGURIDAD FISICA') {
      query = query.in('protocolo', ['Seguridad Fisica', 'SEGURIDAD FÍSICA', 'seguridad Fisica', 'Seguridad Física', 'SEGURIDAD FISICA'])
    } else if (pNorm === 'CLIMATIZACION') {
      query = query.in('protocolo', ['Climatización', 'Climatizacion', 'CLIMATIZACIÓN', 'CLIMATIZACION'])
    } else if (pNorm === 'ENERGIA') {
      query = query.in('protocolo', ['Energia', 'Energía', 'ENERGIA', 'ENERGÍA'])
    } else {
      query = query.eq('protocolo', protocolo)
    }
  }
  if (estadoCovepa) {
    const st = estadoCovepa.trim()
    if (st === 'Pendiente') {
      query = query.or('estado_covepa.eq.Pendiente,estado_covepa.is.null')
    } else if (st === 'Solicitando Revisión' || st === 'Solicitando Revision') {
      query = query.in('estado_covepa', ['Solicitando Revisión', 'Solicitando Revision'])
    } else if (st === 'En Revisión' || st === 'En Revision') {
      query = query.in('estado_covepa', ['En Revisión', 'En Revision'])
    } else if (st === 'Documentación' || st === 'Documentacion') {
      query = query.in('estado_covepa', ['Documentación', 'Documentacion'])
    } else if (st === 'Pre-validado' || st === 'Pre-Validado' || st === 'Prevalidado') {
      query = query.in('estado_covepa', ['Pre-validado', 'Pre-Validado', 'Prevalidado'])
    } else if (st === 'Validado') {
      query = query.or(VALIDADO_OR_EXPR)
    } else if (st === 'Crítico' || st === 'Critico') {
      query = query.in('estado_covepa', ['Crítico', 'Critico'])
    } else {
      query = query.eq('estado_covepa', st)
    }
  }
  if (idSitio)        query = query.eq('id_sitio', idSitio)
  if (Array.isArray(idSitios)) {
    // Filtro por cuadrilla: si la cuadrilla no tiene sitios asignados, no debe devolver todo el universo
    query = idSitios.length > 0
      ? query.in('id_sitio', idSitios)
      : query.eq('id_sitio', '__SIN_SITIOS__')
  }
  if (filtroDemora === 'CON_DEMORA') {
    query = query.not('justificacion_demora', 'is', null).neq('justificacion_demora', '')
  } else if (filtroDemora === 'SIN_DEMORA') {
    query = query.or('justificacion_demora.is.null,justificacion_demora.eq.')
  }
  if (proyecto === 'ampliacion') {
    query = query.like('id_sitio', 'AMEX%')
  } else if (proyecto === 'original') {
    query = query.not('id_sitio', 'like', 'AMEX%')
  }
  return query
}

// Helper para traer todos los registros de una consulta en bloques de 1,000 en paralelo
async function fetchAllRowsInBatches(tableName, selectColumns, filters = {}) {
  const countQuery = applyQueryFilters(
    supabase.from(tableName).select('*', { count: 'exact', head: true }),
    filters
  )
  const { count, error: countErr } = await countQuery
  if (countErr) throw new Error(countErr.message)

  const total = count || 0
  if (total === 0) return []

  const numBatches = Math.ceil(total / PAGE_SIZE_MAX)
  const promises = []

  for (let i = 0; i < numBatches; i++) {
    const from = i * PAGE_SIZE_MAX
    const to = Math.min((i + 1) * PAGE_SIZE_MAX - 1, total - 1)
    let q = supabase.from(tableName).select(selectColumns)
    q = applyQueryFilters(q, filters)
    q = q
      .order('id_sitio', { ascending: true })
      .order('id_obs', { ascending: true })
      .range(from, to)
    promises.push(q)
  }

  const results = await Promise.all(promises)
  const allRows = []
  for (const res of results) {
    if (res.error) throw new Error(res.error.message)
    if (res.data) allRows.push(...res.data)
  }
  return allRows
}

// ────────────────────────────────────────────────────────────
// 1. Obtiene observaciones con filtros aplicados y paginación
// ────────────────────────────────────────────────────────────
export async function fetchObservaciones({ 
  search = '', 
  protocolo = '', 
  estadoCovepa = '', 
  idSitio = '',
  idSitios = null,
  searchSitios = null,
  searchTecnicos = null,
  filtroDemora = '',
  proyecto = 'todos',
  page = 1,
  pageSize = 20,
  sortBy = 'id_obs',
  sortOrder = 'asc'
} = {}) {
  let query = supabase
    .from('observaciones')
    .select('id_obs,hito,id_sitio,protocolo,subsistema,detalle,item,sub_item,estado_gilat,estado_covepa,estado_pronatel,ultimo_comentario_pronatel,comentario_covepa,fecha_subsanacion,revisor,justificacion_demora,fecha_registro_demora,tiempo_ejecucion_real,tiempo_ejecucion_demora,tecnico_ejecutor', { count: 'exact' })

  query = applyQueryFilters(query, { search, protocolo, estadoCovepa, idSitio, idSitios, searchSitios, searchTecnicos, filtroDemora, proyecto })

  const from = (page - 1) * pageSize
  const to = from + pageSize - 1

  const isAsc = sortOrder === 'asc'
  const validDbCols = {
    codigo: 'id_obs',
    id_obs: 'id_obs',
    tecnico: 'tecnico_ejecutor',
    tecnico_ejecutor: 'tecnico_ejecutor',
    sitio: 'id_sitio',
    id_sitio: 'id_sitio',
    estado: 'estado_covepa',
    estado_covepa: 'estado_covepa',
    fecha: 'fecha_subsanacion',
    fecha_subsanacion: 'fecha_subsanacion',
    revisor: 'revisor',
    demora: 'justificacion_demora',
    justificacion_demora: 'justificacion_demora',
    fecha_demora: 'fecha_registro_demora',
    fecha_registro_demora: 'fecha_registro_demora'
  }

  const dbCol = validDbCols[sortBy] || 'id_obs'
  query = query.order(dbCol, { ascending: isAsc, nullsFirst: false })
  if (dbCol !== 'id_obs') {
    query = query.order('id_obs', { ascending: true })
  }
  query = query.range(from, to)

  let { data, count, error } = await query
  if (error && (error.code === 'PGRST204' || error.message?.includes('tiempo_ejecucion') || error.message?.includes('tecnico_ejecutor') || error.message?.includes('ultimo_comentario_pronatel'))) {
    // Fallback sin columnas nuevas si aún no se ejecutó la migración SQL
    let fallbackQuery = supabase
      .from('observaciones')
      .select('id_obs,hito,id_sitio,protocolo,subsistema,detalle,item,sub_item,estado_gilat,estado_covepa,estado_pronatel,comentario_covepa,fecha_subsanacion,revisor,justificacion_demora', { count: 'exact' })
    fallbackQuery = applyQueryFilters(fallbackQuery, { search, protocolo, estadoCovepa, idSitio, idSitios, searchSitios, searchTecnicos, filtroDemora, proyecto })
    fallbackQuery = fallbackQuery.order(dbCol, { ascending: isAsc, nullsFirst: false })
    if (dbCol !== 'id_obs') {
      fallbackQuery = fallbackQuery.order('id_obs', { ascending: true })
    }
    const res = await fallbackQuery.range(from, to)
    data = res.data
    count = res.count
    error = res.error
  }
  if (error) throw new Error(error.message)
  return { data: data || [], count: count || 0 }
}

// ────────────────────────────────────────────────────────────
// 2. Obtiene los KPIs globales de COVEPA (Medidores / Indicadores)
// Siempre calcula los totales del ámbito seleccionado ('todos' | 'original' | 'ampliacion')
// Utiliza head: true en paralelo con caché TTL inteligente en memoria
// ────────────────────────────────────────────────────────────
const _cachedKpis = new Map()
const KPIS_CACHE_TTL_MS = 45 * 1000 // 45 segundos de caché

export function invalidateObservacionesKPIsCache() {
  _cachedKpis.clear()
}

export async function fetchObservacionesKPIs(proyecto = 'todos', forceRefresh = false) {
  const now = Date.now()
  const cached = _cachedKpis.get(proyecto)
  if (!forceRefresh && cached && (now - cached.timestamp < KPIS_CACHE_TTL_MS)) {
    return cached.data
  }

  try {
    // Helper para aplicar filtro de proyecto a consultas head
    const applyProj = (q) => {
      if (proyecto === 'ampliacion') return q.like('id_sitio', 'AMEX%')
      if (proyecto === 'original') return q.not('id_sitio', 'like', 'AMEX%')
      return q
    }

    // Consultas HEAD paralelas (exactas, sin descarga de filas y sin 404 de RPC)
    const [qTotal, qPend, qSol, qRev, qDoc, qPreVal, qValidadas, qCrit, qRech, qDesc] = await Promise.all([
      applyProj(supabase.from('observaciones').select('*', { count: 'exact', head: true })),
      applyProj(supabase.from('observaciones').select('*', { count: 'exact', head: true }).or('estado_covepa.eq.Pendiente,estado_covepa.is.null')),
      applyProj(supabase.from('observaciones').select('*', { count: 'exact', head: true }).in('estado_covepa', ['Solicitando Revisión', 'Solicitando Revision'])),
      applyProj(supabase.from('observaciones').select('*', { count: 'exact', head: true }).in('estado_covepa', ['En Revisión', 'En Revision'])),
      applyProj(supabase.from('observaciones').select('*', { count: 'exact', head: true }).in('estado_covepa', ['Documentación', 'Documentacion'])),
      applyProj(supabase.from('observaciones').select('*', { count: 'exact', head: true }).in('estado_covepa', ['Pre-validado', 'Pre-Validado', 'Prevalidado'])),
      applyProj(supabase.from('observaciones').select('*', { count: 'exact', head: true }).or('estado_covepa.eq.Validado,estado_covepa.eq.Enviado,and(fecha_subsanacion.not.is.null,estado_covepa.neq.Pendiente,estado_covepa.neq.Descartado,estado_covepa.neq.Crítico,estado_covepa.neq.Critico,estado_covepa.neq.En Revision,estado_covepa.neq.En Revisión,estado_covepa.neq.Solicitando Revision,estado_covepa.neq.Solicitando Revisión,estado_covepa.neq.Rechazado,estado_covepa.neq.Documentación,estado_covepa.neq.Documentacion,estado_covepa.neq.Pre-validado,estado_covepa.neq.Pre-Validado,estado_covepa.neq.Prevalidado)')),
      applyProj(supabase.from('observaciones').select('*', { count: 'exact', head: true }).in('estado_covepa', ['Crítico', 'Critico'])),
      applyProj(supabase.from('observaciones').select('*', { count: 'exact', head: true }).eq('estado_covepa', 'Rechazado')),
      applyProj(supabase.from('observaciones').select('*', { count: 'exact', head: true }).eq('estado_covepa', 'Descartado')),
    ])

    const result = {
      total: qTotal.count ?? 0,
      pendientes: qPend.count ?? 0,
      solicitando: qSol.count ?? 0,
      enRevision: qRev.count ?? 0,
      documentacion: qDoc.count ?? 0,
      prevalidadas: qPreVal.count ?? 0,
      validadas: qValidadas.count ?? 0,
      criticas: qCrit.count ?? 0,
      rechazadas: qRech.count ?? 0,
      descartadas: qDesc.count ?? 0,
    }

    _cachedKpis.set(proyecto, { data: result, timestamp: now })
    return result
  } catch (err) {
    console.error('Error al calcular KPIs globales:', err)
    return { total: 0, pendientes: 0, solicitando: 0, enRevision: 0, documentacion: 0, prevalidadas: 0, validadas: 0, criticas: 0, rechazadas: 0, descartadas: 0 }
  }
}

// Caché en memoria para opciones de filtros
let _cachedFiltros = null
let _cachedFiltrosAt = 0
const FILTROS_CACHE_TTL_MS = 15 * 60 * 1000 // 15 minutos de caché

export function invalidateFiltrosCache() {
  _cachedFiltros = null
  _cachedFiltrosAt = 0
}

// ────────────────────────────────────────────────────────────
// 3. Obtiene los valores únicos para los filtros de la toolbar
// Optimizado: Utiliza el catálogo oficial en memoria para 0 descargas de filas masivas
// ────────────────────────────────────────────────────────────
export async function fetchFiltrosObservaciones(forceRefresh = false) {
  const now = Date.now()
  if (!forceRefresh && _cachedFiltros && (now - _cachedFiltrosAt < FILTROS_CACHE_TTL_MS)) {
    return _cachedFiltros
  }

  try {
    const baseSites = (ASIGNACIONES_BASE || []).map(s => s.id_site).filter(Boolean)
    const uniqueSitios = [...new Set(baseSites)].sort()

    const protocolosOficiales = [
      'Cableado Estructurado',
      'CAMARAS Y SENSORES',
      'Climatización',
      'COBERTURA',
      'Energia',
      'Enlace Microondas',
      'HOTSPOT',
      'IAO',
      'Networking',
      'OBRA CIVIL',
      'Seguridad Física',
      'SHELTER',
      'SPAT'
    ]

    const estadosOficiales = [
      'Pendiente',
      'Solicitando Revisión',
      'En Revisión',
      'Documentación',
      'Pre-validado',
      'Validado',
      'Crítico',
      'Rechazado',
      'Descartado'
    ]

    const result = {
      protocolos: protocolosOficiales,
      estadosCovepa: estadosOficiales,
      sitios: uniqueSitios
    }
    _cachedFiltros = result
    _cachedFiltrosAt = now
    return result
  } catch (err) {
    console.error('Error al cargar filtros:', err)
    return _cachedFiltros || { protocolos: [], estadosCovepa: [], sitios: [] }
  }
}

// ────────────────────────────────────────────────────────────
// 4. Actualiza y sincroniza los campos de auditoría COVEPA
// (Conectado con el puente de auditoría para la app de fotos de campo)
// ────────────────────────────────────────────────────────────
export async function updateObservacionCovepa(idObs, { estado_covepa, fecha_subsanacion, comentario_covepa, revisor, validado_por, tecnico_ejecutor, id_sitio, idSitio } = {}, maybeSitio = null) {
  const rev = revisor !== undefined ? revisor : validado_por
  const siteId = idSitio || id_sitio || maybeSitio

  // Si se actualiza el estado de la observación, delegar al puente oficial de auditoría
  if (estado_covepa !== undefined) {
    invalidateObservacionesKPIsCache()
    const res = await sincronizarAuditoriaObservacion(idObs, {
      nuevoEstado: estado_covepa,
      revisor: rev,
      comentarioTexto: comentario_covepa,
      fechaSubsanacion: fecha_subsanacion,
      tecnicoDesignado: tecnico_ejecutor,
      idSitio: siteId
    })
    return res.data
  }

  // Si sólo se actualiza el comentario sin alterar estado ni otros campos
  if (comentario_covepa !== undefined && estado_covepa === undefined && fecha_subsanacion === undefined && rev === undefined && tecnico_ejecutor === undefined) {
    const res = await sincronizarComentarioObservacion(idObs, comentario_covepa, siteId)
    return res.data
  }

  const payload = {}
  if (fecha_subsanacion !== undefined) payload.fecha_subsanacion = fecha_subsanacion || null
  if (comentario_covepa !== undefined) payload.comentario_covepa = comentario_covepa
  if (rev !== undefined) {
    payload.revisor = (rev && esRevisorGilat(rev)) ? String(rev).trim() : null
  }
  if (tecnico_ejecutor !== undefined) {
    payload.tecnico_ejecutor = tecnico_ejecutor ? String(tecnico_ejecutor).trim() : null
  }

  let query = supabase
    .from('observaciones')
    .update(payload)
    .eq('id_obs', idObs)

  if (siteId) {
    query = query.eq('id_sitio', siteId)
  }

  const { data, error } = await query
    .select('id_obs, id_sitio, estado_covepa, fecha_subsanacion, revisor, comentario_covepa, tecnico_ejecutor')
    .single()

  if (error) {
    // Si la columna revisor o tecnico_ejecutor aún no fue creada en Supabase (error PGRST204 o 42703), reintentar
    if ((error.code === 'PGRST204' || error.code === '42703') && (payload.revisor !== undefined || payload.tecnico_ejecutor !== undefined)) {
      if (payload.revisor !== undefined) {
        delete payload.revisor
        if (rev !== undefined) payload.validado_por = rev || null
      }
      if (payload.tecnico_ejecutor !== undefined) {
        delete payload.tecnico_ejecutor
      }
      let retryQuery = supabase.from('observaciones').update(payload).eq('id_obs', idObs)
      if (siteId) retryQuery = retryQuery.eq('id_sitio', siteId)
      const retryVal = await retryQuery.select('id_obs, id_sitio, estado_covepa, fecha_subsanacion, comentario_covepa').single()
      if (!retryVal.error) return retryVal.data

      // Si tampoco existe validado_por, guardar sin ese campo
      delete payload.validado_por
      let retryClean = supabase.from('observaciones').update(payload).eq('id_obs', idObs)
      if (siteId) retryClean = retryClean.eq('id_sitio', siteId)
      const retry = await retryClean.select('id_obs, id_sitio, estado_covepa, fecha_subsanacion, comentario_covepa').single()
      if (retry.error) throw new Error(retry.error.message)
      return retry.data
    }
    throw new Error(error.message)
  }
  invalidateObservacionesKPIsCache()
  return data
}


// ────────────────────────────────────────────────────────────
// 5. Exporta a CSV todas las observaciones del filtro actual
// ────────────────────────────────────────────────────────────
export async function exportObservacionesCSV(filters = {}) {
  const selectCols = 'id_obs,hito,id_sitio,protocolo,subsistema,detalle,item,sub_item,comentario_inicial,comentario_complementario,comentario_final,acuerdo_subsanacion,estado_gilat,estado_covepa,estado_pronatel,comentario_pronatel,ultimo_comentario_pronatel,comentario_covepa,fecha_subsanacion,revisor,justificacion_demora,tiempo_ejecucion_real,tiempo_ejecucion_demora,tecnico_ejecutor'
  try {
    const allRows = await fetchAllRowsInBatches('observaciones', selectCols, filters)
    return allRows.sort((a, b) => (a.id_obs || '').localeCompare(b.id_obs || ''))
  } catch (err) {
    if (err.message?.includes('ultimo_comentario_pronatel')) {
      const fallbackCols = 'id_obs,hito,id_sitio,protocolo,subsistema,detalle,item,sub_item,comentario_inicial,comentario_complementario,comentario_final,acuerdo_subsanacion,estado_gilat,estado_covepa,estado_pronatel,comentario_pronatel,comentario_covepa,fecha_subsanacion,revisor,justificacion_demora,tiempo_ejecucion_real,tiempo_ejecucion_demora,tecnico_ejecutor'
      const allRows = await fetchAllRowsInBatches('observaciones', fallbackCols, filters)
      return allRows.sort((a, b) => (a.id_obs || '').localeCompare(b.id_obs || ''))
    }
    throw err
  }
}

// ────────────────────────────────────────────────────────────
// 6. VISTA AGRUPADA — Paso 1: Resumen por sitio de COVEPA
// ────────────────────────────────────────────────────────────
export async function fetchResumenPorSitio(filters = {}) {
  const data = await fetchAllRowsInBatches('observaciones', 'id_obs,id_sitio,estado_covepa,fecha_subsanacion', filters)

  const resumen = {}
  const seenKeys = new Set()
  for (const row of data) {
    const siteId = (row.id_sitio || '').trim()
    if (!siteId) continue
    if (row.id_obs) {
      const dedupKey = `${siteId}|${row.id_obs}`
      if (seenKeys.has(dedupKey)) continue
      seenKeys.add(dedupKey)
    }

    if (!resumen[siteId]) {
      resumen[siteId] = {
        total: 0,
        pendientes: 0,
        solicitando: 0,
        enRevision: 0,
        documentacion: 0,
        prevalidadas: 0,
        validadas: 0,
        subsanadas: 0,
        rechazadas: 0,
        criticas: 0,
        descartadas: 0
      }
    }
    const r = resumen[siteId]
    r.total++

    const st = normalizarEstadoObservacion(row.estado_covepa, Boolean(row.fecha_subsanacion))

    if (st === 'Pendiente') {
      r.pendientes++
    } else if (st === 'Solicitando Revisión') {
      r.solicitando++
    } else if (st === 'En Revisión') {
      r.enRevision++
    } else if (st === 'Documentación') {
      r.documentacion++
    } else if (st === 'Pre-validado') {
      r.prevalidadas++
    } else if (st === 'Validado') {
      r.subsanadas++
      r.validadas++
    } else if (st === 'Rechazado') {
      r.rechazadas++
    } else if (st === 'Crítico') {
      r.criticas++
    } else if (st === 'Descartado') {
      r.descartadas++
    } else {
      r.pendientes++
    }
  }

  return resumen
}

// ────────────────────────────────────────────────────────────
// 7. VISTA AGRUPADA — Paso 2: Detalle de un sitio específico
// ────────────────────────────────────────────────────────────
export async function fetchObservacionesPorSitio(idSitio, filters = {}) {
  let query = supabase
    .from('observaciones')
    .select('id_obs,hito,id_sitio,protocolo,subsistema,detalle,item,sub_item,estado_gilat,estado_covepa,estado_pronatel,comentario_covepa,fecha_subsanacion,revisor,justificacion_demora,tiempo_ejecucion_real,tiempo_ejecucion_demora,tecnico_ejecutor')
    .eq('id_sitio', idSitio)

  query = applyQueryFilters(query, filters)
  query = query.order('id_obs')

  let { data, error } = await query
  if (error && (error.code === 'PGRST204' || error.message?.includes('tiempo_ejecucion') || error.message?.includes('tecnico_ejecutor'))) {
    let fallbackQuery = supabase
      .from('observaciones')
      .select('id_obs,hito,id_sitio,protocolo,subsistema,detalle,item,sub_item,estado_gilat,estado_covepa,estado_pronatel,comentario_covepa,fecha_subsanacion,revisor,justificacion_demora')
      .eq('id_sitio', idSitio)
    fallbackQuery = applyQueryFilters(fallbackQuery, filters)
    fallbackQuery = fallbackQuery.order('id_obs')
    const res = await fallbackQuery
    data = res.data
    error = res.error
  }
  if (error) throw new Error(error.message)
  return data || []
}

// ────────────────────────────────────────────────────────────
// 8. TRANSICIÓN MASIVA: Pasar todas las que están 'Solicitando Revisión' a 'En Revisión'
//    Cumple estrictamente la Regla de Auto-Programación:
//    Verifica si existe programación en el día para el sitio; de no existir,
//    genera automáticamente la programación antes de actualizar el estado.
// ────────────────────────────────────────────────────────────
export async function pasarTodasSolicitudesAEnRevision(usuarioInfo = {}) {
  // 1. Consultar todas las observaciones que están solicitando revisión
  const { data: rows, error: fetchErr } = await supabase
    .from('observaciones')
    .select('id_obs, id_sitio, revisor, detalle, subsistema, fecha_subsanacion, estado_covepa')
    .in('estado_covepa', ['Solicitando Revisión', 'Solicitando Revision'])

  if (fetchErr) {
    throw new Error(`Error al consultar observaciones solicitando revisión: ${fetchErr.message}`)
  }

  const hoyPeru = getPeruDateStr(new Date())
  const hoyPeruIso = getPeruISOString()

  // Si no hay observaciones en Solicitando Revisión, retornar count 0 limpiamente
  if (!rows || rows.length === 0) {
    return {
      count: 0,
      items: [],
      codes: [],
      programaciones: []
    }
  }

  // 2. Regla de Auto-Programación:
  // Agrupar por sitio y fecha para verificar si existe programación en esa fecha;
  // de no existir, generar automáticamente la programación con la cuadrilla y técnico oficial.
  const sitiosFechasMap = new Map()

  rows.forEach(r => {
    const siteId = (r.id_sitio || '').trim().toUpperCase()
    if (!siteId) return

    let fechaYmd = hoyPeru
    if (r.fecha_subsanacion) {
      try {
        const parsed = getPeruDateStr(r.fecha_subsanacion)
        if (parsed) fechaYmd = parsed
      } catch {
        fechaYmd = hoyPeru
      }
    }

    const key = `${siteId}|${fechaYmd}`
    if (!sitiosFechasMap.has(key)) {
      sitiosFechasMap.set(key, { idSitio: siteId, fecha: fechaYmd, idObs: r.id_obs })
    }
  })

  // Ejecutar asegurarProgramacionSitio para cada sitio en paralelo
  const progResults = await Promise.all(
    [...sitiosFechasMap.values()].map(item =>
      asegurarProgramacionSitio({
        idSitio: item.idSitio,
        idObs: item.idObs,
        fecha: item.fecha
      }).catch(autoProgErr => {
        console.warn(`[AUTO-PROG-BULK-WARN] Error asegurando programación para ${item.idSitio}:`, autoProgErr)
        return null
      })
    )
  )

  const idObsList = rows.map(r => r.id_obs)
  const auditorNombre = usuarioInfo.nombre && !usuarioInfo.nombre.includes('@')
    ? usuarioInfo.nombre
    : resolverNombreAuditor(usuarioInfo, null, 'Coordinador COVEPA')

  // 3. Actualizar estado a 'En Revisión' (asegurando revisor en null)
  const { error: updateErr } = await supabase
    .from('observaciones')
    .update({
      estado_covepa: 'En Revisión',
      revisor: null
    })
    .in('id_obs', idObsList)

  if (updateErr) {
    throw new Error(`Error al actualizar estado a En Revisión: ${updateErr.message}`)
  }

  // Si alguna observación no tenía fecha_subsanacion, asignarle la fecha actual de Perú
  const obsSinFecha = rows.filter(r => !r.fecha_subsanacion).map(r => r.id_obs)
  if (obsSinFecha.length > 0) {
    await supabase
      .from('observaciones')
      .update({ fecha_subsanacion: hoyPeruIso })
      .in('id_obs', obsSinFecha)
  }

  // 4. Registrar trazabilidad en historial_estados_observaciones (no bloqueante)
  rows.forEach(r => {
    // Registrar el pase a En Revisión por parte del usuario de oficina (con su nombre completo oficial)
    const solicitanteInfo = (r.revisor && !esRevisorGilat(r.revisor)) ? ` (Solicitado por: ${r.revisor})` : ''
    registrarHistorialEstado({
      idObs: r.id_obs,
      idSitio: r.id_sitio,
      estadoAnterior: r.estado_covepa || 'Solicitando Revisión',
      estadoNuevo: 'En Revisión',
      usuarioNombre: auditorNombre,
      usuarioEmail: usuarioInfo.email || null,
      usuarioId: usuarioInfo.id || null,
      comentario: `Pase masivo a En Revisión (con verificación/generación de programación)${solicitanteInfo}`,
      origen: 'web_erp'
    }).catch(err => console.warn('[HISTORIAL-WARN] Error registrando historial masivo:', err))
  })

  // 5. Emitir evento para refrescar vistas de Programación
  if (typeof window !== 'undefined') {
    window.dispatchEvent(new CustomEvent('covepa-programacion-actualizada', {
      detail: { bulk: true, count: idObsList.length, programaciones: progResults }
    }))
  }

  return {
    count: idObsList.length,
    items: rows,
    codes: idObsList,
    programaciones: progResults
  }
}

/**
 * Obtiene las observaciones que pertenecen exactamente al mismo Hito + Protocolo + Ítem + Sub-ítem
 * de la observación indicada (en todos los sitios), excluyendo la propia observación.
 */
export async function fetchObservacionesRelacionadas(obs) {
  const { obtenerClaveAgrupacionProtocolo, perteneceMismaPartida } = await import('../utils/protocolosCatalogo')
  const clave = obtenerClaveAgrupacionProtocolo(obs)
  if (!clave) return { clave: null, data: [] }

  let query = supabase
    .from('observaciones')
    .select('id_obs, id_sitio, hito, protocolo, item, sub_item, estado_covepa, fecha_subsanacion')
    .ilike('hito', clave.hito)
    .in('protocolo', clave.variantesProtocolo)

  if (clave.variantesSubItem.length > 0) {
    query = query.in('sub_item', clave.variantesSubItem)
  } else if (clave.item) {
    query = query.eq('item', clave.item)
  } else {
    return { clave, data: [] }
  }

  const { data, error } = await query
    .order('id_obs', { ascending: true })
    .limit(1000)

  if (error) throw new Error(error.message)

  const relacionadas = (data || [])
    .filter(o =>
      !(o.id_obs === obs.id_obs && o.id_sitio === obs.id_sitio) &&
      perteneceMismaPartida(clave, o)
    )
    .sort((a, b) => {
      const aMismo = a.id_sitio === obs.id_sitio
      const bMismo = b.id_sitio === obs.id_sitio
      if (aMismo !== bMismo) return aMismo ? -1 : 1
      return String(a.id_obs || '').localeCompare(String(b.id_obs || ''), undefined, { numeric: true })
    })

  return { clave, data: relacionadas }
}

/**
 * Obtiene la fila completa de una observación específica para abrir su modal de detalles
 * al hacer clic desde Observaciones Relacionadas.
 */
export async function fetchObservacionDetalleCompleto(idObs, idSitio = null) {
  if (!idObs) throw new Error('Se requiere idObs para consultar la observación.')
  const selectFull = 'id_obs,hito,id_sitio,protocolo,subsistema,detalle,item,sub_item,comentario_inicial,comentario_complementario,comentario_final,acuerdo_subsanacion,estado_gilat,estado_covepa,estado_pronatel,comentario_pronatel,ultimo_comentario_pronatel,comentario_covepa,fecha_subsanacion,revisor,justificacion_demora,fecha_registro_demora,tiempo_ejecucion_real,tiempo_ejecucion_demora,tecnico_ejecutor'
  const selectBase = 'id_obs,hito,id_sitio,protocolo,subsistema,detalle,item,sub_item,comentario_inicial,comentario_complementario,comentario_final,acuerdo_subsanacion,estado_gilat,estado_covepa,estado_pronatel,comentario_pronatel,comentario_covepa,fecha_subsanacion,revisor,justificacion_demora'

  let q = supabase.from('observaciones').select(selectFull).eq('id_obs', idObs)
  if (idSitio) q = q.eq('id_sitio', idSitio)

  let { data, error } = await q.maybeSingle()
  if (error && (error.code === 'PGRST204' || error.message?.includes('tiempo_ejecucion') || error.message?.includes('tecnico_ejecutor') || error.message?.includes('ultimo_comentario_pronatel'))) {
    let qFallback = supabase.from('observaciones').select(selectBase).eq('id_obs', idObs)
    if (idSitio) qFallback = qFallback.eq('id_sitio', idSitio)
    const res = await qFallback.maybeSingle()
    data = res.data
    error = res.error
  }

  if (error) throw new Error(error.message)
  return data
}
