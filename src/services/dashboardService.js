import { supabase } from '../lib/supabase'
import { supabaseExt } from '../lib/supabase'
import { ASIGNACIONES_BASE, getZonaBySiteId, sincronizarAsignacionesDesdeBD } from './sitiosService'
import { fetchPersonal, DEFAULT_CUADRILLAS_CONFIG } from './personalService.js'
import {
  normalizarEstadoObservacion,
  resolveTecnicoAndCuadrilla,
  resolveCuadrillaDeSitio,
  resolverNombreTecnico,
  esAmpliacionObs,
  esEjecutadoPorDennis,
  DENNIS_NOMBRE_COMPLETO,
  DENNIS_PERSONAL_ID
} from '../shared/reportesCore.js'
import { formatPrimerNombrePrimerApellido } from '../utils/helpers.js'

// Cache en memoria de catálogo de sitios para no saturar la BD externa
let cachedSitiosCatalog = null

export function getDiasSemanaActual() {
  const now = new Date()
  let peruStr = ''
  try {
    peruStr = new Intl.DateTimeFormat('en-CA', { timeZone: 'America/Lima' }).format(now)
  } catch {
    const y = now.getFullYear()
    const m = String(now.getMonth() + 1).padStart(2, '0')
    const d = String(now.getDate()).padStart(2, '0')
    peruStr = `${y}-${m}-${d}`
  }

  const [y, m, d] = peruStr.split('-').map(Number)
  const todayLima = new Date(y, m - 1, d)
  const dayOfWeek = (todayLima.getDay() + 6) % 7 // Lunes = 0 ... Domingo = 6
  const monday = new Date(todayLima)
  monday.setDate(todayLima.getDate() - dayOfWeek)

  const DIAS_SHORT = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom']
  const DIAS_FULL = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo']
  const dias = []

  for (let i = 0; i < 7; i++) {
    const cur = new Date(monday)
    cur.setDate(monday.getDate() + i)
    const yyyy = cur.getFullYear()
    const mm = String(cur.getMonth() + 1).padStart(2, '0')
    const dd = String(cur.getDate()).padStart(2, '0')
    const dateStr = `${yyyy}-${mm}-${dd}`
    dias.push({
      dateStr,
      diaSemana: DIAS_SHORT[i],
      diaNombre: DIAS_FULL[i],
      shortLabel: `${DIAS_SHORT[i]} ${dd}/${mm}`,
      dayNum: dd,
      monthNum: mm,
      isToday: dateStr === peruStr
    })
  }

  return {
    dias,
    todayStr: peruStr,
    rangoSemana: `${dias[0].shortLabel} - ${dias[6].shortLabel}`
  }
}

export function getLimaDateStr(dateVal) {
  if (!dateVal) return null
  try {
    const d = new Date(dateVal)
    if (isNaN(d.getTime())) return String(dateVal).slice(0, 10)
    return new Intl.DateTimeFormat('en-CA', { timeZone: 'America/Lima' }).format(d)
  } catch {
    return String(dateVal).slice(0, 10)
  }
}

