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
 * Organiza la información técnica de una observación eliminando textos redundantes o duplicados
 * entre Subsistema / Ítem / Sub-ítem y entre Detalle / Comentario Inicial / Complementario / Final / PRONATEL.
 */
export function construirFichaTecnicaEstructurada(obs) {
  if (!obs || typeof obs !== 'object') {
    return {
      hito: '—',
      protocolo: '—',
      filasPartida: [],
      bloquesComentarios: []
    }
  }

  const infoProto = resolverInfoProtocolo(obs)
  const hito = esTextoSignificativo(obs.hito) ? String(obs.hito).trim() : (infoProto?.hito || '—')
  const protocolo = esTextoSignificativo(obs.protocolo) ? String(obs.protocolo).trim() : (infoProto?.protocolo || '—')

  const rawItem = esTextoSignificativo(obs.item) ? limpiarCodigoItem(obs.item) : ''
  const rawSub = esTextoSignificativo(obs.sub_item) ? String(obs.sub_item).trim().toUpperCase() : ''
  const rawSubsistema = esTextoSignificativo(obs.subsistema) ? String(obs.subsistema).trim() : ''

  const itemCodigo = infoProto?.itemCodigo || rawItem
  const subItemCodigo = infoProto?.subItemCodigo || rawSub
  const itemDescripcion = infoProto?.descripcionItem || rawSubsistema || ''
  const subItemDetalle = infoProto?.detalleSubItem || ''

  // Construir filas limpias de partida técnica (Ítem y Sub-ítem) sin repetir "OTROS" ni cajas vacías
  const filasPartida = []

  const esOtrosGenerico =
    (!itemCodigo || itemCodigo === 'OTROS') &&
    (!subItemCodigo || subItemCodigo === 'OTROS') &&
    (!itemDescripcion || normalizarParaComparar(itemDescripcion) === 'OTROS') &&
    !subItemDetalle

  if (esOtrosGenerico) {
    if (rawSubsistema || rawSub || rawItem) {
      filasPartida.push({
        key: 'partida-otros',
        badge: 'Partida / Subsistema',
        texto: rawSubsistema || rawSub || rawItem
      })
    }
  } else {
    const subEsRedundanteConItem =
      !subItemDetalle &&
      (!subItemCodigo || subItemCodigo === itemCodigo || normalizarParaComparar(subItemCodigo) === normalizarParaComparar(itemDescripcion))

    // Si aún no hay glosa de sub-ítem en catálogo (ej. Hito 3), combinar "Ítem 6 · Sub 6.12" en una sola fila limpia
    const combinarCodigosEnUnaFila = !subItemDetalle && !subEsRedundanteConItem && Boolean(subItemCodigo)

    if (itemCodigo || itemDescripcion || combinarCodigosEnUnaFila) {
      let badgeItem = itemCodigo ? `Ítem ${itemCodigo}` : 'Subsistema'
      if (combinarCodigosEnUnaFila) {
        badgeItem = itemCodigo ? `Ítem ${itemCodigo} · ${subItemCodigo}` : `Sub-ítem ${subItemCodigo}`
      }
      filasPartida.push({
        key: 'item',
        badge: badgeItem,
        texto: itemDescripcion || (itemCodigo ? `Partida ${itemCodigo}` : subItemCodigo)
      })
    }

    // Si en BD había un subsistema distinto a la Descripción oficial del Ítem, conservarlo sin perder info
    if (
      rawSubsistema &&
      infoProto?.descripcionItem &&
      !textoContenidoEn(rawSubsistema, infoProto.descripcionItem) &&
      !textoContenidoEn(infoProto.descripcionItem, rawSubsistema)
    ) {
      filasPartida.push({
        key: 'subsistema-extra',
        badge: 'Subsistema',
        texto: rawSubsistema
      })
    }

    if (subItemDetalle) {
      filasPartida.push({
        key: 'subitem',
        badge: subItemCodigo ? `Sub-ítem ${subItemCodigo}` : 'Sub-ítem',
        texto: subItemDetalle
      })
    }
  }

  // Construir bloques de expediente/comentarios eliminando duplicados exactos o contenidos
  const bloquesComentarios = []
  const textosYaMostrados = []

  if (subItemDetalle) {
    textosYaMostrados.push(subItemDetalle)
  }

  const yaFueMostrado = (txt) => textosYaMostrados.some(prev => textoContenidoEn(txt, prev))
  const registrarBloque = (key, label, rawText, boxClass) => {
    if (!esTextoSignificativo(rawText)) return
    const clean = String(rawText).trim()
    if (yaFueMostrado(clean)) return
    bloquesComentarios.push({ key, label, text: clean, boxClass })
    textosYaMostrados.push(clean)
  }

  // 1. Acuerdo de Subsanación (prioridad operativa arriba)
  if (esTextoSignificativo(obs.acuerdo_subsanacion)) {
    const ac = String(obs.acuerdo_subsanacion).trim()
    bloquesComentarios.push({
      key: 'acuerdo',
      label: 'Acuerdo de Subsanación:',
      text: ac,
      boxClass: 'box-acuerdo'
    })
  }

  // 2. Detalle específico de la observación vs Comentario Inicial (sin duplicar con glosa del sub-ítem ni entre sí)
  const det = esTextoSignificativo(obs.detalle) ? String(obs.detalle).trim() : ''
  const ini = esTextoSignificativo(obs.comentario_inicial) ? String(obs.comentario_inicial).trim() : ''

  if (det && ini && normalizarParaComparar(det) === normalizarParaComparar(ini)) {
    registrarBloque('inicial', 'Observación Inicial (Expediente):', ini, 'box-inicial')
  } else {
    if (det) {
      registrarBloque('detalle', 'Observación Específica:', det, 'box-detalle')
    }
    if (ini) {
      registrarBloque('inicial', 'Comentario Inicial (Expediente):', ini, 'box-inicial')
    }
  }

  // 3. Seguimiento Final y PRONATEL (unifica los >4,100 registros donde ambos textos son idénticos o uno incluye al otro)
  const cf = esTextoSignificativo(obs.comentario_final) ? String(obs.comentario_final).trim() : ''
  const cp = esTextoSignificativo(obs.comentario_pronatel) ? String(obs.comentario_pronatel).trim() : ''
  const cc = esTextoSignificativo(obs.comentario_complementario) ? String(obs.comentario_complementario).trim() : ''

  // Verificar primero si Comentario Complementario aporta algo distinto a Inicial, Final y PRONATEL
  if (
    cc &&
    !textoContenidoEn(cc, ini) &&
    !textoContenidoEn(cc, cf) &&
    !textoContenidoEn(cc, cp)
  ) {
    registrarBloque('complementario', 'Comentario Complementario:', cc, 'box-complementario')
  }

  if (cf && cp) {
    if (normalizarParaComparar(cf) === normalizarParaComparar(cp)) {
      registrarBloque('final_pronatel', 'Seguimiento Final / PRONATEL:', cf, 'box-final')
    } else if (textoContenidoEn(cf, cp)) {
      // Comentario PRONATEL ya contiene el historial de Comentario Final + actualización nueva
      registrarBloque('final_pronatel', 'Seguimiento Final / PRONATEL:', cp, 'box-pronatel')
    } else if (textoContenidoEn(cp, cf)) {
      registrarBloque('final_pronatel', 'Seguimiento Final / PRONATEL:', cf, 'box-final')
    } else {
      registrarBloque('final', 'Comentario Final:', cf, 'box-final')
      registrarBloque('pronatel', 'Comentario PRONATEL:', cp, 'box-pronatel')
    }
  } else if (cf) {
    registrarBloque('final', 'Comentario Final:', cf, 'box-final')
  } else if (cp) {
    registrarBloque('pronatel', 'Comentario PRONATEL:', cp, 'box-pronatel')
  }

  return {
    hito,
    protocolo,
    infoProto,
    filasPartida,
    bloquesComentarios
  }
}
