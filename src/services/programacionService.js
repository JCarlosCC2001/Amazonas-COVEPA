import { supabase, handleSupabaseAuthError } from '../lib/supabase.js'
import { fetchPersonal, DEFAULT_CUADRILLAS_CONFIG } from './personalService.js'
import { ASIGNACIONES_BASE, sincronizarAsignacionesDesdeBD } from './sitiosService.js'
import { toLocalDateString } from '../utils/helpers.js'
import { resolveCuadrillaDeSitio, normalizarEstadoObservacion } from '../shared/reportesCore.js'

// ────────────────────────────────────────────────────────────
// 1. Obtener la lista de todo el personal activo (técnicos, conductores, supervisores)
// ────────────────────────────────────────────────────────────
export async function getPersonalActivo() {
  try {
    const list = await fetchPersonal()
    const activeOnly = (list || []).filter(p => p.activo)
    return activeOnly.sort((a, b) => {
      const aIsTec = (a.cargo || '').includes('TÉCNICO') || (a.cargo || '').includes('TECNICO')
      const bIsTec = (b.cargo || '').includes('TÉCNICO') || (b.cargo || '').includes('TECNICO')
      if (aIsTec && !bIsTec) return -1
      if (!aIsTec && bIsTec) return 1
      if (a.cuadrilla && b.cuadrilla) return a.cuadrilla.localeCompare(b.cuadrilla)
      return (a.nombre_completo || '').localeCompare(b.nombre_completo || '')
    })
  } catch (err) {
    console.error('Error fetching personal:', err)
    return []
  }
}

// Alias para compatibilidad
export const getPersonalTecnico = getPersonalActivo

// ────────────────────────────────────────────────────────────
// 2. Obtener programaciones en un rango de fechas con sus sitios y equipo completo
// Diccionario de nombres históricos para resolver asignaciones anteriores mientras se reasignan IDs
export const KNOWN_LEGACY_NAMES = {
  'b0e30c52-ef5e-46cb-8ae1-82e992ec69b4': 'Jhonatan Flores',
  '9184f892-b8f4-441c-af48-fe801cae68c7': 'Daniel Javier',
  '84624160-b95e-46a0-be80-6aa9cb0974a9': 'Alfonso Curi',
  'eb9daa58-60db-4c93-b955-9c520a2281a4': 'William Avila',
  'a7533248-7885-4cb7-ab7c-8f97093c2b52': 'Gabriel Farro',
  '739fa2c9-5d60-43af-add6-6fb897c8ba7b': 'Cristian Isla',
  '4f9d2cc7-3a88-42f9-b9ac-e97eec0277fe': 'Marco Chamba',
  '1': 'Jhonatan Flores',
  '2': 'Ander Peralta',
  '3': 'Daniel Javier',
  '4': 'Lino Ticlla',
  '5': 'Alfonso Curi',
  '6': 'Jhordith Zulueta',
  '7': 'William Avila',
  '8': 'Jhordin Perez',
  '9': 'Gabriel Farro',
  '10': 'Nilson Vera',
  '11': 'Cristian Isla'
}

// Caché de corta duración para evitar peticiones idénticas concurrentes en vistas de programación
const _cachedProgsMap = new Map()
const PROGS_CACHE_TTL_MS = 25 * 1000 // 25 segundos

export function invalidateProgramacionesCache() {
  _cachedProgsMap.clear()
}