export async function getSitiosCatalogMap(forceRefresh = false) {
  await sincronizarAsignacionesDesdeBD({ forceRefresh })

  if (cachedSitiosCatalog && !forceRefresh) {
    // Actualizar siempre cuadrilla y zona desde ASIGNACIONES_BASE sincronizado
    ASIGNACIONES_BASE.forEach(a => {
      if (cachedSitiosCatalog[a.id_site]) {
        cachedSitiosCatalog[a.id_site].cuadrilla = a.cuadrilla
        cachedSitiosCatalog[a.id_site].grupo = a.cuadrilla
        cachedSitiosCatalog[a.id_site].zona = a.zona
      } else {
        cachedSitiosCatalog[a.id_site] = {
          nombre_nodo: a.localidad || a.id_site,
          localidad: a.localidad || '',
          distrito: '',
          provincia: '',
          cuadrilla: a.cuadrilla,
          grupo: a.cuadrilla,
          zona: a.zona
        }
      }
    })
    return cachedSitiosCatalog
  }

  const map = {}
  const asigLookup = new Map(ASIGNACIONES_BASE.map(a => [a.id_site, a]))
  try {
    // Paginar catálogo externo (>1,000 filas) para no truncar sitios como AM-0229-A01 o AM-0177-A01
    const allExt = []
    let from = 0
    while (true) {
      const { data, error } = await supabaseExt
        .from('sitios')
        .select('id_site, nombre_nodo, localidad, distrito, provincia')
        .range(from, from + 999)

      if (error || !data || data.length === 0) break
      allExt.push(...data)
      if (data.length < 1000) break
      from += 1000
    }

    allExt.forEach(s => {
      const asig = asigLookup.get(s.id_site)
      map[s.id_site] = {
        nombre_nodo: s.nombre_nodo,
        localidad: s.localidad,
        distrito: s.distrito,
        provincia: s.provincia,
        ...(asig ? { cuadrilla: asig.cuadrilla, grupo: asig.cuadrilla, zona: asig.zona } : {})
      }
    })
  } catch (err) {
    console.warn('Advertencia al consultar catálogo de sitios externos:', err.message)
  }

  ASIGNACIONES_BASE.forEach(a => {
    if (!map[a.id_site]) {
      map[a.id_site] = {
        nombre_nodo: a.localidad || a.id_site,
        localidad: a.localidad || '',
        distrito: '',
        provincia: '',
        cuadrilla: a.cuadrilla,
        grupo: a.cuadrilla,
        zona: a.zona
      }
    }
  })

  cachedSitiosCatalog = map
  return map
}

function getTodayDateStr() {
  const d = new Date()
  const year = d.getFullYear()
  const month = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  return `${year}-${month}-${day}`
}

// Caché inteligente en memoria para avances diarios
const _cachedAvanceMap = new Map()
const AVANCE_HOY_TTL_MS = 45 * 1000 // 45 segundos para la jornada viva de hoy
const AVANCE_HISTORICO_TTL_MS = 15 * 60 * 1000 // 15 minutos para jornadas anteriores

export function invalidateAvanceFechaCache(fechaStr = null) {
  if (fechaStr) {
    _cachedAvanceMap.delete(fechaStr)
  } else {
    _cachedAvanceMap.clear()
  }
}

if (typeof window !== 'undefined') {
  window.addEventListener('covepa-asignaciones-sitios-actualizadas', () => {
    _cachedAvanceMap.clear()
    invalidateDashboardCache()
  })
}

/**
 * Obtiene todo lo avanzado en una fecha específica (por defecto hoy)
 * Cruza con técnicos asignados a la jornada, observaciones en revisión y catálogo de sitios
 * Optimizado con caché inteligente por jornada (45s para hoy, 15m para histórico)
 */
