import catalogoProtocolos from '../data/catalogo_protocolos.json' with { type: 'json' }

function normalizarClaveSinTildes(str) {
  return String(str || '')
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/\s+/g, ' ')
    .trim()
    .toUpperCase()
}

function resolverClaveHito(rawHito, rawIdObs = '') {
  const h = normalizarClaveSinTildes(rawHito)
  const mHito = h.match(/HITO\s*(\d+)/)
  if (mHito) return `HITO ${mHito[1]}`
  if (/^\d+$/.test(h)) return `HITO ${h}`
  const mShort = h.match(/^H(\d+)$/)
  if (mShort) return `HITO ${mShort[1]}`

  // Inferir desde el código de observación (ej: H1-OC-50-1032, AM-H1-OC-100-951, AMEX-H3-100-64)
  const idClean = normalizarClaveSinTildes(rawIdObs)
  const mObs = idClean.match(/(?:^|-)H(\d+)(?:-|$)/)
  if (mObs) return `HITO ${mObs[1]}`

  return h || ''
}

function resolverClaveProtocolo(hitoObj, rawProtocolo, rawIdObs = '') {
  if (!hitoObj || typeof hitoObj !== 'object') return ''
  const pNorm = normalizarClaveSinTildes(rawProtocolo)

  const aliasProtocolos = {
    'OBRAS CIVILES': 'OBRA CIVIL',
    'OBRA CIVIL': 'OBRA CIVIL',
    'SEGURIDAD FISICA': 'SEGURIDAD FISICA',
    'SEGURIDAD FISICA-INSTALACION': 'SEGURIDAD FISICA',
    'SEGURIDAD FISICA-FUNCIONAL EN SITIO': 'SEGURIDAD FISICA',
    'SEGURIDAD FISICA-INTEGRACION': 'SEGURIDAD FISICA',
    'CAMARAS Y SENSORES': 'CAMARAS Y SENSORES',
    'ENLACE MICROONDA': 'ENLACE MICROONDAS',
    'ENLACE MICROONDAS': 'ENLACE MICROONDAS'
  }

  let candidate = aliasProtocolos[pNorm] || pNorm

  if (!candidate) {
    const idClean = normalizarClaveSinTildes(rawIdObs)
    if (idClean.includes('-OC-') || idClean.startsWith('OCI-')) candidate = 'OBRA CIVIL'
    else if (idClean.includes('-SH-')) candidate = 'SHELTER'
    else if (idClean.includes('-SP-')) candidate = 'SPAT'
    else if (idClean.includes('-SF-')) candidate = 'SEGURIDAD FISICA'
    else if (idClean.includes('-HS-')) candidate = 'HOTSPOT'
    else if (idClean.includes('-IAO-')) candidate = 'IAO'
  }

  if (hitoObj[candidate]) return candidate

  // Búsqueda tolerante a tildes/mayúsculas dentro de las claves del hito
  for (const key of Object.keys(hitoObj)) {
    if (normalizarClaveSinTildes(key) === candidate) {
      return key
    }
  }
  return ''
}

function limpiarCodigoItem(rawItem) {
  const clean = String(rawItem || '').trim().toUpperCase()
  if (!clean || clean === '*' || clean === 'NULL') return ''
  // Ej: "B.00" -> "B"
  const mZero = clean.match(/^([A-Z0-9]+)\.0+$/)
  if (mZero) return mZero[1]
  return clean
}