// ────────────────────────────────────────────────────────────
export async function getProgramaciones(fechaInicio, fechaFin, forceRefresh = false) {
  const cacheKey = `${fechaInicio || ''}_${fechaFin || ''}`
  const now = Date.now()
  const cached = _cachedProgsMap.get(cacheKey)
  if (!forceRefresh && cached && (now - cached.timestamp < PROGS_CACHE_TTL_MS)) {
    return cached.data
  }

  // 1. Preparar consulta de programaciones
  let query = supabase
    .from('programaciones')
    .select(`
      id,
      id_tecnico,
      fecha,
      notas,
      created_at,
      asignaciones_personal:programacion_personal (
        id,
        id_personal
      ),
      sitios:programacion_sitios (
        id,
        id_sitio,
        orden,
        notas_visita
      )
    `)
    .order('fecha', { ascending: true })

  if (fechaInicio) query = query.gte('fecha', fechaInicio)
  if (fechaFin) query = query.lte('fecha', fechaFin)

  // 2. Consultar en paralelo catálogo de personal activo y programaciones
  const [allStaff, { data, error }] = await Promise.all([
    getPersonalActivo(),
    query
  ])

  const staffMap = {}
  ;(allStaff || []).forEach(p => {
    staffMap[p.id] = p
    if (p.id_personal) staffMap[p.id_personal] = p
  })

  if (error) {
    handleSupabaseAuthError(error)
    console.error('Error fetching programaciones:', error)
    throw new Error(error.message)
  }

  // 3. Mapear equipo relacional con soporte múltiple personal y notas limpias
  return (data || []).map(row => {
    // 1. Extraer equipo desde la tabla relacional programacion_personal cruzando con staffMap
    let equipo = (row.asignaciones_personal || [])
      .map(ap => staffMap[ap.id_personal])
      .filter(Boolean)

    let textoNotas = row.notas || ''

    // 2. Fallback de retrocompatibilidad si hubo personal_ids guardados en notas
    if (row.notas && row.notas.startsWith('{') && row.notas.endsWith('}')) {
      try {
        const parsed = JSON.parse(row.notas)
        if (Array.isArray(parsed.personal_ids) && parsed.personal_ids.length > 0) {
          const fromNotas = parsed.personal_ids.map(pid => staffMap[pid]).filter(Boolean)
          if (fromNotas.length > 0 && equipo.length === 0) {
            equipo = fromNotas
          }
        }
        textoNotas = parsed.texto || parsed.notas || ''
      } catch (e) {
        // Fallback a texto estándar
      }
    }

    // 3. Resolver técnico principal
    let tecnicoPrincipal = staffMap[row.id_tecnico] || null
    if (!tecnicoPrincipal && row.id_tecnico) {
      const legacyName = KNOWN_LEGACY_NAMES[row.id_tecnico] || 'Personal por vincular'
      tecnicoPrincipal = {
        id: row.id_tecnico,
        id_personal: row.id_tecnico,
        nombre_completo: legacyName,
        cargo: 'TÉCNICO',
        telefono: null,
        is_legacy_unlinked: true
      }
    }

    if (equipo.length === 0 && tecnicoPrincipal) {
      equipo = [tecnicoPrincipal]
    }

    return {
      ...row,
      personal: tecnicoPrincipal,
      notas: textoNotas,
      equipo
    }
  })

  _cachedProgsMap.set(cacheKey, { data: result, timestamp: now })
  return result
}

// ────────────────────────────────────────────────────────────
// 3. Crear una nueva jornada / programación con sus sitios y personal asignado
// ────────────────────────────────────────────────────────────
export async function createProgramacion({ personal_ids = [], id_tecnico, fecha, notas = '', sitios = [] }) {
  invalidateProgramacionesCache()
  // Asegurar que tengamos al menos un integrante de personal
  const ids = Array.isArray(personal_ids) && personal_ids.length > 0
    ? personal_ids
    : id_tecnico ? [id_tecnico] : []

  if (ids.length === 0) {
    throw new Error('Debes seleccionar al menos un integrante de personal para la programación.')
  }

  const primaryTecnicoId = ids[0]

  // Serializar payload con la lista completa de personal en notas
  const notasPayload = JSON.stringify({
    personal_ids: ids,
    texto: (notas || '').trim()
  })

  // 1. Insertar la programación en tabla maestra
  const { data: prog, error: progErr } = await supabase
    .from('programaciones')
    .insert([{
      id_tecnico: primaryTecnicoId,
      fecha,
      notas: notasPayload
    }])
    .select()
    .single()

  if (progErr) {
    if (progErr.code === '23505') {
      throw new Error('Ya existe una programación para este personal en esa misma fecha. Puedes agregar más sitios a su jornada existente.')
    }
    throw new Error(progErr.message)
  }

  // 2. Insertar asignaciones de personal en la tabla relacional programacion_personal
  try {
    const personalRows = ids.map(pId => ({
      id_programacion: prog.id,
      id_personal: pId
    }))

    const { error: persErr } = await supabase
      .from('programacion_personal')
      .insert(personalRows)

    if (persErr) {
      console.warn('Advertencia insertando en programacion_personal:', persErr.message)
    }
  } catch (err) {
    console.warn('Error no bloqueante al vincular programacion_personal:', err)
  }

  // 3. Si se pasaron sitios, insertarlos en programacion_sitios
  if (sitios && sitios.length > 0) {
    const sitiosRows = sitios.map((siteId, index) => ({
      id_programacion: prog.id,
      id_sitio: siteId,
      orden: index + 1
    }))

    const { error: sitiosErr } = await supabase
      .from('programacion_sitios')
      .insert(sitiosRows)

    if (sitiosErr) {
      console.error('Error insertando sitios en programacion:', sitiosErr)
    }
  }

  return prog
}

