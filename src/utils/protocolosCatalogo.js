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
    'CAMARAS Y SENSORES': 'CAMARAS Y SENSORES'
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

  // 1. Coincidencia exacta (ej: "3.01", "3.10", "4.02.1", "A.10")
  if (subItemsMap[clean]) {
    return { codigo: clean, detalle: subItemsMap[clean] }
  }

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

  // 3. Normalización de 3 segmentos (ej: "11.04.01" -> "11.04.1" o "4.2.1" -> "4.02.1")
  const parts = clean.split('.')
  if (parts.length === 3) {
    const [p1, p2, p3] = parts
    const p2Pad = /^\d$/.test(p2) ? `0${p2}` : p2
    const p3Trim = /^\d+$/.test(p3) ? String(parseInt(p3, 10)) : p3
    const cand3 = `${p1}.${p2Pad}.${p3Trim}`
    if (subItemsMap[cand3]) {
      return { codigo: cand3, detalle: subItemsMap[cand3] }
    }
  }

  return null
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

    // Respaldo: si el campo `item` en BD tenía un error de tipeo (ej. item="3", sub_item="10.03"),
    // buscar en el item deducido por el prefijo del sub_item ("10")
    if (!match && sp.includes('.')) {
      const altItemKey = sp.split('.')[0]
      if (protoObj[altItemKey]) {
        match = buscarSubItemEnMapa(protoObj[altItemKey].sub_items, sp)
        if (match && !itemNode) {
          itemKey = altItemKey
          itemNode = protoObj[altItemKey]
        }
      }
    }

    if (match) {
      codigosResueltos.push(match.codigo)
      detallesResueltos.push(match.detalle)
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

  const tarjetasCampos = []
  if (codigoAsignado) {
    tarjetasCampos.push({ key: 'codigo_asignado', label: 'Código Asignado', value: codigoAsignado, isCode: true })
  }
  if (localidad) {
    tarjetasCampos.push({ key: 'localidad', label: 'Localidad', value: localidad })
  }
  if (distrito) {
    tarjetasCampos.push({ key: 'distrito', label: 'Distrito', value: distrito })
  }
  if (provincia) {
    tarjetasCampos.push({ key: 'provincia', label: 'Provincia', value: provincia })
  }
  if (codigoObservacion) {
    tarjetasCampos.push({ key: 'codigo_obs', label: 'Código de Observación', value: codigoObservacion, isCode: true, highlight: true })
  }

  // Siempre visibles: Hito y Protocolo
  tarjetasCampos.push({ key: 'hito', label: 'Hito', value: hito })
  tarjetasCampos.push({ key: 'protocolo', label: 'Protocolo', value: protocolo })

  if (subsistema) {
    tarjetasCampos.push({ key: 'subsistema', label: 'Subsistema', value: subsistema, wide: true })
  }

  // Ítem y Sub-ítem SIEMPRE aparecen: muestran el valor asignado en BD y, si existe info adicional en el JSON, la muestran seguido
  const rawItemAsignado = esTextoSignificativo(obs.item) ? String(obs.item).trim() : ''
  const rawSubAsignado = esTextoSignificativo(obs.sub_item) ? String(obs.sub_item).trim() : ''

  // Solo mostrar descripción del JSON en Ítem si la observación realmente tiene un Ítem asignado (o deducible de su sub-ítem numérico)
  const itemRow = {
    asignado: rawItemAsignado || '—',
    adicionalJson: rawItemAsignado && infoProto?.descripcionItem ? infoProto.descripcionItem : ''
  }

  const subItemRow = {
    asignado: rawSubAsignado || '—',
    adicionalJson: rawSubAsignado && infoProto?.detalleSubItem ? infoProto.detalleSubItem : ''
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

  const yaMostrado = (txt) => textosMostrados.some(prev => textoContenidoEn(txt, prev))
  const pushComentarioUnico = (key, label, rawVal, boxClass) => {
    if (!esTextoSignificativo(rawVal)) return
    const clean = String(rawVal).trim()
    if (yaMostrado(clean)) return
    bloquesComentarios.push({ key, label, text: clean, boxClass })
    textosMostrados.push(clean)
  }

  const det = esTextoSignificativo(obs.detalle) ? String(obs.detalle).trim() : ''
  const ini = esTextoSignificativo(obs.comentario_inicial) ? String(obs.comentario_inicial).trim() : ''
  const cc = esTextoSignificativo(obs.comentario_complementario) ? String(obs.comentario_complementario).trim() : ''
  const cf = esTextoSignificativo(obs.comentario_final) ? String(obs.comentario_final).trim() : ''
  const ac = esTextoSignificativo(obs.acuerdo_subsanacion) ? String(obs.acuerdo_subsanacion).trim() : ''
  const cp = esTextoSignificativo(obs.comentario_pronatel) ? String(obs.comentario_pronatel).trim() : ''

  // 1. Detalle (si tiene info en observaciones y no repite exactamente el texto ya mostrado en Sub-ítem o Comentario Inicial)
  if (det && (!ini || normalizarParaComparar(det) !== normalizarParaComparar(ini))) {
    pushComentarioUnico('detalle', 'Detalle:', det, 'box-detalle')
  }

  // 2. Comentario Inicial
  if (ini) {
    pushComentarioUnico('comentario_inicial', 'Comentario Inicial:', ini, 'box-inicial')
  }

  // 3. Comentario Complementario (solo si no duplica Inicial, Final o PRONATEL)
  if (
    cc &&
    !textoContenidoEn(cc, ini) &&
    !textoContenidoEn(cc, cf) &&
    !textoContenidoEn(cc, cp)
  ) {
    pushComentarioUnico('comentario_complementario', 'Comentario Complementario:', cc, 'box-complementario')
  }

  // Evaluar duplicidad entre Comentario Final y Comentario PRONATEL respetando la posición de Acuerdo de Subsanación
  const finalIgualPronatel = Boolean(cf && cp && normalizarParaComparar(cf) === normalizarParaComparar(cp))
  const finalContenidoEnPronatel = Boolean(cf && cp && !finalIgualPronatel && textoContenidoEn(cf, cp))
  const pronatelContenidoEnFinal = Boolean(cf && cp && !finalIgualPronatel && textoContenidoEn(cp, cf))

  // 4. Comentario Final
  if (cf) {
    if (finalIgualPronatel || pronatelContenidoEnFinal) {
      pushComentarioUnico('comentario_final', 'Comentario Final / PRONATEL:', cf, 'box-final')
    } else if (!finalContenidoEnPronatel) {
      pushComentarioUnico('comentario_final', 'Comentario Final:', cf, 'box-final')
    }
  }

  // 5. Acuerdo de Subsanación (siempre se muestra cuando tiene info en observaciones)
  if (ac) {
    bloquesComentarios.push({
      key: 'acuerdo_subsanacion',
      label: 'Acuerdo de Subsanación:',
      text: ac,
      boxClass: 'box-acuerdo'
    })
  }

  // 6. Comentario PRONATEL
  if (cp && !finalIgualPronatel && !pronatelContenidoEnFinal) {
    const labelPronatel = finalContenidoEnPronatel ? 'Comentario Final / PRONATEL:' : 'Comentario PRONATEL:'
    pushComentarioUnico('comentario_pronatel', labelPronatel, cp, 'box-pronatel')
  }

  return {
    hito,
    protocolo,
    infoProto,
    tarjetasCampos,
    itemRow,
    subItemRow,
    bloquesComentarios
  }
}