export async function getAvancePorFecha(fechaStr, forceRefresh = false) {
  const now = Date.now()
  const isToday = fechaStr === getTodayDateStr()
  const ttl = isToday ? AVANCE_HOY_TTL_MS : AVANCE_HISTORICO_TTL_MS
  const cached = _cachedAvanceMap.get(fechaStr)

  if (!forceRefresh && cached && (now - cached.timestamp < ttl)) {
    return cached.data
  }

  try {
    // Delimitar jornada exacta en zona horaria de Perú (UTC-5) convertida a ISO UTC
    const startIsoUtc = new Date(`${fechaStr}T00:00:00-05:00`).toISOString()
    const endIsoUtc = new Date(`${fechaStr}T23:59:59.999-05:00`).toISOString()

    // Cargar catálogo de personal desde la BD externa para resolución en memoria
    let staffMap = {}
    try {
      const allStaff = await fetchPersonal()
      ;(allStaff || []).forEach(p => {
        staffMap[p.id] = p
        if (p.id_personal) staffMap[p.id_personal] = p
      })
    } catch (e) {
      console.warn('Aviso cargando personal externo en getAvancePorFecha:', e)
    }

    // 1. Obtener programaciones de la jornada sin joins relacionales a personal local
    const { data: rawProgsData, error: progErr } = await supabase
      .from('programaciones')
      .select(`
        id,
        fecha,
        id_tecnico,
        notas,
        asignaciones_personal:programacion_personal (
          id_personal
        ),
        programacion_sitios (
          id_sitio
        )
      `)
      .eq('fecha', fechaStr)

    const rawProgs = (rawProgsData || []).map(p => ({
      ...p,
      personal: staffMap[p.id_tecnico] || null,
      asignaciones_personal: (p.asignaciones_personal || []).map(ap => ({
        personal: staffMap[ap.id_personal] || null
      }))
    }))

    if (progErr) console.warn('Advertencia cargando programaciones:', progErr.message)

    // Extraer lista de sitios programados en la fecha
    const programmedSiteIds = []
    ;(rawProgs || []).forEach(p => {
      ;(p.programacion_sitios || []).forEach(s => {
        if (s.id_sitio && !programmedSiteIds.includes(s.id_sitio)) {
          programmedSiteIds.push(s.id_sitio)
        }
      })
    })

    // Mapa: id_sitio -> Técnico / Cuadrilla asignada en la fecha
    const siteTechMap = {}
    ;(rawProgs || []).forEach(p => {
      const members = []
      if (p.personal?.nombre_completo) {
        members.push({
          nombre: p.personal.nombre_completo,
          cuadrilla: p.personal.cuadrilla,
          cargo: p.personal.cargo
        })
      }
      if (Array.isArray(p.asignaciones_personal)) {
        p.asignaciones_personal.forEach(ap => {
          if (ap.personal?.nombre_completo && !members.some(m => m.nombre === ap.personal.nombre_completo)) {
            members.push({
              nombre: ap.personal.nombre_completo,
              cuadrilla: ap.personal.cuadrilla,
              cargo: ap.personal.cargo
            })
          }
        })
      }

      const mainTech = members[0] || { nombre: 'Técnico en ruta', cuadrilla: null }
      const allNames = members.map(m => m.nombre).join(', ')

      ;(p.programacion_sitios || []).forEach(s => {
        if (s.id_sitio) {
          siteTechMap[s.id_sitio] = {
            nombre: mainTech.nombre,
            cuadrilla: mainTech.cuadrilla,
            equipoCompleto: allNames
          }
        }
      })
    })

    // 2. Obtener observaciones con fecha de revisión/modificación en ese día en hora Perú (UTC-5)
    const { data: rawObsFecha, error: obsErr } = await supabase
      .from('observaciones')
      .select('id_obs, id_sitio, protocolo, subsistema, detalle, acuerdo_subsanacion, estado_covepa, fecha_subsanacion, revisor, justificacion_demora, tecnico_ejecutor')
      .gte('fecha_subsanacion', startIsoUtc)
      .lte('fecha_subsanacion', endIsoUtc)
      .order('fecha_subsanacion', { ascending: false })

    if (obsErr) throw obsErr

    // 2.1 Obtener observaciones que tuvieron cambios de estado/auditoría en ese día (historial_estados_observaciones)
    const histMap = new Map()
    const histEventsByObs = new Map()
    try {
      const { data: rawHist } = await supabase
        .from('historial_estados_observaciones')
        .select('id_obs, id_sitio, estado_anterior, estado_nuevo, created_at, usuario_nombre, comentario')
        .gte('created_at', startIsoUtc)
        .lte('created_at', endIsoUtc)
        .order('created_at', { ascending: true })

      ;(rawHist || []).forEach(h => {
        histMap.set(h.id_obs, h)
        if (!histEventsByObs.has(h.id_obs)) {
          histEventsByObs.set(h.id_obs, [])
        }
        histEventsByObs.get(h.id_obs).push(h)
      })
    } catch (histErr) {
      console.warn('Aviso consultando historial de cambios en fecha:', histErr.message)
    }

    // Traer observaciones complementarias que registraron actividad en historial pero cuya fecha_subsanacion no cayó en la ventana
    const obsFechaSet = new Set((rawObsFecha || []).map(o => o.id_obs))
    const missingObsIds = Array.from(histMap.keys()).filter(id => !obsFechaSet.has(id))

    let additionalObs = []
    if (missingObsIds.length > 0) {
      try {
        const { data: addData } = await supabase
          .from('observaciones')
          .select('id_obs, id_sitio, protocolo, subsistema, detalle, acuerdo_subsanacion, estado_covepa, fecha_subsanacion, revisor, justificacion_demora, tecnico_ejecutor')
          .in('id_obs', missingObsIds)
        additionalObs = addData || []
      } catch (addErr) {
        console.warn('Aviso consultando observaciones complementarias de historial:', addErr.message)
      }
    }

    // Consolidar únicamente las observaciones que tuvieron modificación en la fecha seleccionada
    const obsMap = new Map()
    ;(rawObsFecha || []).forEach(o => obsMap.set(o.id_obs, { ...o }))
    additionalObs.forEach(o => {
      if (!obsMap.has(o.id_obs)) {
        obsMap.set(o.id_obs, { ...o })
      }
    })
    const obsList = Array.from(obsMap.values())

    // 4. Si hay sitios en revisión no mapeados en la programación de hoy, buscar técnico en su última programación
    const missingSites = Array.from(new Set(obsList.map(o => o.id_sitio))).filter(id => !siteTechMap[id])
    if (missingSites.length > 0) {
      try {
        const { data: pastProgs } = await supabase
          .from('programaciones')
          .select(`
            fecha,
            id_tecnico,
            asignaciones_personal:programacion_personal (
              id_personal
            ),
            programacion_sitios!inner ( id_sitio )
          `)
          .in('programacion_sitios.id_sitio', missingSites)
          .order('fecha', { ascending: false })

        ;(pastProgs || []).forEach(p => {
          const pSites = p.programacion_sitios || []
          const mainStaff = staffMap[p.id_tecnico] || staffMap[p.asignaciones_personal?.[0]?.id_personal] || null
          const techName = mainStaff?.nombre_completo || 'Técnico de Cuadrilla'
          const techCuad = mainStaff?.cuadrilla || null
          pSites.forEach(s => {
            if (s.id_sitio && !siteTechMap[s.id_sitio]) {
              siteTechMap[s.id_sitio] = {
                nombre: techName,
                cuadrilla: techCuad,
                equipoCompleto: techName
              }
            }
          })
        })
      } catch (pastErr) {
        console.warn('Advertencia buscando técnicos de programaciones anteriores:', pastErr.message)
      }
    }

    // 5. Catálogo de sitios (para código de lugar y localidad)
    const sitiosMap = await getSitiosCatalogMap()

    // 5.1 Resolver ejecutor real de campo desde historial_estados_observaciones para observaciones cuyo tecnico_ejecutor está vacío
    //     (ej. solicitudes enviadas por Denis Torres Paz desde App Fotos el día previo y auditadas hoy)
    const fieldExecutorMap = new Map()
    const obsSinTecnicoIds = obsList
      .filter(o => !o.tecnico_ejecutor || !String(o.tecnico_ejecutor).trim())
      .map(o => o.id_obs)
      .filter(Boolean)

    if (obsSinTecnicoIds.length > 0) {
      try {
        for (let i = 0; i < obsSinTecnicoIds.length; i += 200) {
          const chunkIds = obsSinTecnicoIds.slice(i, i + 200)
          const { data: histExecRows } = await supabase
            .from('historial_estados_observaciones')
            .select('id_obs, usuario_nombre, usuario_id, origen, estado_nuevo, created_at')
            .in('id_obs', chunkIds)
            .lte('created_at', endIsoUtc)
            .order('created_at', { ascending: false })

          ;(histExecRows || []).forEach(h => {
            if (!h?.id_obs || fieldExecutorMap.has(h.id_obs)) return
            const uNom = String(h.usuario_nombre || '').trim()
            const uId = String(h.usuario_id || '').trim()
            if (!uNom && !uId) return
            if (uNom.toUpperCase().includes('APP FOTOS') || uNom.toUpperCase() === 'ADMINISTRADOR') return

            const esEventoCampo = h.origen === 'app_fotos' ||
              h.estado_nuevo === 'Solicitando Revisión' ||
              h.estado_nuevo === 'Solicitando Revision' ||
              h.estado_nuevo === 'Documentación' ||
              h.estado_nuevo === 'Documentacion'

            if (!esEventoCampo) return

            const candidate = uNom || uId
            if (
              esEjecutadoPorDennis({ tecnico_ejecutor: candidate }) ||
              esEjecutadoPorDennis({ tecnico_ejecutor: uId }) ||
              resolveTecnicoAndCuadrilla(candidate)
            ) {
              fieldExecutorMap.set(h.id_obs, esEjecutadoPorDennis({ tecnico_ejecutor: uId }) ? uId : candidate)
            }
          })
        }
      } catch (execHistErr) {
        console.warn('Aviso consultando ejecutor de campo en historial:', execHistErr.message)
      }
    }

    // 6. Mapear observaciones con los datos completos
    const rows = obsList.map(o => {
      const siteId = o.id_sitio || ''
      const parts = siteId.split('-')
      const codigoLugar = parts.length >= 2 ? `${parts[0]}-${parts[1]}` : siteId
      const siteInfo = sitiosMap[siteId] || {}
      const localidad = siteInfo.localidad || siteInfo.nombre_nodo || ''

      const ejecutorHistorial = fieldExecutorMap.get(o.id_obs) || null
      const oEnriquecida = { ...o, ejecutor_historial: ejecutorHistorial }
      const isAmex = esAmpliacionObs(siteId, o.id_obs)
      const isDennis = !isAmex && esEjecutadoPorDennis(oEnriquecida)

      const officialCuadrilla = isDennis
        ? 'CUADRILLA 0'
        : resolveCuadrillaDeSitio(siteId, o.id_obs, sitiosMap)
      const cuadrillaTecnico = officialCuadrilla

      // Técnico ejecutor: Proviene directamente de la base de datos o trazabilidad de campo App Fotos
      let nombreTecnico = ''
      if (isDennis) {
        nombreTecnico = DENNIS_NOMBRE_COMPLETO
      } else if (o.tecnico_ejecutor) {
        const nom = resolverNombreTecnico(o.tecnico_ejecutor) || o.tecnico_ejecutor
        nombreTecnico = formatPrimerNombrePrimerApellido(nom)
      } else if (ejecutorHistorial) {
        const resolvedHist = resolveTecnicoAndCuadrilla(ejecutorHistorial)
        const nomHist = resolvedHist?.tecnico || resolverNombreTecnico(ejecutorHistorial) || ejecutorHistorial
        nombreTecnico = formatPrimerNombrePrimerApellido(nomHist)
      } else {
        // Fallback a programación del sitio o catálogo territorial oficial
        let techInfo = siteTechMap[siteId]
        if (officialCuadrilla && (!techInfo?.cuadrilla || officialCuadrilla !== techInfo.cuadrilla.toUpperCase().trim())) {
          const defaultCfg = DEFAULT_CUADRILLAS_CONFIG[officialCuadrilla]
          techInfo = {
            nombre: defaultCfg?.tecnicoNombre || techInfo?.nombre || 'Técnico de Cuadrilla',
            cuadrilla: officialCuadrilla,
            equipoCompleto: defaultCfg?.tecnicoNombre || techInfo?.equipoCompleto || 'Técnico de Cuadrilla'
          }
        }

        nombreTecnico = formatPrimerNombrePrimerApellido(techInfo ? techInfo.nombre : (o.revisor || 'Técnico de Cuadrilla'))
      }

      // Para la jornada de hoy (isToday), el estado prioritario es el estado vivo actual en la BD (o.estado_covepa).
      // Para jornadas anteriores, si tuvo transición en esa fecha, se toma el estado que alcanzó en dicha fecha (hTransition.estado_nuevo).
      const hTransition = histMap.get(o.id_obs)
      const rawSt = (isToday ? (o.estado_covepa || hTransition?.estado_nuevo || '') : (hTransition ? hTransition.estado_nuevo : (o.estado_covepa || ''))).trim()

      // Normalizar estado desde el núcleo único compartido
      const estadoNormalizado = normalizarEstadoObservacion(rawSt, Boolean(o.fecha_subsanacion))

      const isEnRevision = estadoNormalizado === 'En Revisión'
      const isSolicitando = estadoNormalizado === 'Solicitando Revisión'
      const isPendingReview = isEnRevision || isSolicitando

      return {
        id_obs: o.id_obs,
        id_sitio: siteId,
        zona: getZonaBySiteId(siteId),
        codigo_lugar: codigoLugar,
        localidad: localidad,
        tecnico: nombreTecnico,
        cuadrilla: cuadrillaTecnico,
        tecnico_ejecutor: isDennis ? (o.tecnico_ejecutor || DENNIS_PERSONAL_ID) : (o.tecnico_ejecutor || null),
        ejecutor_historial: ejecutorHistorial,
        cuadrilla_ejecutora: cuadrillaTecnico,
        estado: estadoNormalizado,
        revisor: (o.revisor && o.revisor.trim()) ? o.revisor.trim() : null,
        fecha_subsanacion: isPendingReview ? (o.fecha_subsanacion || 'Pendiente') : o.fecha_subsanacion,
        detalle: o.detalle,
        subsistema: o.subsistema,
        protocolo: o.protocolo,
        acuerdo_subsanacion: o.acuerdo_subsanacion,
        justificacion_demora: o.justificacion_demora
      }
    })

    // Métricas del día
    const revisionRows = rows.filter(r => r.estado === 'En Revisión')
    const solicitandoRows = rows.filter(r => r.estado === 'Solicitando Revisión')
    const documentacionRows = rows.filter(r => r.estado === 'Documentación')
    const prevalidadasRows = rows.filter(r => r.estado === 'Pre-validado')
    const validadasRows = rows.filter(r => r.estado === 'Validado')
    const criticasRows = rows.filter(r => r.estado === 'Crítico')
    const rechazadasRows = rows.filter(r => r.estado === 'Rechazado')
    const descartadasRows = rows.filter(r => r.estado === 'Descartado')
    const sitiosEnRevision = Array.from(new Set(revisionRows.map(r => r.id_sitio)))

    const statsDia = {
      total: rows.length,
      validadas: validadasRows.length,
      prevalidadas: prevalidadasRows.length,
      criticas: criticasRows.length,
      solicitando: solicitandoRows.length,
      enRevision: revisionRows.length,
      documentacion: documentacionRows.length,
      descartadas: descartadasRows.length,
      rechazadas: rechazadasRows.length,
      enEspera: solicitandoRows.length + revisionRows.length,
      sitiosEnRevision: sitiosEnRevision,
      totalSitiosEnRevision: sitiosEnRevision.length,
      sitiosUnicos: new Set(rows.map(r => r.id_sitio)).size,
      tecnicosUnicos: new Set(rows.map(r => r.tecnico).filter(t => t && t !== 'Técnico de Cuadrilla')).size
    }

    const result = {
      rows,
      stats: statsDia,
      programacionesDelDia: (rawProgs || []).length
    }

    _cachedAvanceMap.set(fechaStr, { data: result, timestamp: now })
    return result
  } catch (err) {
    console.error('Error en getAvancePorFecha:', err)
    throw err
  }
}