// ────────────────────────────────────────────────────────────
// 4. Actualizar una programación existente (fecha, personal, sitios, notas)
// ────────────────────────────────────────────────────────────
export async function updateProgramacion(idProgramacion, { personal_ids = [], fecha, notas = '', sitios = [] }) {
  invalidateProgramacionesCache()
  const ids = Array.isArray(personal_ids) && personal_ids.length > 0 ? personal_ids : []
  if (ids.length === 0) {
    throw new Error('Debes seleccionar al menos un integrante de personal para la programación.')
  }

  const primaryTecnicoId = ids[0]
  const cleanNotas = typeof notas === 'string' ? notas.trim() : ''

  // 1. Actualizar registro en tabla programaciones
  const notasPayload = JSON.stringify({
    personal_ids: ids,
    texto: cleanNotas
  })

  const { error: progErr } = await supabase
    .from('programaciones')
    .update({
      id_tecnico: primaryTecnicoId,
      fecha,
      notas: notasPayload
    })
    .eq('id', idProgramacion)

  if (progErr) throw new Error(progErr.message)

  // 2. Sincronizar asignaciones en programacion_personal
  try {
    await supabase
      .from('programacion_personal')
      .delete()
      .eq('id_programacion', idProgramacion)

    const personalRows = ids.map(pId => ({
      id_programacion: idProgramacion,
      id_personal: pId
    }))

    const { error: persErr } = await supabase
      .from('programacion_personal')
      .insert(personalRows)

    if (persErr) {
      console.warn('Advertencia actualizando programacion_personal:', persErr.message)
    }
  } catch (err) {
    console.warn('Error no bloqueante al actualizar programacion_personal:', err)
  }

  // 3. Sincronizar sitios en programacion_sitios
  if (sitios && sitios.length > 0) {
    try {
      await supabase
        .from('programacion_sitios')
        .delete()
        .eq('id_programacion', idProgramacion)

      const sitiosRows = sitios.map((siteId, index) => ({
        id_programacion: idProgramacion,
        id_sitio: siteId,
        orden: index + 1
      }))

      const { error: sitiosErr } = await supabase
        .from('programacion_sitios')
        .insert(sitiosRows)

      if (sitiosErr) {
        console.error('Error sincronizando sitios en programación:', sitiosErr)
      }
    } catch (err) {
      console.warn('Error sincronizando programacion_sitios:', err)
    }
  }

  return true
}

// ────────────────────────────────────────────────────────────
// 4. Eliminar una programación completa
// ────────────────────────────────────────────────────────────
export async function deleteProgramacion(idProgramacion) {
  invalidateProgramacionesCache()
  const { error } = await supabase
    .from('programaciones')
    .delete()
    .eq('id', idProgramacion)

  if (error) throw new Error(error.message)
  return true
}

// ────────────────────────────────────────────────────────────
// 5. Obtener resumen de observaciones para una lista de sitios
// Devuelve un mapa: { [id_sitio]: { total, subsanadas, descartadas, pendientes } }
// ────────────────────────────────────────────────────────────
export async function getSitiosObservacionesResumen(sitiosIds = []) {
  if (!sitiosIds || sitiosIds.length === 0) return {}

  // Limitamos o dividimos en chunks si hay muchos
  const uniqueIds = [...new Set(sitiosIds)]
  
  const { data, error } = await supabase
    .from('observaciones')
    .select('id_sitio, estado_covepa, fecha_subsanacion')
    .in('id_sitio', uniqueIds)

  if (error) {
    console.error('Error al obtener conteo de observaciones por sitio:', error)
    return {}
  }

  const resumen = {}
  uniqueIds.forEach(id => {
    resumen[id] = { total: 0, validadas: 0, prevalidadas: 0, subsanadas: 0, descartadas: 0, criticas: 0, solicitando: 0, enRevision: 0, rechazadas: 0, pendientes: 0, documentacion: 0 }
  })

  ;(data || []).forEach(row => {
    if (!resumen[row.id_sitio]) {
      resumen[row.id_sitio] = { total: 0, validadas: 0, prevalidadas: 0, subsanadas: 0, descartadas: 0, criticas: 0, solicitando: 0, enRevision: 0, rechazadas: 0, pendientes: 0, documentacion: 0 }
    }
    const s = resumen[row.id_sitio]
    s.total++

    const st = normalizarEstadoObservacion(row.estado_covepa, Boolean(row.fecha_subsanacion))

    if (st === 'Descartado') {
      s.descartadas++
    } else if (st === 'Crítico') {
      s.criticas++
    } else if (st === 'Pre-validado') {
      s.prevalidadas++
    } else if (st === 'Documentación') {
      s.documentacion = (s.documentacion || 0) + 1
    } else if (st === 'Solicitando Revisión') {
      s.solicitando++
    } else if (st === 'En Revisión') {
      s.enRevision++
    } else if (st === 'Validado') {
      s.validadas++
      s.subsanadas++
    } else if (st === 'Rechazado') {
      s.rechazadas++
    } else {
      s.pendientes++
    }
  })

  return resumen
}