function buscarSubItemEnMapa(subItemsMap, rawSub) {
  if (!subItemsMap || !rawSub) return null
  const clean = String(rawSub).trim().toUpperCase()
  if (!clean || clean === '*' || clean === 'NULL') return null

  // 1. Coincidencia exacta (ej: "3.01", "3.10", "4.02.1", "A.10", "4.1.1.14")
  if (subItemsMap[clean]) {
    return { codigo: clean, detalle: subItemsMap[clean] }
  }

  // Determinar si este bloque usa formato de 2 dígitos decimales (ej: 3.01..3.09)
  const keys = Object.keys(subItemsMap)
  const usaCeroIzquierda = keys.some(k => /^[A-Z0-9]+\.0\d$/.test(k))

  // 2. Restauración de decimales truncados por Excel/BD (ej: "3.1" -> "3.10", "10.7" -> "10.07")
  const mTwoSeg = clean.match(/^([A-Z0-9]+)\.(\d)$/)
  if (mTwoSeg) {
    const [, pref, dig] = mTwoSeg
    const trailingZero = `${pref}.${dig}0`
    if (subItemsMap[trailingZero]) {
      return { codigo: trailingZero, detalle: subItemsMap[trailingZero] }
    }
    const leadingZero = `${pref}.0${dig}`
    if (subItemsMap[leadingZero]) {
      return { codigo: leadingZero, detalle: subItemsMap[leadingZero] }
    }
  }

  // 2b. Si BD trae cero a la izquierda ("2.02") pero el catálogo usa 1 dígito ("2.2") sin ".0X" ni ".20"
  const mZeroLead = clean.match(/^([A-Z0-9]+)\.0(\d)$/)
  if (mZeroLead && !usaCeroIzquierda) {
    const [, pref, dig] = mZeroLead
    const shortCand = `${pref}.${dig}`
    if (subItemsMap[shortCand]) {
      return { codigo: shortCand, detalle: subItemsMap[shortCand] }
    }
  }

  // 3. Normalización de 3 o más segmentos (ej: "11.04.01" -> "11.04.1" o "4.2.1" -> "4.02.1")
  const parts = clean.split('.')
  if (parts.length === 3) {
    const [p1, p2, p3] = parts
    const p2Pad = /^\d$/.test(p2) ? `0${p2}` : p2
    const p2NoPad = /^\d+$/.test(p2) ? String(parseInt(p2, 10)) : p2
    const p3Trim = /^\d+$/.test(p3) ? String(parseInt(p3, 10)) : p3
    const p3Pad = /^\d$/.test(p3) ? `0${p3}` : p3
    const cands = [
      `${p1}.${p2Pad}.${p3Trim}`,
      `${p1}.${p2NoPad}.${p3Trim}`,
      `${p1}.${p2Pad}.${p3Pad}`
    ]
    for (const cand of cands) {
      if (subItemsMap[cand]) {
        return { codigo: cand, detalle: subItemsMap[cand] }
      }
    }
  }

  // 4. Incisos alfabéticos derivados de un sub-ítem (ej: "6.08.A" -> "6.08", "1.7 A" -> "1.7")
  const mLetterSuffix = clean.match(/^(.+?)(?:\s+|\.)([A-Z])$/)
  if (mLetterSuffix) {
    const baseSub = mLetterSuffix[1].trim()
    if (subItemsMap[baseSub]) {
      return { codigo: baseSub, detalle: subItemsMap[baseSub] }
    }
  }

  return null
}

function obtenerPrefijosCandidatosItem(sp) {
  if (!sp || !sp.includes('.')) return [sp].filter(Boolean)
  const parts = sp.split('.')
  const prefs = []
  for (let len = parts.length - 1; len >= 1; len--) {
    prefs.push(parts.slice(0, len).join('.'))
  }
  return prefs
}

/**
 * Compara dos textos ignorando mayúsculas, tildes, puntuación final y espacios múltiples
 * para evitar mostrar dos veces el mismo Detalle cuando la BD ya trae la misma glosa del protocolo.
 */
export function esMismoTextoProtocolo(textoA, textoB) {
  if (!textoA || !textoB) return false
  const norm = (s) => normalizarClaveSinTildes(s).replace(/[.;:,]+$/g, '')
  return norm(textoA) === norm(textoB)
}

/**
 * Resuelve la Descripción (vinculada al ITEM) y el Detalle (vinculado al SUB ITEM)
 * desde `src/data/catalogo_protocolos.json` para una observación dada.
 *
 * @param {Object} obs - Objeto de observación ({ hito, protocolo, item, sub_item, id_obs })
 * @returns {{
 *   hito: string,
 *   protocolo: string,
 *   itemCodigo: string,
 *   subItemCodigo: string,
 *   descripcionItem: string,
 *   detalleSubItem: string
 * } | null}
 */