// Caché en memoria del consolidado general del proyecto
let _cachedDashboardOverview = null
let _cachedDashboardOverviewAt = 0
const DASHBOARD_OVERVIEW_TTL_MS = 3 * 60 * 1000 // 3 minutos

export function invalidateDashboardCache() {
  _cachedDashboardOverview = null
  _cachedDashboardOverviewAt = 0
}

/**
 * Obtiene el consolidado general de todo el proyecto:
 * 1. Métricas exactas de observaciones (Total, Subsanadas, En Revisión, Descartadas, Rechazadas, Pendientes).
 * 2. Avance por cada uno de los 6 Grupos Territoriales.
 * 3. Consolidado por cada uno de los 156 Sitios asignados.
 * Optimizado con caché en memoria (3 minutos)
 */
export async function getDashboardProjectOverview(forceRefresh = false) {
  const now = Date.now()
  if (!forceRefresh && _cachedDashboardOverview && (now - _cachedDashboardOverviewAt < DASHBOARD_OVERVIEW_TTL_MS)) {
    return _cachedDashboardOverview
  }

  try {
    // 1. Obtener catálogo externo y asignaciones locales de cuadrillas
    const [sitiosCatalog, { data: dbCuadSites }] = await Promise.all([
      getSitiosCatalogMap(),
      supabase.from('sitios_cuadrillas').select('id_site, cuadrilla, zona').eq('activo', true)
    ])

    const baseMap = new Map(ASIGNACIONES_BASE.map(a => [a.id_site, { ...a }]))
    ;(dbCuadSites || []).forEach(a => {
      if (a.id_site) {
        const cName = String(a.cuadrilla || 'CUADRILLA 1').replace(/GRUPO/gi, 'CUADRILLA').toUpperCase().trim()
        baseMap.set(a.id_site, { id_site: a.id_site, grupo: cName, cuadrilla: cName, zona: a.zona || 'ZONA 7' })
      }
    })
    const asignaciones = Array.from(baseMap.values())
    const siteMap = baseMap

    // 2. Traer todas las observaciones (7 lotes en paralelo = capacidad hasta 7,000 registros para cubrir 5,352+)
    const promises = []
    for (let i = 0; i < 7; i++) {
      promises.push(
        supabase
          .from('observaciones')
          .select('id_sitio, estado_covepa, fecha_subsanacion')
          .order('id_obs', { ascending: true })
          .range(i * 1000, (i + 1) * 1000 - 1)
      )
    }
    const results = await Promise.all(promises)
    const allRows = results.flatMap(r => r.data || [])

    // 3. Contadores Globales
    const total = allRows.length
    let validadas = 0
    let enviadas = 0
    let subsanadas = 0
    let solicitando = 0
    let enRevision = 0
    let descartadas = 0
    let rechazadas = 0
    let pendientes = 0

    // Diccionario de los 183 sitios (156 Original + 27 Ampliación)
    const perSite = {}
    asignaciones.forEach(a => {
      const ext = sitiosCatalog[a.id_site] || {}
      perSite[a.id_site] = {
        id_sitio: a.id_site,
        nombre_nodo: ext.nombre_nodo || a.id_site,
        localidad: ext.localidad || ext.distrito || a.id_site,
        distrito: ext.distrito || '',
        provincia: ext.provincia || '',
        grupo: a.grupo || 'CUADRILLA 1',
        zona: a.zona || 'ZONA 2',
        total: 0,
        subsanadas: 0,
        solicitando: 0,
        enRevision: 0,
        descartadas: 0,
        rechazadas: 0,
        pendientes: 0,
        resueltas: 0,
        porcentaje: 0
      }
    })

    // Diccionario de las 7 Cuadrillas Operativas con técnico asignado
    const semanaInfo = getDiasSemanaActual()
    const semanaFechasSet = new Set(semanaInfo.dias.map(d => d.dateStr))

    const perGroup = {}
    for (let g = 1; g <= 7; g++) {
      const gName = `CUADRILLA ${g}`
      const cfg = DEFAULT_CUADRILLAS_CONFIG[gName] || {}
      
      const semanaMap = {}
      semanaInfo.dias.forEach(d => {
        semanaMap[d.dateStr] = 0
      })

      perGroup[gName] = {
        grupo: gName,
        cuadrilla: gName,
        numero: g,
        tecnico: cfg.tecnicoNombre || '',
        zona: (g <= 2 || g === 7) ? 'ZONA 2 y ZONA 7' : 'ZONA 7',
        sitiosCount: asignaciones.filter(a => (a.cuadrilla || a.grupo || '').replace(/GRUPO/gi, 'CUADRILLA') === gName).length,
        total: 0,
        subsanadas: 0,
        solicitando: 0,
        enRevision: 0,
        descartadas: 0,
        rechazadas: 0,
        pendientes: 0,
        resueltas: 0,
        porcentaje: 0,
        semana: semanaMap,
        totalSemana: 0
      }
    }

    // Consultar si hay asignaciones dinámicas en la tabla local personal_cuadrillas vinculadas por id_personal
    try {
      const [dbCuadRes, allStaff] = await Promise.all([
        supabase
          .from('personal_cuadrillas')
          .select('id_personal, cuadrilla, cargo')
          .eq('activo', true),
        fetchPersonal().catch(() => [])
      ])
      const dbCuad = dbCuadRes?.data || []
      const staffMap = {}
      ;(allStaff || []).forEach(p => {
        if (p.id) staffMap[p.id] = p.nombre_completo || p.nombre || ''
      })

      if (dbCuad && dbCuad.length > 0) {
        dbCuad.forEach(cRow => {
          const cName = (cRow.cuadrilla || '').toUpperCase().trim().replace(/GRUPO/gi, 'CUADRILLA')
          const isLead = (cRow.cargo || '').toUpperCase().includes('TÉCNICO') || (cRow.cargo || '').toUpperCase().includes('SUPERVISOR')
          const techName = staffMap[cRow.id_personal]
          if (isLead && perGroup[cName] && techName) {
            perGroup[cName].tecnico = techName
          }
        })
      }
    } catch {
      // Mantener fallback de DEFAULT_CUADRILLAS_CONFIG
    }

    let documentacion = 0
    let prevalidadas = 0
    let criticas = 0

    // Procesar observaciones con normalización canónica compartida
    allRows.forEach(row => {
      const rawSt = (row.estado_covepa || '').trim()
      const st = normalizarEstadoObservacion(rawSt, Boolean(row.fecha_subsanacion))

      if (st === 'Solicitando Revisión') {
        solicitando++
      } else if (st === 'En Revisión') {
        enRevision++
      } else if (st === 'Documentación') {
        documentacion++
      } else if (st === 'Pre-validado') {
        prevalidadas++
      } else if (st === 'Crítico') {
        criticas++
      } else if (st === 'Descartado') {
        descartadas++
      } else if (st === 'Rechazado') {
        rechazadas++
      } else if (st === 'Validado') {
        subsanadas++
        if (rawSt === 'Enviado') enviadas++
        else validadas++
      } else {
        pendientes++
      }

      // Por sitio
      if (perSite[row.id_sitio]) {
        const s = perSite[row.id_sitio]
        s.total++
        if (st === 'Solicitando Revisión') s.solicitando++
        else if (st === 'En Revisión') s.enRevision++
        else if (st === 'Documentación') s.documentacion = (s.documentacion || 0) + 1
        else if (st === 'Pre-validado') s.prevalidadas = (s.prevalidadas || 0) + 1
        else if (st === 'Crítico') s.criticas = (s.criticas || 0) + 1
        else if (st === 'Descartado') s.descartadas++
        else if (st === 'Rechazado') s.rechazadas++
        else if (st === 'Validado') s.subsanadas++
        else s.pendientes++
      }

      // Por cuadrilla (resuelta canónicamente por sitio asignado)
      const gName = resolveCuadrillaDeSitio(row.id_sitio, row.id_obs)
      if (gName && perGroup[gName]) {
        const g = perGroup[gName]
        g.total++
        if (st === 'Solicitando Revisión') g.solicitando++
        else if (st === 'En Revisión') g.enRevision++
        else if (st === 'Documentación') g.documentacion = (g.documentacion || 0) + 1
        else if (st === 'Pre-validado') g.prevalidadas = (g.prevalidadas || 0) + 1
        else if (st === 'Crítico') g.criticas = (g.criticas || 0) + 1
        else if (st === 'Descartado') g.descartadas++
        else if (st === 'Rechazado') g.rechazadas++
        else if (st === 'Validado') g.subsanadas++
        else g.pendientes++

        // Conteo de observaciones validadas en la semana actual por cuadrilla (coincide con Programación)
        if (row.fecha_subsanacion && st === 'Validado') {
          const fLima = getLimaDateStr(row.fecha_subsanacion)
          if (fLima && semanaFechasSet.has(fLima)) {
            g.semana[fLima] = (g.semana[fLima] || 0) + 1
            g.totalSemana = (g.totalSemana || 0) + 1
          }
        }
      }
    })

    // Porcentaje global
    const resueltas = subsanadas + descartadas
    const porcentajeGlobal = total > 0 ? parseFloat(((resueltas / total) * 100).toFixed(1)) : 0

    // Porcentajes por grupo
    Object.values(perGroup).forEach(g => {
      g.resueltas = g.subsanadas + g.descartadas
      g.porcentaje = g.total > 0 ? parseFloat(((g.resueltas / g.total) * 100).toFixed(1)) : 0
    })

    // Porcentajes por sitio y ordenar por volumen de observaciones
    const sitiosList = Object.values(perSite).map(s => {
      s.resueltas = s.subsanadas + s.descartadas
      s.porcentaje = s.total > 0 ? parseFloat(((s.resueltas / s.total) * 100).toFixed(1)) : 0
      const sCuad = (s.cuadrilla || s.grupo || '').replace(/GRUPO/gi, 'CUADRILLA')
      s.tecnico = perGroup[sCuad]?.tecnico || ''
      return s
    })

    sitiosList.sort((a, b) => b.total - a.total)

    const result = {
      kpis: {
        total,
        pendientes,
        solicitando,
        subsanadas,
        validadas,
        enviadas,
        enRevision,
        descartadas,
        rechazadas,
        resueltas,
        porcentajeGlobal,
        totalSitios: asignaciones.length
      },
      grupos: Object.values(perGroup).sort((a, b) => a.numero - b.numero),
      sitios: sitiosList,
      semanaActual: semanaInfo
    }

    _cachedDashboardOverview = result
    _cachedDashboardOverviewAt = now
    return result
  } catch (err) {
    console.error('Error en getDashboardProjectOverview:', err)
    throw err
  }
}