// ────────────────────────────────────────────────────────────
// 8. Obtener observaciones detalladas de un sitio
// ────────────────────────────────────────────────────────────
export async function getObservacionesSitioDetalle(idSitio) {
  // Intentar traer campos con hito, item, sub_item, comentarios de expediente, revisor, protocolo, subsistema, demoras y tiempos
  const selectConRevisor = 'id_obs, id_sitio, hito, protocolo, subsistema, item, sub_item, detalle, comentario_inicial, comentario_complementario, comentario_final, comentario_pronatel, acuerdo_subsanacion, estado_covepa, fecha_subsanacion, comentario_covepa, revisor, justificacion_demora, fecha_registro_demora, tiempo_ejecucion_real, tiempo_ejecucion_demora, tecnico_ejecutor'
  const selectConValidador = 'id_obs, id_sitio, hito, protocolo, subsistema, item, sub_item, detalle, comentario_inicial, comentario_complementario, comentario_final, comentario_pronatel, acuerdo_subsanacion, estado_covepa, fecha_subsanacion, comentario_covepa, validado_por, justificacion_demora'
  const selectSinRevisor = 'id_obs, id_sitio, hito, protocolo, subsistema, item, sub_item, detalle, comentario_inicial, comentario_complementario, comentario_final, comentario_pronatel, acuerdo_subsanacion, estado_covepa, fecha_subsanacion, comentario_covepa, justificacion_demora'

  let { data, error } = await supabase
    .from('observaciones')
    .select(selectConRevisor)
    .eq('id_sitio', idSitio)
    .order('id_obs', { ascending: true })

  if (error && (error.code === 'PGRST204' || error.message?.includes('tiempo_ejecucion') || error.message?.includes('tecnico_ejecutor'))) {
    const fallbackTiempos = await supabase
      .from('observaciones')
      .select('id_obs, id_sitio, hito, protocolo, subsistema, item, sub_item, detalle, comentario_inicial, acuerdo_subsanacion, estado_covepa, fecha_subsanacion, comentario_covepa, revisor, justificacion_demora')
      .eq('id_sitio', idSitio)
      .order('id_obs', { ascending: true })
    if (!fallbackTiempos.error && fallbackTiempos.data) {
      data = fallbackTiempos.data
      error = null
    }
  }

  if (error && error.code === 'PGRST204') {
    // Si aún se llama validado_por en Supabase
    const fallbackVal = await supabase
      .from('observaciones')
      .select(selectConValidador)
      .eq('id_sitio', idSitio)
      .order('id_obs', { ascending: true })

    if (!fallbackVal.error && fallbackVal.data) {
      return fallbackVal.data.map(row => ({
        ...row,
        revisor: row.revisor || row.validado_por || null
      }))
    }

    // Fallback sin la columna
    const fallback = await supabase
      .from('observaciones')
      .select(selectSinRevisor)
      .eq('id_sitio', idSitio)
      .order('id_obs', { ascending: true })
    if (fallback.error) throw new Error(fallback.error.message)
    return fallback.data || []
  }

  if (error) throw new Error(error.message)
  return data || []
}