export function resolverInfoProtocolo(obs) {
  if (!obs || typeof obs !== 'object') return null

  const hitoKey = resolverClaveHito(obs.hito, obs.id_obs)
  const hitoObj = catalogoProtocolos[hitoKey]
  if (!hitoObj) return null

  const protoKey = resolverClaveProtocolo(hitoObj, obs.protocolo, obs.id_obs)
  const protoObj = hitoObj[protoKey]
  if (!protoObj) return null

  const rawItem = limpiarCodigoItem(obs.item)
  const rawSub = String(obs.sub_item || '').trim().toUpperCase()

  // Soportar sub-ítems compuestos separados por "/" (ej: "12.01/12.04")
  const subParts = rawSub.includes('/')
    ? rawSub.split('/').map(s => s.trim()).filter(Boolean)
    : (rawSub ? [rawSub] : [])

  // Determinar el nodo de ITEM en el protocolo
  let itemKey = ''
  if (rawItem && protoObj[rawItem]) {
    itemKey = rawItem
  } else if (rawItem && rawItem.includes('.')) {
    const prefixFromItem = rawItem.split('.')[0]
    if (protoObj[prefixFromItem]) itemKey = prefixFromItem
  }

  if (!itemKey && subParts.length > 0 && subParts[0].includes('.')) {
    const prefixFromSub = subParts[0].split('.')[0]
    if (protoObj[prefixFromSub]) itemKey = prefixFromSub
  }

  let itemNode = itemKey ? protoObj[itemKey] : null

  // Resolver sub-ítem(s)
  const codigosResueltos = []
  const detallesResueltos = []

  for (const sp of subParts) {
    let match = itemNode ? buscarSubItemEnMapa(itemNode.sub_items, sp) : null

    // Respaldo: buscar por prefijos progresivos del sub-ítem en protoObj
    // (soporta tanto tippos item="3" con sub_item="10.03", como Seguridad Física item="4" con sub_item="4.3.1.3",
    // Networking item="1" con sub_item="1.2.3", o Shelter item="1" con sub_item="3")
    if (!match) {
      const prefijos = obtenerPrefijosCandidatosItem(sp)
      for (const altItemKey of prefijos) {
        if (protoObj[altItemKey]) {
          match = buscarSubItemEnMapa(protoObj[altItemKey].sub_items, sp)
          if (match) {
            itemKey = altItemKey
            itemNode = protoObj[altItemKey]
            break
          }
        }
      }
    }

    if (match) {
      codigosResueltos.push(match.codigo)
      detallesResueltos.push(match.detalle)
    } else if (!itemNode && protoObj[sp]) {
      // Ej. Seguridad Física con item="4", sub_item="4.3.1" (apunta directo al grupo 4.3.1 sin sub-nivel final)
      itemKey = sp
      itemNode = protoObj[sp]
    }
  }

  const descripcionItem = itemNode?.descripcion || ''
  const detalleSubItem = detallesResueltos.join(' / ')
  const subItemCodigo = codigosResueltos.length > 0
    ? codigosResueltos.join(' / ')
    : (rawSub && rawSub !== '*' && rawSub !== 'NULL' ? rawSub : '')

  if (!descripcionItem && !detalleSubItem) return null

  return {
    hito: hitoKey,
    protocolo: protoKey,
    itemCodigo: itemKey || rawItem,
    subItemCodigo,
    descripcionItem,
    detalleSubItem
  }
}

