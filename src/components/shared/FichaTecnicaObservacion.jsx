import { useState, useEffect, useMemo } from 'react'
import { Info, Layers, ChevronDown, ChevronUp, ArrowUpRight, Loader2 } from 'lucide-react'
import { fetchObservacionesRelacionadas } from '../../services/observacionesService'
import {
  construirFichaTecnicaEstructurada,
  resolverDatosGeograficosSitio
} from '../../utils/protocolosCatalogo'
import { normalizarEstadoObservacion } from '../../shared/reportesCore'
import { estadoCovepaBadge } from '../../utils/helpers'

export default function FichaTecnicaObservacion({
  obs,
  sitioInfo = {},
  sitiosMap = {},
  onSelectRelacionada = null,
  showSectionTitle = true,
  compact = false
}) {
  const [relLoading, setRelLoading] = useState(false)
  const [relClave, setRelClave] = useState(null)
  const [relacionadas, setRelacionadas] = useState([])
  const [relScope, setRelScope] = useState('ALL') // 'ALL' | 'SITE' | 'OTHER'
  const [relEstadoFilter, setRelEstadoFilter] = useState('ALL')
  const [showAllRel, setShowAllRel] = useState(false)

  const ficha = useMemo(
    () => construirFichaTecnicaEstructurada(obs, sitioInfo),
    [obs, sitioInfo]
  )

  useEffect(() => {
    let active = true
    if (!obs?.id_obs) {
      setRelacionadas([])
      setRelClave(null)
      return () => { active = false }
    }

    setRelLoading(true)
    setRelScope('ALL')
    setRelEstadoFilter('ALL')
    setShowAllRel(false)

    fetchObservacionesRelacionadas(obs)
      .then(({ clave, data }) => {
        if (!active) return
        setRelClave(clave)
        setRelacionadas(data || [])
      })
      .catch(err => {
        console.warn('[FICHA-REL] Error cargando observaciones relacionadas:', err)
        if (active) setRelacionadas([])
      })
      .finally(() => {
        if (active) setRelLoading(false)
      })

    return () => { active = false }
  }, [obs?.id_obs, obs?.id_sitio, obs?.hito, obs?.protocolo, obs?.item, obs?.sub_item])

  // Normalizar estados y contar resumen para filtros rápidos
  const relacionadasEnriquecidas = useMemo(() => {
    return (relacionadas || []).map(item => {
      const estadoNorm = normalizarEstadoObservacion(item.estado_covepa, Boolean(item.fecha_subsanacion))
      const geo = resolverDatosGeograficosSitio(item.id_sitio, sitiosMap)
      const loc = geo?.localidad || geo?.nombre_nodo || ''
      const esMismoSitio = Boolean(obs?.id_sitio && item.id_sitio === obs.id_sitio)
      return {
        ...item,
        estadoNorm,
        localidad: loc,
        esMismoSitio
      }
    })
  }, [relacionadas, sitiosMap, obs?.id_sitio])

  const countsPorAlcance = useMemo(() => {
    let mismoSitio = 0
    let otrosSitios = 0
    relacionadasEnriquecidas.forEach(r => {
      if (r.esMismoSitio) mismoSitio++
      else otrosSitios++
    })
    return { total: relacionadasEnriquecidas.length, mismoSitio, otrosSitios }
  }, [relacionadasEnriquecidas])

  const countsPorEstado = useMemo(() => {
    const map = {}
    relacionadasEnriquecidas.forEach(r => {
      if (relScope === 'SITE' && !r.esMismoSitio) return
      if (relScope === 'OTHER' && r.esMismoSitio) return
      map[r.estadoNorm] = (map[r.estadoNorm] || 0) + 1
    })
    return Object.entries(map).sort((a, b) => b[1] - a[1])
  }, [relacionadasEnriquecidas, relScope])

  const relacionadasFiltradas = useMemo(() => {
    return relacionadasEnriquecidas.filter(r => {
      if (relScope === 'SITE' && !r.esMismoSitio) return false
      if (relScope === 'OTHER' && r.esMismoSitio) return false
      if (relEstadoFilter !== 'ALL' && r.estadoNorm !== relEstadoFilter) return false
      return true
    })
  }, [relacionadasEnriquecidas, relScope, relEstadoFilter])

  const limitInicial = compact ? 6 : 9
  const visibles = showAllRel ? relacionadasFiltradas : relacionadasFiltradas.slice(0, limitInicial)
  const restantes = Math.max(0, relacionadasFiltradas.length - visibles.length)

  if (!obs) return null

  return (
    <div className="ficha-tecnica-container">
      {showSectionTitle && (
        <div className="obs-modal-section-title">
          <Info size={14} /> Ficha Técnica de la Observación
        </div>
      )}

      {/* 1. Identificación y Ubicación Territorial (solo campos con datos) */}
      {ficha.camposIdentidad.length > 0 && (
        <div className="ficha-meta-strip">
          {ficha.camposIdentidad.map(campo => (
            <div key={campo.key} className="obs-meta-card">
              <span className="obs-meta-label">{campo.label}</span>
              <span
                className={`obs-meta-value${campo.isCode ? ' ficha-tabular' : ''}${campo.highlight ? ' ficha-code-highlight' : ''}`}
              >
                {campo.value}
              </span>
            </div>
          ))}
        </div>
      )}

      {/* 2. Tarjeta Unificada de Clasificación Técnica (Hito, Protocolo, Subsistema, Ítem y Sub-ítem) */}
      <div className="ficha-protocolo-card">
        <div className="ficha-protocolo-header">
          <div className="ficha-protocolo-header-tags">
            <span className="ficha-hito-pill">{ficha.hito}</span>
            <span className="ficha-proto-name">Protocolo: {ficha.protocolo}</span>
          </div>
          {ficha.subsistema && (
            <span className="ficha-subsistema-pill" title={`Subsistema: ${ficha.subsistema}`}>
              Subsistema: <strong>{ficha.subsistema}</strong>
            </span>
          )}
        </div>

        <div className="ficha-protocolo-rows">
          <div className="ficha-protocolo-row">
            <span className="ficha-proto-code-pill">Ítem</span>
            <span className={`ficha-proto-text${ficha.itemRow.asignado === '—' ? ' is-muted' : ''}`}>
              <strong className={`ficha-tabular${ficha.itemRow.asignado === '—' ? ' is-muted' : ' is-accent'}`}>
                {ficha.itemRow.asignado}
              </strong>
              {ficha.itemRow.adicionalJson
                ? ` — ${ficha.itemRow.adicionalJson}`
                : <span className="ficha-no-catalog"> — Sin información en el catálogo de protocolos</span>}
            </span>
          </div>

          <div className="ficha-protocolo-row">
            <span className="ficha-proto-code-pill">Sub-ítem</span>
            <span className={`ficha-proto-text${ficha.subItemRow.asignado === '—' ? ' is-muted' : ''}`}>
              <strong className={`ficha-tabular${ficha.subItemRow.asignado === '—' ? ' is-muted' : ' is-accent'}`}>
                {ficha.subItemRow.asignado}
              </strong>
              {ficha.subItemRow.adicionalJson
                ? ` — ${ficha.subItemRow.adicionalJson}`
                : <span className="ficha-no-catalog"> — Sin información en el catálogo de protocolos</span>}
            </span>
          </div>
        </div>
      </div>

      {/* 3. Bloques del Expediente Técnico y Comentarios (sin duplicados y solo si tienen datos) */}
      {ficha.bloquesComentarios.length > 0 && (
        <div className="prog-obs-blocks-wrap">
          {ficha.bloquesComentarios.map(bloque => (
            <div key={bloque.key} className={`obs-content-box ${bloque.boxClass}`}>
              <span className="box-label">{bloque.label}</span>
              <div className="box-body-text ficha-preline">{bloque.text}</div>
            </div>
          ))}
        </div>
      )}

      {/* 4. Observaciones con el mismo Hito, Protocolo, Ítem y Sub-ítem */}
      {(relLoading || relClave) && (
        <div className="ficha-relacionadas-card">
          <div className="ficha-relacionadas-header">
            <div className="ficha-relacionadas-title-group">
              <Layers size={14} color="#003060" />
              <span className="ficha-relacionadas-title">
                Observaciones con el mismo Hito, Protocolo, Ítem y Sub-ítem
              </span>
              {!relLoading && (
                <span className="ficha-relacionadas-count ficha-tabular">
                  {countsPorAlcance.total}
                </span>
              )}
            </div>

            {!relLoading && countsPorAlcance.total > 0 && (
              <div className="ficha-rel-scope-tabs">
                <button
                  type="button"
                  className={`ficha-rel-scope-btn${relScope === 'ALL' ? ' active' : ''}`}
                  onClick={() => { setRelScope('ALL'); setRelEstadoFilter('ALL'); setShowAllRel(false) }}
                >
                  Todas ({countsPorAlcance.total})
                </button>
                <button
                  type="button"
                  className={`ficha-rel-scope-btn${relScope === 'SITE' ? ' active' : ''}`}
                  onClick={() => { setRelScope('SITE'); setRelEstadoFilter('ALL'); setShowAllRel(false) }}
                >
                  Mismo sitio ({countsPorAlcance.mismoSitio})
                </button>
                <button
                  type="button"
                  className={`ficha-rel-scope-btn${relScope === 'OTHER' ? ' active' : ''}`}
                  onClick={() => { setRelScope('OTHER'); setRelEstadoFilter('ALL'); setShowAllRel(false) }}
                >
                  Otros sitios ({countsPorAlcance.otrosSitios})
                </button>
              </div>
            )}
          </div>

          {relLoading ? (
            <div className="ficha-rel-empty">
              <Loader2 size={14} className="spinning" />
              <span>Buscando observaciones equivalentes en el proyecto...</span>
            </div>
          ) : countsPorAlcance.total === 0 ? (
            <div className="ficha-rel-empty">
              <span>No existen otras observaciones registradas con esta misma partida técnica.</span>
            </div>
          ) : (
            <div className="ficha-rel-body">
              {/* Filtros rápidos por estado */}
              {countsPorEstado.length > 1 && (
                <div className="ficha-rel-status-bar">
                  <button
                    type="button"
                    className={`ficha-rel-status-chip${relEstadoFilter === 'ALL' ? ' active' : ''}`}
                    onClick={() => setRelEstadoFilter('ALL')}
                  >
                    Todos
                  </button>
                  {countsPorEstado.map(([estado, cnt]) => (
                    <button
                      key={estado}
                      type="button"
                      className={`ficha-rel-status-chip${relEstadoFilter === estado ? ' active' : ''}`}
                      onClick={() => setRelEstadoFilter(prev => prev === estado ? 'ALL' : estado)}
                      title={`Filtrar observaciones en estado ${estado}`}
                    >
                      <span>{estado}</span>
                      <strong className="ficha-tabular">{cnt}</strong>
                    </button>
                  ))}
                </div>
              )}

              {/* Grilla de tarjetas clicables (código + estado + sitio) */}
              {visibles.length === 0 ? (
                <div className="ficha-rel-empty">
                  <span>
                    {relScope === 'SITE'
                      ? 'No hay otras observaciones de esta misma partida en este sitio.'
                      : relScope === 'OTHER'
                        ? 'No hay otras observaciones de esta misma partida en otros sitios.'
                        : 'No hay observaciones que coincidan con el filtro seleccionado.'}
                  </span>
                </div>
              ) : (
                <div className="ficha-rel-grid">
                  {visibles.map(item => (
                    <button
                      key={`${item.id_obs}-${item.id_sitio}`}
                      type="button"
                      className={`ficha-rel-item-card${item.esMismoSitio ? ' is-same-site' : ''}`}
                      onClick={() => onSelectRelacionada && onSelectRelacionada(item)}
                      title={`Abrir detalles de ${item.id_obs} (${item.id_sitio}${item.localidad ? ` · ${item.localidad}` : ''})`}
                    >
                      <div className="ficha-rel-item-top">
                        <span className="ficha-rel-item-code ficha-tabular">{item.id_obs}</span>
                        <span className={`estado-badge ficha-rel-item-badge ${estadoCovepaBadge(item.estadoNorm)}`}>
                          {item.estadoNorm}
                        </span>
                      </div>
                      <div className="ficha-rel-item-bottom">
                        <span className="ficha-rel-item-site ficha-tabular">
                          {item.id_sitio}{item.localidad ? ` · ${item.localidad}` : ''}
                        </span>
                        <span className="ficha-rel-item-go">
                          {item.esMismoSitio && <span className="ficha-rel-same-tag">Mismo sitio</span>}
                          <ArrowUpRight size={13} />
                        </span>
                      </div>
                    </button>
                  ))}
                </div>
              )}

              {relacionadasFiltradas.length > limitInicial && (
                <div className="ficha-rel-footer">
                  <button
                    type="button"
                    className="ficha-rel-toggle-more"
                    onClick={() => setShowAllRel(prev => !prev)}
                  >
                    {showAllRel ? (
                      <>
                        <span>Mostrar menos</span>
                        <ChevronUp size={14} />
                      </>
                    ) : (
                      <>
                        <span>Ver {restantes} observaciones más</span>
                        <ChevronDown size={14} />
                      </>
                    )}
                  </button>
                </div>
              )}
            </div>
          )}
        </div>
      )}
    </div>
  )
}