// ────────────────────────────────────────────────────────────
// 9. Asegurar Programación de Sitio (Auto-Programación)
//
// Cada vez que una observación tiene un cambio de estado:
// 1. Verifica si existe una programación para ese día/fecha que incluya ese sitio.
// 2. Si ya existe, continúa con el proceso normal.
// 3. Si NO existe:
//    - Determina la cuadrilla oficial del sitio y su técnico titular.
//    - Si el técnico ya tiene programación ese día, agrega el sitio a su jornada.
//    - Si no tiene programación ese día, genera una nueva programación con ese sitio.
// ────────────────────────────────────────────────────────────
export async function asegurarProgramacionSitio({ idSitio = null, idObs = null, fecha = null } = {}) {
  try {
    let siteId = idSitio ? String(idSitio).trim().toUpperCase() : null

    // Si no se proporcionó idSitio, obtenerlo de la observación
    if (!siteId && idObs) {
      const { data: obsData } = await supabase
        .from('observaciones')
        .select('id_sitio, fecha_subsanacion')
        .eq('id_obs', idObs)
        .maybeSingle()

      if (obsData?.id_sitio) {
        siteId = obsData.id_sitio.trim().toUpperCase()
      }
    }

    if (!siteId) {
      console.warn('[AUTO-PROG] No se pudo determinar id_sitio para asegurar programación.')
      return { success: false, reason: 'site_not_found' }
    }

    // Normalizar la fecha a formato YYYY-MM-DD (hora local)
    let fechaYmd = null
    if (fecha) {
      if (typeof fecha === 'string') {
        const trimmed = fecha.trim()
        if (/^\d{4}-\d{2}-\d{2}$/.test(trimmed)) {
          fechaYmd = trimmed
        } else {
          const parsed = new Date(trimmed)
          if (!isNaN(parsed.getTime())) fechaYmd = toLocalDateString(parsed)
        }
      } else if (fecha instanceof Date && !isNaN(fecha.getTime())) {
        fechaYmd = toLocalDateString(fecha)
      }
    }
    if (!fechaYmd) {
      fechaYmd = toLocalDateString(new Date())
    }

    // 1. Sincronizar primero asignaciones dinámicas de sitios_cuadrillas en BD
    await sincronizarAsignacionesDesdeBD()

    // 2. Determinar la cuadrilla oficial vigente del sitio (BD sitios_cuadrillas tiene prioridad máxima sobre JSON base)
    let cuadrillaName = null

    // Si es sitio AMEX, pertenece sin excepción a CUADRILLA 4
    if (siteId.startsWith('AMEX')) {
      cuadrillaName = 'CUADRILLA 4'
    }

    if (!cuadrillaName) {
      try {
        const { data: scData } = await supabase
          .from('sitios_cuadrillas')
          .select('cuadrilla, activo')
          .eq('id_site', siteId)
          .maybeSingle()

        if (scData && scData.activo !== false && scData.cuadrilla) {
          cuadrillaName = scData.cuadrilla.toUpperCase().trim().replace(/GRUPO/gi, 'CUADRILLA')
        }
      } catch {}
    }

    if (!cuadrillaName) {
      const fallbackSite = (ASIGNACIONES_BASE || []).find(s => s.id_site === siteId)
      if (fallbackSite?.cuadrilla) {
        cuadrillaName = fallbackSite.cuadrilla.toUpperCase().trim().replace(/GRUPO/gi, 'CUADRILLA')
      }
    }

    if (!cuadrillaName) {
      cuadrillaName = resolveCuadrillaDeSitio(siteId, idObs || '')
    }

    if (!cuadrillaName) {
      cuadrillaName = 'CUADRILLA 1'
    }

    // Normalizar a una de las 4 cuadrillas oficiales
    if (cuadrillaName.includes('4') || cuadrillaName.includes('7') || cuadrillaName.includes('AMEX') || siteId.startsWith('AMEX')) {
      cuadrillaName = 'CUADRILLA 4'
    } else if (cuadrillaName.includes('2') || cuadrillaName.includes('6')) {
      cuadrillaName = 'CUADRILLA 2'
    } else if (cuadrillaName.includes('3') || cuadrillaName.includes('5')) {
      cuadrillaName = 'CUADRILLA 3'
    } else {
      cuadrillaName = 'CUADRILLA 1'
    }

    // 3. Determinar los técnicos de esa cuadrilla
    const defaultCfg = DEFAULT_CUADRILLAS_CONFIG[cuadrillaName] || DEFAULT_CUADRILLAS_CONFIG['CUADRILLA 1']
    let idTecnico = defaultCfg?.idTecnico
    const candidateTechIds = new Set([
      defaultCfg?.idTecnico,
      defaultCfg?.idTecnico2,
      ...(defaultCfg?.tecnicosIds || [])
    ].filter(Boolean))

    try {
      const { data: pcRows } = await supabase
        .from('personal_cuadrillas')
        .select('id_personal, cargo, cuadrilla')
        .eq('cuadrilla', cuadrillaName)
        .eq('activo', true)

      if (pcRows && pcRows.length > 0) {
        pcRows.forEach(p => {
          if (p.id_personal) candidateTechIds.add(p.id_personal)
        })
        const tec = pcRows.find(p => {
          const c = (p.cargo || '').toUpperCase()
          return (c.includes('TÉCN') || c.includes('TECN') || c.includes('SUPERVISOR')) && !c.includes('CONDUCTOR')
        })
        if (tec?.id_personal) idTecnico = tec.id_personal
      }
    } catch {}

    if (!idTecnico) {
      idTecnico = '8359c281-33ce-423e-9823-0e9e09663889' // Carlos Cóndor (Supervisor) fallback
    }

    // 4. Consultar programaciones existentes en esa fecha (incluyendo notas y personal para validar cuadrilla)
    const { data: progsFecha, error: errProgs } = await supabase
      .from('programaciones')
      .select(`
        id,
        id_tecnico,
        fecha,
        notas,
        asignaciones_personal:programacion_personal (
          id,
          id_personal
        ),
        sitios:programacion_sitios (
          id,
          id_sitio,
          orden
        )
      `)
      .eq('fecha', fechaYmd)

    if (errProgs) {
      console.error('[AUTO-PROG] Error consultando programaciones de la fecha:', errProgs)
      return { success: false, error: errProgs.message }
    }

    // 5. Verificar si la cuadrilla correcta ya tiene una jornada iniciada en esa fecha
    const progExistenteCuadrilla = (progsFecha || []).find(p => {
      if (candidateTechIds.has(p.id_tecnico)) return true
      if (p.personal?.id_personal && candidateTechIds.has(p.personal.id_personal)) return true
      if (Array.isArray(p.asignaciones_personal)) {
        if (p.asignaciones_personal.some(ap => candidateTechIds.has(ap.id_personal))) return true
      }
      return false
    })

    // Si el sitio ya está asignado a la cuadrilla correcta en esa fecha, continuar normal
    const yaEnCuadrillaCorrecta = Boolean(
      progExistenteCuadrilla &&
      (progExistenteCuadrilla.sitios || []).some(s => (s.id_sitio || '').toUpperCase().trim() === siteId)
    )

    if (yaEnCuadrillaCorrecta) {
      console.log(`[AUTO-PROG] El sitio ${siteId} ya existe en la programación de ${cuadrillaName} del día ${fechaYmd}. Continuando normal.`)
      return { success: true, yaExiste: true, fecha: fechaYmd, idSitio: siteId, cuadrilla: cuadrillaName }
    }

    // Verificar si el sitio está en otra cuadrilla en esa fecha:
    // - Si fue programado MANUALMENTE por el coordinador en otra cuadrilla, se respeta la programación manual.
    // - Si fue AUTO-GENERADO en otra cuadrilla por desajuste previo, reubicamos esa fila existente (UPDATE) a la cuadrilla oficial.
    let wrongAutoProgSitioRow = null
    for (const p of (progsFecha || [])) {
      if (progExistenteCuadrilla && p.id === progExistenteCuadrilla.id) continue
      const matchSitio = (p.sitios || []).find(s => (s.id_sitio || '').toUpperCase().trim() === siteId)
      if (matchSitio) {
        const esAuto = String(p.notas || '').includes('Auto-generada')
        if (!esAuto) {
          console.log(`[AUTO-PROG] El sitio ${siteId} tiene programación manual en el día ${fechaYmd}. Se respeta asignación manual.`)
          return { success: true, yaExiste: true, fecha: fechaYmd, idSitio: siteId }
        }
        wrongAutoProgSitioRow = matchSitio
        break
      }
    }

    console.log(`[AUTO-PROG] ⚡ Asegurando sitio ${siteId} en ${cuadrillaName} (${fechaYmd})${wrongAutoProgSitioRow ? ' [reubicando desde otra cuadrilla]' : ''}...`)

    if (progExistenteCuadrilla) {
      // Caso A: La cuadrilla oficial ya tiene programación en esa fecha
      const sitiosExistentes = progExistenteCuadrilla.sitios || []
      const yaEnLista = sitiosExistentes.some(s => (s.id_sitio || '').toUpperCase().trim() === siteId)

      if (!yaEnLista) {
        const maxOrden = sitiosExistentes.reduce((max, s) => Math.max(max, s.orden || 0), 0)

        if (wrongAutoProgSitioRow?.id) {
          // Reubicar fila existente mediante UPDATE hacia la programación de la cuadrilla oficial
          const { error: moveErr } = await supabase
            .from('programacion_sitios')
            .update({
              id_programacion: progExistenteCuadrilla.id,
              orden: maxOrden + 1
            })
            .eq('id', wrongAutoProgSitioRow.id)

          if (moveErr) {
            console.error('[AUTO-PROG] Error reubicando sitio a cuadrilla oficial:', moveErr)
            return { success: false, error: moveErr.message }
          }
        } else {
          const { error: insSitioErr } = await supabase
            .from('programacion_sitios')
            .insert([{
              id_programacion: progExistenteCuadrilla.id,
              id_sitio: siteId,
              orden: maxOrden + 1
            }])

          if (insSitioErr) {
            console.error('[AUTO-PROG] Error agregando sitio a programación:', insSitioErr)
            return { success: false, error: insSitioErr.message }
          }
        }
      }

      console.log(`[AUTO-PROG] ✅ Sitio ${siteId} agregado a jornada de ${cuadrillaName} para ${fechaYmd}.`)
      invalidateProgramacionesCache()

      if (typeof window !== 'undefined') {
        window.dispatchEvent(new CustomEvent('covepa-programacion-actualizada', {
          detail: { idSitio: siteId, fecha: fechaYmd, programacionId: progExistenteCuadrilla.id }
        }))
      }

      return {
        success: true,
        generado: true,
        tipo: 'sitio_agregado',
        cuadrilla: cuadrillaName,
        fecha: fechaYmd,
        programacionId: progExistenteCuadrilla.id
      }
    } else {
      // Caso B: El técnico no tiene programación esa fecha, creamos una nueva jornada ÚNICAMENTE con el técnico (sin conductor)
      const personalIds = [idTecnico]

      let nuevaProg = null
      try {
        nuevaProg = await createProgramacion({
          personal_ids: personalIds,
          id_tecnico: idTecnico,
          fecha: fechaYmd,
          notas: `Auto-generada por actualización técnica en sitio ${siteId}`,
          sitios: wrongAutoProgSitioRow?.id ? [] : [siteId]
        })

        if (wrongAutoProgSitioRow?.id && nuevaProg?.id) {
          await supabase
            .from('programacion_sitios')
            .update({
              id_programacion: nuevaProg.id,
              orden: 1
            })
            .eq('id', wrongAutoProgSitioRow.id)
        }
      } catch (createErr) {
        // En caso de concurrencia (código 23505), intentar agregar/reubicar a la creada en paralelo
        if (createErr.message?.includes('Ya existe una programación') || createErr.code === '23505') {
          const { data: retryProg } = await supabase
            .from('programaciones')
            .select('id, sitios:programacion_sitios(id, id_sitio, orden)')
            .eq('fecha', fechaYmd)
            .eq('id_tecnico', idTecnico)
            .maybeSingle()

          if (retryProg) {
            const sitiosRetry = retryProg.sitios || []
            const yaEnRetry = sitiosRetry.some(s => (s.id_sitio || '').toUpperCase().trim() === siteId)
            if (!yaEnRetry) {
              const maxOrden = sitiosRetry.reduce((max, s) => Math.max(max, s.orden || 0), 0)
              if (wrongAutoProgSitioRow?.id) {
                await supabase
                  .from('programacion_sitios')
                  .update({
                    id_programacion: retryProg.id,
                    orden: maxOrden + 1
                  })
                  .eq('id', wrongAutoProgSitioRow.id)
              } else {
                await supabase.from('programacion_sitios').insert([{
                  id_programacion: retryProg.id,
                  id_sitio: siteId,
                  orden: maxOrden + 1
                }])
              }
            }
            nuevaProg = retryProg
          }
        } else {
          throw createErr
        }
      }

      console.log(`[AUTO-PROG] ✅ Nueva jornada creada para ${cuadrillaName} en ${fechaYmd} con sitio ${siteId}.`)

      if (typeof window !== 'undefined') {
        window.dispatchEvent(new CustomEvent('covepa-programacion-actualizada', {
          detail: { idSitio: siteId, fecha: fechaYmd, programacionId: nuevaProg?.id }
        }))
      }

      return {
        success: true,
        generado: true,
        tipo: 'nueva_programacion',
        cuadrilla: cuadrillaName,
        fecha: fechaYmd,
        programacion: nuevaProg
      }
    }
  } catch (err) {
    console.error('[AUTO-PROG] Error inesperado en asegurarProgramacionSitio:', err)
    return { success: false, error: err.message }
  }
}