function esTextoSignificativo(val) {
  if (val === null || val === undefined) return false
  const s = String(val).trim()
  if (!s) return false
  const low = s.toLowerCase()
  if (s === '0' || s === '-' || s === '—' || s === '*' || low === 'null' || low === 'undefined') return false
  if (/^#[a-z¡!/?]+!?$/i.test(s)) return false // Filtra errores residuales de Excel (#VALUE!, #N/A, #REF!, #¡VALOR!)
  return true
}

function normalizarParaComparar(val) {
  if (!esTextoSignificativo(val)) return ''
  return normalizarClaveSinTildes(val).replace(/[.;:,]+$/g, '')
}

function textoContenidoEn(corto, largo) {
  const nCorto = normalizarParaComparar(corto)
  const nLargo = normalizarParaComparar(largo)
  if (!nCorto || !nLargo) return false
  return nCorto === nLargo || nLargo.includes(nCorto)
}

/**
 * Resuelve los metadatos geográficos del sitio (localidad, distrito, provincia, zona, cuadrilla)
 * con respaldo por prefijo de nodo (ej: AM-0222-HS01 -> AM-0222-A01).
 */
export function resolverDatosGeograficosSitio(idSitio, sitiosMap = {}) {
  if (!idSitio || !sitiosMap) return {}
  const exact = sitiosMap[idSitio]
  if (exact && (exact.provincia || exact.distrito || exact.localidad)) return exact

  const clean = String(idSitio).trim().toUpperCase()
  const parts = clean.split('-')
  if (parts.length >= 2) {
    const prefix = `${parts[0]}-${parts[1]}-`
    for (const [k, val] of Object.entries(sitiosMap)) {
      if (k.toUpperCase().startsWith(prefix) && (val?.provincia || val?.distrito || val?.localidad)) {
        return { ...(exact || {}), ...val }
      }
    }
  }
  return exact || {}
}

/**
 * Organiza los 16 campos oficiales de la Ficha Técnica de la Observación:
 * - Siempre visibles: Hito, Protocolo, Ítem (+ info JSON seguida), Sub-ítem (+ info JSON seguida).
 * - Condicionales (solo si tienen información): Código asignado, Localidad, Distrito, Provincia,
 *   Código de observación, Subsistema, Detalle, Comentario inicial, Comentario complementario,
 *   Comentario final, Acuerdo de subsanación y Comentario PRONATEL (deduplicando comentarios repetidos).
 */
export function construirFichaTecnicaEstructurada(obs, sitioInfo = {}) {
  if (!obs || typeof obs !== 'object') {
    return {
      hito: '—',
      protocolo: '—',
      subsistema: '',
      camposIdentidad: [],
      tarjetasCampos: [],
      itemRow: { asignado: '—', adicionalJson: '' },
      subItemRow: { asignado: '—', adicionalJson: '' },
      bloquesComentarios: []
    }
  }

  const infoProto = resolverInfoProtocolo(obs)

  // Campos de ubicación e identificación + Hito, Protocolo y Subsistema
  const codigoAsignado = esTextoSignificativo(obs.id_sitio) ? String(obs.id_sitio).trim() : ''
  const localidad = esTextoSignificativo(sitioInfo?.localidad || sitioInfo?.nombre_nodo)
    ? String(sitioInfo.localidad || sitioInfo.nombre_nodo).trim()
    : ''
  const distrito = esTextoSignificativo(sitioInfo?.distrito) ? String(sitioInfo.distrito).trim() : ''
  const provincia = esTextoSignificativo(sitioInfo?.provincia) ? String(sitioInfo.provincia).trim() : ''
  const codigoObservacion = esTextoSignificativo(obs.id_obs) ? String(obs.id_obs).trim() : ''

  // Hito y Protocolo SIEMPRE aparecen (solo toman el valor de la tabla observaciones, o '—' si está vacío)
  const hito = esTextoSignificativo(obs.hito) ? String(obs.hito).trim() : '—'
  const protocolo = esTextoSignificativo(obs.protocolo) ? String(obs.protocolo).trim() : '—'

  // Subsistema SOLO aparece si tiene información en la tabla observaciones
  const subsistema = esTextoSignificativo(obs.subsistema) ? String(obs.subsistema).trim() : ''

  const camposIdentidad = []
  if (codigoAsignado) {
    camposIdentidad.push({ key: 'codigo_asignado', label: 'Código Asignado', value: codigoAsignado, isCode: true })
  }
  if (localidad) {
    camposIdentidad.push({ key: 'localidad', label: 'Localidad', value: localidad })
  }
  if (distrito) {
    camposIdentidad.push({ key: 'distrito', label: 'Distrito', value: distrito })
  }
  if (provincia) {
    camposIdentidad.push({ key: 'provincia', label: 'Provincia', value: provincia })
  }
  if (codigoObservacion) {
    camposIdentidad.push({ key: 'codigo_obs', label: 'Código de Observación', value: codigoObservacion, isCode: true, highlight: true })
  }

  const tarjetasCampos = [
    ...camposIdentidad,
    { key: 'hito_protocolo', label: 'Hito · Protocolo', value: `${hito} · ${protocolo}`, wide: true },
    ...(subsistema ? [{ key: 'subsistema', label: 'Subsistema', value: subsistema, wide: true }] : [])
  ]

  // Ítem y Sub-ítem SIEMPRE aparecen: muestran el valor asignado en BD y, si existe info adicional en el JSON, la muestran seguido
  const rawItemAsignado = esTextoSignificativo(obs.item) ? String(obs.item).trim() : ''
  const rawSubAsignado = esTextoSignificativo(obs.sub_item) ? String(obs.sub_item).trim() : ''

  // Solo mostrar descripción del JSON en Ítem si la observación realmente tiene un Ítem asignado (o deducible de su sub-ítem numérico)
  const itemRow = {
    asignado: rawItemAsignado || '—',
    adicionalJson: infoProto?.descripcionItem || ''
  }

  const subItemRow = {
    asignado: rawSubAsignado || '—',
    adicionalJson: infoProto?.detalleSubItem || ''
  }

  // Bloques de texto en el orden solicitado (solo si tienen información en observaciones y sin duplicar comentarios idénticos):
  // 1. Detalle
  // 2. Comentario Inicial
  // 3. Comentario Complementario
  // 4. Comentario Final
  // 5. Acuerdo de Subsanación
  // 6. Comentario PRONATEL
  const bloquesComentarios = []
  const textosMostrados = []

  if (subItemRow.adicionalJson) {
    textosMostrados.push(subItemRow.adicionalJson)
  }

  const limpiarComentarioTexto = (rawVal) => String(rawVal)
    .replace(/\r\n/g, '\n')
    .replace(/\n{3,}/g, '\n\n')
    .trim()

  const yaMostrado = (txt) => textosMostrados.some(prev => textoContenidoEn(txt, prev))
  const pushComentarioUnico = (key, label, rawVal, boxClass) => {
    if (!esTextoSignificativo(rawVal)) return
    const clean = limpiarComentarioTexto(rawVal)
    if (yaMostrado(clean)) return
    bloquesComentarios.push({ key, label, text: clean, boxClass })
    textosMostrados.push(clean)
  }

  const det = esTextoSignificativo(obs.detalle) ? limpiarComentarioTexto(obs.detalle) : ''
  const ini = esTextoSignificativo(obs.comentario_inicial) ? limpiarComentarioTexto(obs.comentario_inicial) : ''
  const cc = esTextoSignificativo(obs.comentario_complementario) ? limpiarComentarioTexto(obs.comentario_complementario) : ''
  const cf = esTextoSignificativo(obs.comentario_final) ? limpiarComentarioTexto(obs.comentario_final) : ''
  const ac = esTextoSignificativo(obs.acuerdo_subsanacion) ? limpiarComentarioTexto(obs.acuerdo_subsanacion) : ''
  const cp = esTextoSignificativo(obs.comentario_pronatel) ? limpiarComentarioTexto(obs.comentario_pronatel) : ''
  const ucp = esTextoSignificativo(obs.ultimo_comentario_pronatel) ? limpiarComentarioTexto(obs.ultimo_comentario_pronatel) : ''

  // 1. Acuerdo de Subsanación (siempre arriba cuando tiene info en observaciones)
  if (ac) {
    bloquesComentarios.push({
      key: 'acuerdo_subsanacion',
      label: 'Acuerdo de Subsanación:',
      text: ac,
      boxClass: 'box-acuerdo'
    })
  }

  // 2. Detalle (si tiene info en observaciones y no repite exactamente el texto ya mostrado en Sub-ítem o Comentario Inicial)
  if (det && (!ini || normalizarParaComparar(det) !== normalizarParaComparar(ini))) {
    pushComentarioUnico('detalle', 'Detalle:', det, 'box-detalle')
  }

  // 3. Comentario Inicial
  if (ini) {
    pushComentarioUnico('comentario_inicial', 'Comentario Inicial:', ini, 'box-inicial')
  }

  // 4. Comentario Complementario (solo si no duplica Inicial, Final o PRONATEL)
  if (
    cc &&
    !textoContenidoEn(cc, ini) &&
    !textoContenidoEn(cc, cf) &&
    !textoContenidoEn(cc, cp)
  ) {
    pushComentarioUnico('comentario_complementario', 'Comentario Complementario:', cc, 'box-complementario')
  }

  // Evaluar duplicidad entre Comentario Final y Comentario PRONATEL
  const finalIgualPronatel = Boolean(cf && cp && normalizarParaComparar(cf) === normalizarParaComparar(cp))
  const finalContenidoEnPronatel = Boolean(cf && cp && !finalIgualPronatel && textoContenidoEn(cf, cp))
  const pronatelContenidoEnFinal = Boolean(cf && cp && !finalIgualPronatel && textoContenidoEn(cp, cf))

  // 5. Comentario Final
  if (cf) {
    if (finalIgualPronatel || pronatelContenidoEnFinal) {
      pushComentarioUnico('comentario_final', 'Comentario Final / PRONATEL:', cf, 'box-final')
    } else if (!finalContenidoEnPronatel) {
      pushComentarioUnico('comentario_final', 'Comentario Final:', cf, 'box-final')
    }
  }

  // 6. Comentario PRONATEL
  if (cp && !finalIgualPronatel && !pronatelContenidoEnFinal) {
    const labelPronatel = finalContenidoEnPronatel ? 'Comentario Final / PRONATEL:' : 'Comentario PRONATEL:'
    pushComentarioUnico('comentario_pronatel', labelPronatel, cp, 'box-pronatel')
  }

  // 7. Último Comentario de PRONATEL (siempre al final y remarcado con color propio)
  if (ucp) {
    bloquesComentarios.push({
      key: 'ultimo_comentario_pronatel',
      label: 'Último Comentario de PRONATEL (Nuevo):',
      text: ucp,
      boxClass: 'box-ultimo-pronatel'
    })
  }

  return {
    hito,
    protocolo,
    subsistema,
    infoProto,
    camposIdentidad,
    tarjetasCampos,
    itemRow,
    subItemRow,
    bloquesComentarios
  }
}

function normalizarSubItemParaAgrupacion(rawSub) {
  if (!esTextoSignificativo(rawSub)) return ''
  const clean = String(rawSub).trim().toUpperCase()
  if (clean === 'OTROS.00' || clean === 'OTROS') return 'OTROS'

  // Estandarizar trailing zero truncado (ej: "3.1" <-> "3.10", "10.7" <-> "10.07" -> pero "3.01" queda como "3.01")
  const m2 = clean.match(/^([A-Z0-9]+)\.(\d)$/)
  if (m2) {
    // Ver si en catálogo existe .X0 o .0X; si no, canonicalizar como X.Y0 / X.0Y según patrón
    // Para Obra Civil Hito 1: 3.1 es 3.10, 10.1 es 10.10, 10.7 es 10.07
    if (m2[2] === '1') return `${m2[1]}.10`
    return `${m2[1]}.0${m2[2]}`
  }
  const m3 = clean.match(/^([A-Z0-9]+)\.(\d{2})\.0*(\d+)$/)
  if (m3) {
    return `${m3[1]}.${m3[2]}.${m3[3]}`
  }
  return clean
}

function obtenerVariantesSubItem(rawSub) {
  if (!esTextoSignificativo(rawSub)) return []
  const raw = String(rawSub).trim()
  const upper = raw.toUpperCase()
  const set = new Set([raw, upper, raw.toLowerCase()])

  if (upper === 'OTROS' || upper === 'OTROS.00') {
    set.add('OTROS')
    set.add('Otros')
    set.add('otros')
    set.add('OTROS.00')
  }

  const m2OneDig = upper.match(/^([A-Z0-9]+)\.(\d)$/)
  if (m2OneDig) {
    set.add(`${m2OneDig[1]}.${m2OneDig[2]}0`)
    if (m2OneDig[2] !== '1') {
      set.add(`${m2OneDig[1]}.0${m2OneDig[2]}`)
    }
  }

  const m2TwoDig = upper.match(/^([A-Z0-9]+)\.(\d)0$/)
  if (m2TwoDig) {
    set.add(`${m2TwoDig[1]}.${m2TwoDig[2]}`)
  }

  const m2ZeroLead = upper.match(/^([A-Z0-9]+)\.0(\d)$/)
  if (m2ZeroLead && m2ZeroLead[2] !== '1') {
    set.add(`${m2ZeroLead[1]}.${m2ZeroLead[2]}`)
  }

  const m3 = upper.match(/^([A-Z0-9]+)\.(\d{2})\.0*(\d+)$/)
  if (m3) {
    set.add(`${m3[1]}.${m3[2]}.${m3[3]}`)
    if (m3[3].length === 1) {
      set.add(`${m3[1]}.${m3[2]}.0${m3[3]}`)
    }
  }

  return Array.from(set)
}

function obtenerVariantesProtocolo(rawProto) {
  if (!esTextoSignificativo(rawProto)) return []
  const raw = String(rawProto).trim()
  const norm = normalizarClaveSinTildes(raw)
  const grupos = {
    'OBRA CIVIL': ['OBRA CIVIL', 'Obra Civil', 'OBRAS CIVILES'],
    'OBRAS CIVILES': ['OBRA CIVIL', 'Obra Civil', 'OBRAS CIVILES'],
    'SEGURIDAD FISICA': ['Seguridad Fisica', 'SEGURIDAD FÍSICA', 'seguridad Fisica', 'Seguridad Física', 'SEGURIDAD FISICA'],
    'ENERGIA': ['Energia', 'ENERGIA', 'Energía', 'ENERGÍA'],
    'CLIMATIZACION': ['Climatización', 'Climatizacion', 'CLIMATIZACIÓN', 'CLIMATIZACION'],
    'CAMARAS Y SENSORES': ['CAMARAS Y SENSORES', 'Cámaras y Sensores', 'Camaras y Sensores'],
    'CABLEADO ESTRUCTURADO': ['Cableado Estructurado', 'CABLEADO ESTRUCTURADO'],
    'ENLACE MICROONDAS': ['Enlace Microondas', 'ENLACE MICROONDAS']
  }
  const set = new Set([raw, ...(grupos[norm] || [raw.toUpperCase()])])
  return Array.from(set)
}

/**
 * Construye la clave normalizada (Hito + Protocolo + Ítem + Sub-ítem) para buscar observaciones
 * equivalentes en todo el proyecto.
 */
export function obtenerClaveAgrupacionProtocolo(obs) {
  if (!obs || typeof obs !== 'object') return null
  const hito = esTextoSignificativo(obs.hito) ? String(obs.hito).trim() : ''
  const protocolo = esTextoSignificativo(obs.protocolo) ? String(obs.protocolo).trim() : ''
  const item = esTextoSignificativo(obs.item) ? limpiarCodigoItem(obs.item) : ''
  const subItemRaw = esTextoSignificativo(obs.sub_item) ? String(obs.sub_item).trim() : ''

  if (!hito || !protocolo || (!item && !subItemRaw)) return null

  const protoNorm = normalizarClaveSinTildes(protocolo) === 'OBRAS CIVILES' ? 'OBRA CIVIL' : normalizarClaveSinTildes(protocolo)
  const subItemNorm = normalizarSubItemParaAgrupacion(subItemRaw)
  const variantesProtocolo = obtenerVariantesProtocolo(protocolo)
  const variantesSubItem = obtenerVariantesSubItem(subItemRaw)

  const itemDisplay = item || (subItemRaw.includes('.') ? subItemRaw.split('.')[0].toUpperCase() : '')

  return {
    hito,
    hitoNorm: normalizarClaveSinTildes(hito),
    protocolo,
    protoNorm,
    variantesProtocolo,
    item,
    itemDisplay,
    subItemRaw,
    subItemNorm,
    variantesSubItem
  }
}

/**
 * Valida en memoria que una observación candidata pertenezca exactamente
 * al mismo Hito, Protocolo, Ítem y Sub-ítem que la clave base.
 */
export function perteneceMismaPartida(clave, candidato) {
  if (!clave || !candidato) return false
  const hNorm = normalizarClaveSinTildes(candidato.hito)
  if (hNorm !== clave.hitoNorm) return false

  let pNorm = normalizarClaveSinTildes(candidato.protocolo)
  if (pNorm === 'OBRAS CIVILES') pNorm = 'OBRA CIVIL'
  if (pNorm !== clave.protoNorm) return false

  const subNorm = normalizarSubItemParaAgrupacion(candidato.sub_item)
  if (clave.subItemNorm) {
    if (subNorm !== clave.subItemNorm) return false
  } else if (subNorm) {
    return false
  }

  const itemNorm = esTextoSignificativo(candidato.item) ? limpiarCodigoItem(candidato.item) : ''
  if (clave.item && itemNorm) {
    // Si ambos tienen item definido, deben coincidir (salvo error menor de prefijo como 3.1 vs 3 cuando sub_item ya coincidió)
    const basePref = clave.item.split('.')[0]
    const candPref = itemNorm.split('.')[0]
    if (clave.item !== itemNorm && basePref !== candPref) return false
  }

  return true
}