/**
 * Si un sitio ya aparece en una programación auto-generada de la fecha activa bajo otra cuadrilla,
 * lo reubica inmediatamente a su nueva cuadrilla oficial tras un cambio en `sitios_cuadrillas`.
 */
export async function reubicarSitioEnProgramacionActiva(idSitio, _nuevaCuadrilla = null, fechaYmd = null) {
  try {
    if (!idSitio) return { success: false }
    const siteKey = String(idSitio).trim().toUpperCase()
    const targetFecha = fechaYmd || toLocalDateString(new Date())

    const { data: progsFecha } = await supabase
      .from('programaciones')
      .select('id, sitios:programacion_sitios(id, id_sitio)')
      .eq('fecha', targetFecha)

    const estaProgramadoHoy = (progsFecha || []).some(p =>
      (p.sitios || []).some(s => String(s.id_sitio || '').trim().toUpperCase() === siteKey)
    )

    if (!estaProgramadoHoy) {
      return { success: true, moved: false }
    }

    return await asegurarProgramacionSitio({ idSitio: siteKey, fecha: targetFecha })
  } catch (err) {
    console.warn('[AUTO-PROG] Aviso en reubicarSitioEnProgramacionActiva:', err)
    return { success: false, error: err.message }
  }
}

/**
 * Reconcilia la programación de una fecha con todas las observaciones que tuvieron
 * modificación de estado o actividad en esa fecha.
 * Verifica si cada sitio activo ya tiene programación en su cuadrilla oficial;
 * si no tiene o quedó auto-programado en una cuadrilla distinta tras una reasignación,
 * la crea o reubica automáticamente a su cuadrilla oficial vigente.
 */
export async function reconciliarProgramacionesConObservacionesModificadas(fechaYmd = null) {
  try {
    await sincronizarAsignacionesDesdeBD()

    let targetFecha = fechaYmd
    if (!targetFecha) {
      targetFecha = toLocalDateString(new Date())
    }

    // Delimitar jornada exacta en zona horaria de Perú (UTC-5)
    const startIsoUtc = new Date(`${targetFecha}T00:00:00-05:00`).toISOString()
    const endIsoUtc = new Date(`${targetFecha}T23:59:59.999-05:00`).toISOString()

    // 1. Obtener observaciones modificadas en la fecha
    const { data: obsFecha } = await supabase
      .from('observaciones')
      .select('id_obs, id_sitio')
      .gte('fecha_subsanacion', startIsoUtc)
      .lte('fecha_subsanacion', endIsoUtc)

    if (!obsFecha || obsFecha.length === 0) {
      return { totalModificados: 0, nuevosAgregados: 0 }
    }

    // 2. Extraer sitios únicos con actividad
    const sitiosActivosSet = new Set(obsFecha.map(o => o.id_sitio).filter(Boolean))
    const sitiosActivos = Array.from(sitiosActivosSet)

    // 3. Consultar sitios ya programados en esa fecha junto con su técnico/cuadrilla
    const [{ data: progsFecha }, { data: pcRows }] = await Promise.all([
      supabase
        .from('programaciones')
        .select(`
          id,
          id_tecnico,
          notas,
          asignaciones_personal:programacion_personal (
            id_personal
          ),
          programacion_sitios (
            id,
            id_sitio
          )
        `)
        .eq('fecha', targetFecha),
      supabase
        .from('personal_cuadrillas')
        .select('id_personal, cuadrilla')
        .eq('activo', true)
    ])

    const techToCuadrilla = new Map()
    Object.entries(DEFAULT_CUADRILLAS_CONFIG || {}).forEach(([cName, cfg]) => {
      if (cfg?.idTecnico) techToCuadrilla.set(cfg.idTecnico, cName)
      if (cfg?.idTecnico2) techToCuadrilla.set(cfg.idTecnico2, cName)
      ;(cfg?.tecnicosIds || []).forEach(tid => techToCuadrilla.set(tid, cName))
    })
    ;(pcRows || []).forEach(p => {
      if (p.id_personal && p.cuadrilla) {
        techToCuadrilla.set(p.id_personal, String(p.cuadrilla).toUpperCase().trim().replace(/GRUPO/gi, 'CUADRILLA'))
      }
    })

    // Mapear cada sitio programado a las cuadrillas donde aparece (y si es programación manual)
    const sitiosProgramadosInfo = new Map()
    ;(progsFecha || []).forEach(p => {
      const progCuad = techToCuadrilla.get(p.id_tecnico) ||
        (p.asignaciones_personal || []).map(ap => techToCuadrilla.get(ap.id_personal)).find(Boolean) ||
        null
      const esAuto = String(p.notas || '').includes('Auto-generada')

      ;(p.programacion_sitios || []).forEach(s => {
        if (!s.id_sitio) return
        const sKey = s.id_sitio.toUpperCase().trim()
        const prev = sitiosProgramadosInfo.get(sKey) || { cuadrillas: new Set(), hasManual: false }
        if (progCuad) prev.cuadrillas.add(progCuad)
        if (!esAuto) prev.hasManual = true
        sitiosProgramadosInfo.set(sKey, prev)
      })
    })

    // 4. Identificar sitios sin programación o auto-programados en una cuadrilla desactualizada
    const sitiosFaltantes = sitiosActivos.filter(s => {
      const sKey = s.toUpperCase().trim()
      const info = sitiosProgramadosInfo.get(sKey)
      if (!info) return true
      if (info.hasManual) return false
      const expectedCuad = resolveCuadrillaDeSitio(sKey)
      return !info.cuadrillas.has(expectedCuad)
    })

    if (sitiosFaltantes.length === 0) {
      return { totalModificados: sitiosActivos.length, nuevosAgregados: 0 }
    }

    console.log(`[RECONCILIAR-PROG] ⚡ Reconciliando ${sitiosFaltantes.length} sitios activos sin programación en ${targetFecha}:`, sitiosFaltantes)

    let nuevosAgregados = 0
    for (const siteId of sitiosFaltantes) {
      const matchObs = obsFecha.find(o => o.id_sitio === siteId)
      const res = await asegurarProgramacionSitio({
        idSitio: siteId,
        idObs: matchObs?.id_obs,
        fecha: targetFecha
      })
      if (res?.success && !res?.yaExiste) {
        nuevosAgregados++
      }
    }

    if (nuevosAgregados > 0) {
      invalidateProgramacionesCache()
    }

    return { totalModificados: sitiosActivos.length, nuevosAgregados }
  } catch (err) {
    console.error('[RECONCILIAR-PROG] Error en reconciliación automática:', err)
    return { totalModificados: 0, nuevosAgregados: 0, error: err.message }
  }
}
