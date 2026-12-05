import { useState, useEffect, useMemo, useRef } from 'react'
import {
  Clock, X, MapPin, Users, RefreshCw, MessageSquare, ArrowRight
} from 'lucide-react'
import { supabase } from '../../lib/supabase'
import { getTimelineActividadTecnico } from '../../services/actividadService'
import { DEFAULT_CUADRILLAS_CONFIG } from '../../services/personalService'
import { formatPrimerNombrePrimerApellido } from '../../utils/helpers'
import { usePresentationMode } from '../../context/PresentationContext'

/**
 * Modal Ejecutivo: Línea de Actividad Horizontal de la Cuadrilla
 * Muestra visualmente a lo largo de un carril horizontal en qué momento exacto
 * la cuadrilla ha estado pidiendo validaciones y moviendo observaciones.
 * Cumple con el estándar tipográfico Inter y la Regla 1 (LOCALIDAD al lado de CÓDIGO DE SITIO).
 */
export default function ModalTimelineTecnico({
  tecnico,
  cuadrilla,
  integrantes = [],
  fecha,
  siteIds = [],
  onClose,
  onOpenObservationDetail = null
}) {
  const { presentationMode } = usePresentationMode()
  const trackRef = useRef(null)

  const [loading, setLoading] = useState(true)
  const [errorMsg, setErrorMsg] = useState('')
  const [timelineData, setTimelineData] = useState({
    events: [],
    summary: { total: 0, solicitudes: 0, sitiosCount: 0, ultimaHora: '—', ultimaSolicitud: null, solicitudesPorLugar: [] }
  })
  const [selectedEvent, setSelectedEvent] = useState(null)

  const cuadrillaOficial = cuadrilla || tecnico?.cuadrilla || 'CUADRILLA'
  const nombreTecnico = tecnico?.nombre_completo || 'Técnico'

  // Resolver lista completa y sin duplicados de las personas de la cuadrilla
  const personasCuadrilla = useMemo(() => {
    const rawList = Array.isArray(integrantes) && integrantes.length > 0
      ? integrantes
      : (DEFAULT_CUADRILLAS_CONFIG[cuadrillaOficial]?.tecnicosNombres || (tecnico?.nombre_completo ? [tecnico.nombre_completo] : []))
    const seen = new Set()
    const clean = []
    rawList.forEach(n => {
      const short = formatPrimerNombrePrimerApellido(n) || String(n || '').trim()
      const key = short.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '')
      if (short && !seen.has(key) && !short.toUpperCase().startsWith('CUADRILLA')) {
        seen.add(key)
        clean.push(short)
      }
    })
    return clean
  }, [integrantes, cuadrillaOficial, tecnico])

  // Cargar datos de la línea de tiempo
  const loadTimeline = async () => {
    setLoading(true)
    setErrorMsg('')
    try {
      const res = await getTimelineActividadTecnico({
        nombreTecnico,
        fecha,
        siteIds,
        cuadrilla: cuadrillaOficial
      })
      setTimelineData(res)
      if (res.events.length > 0) {
        setSelectedEvent(res.events[res.events.length - 1])
      } else {
        setSelectedEvent(null)
      }
    } catch (err) {
      console.error('[TIMELINE-LOAD-ERROR]', err)
      setErrorMsg(err.message || 'Error cargando la línea de actividad.')
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    loadTimeline()

    // Suscripción en tiempo real a nuevas solicitudes
    let debounceTimer = null
    const handleRealtime = () => {
      clearTimeout(debounceTimer)
      debounceTimer = setTimeout(() => {
        loadTimeline()
      }, 600)
    }

    const channel = supabase
      .channel(`timeline-live-${fecha}`)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'historial_estados_observaciones' }, handleRealtime)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'observaciones' }, handleRealtime)
      .subscribe()

    return () => {
      clearTimeout(debounceTimer)
      supabase.removeChannel(channel)
    }
  }, [fecha, nombreTecnico])

  // Cerrar únicamente con tecla Escape (o botón X)
  useEffect(() => {
    const handleKeyDown = (e) => {
      if (e.key === 'Escape') onClose()
    }
    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [onClose])

  // Eventos cronológicos deduplicados (de mañana a tarde) y autodesplazamiento al más reciente
  const displayedEvents = useMemo(() => {
    return [...(timelineData.events || [])].sort((a, b) => {
      const ta = new Date(a.timestamp).getTime() || 0
      const tb = new Date(b.timestamp).getTime() || 0
      return ta - tb
    })
  }, [timelineData.events])

  useEffect(() => {
    if (!loading && displayedEvents.length > 0 && trackRef.current) {
      trackRef.current.scrollLeft = trackRef.current.scrollWidth
    }
  }, [loading, displayedEvents.length])

  // Formato legible de fecha
  const formattedDate = useMemo(() => {
    if (!fecha) return ''
    const parts = fecha.split('-')
    if (parts.length === 3) {
      const d = new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]))
      return d.toLocaleDateString('es-ES', {
        weekday: 'long',
        day: 'numeric',
        month: 'long',
        year: 'numeric'
      })
    }
    return fecha
  }, [fecha])

  // Renderizador de badge semántico de estado
  const renderEstadoBadge = (st, customLabel = null, customClass = null) => {
    if (customLabel) {
      const cls = customClass || (st === 'Validado' ? 'validado' : st === 'Rechazado' ? 'rechazado' : 'pendiente')
      return <span className={`prog-avance-badge ${cls}`}>{customLabel}</span>
    }

    switch (st) {
      case 'Validado':
      case 'Enviado':
        return <span className="prog-avance-badge validado">✓ Validada</span>
      case 'En Revision':
      case 'En Revisión':
        return <span className="prog-avance-badge revision">🔍 Pasó a En Revisión</span>
      case 'Solicitando Revision':
      case 'Solicitando Revisión':
        return <span className="prog-avance-badge solicitud">⏳ Solicitó Revisión</span>
      case 'Rechazado':
        return <span className="prog-avance-badge rechazado">✕ Rechazada</span>
      case 'Descartado':
        return <span className="prog-avance-badge descartado">🚫 Descartada</span>
      default:
        return <span className="prog-avance-badge pendiente">● {st || 'Pendiente'}</span>
    }
  }

  // Color e ícono del nodo conector según el evento
  const getNodeIndicator = (ev) => {
    const st = typeof ev === 'string' ? ev : (ev?.estado || '')
    const isSol = typeof ev === 'object' && (ev?.isSolicitud || ev?.tipo === 'SOLICITUD' || st === 'Solicitando Revisión' || st === 'Solicitando Revision')

    if (isSol) {
      return {
        bg: '#fef3c7',
        border: '#f59e0b',
        iconColor: '#d97706',
        label: 'Solicitud'
      }
    }
    if ((typeof ev === 'object' && ev?.tipo === 'EN_REVISION') || st === 'En Revisión' || st === 'En Revision') {
      return {
        bg: '#e0f2fe',
        border: '#0284c7',
        iconColor: '#0284c7',
        label: 'Revisión'
      }
    }
    if (st === 'Validado' || st === 'Enviado') {
      return {
        bg: '#dcfce7',
        border: '#10b981',
        iconColor: '#059669',
        label: 'Validado'
      }
    }
    if (st === 'Rechazado') {
      return {
        bg: '#ffe4e6',
        border: '#f43f5e',
        iconColor: '#e11d48',
        label: 'Rechazado'
      }
    }
    return {
      bg: '#f1f5f9',
      border: '#94a3b8',
      iconColor: '#475569',
      label: 'Cambio'
    }
  }

  return (
    <div className="prog-details-modal-overlay">
      <div className="prog-details-modal prog-timeline-modal" style={{ maxWidth: '1060px' }}>
        {/* Cabecera Ejecutiva del Modal */}
        <div className="prog-details-modal-header">
          <div className="prog-details-header-main">
            <div className="prog-details-site-title-row">
              <div
                className="prog-details-site-badge-icon"
                style={{ background: '#eff6ff', color: '#003060', borderColor: '#bfdbfe' }}
              >
                <Clock size={22} />
              </div>
              <div className="prog-details-site-texts">
                <div className="prog-details-title-line">
                  <h2 className="prog-details-site-title" style={{ fontFamily: 'var(--font-sans)', letterSpacing: 'normal' }}>
                    Línea de Actividad y Solicitudes
                  </h2>
                  <span className="prog-details-site-loc" style={{ textTransform: 'capitalize', color: '#475569', fontSize: 'var(--text-base)' }}>
                    · {formattedDate}
                  </span>
                </div>
                <div className="prog-details-site-meta-pills">
                  <span className="meta-pill" style={{ background: '#003060', color: '#ffffff', borderColor: '#003060', fontWeight: 'var(--fw-bold)' }}>
                    🛡️ {cuadrillaOficial}
                  </span>
                  {!presentationMode && personasCuadrilla.length > 0 && (
                    <span className="meta-pill" style={{ background: '#e0f2fe', color: '#0369a1', borderColor: '#bae6fd', fontWeight: 'var(--fw-bold)', display: 'inline-flex', alignItems: 'center', gap: '5px' }}>
                      <Users size={12} />
                      <span>{personasCuadrilla.join(' · ')}</span>
                    </span>
                  )}
                  {timelineData.summary.ultimaSolicitud ? (
                    <span className="meta-pill" style={{ background: '#fef3c7', color: '#b45309', borderColor: '#fde68a', fontWeight: 'var(--fw-bold)' }}>
                      ⏳ Última solicitud: <strong>{timelineData.summary.ultimaSolicitud.timeAgo}</strong> ({timelineData.summary.ultimaSolicitud.hora})
                    </span>
                  ) : (
                    <span className="meta-pill" style={{ background: '#f8fafc', color: '#64748b', borderColor: '#e2e8f0' }}>
                      ⏳ Sin solicitudes hoy
                    </span>
                  )}
                  <span className="meta-pill" style={{ fontVariantNumeric: 'tabular-nums' }}>
                    Total solicitudes: <strong>{timelineData.summary.solicitudes}</strong>
                  </span>
                </div>
              </div>
            </div>
          </div>

          <div className="prog-details-modal-actions">
            <button
              type="button"
              className="prog-export-btn"
              onClick={loadTimeline}
              disabled={loading}
              title="Refrescar actividad en tiempo real"
              style={{ background: '#ffffff', color: '#003060', borderColor: '#cbd5e1' }}
            >
              <RefreshCw size={13} className={loading ? 'spin' : ''} />
              <span>Actualizar</span>
            </button>
            <button
              type="button"
              className="prog-modal-close-btn"
              onClick={onClose}
              title="Cerrar ventana (Esc)"
              aria-label="Cerrar"
            >
              <X size={18} />
            </button>
          </div>
        </div>

        {/* Resumen de Solicitudes Realizadas por Lugar (Código de Sitio · Localidad) */}
        {(timelineData.summary.solicitudesPorLugar || []).length > 0 && (
          <div className="prog-timeline-ctrl-bar" style={{ justifyContent: 'flex-start', gap: '0.5rem', flexWrap: 'wrap' }}>
            <span style={{ fontSize: 'var(--text-xs)', fontWeight: 'var(--fw-bold)', color: '#003060', display: 'inline-flex', alignItems: 'center', gap: '4px' }}>
              <MapPin size={13} color="#0284c7" />
              <span>Solicitudes por lugar:</span>
            </span>
            <div style={{ display: 'flex', alignItems: 'center', gap: '0.45rem', flexWrap: 'wrap' }}>
              {(timelineData.summary.solicitudesPorLugar || []).map(item => (
                <span
                  key={item.id_sitio}
                  className="meta-pill"
                  style={{
                    background: item.count > 0 ? '#f0f9ff' : '#f8fafc',
                    borderColor: item.count > 0 ? '#7dd3fc' : '#e2e8f0',
                    color: item.count > 0 ? '#003060' : '#64748b',
                    display: 'inline-flex',
                    alignItems: 'center',
                    gap: '6px',
                    padding: '0.25rem 0.6rem',
                    fontVariantNumeric: 'tabular-nums'
                  }}
                >
                  <strong>{item.id_sitio}{item.localidad ? ` · ${item.localidad}` : ''}</strong>
                  <span
                    style={{
                      background: item.count > 0 ? '#0284c7' : '#cbd5e1',
                      color: '#ffffff',
                      borderRadius: '999px',
                      padding: '1px 7px',
                      fontSize: 'var(--text-2xs)',
                      fontWeight: 'var(--fw-bold)'
                    }}
                  >
                    {item.count} {item.count === 1 ? 'solicitud' : 'solicitudes'}
                  </span>
                </span>
              ))}
            </div>
          </div>
        )}

        {/* Cuerpo del Modal: Carril Horizontal */}
        <div className="prog-details-modal-body prog-timeline-modal-body">
          {loading ? (
            <div className="modal-state-msg">
              <RefreshCw size={24} className="spin" color="#0284c7" />
              <span>Consultando línea de actividad de {cuadrillaOficial}...</span>
            </div>
          ) : errorMsg ? (
            <div className="modal-state-msg error">{errorMsg}</div>
          ) : displayedEvents.length === 0 ? (
            <div className="modal-empty-filter-state" style={{ padding: '3.5rem 1.5rem' }}>
              <Clock size={36} color="#94a3b8" style={{ marginBottom: '0.5rem' }} />
              <p style={{ fontSize: 'var(--text-md)', fontWeight: 'var(--fw-bold)', color: '#003060', margin: '0.2rem 0' }}>
                Sin solicitudes de validación registradas
              </p>
              <span style={{ fontSize: 'var(--text-sm)', color: 'var(--text-secondary)', maxWidth: '420px', textAlign: 'center' }}>
                No se encontraron eventos o solicitudes de revisión para {cuadrillaOficial} en la fecha seleccionada.
              </span>
            </div>
          ) : (
            <div className="prog-timeline-h-container">
              {/* Contenedor del Carril Desplazable */}
              <div className="prog-timeline-h-track" ref={trackRef}>
                {/* Eje / Línea Horizontal Continua */}
                <div className="prog-timeline-h-axis" />

                {/* Hitos Horizontales */}
                {displayedEvents.map((ev, idx) => {
                  const nodeInd = getNodeIndicator(ev)
                  const isSelected = selectedEvent?.id === ev.id
                  const isCurrentSolicitud = ev.isSolicitud || ev.estado === 'Solicitando Revisión'

                  return (
                    <div
                      key={ev.id || `${ev.id_obs}-${idx}`}
                      className={`prog-timeline-h-item ${isSelected ? 'is-selected' : ''}`}
                      onClick={() => setSelectedEvent(ev)}
                    >
                      {/* 1. Encabezado del Hito: Hora exacta y tiempo relativo */}
                      <div className="prog-timeline-time-box">
                        <span className="prog-timeline-hour-text" style={{ fontVariantNumeric: 'tabular-nums' }}>
                          {ev.hora}
                        </span>
                        {ev.timeAgo && (
                          <span className="prog-timeline-rel-text">
                            {ev.timeAgo}
                          </span>
                        )}
                      </div>

                      {/* 2. Nodo Conector Visual en el Eje */}
                      <div className="prog-timeline-node-wrap">
                        <div
                          className={`prog-timeline-node-pin ${isCurrentSolicitud ? 'pulse' : ''}`}
                          style={{
                            background: nodeInd.bg,
                            borderColor: nodeInd.border,
                            color: nodeInd.iconColor
                          }}
                          title={`Estado: ${ev.estado}`}
                        >
                          <span style={{ fontSize: 'var(--text-3xs)', fontWeight: 'var(--fw-black)' }}>
                            {idx + 1}
                          </span>
                        </div>
                        <div className="prog-timeline-stalk" />
                      </div>

                      {/* 3. Tarjeta de Solicitud / Observación */}
                      <div className={`prog-timeline-card ${isSelected ? 'active' : ''} ${isCurrentSolicitud ? 'is-solicitud' : ''}`}>
                        {/* Cabecera de la Tarjeta: Código de Sitio · Localidad (Regla 1) */}
                        <div className="prog-timeline-card-site">
                          <MapPin size={12} color="#0284c7" style={{ flexShrink: 0 }} />
                          <span className="prog-timeline-site-code">{ev.id_sitio}</span>
                          {ev.localidad && (
                            <span className="prog-timeline-site-loc">· {ev.localidad}</span>
                          )}
                        </div>

                        {/* Código de Observación y Estado */}
                        <div className="prog-timeline-card-mid">
                          <span className="prog-avance-obs-code" style={{ fontSize: 'var(--text-xs)' }}>
                            {ev.id_obs}
                          </span>
                          <div>{renderEstadoBadge(ev.estado, ev.badgeLabel, ev.badgeClass)}</div>
                        </div>

                        {/* Detalle o Subsistema */}
                        {ev.subsistema && (
                          <div className="prog-timeline-card-subsys">
                            <span>{ev.subsistema}</span>
                            {ev.protocolo && <span>· {ev.protocolo}</span>}
                          </div>
                        )}

                        {/* Acción y estado del evento */}
                        <div className={`prog-timeline-update-box ${ev.badgeClass || (ev.isSolicitud ? 'solicitud' : 'revision')}`}>
                          <span className={`update-box-dot ${ev.badgeClass || (ev.isSolicitud ? 'solicitud' : 'revision')}`} />
                          <span className="update-box-label">Acción:</span>
                          <strong className="update-box-state">{ev.accionLabel || `Se actualizó a: ${ev.estado}`}</strong>
                        </div>

                        {/* Comentario / Sustento técnico */}
                        {ev.comentario ? (
                          <div className="prog-timeline-card-comment" title={ev.comentario}>
                            <MessageSquare size={11} color="#64748b" style={{ flexShrink: 0, marginTop: '2px' }} />
                            <span>{ev.comentario}</span>
                          </div>
                        ) : (
                          <div className="prog-timeline-card-comment-empty">
                            <span>Solicitud de revisión técnica registrada en campo</span>
                          </div>
                        )}

                        {/* Pie de Tarjeta: Usuario */}
                        <div className="prog-timeline-card-foot">
                          <span className="prog-timeline-user-text">
                            👤 {ev.usuario}
                          </span>
                        </div>
                      </div>
                    </div>
                  )
                })}
              </div>

              {/* Panel Inferior: Detalle Rápido del Evento Seleccionado */}
              {selectedEvent && (
                <div className="prog-timeline-detail-panel">
                  <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: '0.5rem' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '0.6rem' }}>
                      <span className="prog-avance-obs-code" style={{ fontSize: 'var(--text-sm)', fontWeight: 'var(--fw-bold)' }}>
                        {selectedEvent.id_obs}
                      </span>
                      <div className="prog-timeline-card-site" style={{ margin: 0 }}>
                        <MapPin size={13} color="#0284c7" />
                        <strong style={{ color: '#003060' }}>{selectedEvent.id_sitio}</strong>
                        {selectedEvent.localidad && (
                          <span style={{ color: 'var(--text-secondary)' }}>· {selectedEvent.localidad}</span>
                        )}
                      </div>
                      <div>{renderEstadoBadge(selectedEvent.estado)}</div>
                    </div>

                    <div style={{ display: 'flex', alignItems: 'center', gap: '0.6rem' }}>
                      <span style={{ fontSize: 'var(--text-xs)', color: 'var(--text-muted)', fontVariantNumeric: 'tabular-nums' }}>
                        🕒 Registrado a las <strong>{selectedEvent.hora}</strong> ({selectedEvent.timeAgo})
                      </span>
                      {onOpenObservationDetail && (
                        <button
                          type="button"
                          className="prog-avance-row-btn"
                          onClick={() => onOpenObservationDetail(selectedEvent)}
                          title="Abrir ventana de dictamen / detalle de esta observación"
                          style={{ height: '26px', padding: '0 0.5rem', display: 'flex', alignItems: 'center', gap: '0.3rem', fontSize: 'var(--text-2xs)' }}
                        >
                          <span>Ver Dictamen</span>
                          <ArrowRight size={12} />
                        </button>
                      )}
                    </div>
                  </div>

                  {/* Stepper Horizontal Expandido con las 3 Etapas */}
                  <div className="prog-timeline-stepper">
                    {/* Paso 1: Pidió Revisión */}
                    <div className={`stepper-step ${selectedEvent.lifecycle?.solicitado || selectedEvent.isSolicitud ? 'done' : 'waiting'}`}>
                      <div className="stepper-step-head">
                        <span className="stepper-step-badge">1</span>
                        <strong className="stepper-step-title">Pidió Revisión</strong>
                      </div>
                      <div className="stepper-step-body">
                        <span className="stepper-step-time">
                          {selectedEvent.lifecycle?.solicitado ? selectedEvent.lifecycle.solicitado.hora : selectedEvent.hora}
                        </span>
                        <span className="stepper-step-ago">
                          {selectedEvent.lifecycle?.solicitado?.timeAgo || selectedEvent.timeAgo || 'Hoy'}
                        </span>
                        <span className="stepper-step-user" title={selectedEvent.lifecycle?.solicitado?.usuario || selectedEvent.usuario}>
                          👤 {selectedEvent.lifecycle?.solicitado?.usuario || selectedEvent.usuario}
                        </span>
                      </div>
                    </div>

                    <div className="stepper-arrow-divider">
                      <ArrowRight size={14} color="#94a3b8" />
                    </div>

                    {/* Paso 2: En Revisión */}
                    <div className={`stepper-step ${selectedEvent.lifecycle?.enRevision ? 'done' : (selectedEvent.estado === 'En Revisión' ? 'current' : 'waiting')}`}>
                      <div className="stepper-step-head">
                        <span className="stepper-step-badge">2</span>
                        <strong className="stepper-step-title">Pasó a En Revisión</strong>
                      </div>
                      <div className="stepper-step-body">
                        <span className="stepper-step-time">
                          {selectedEvent.lifecycle?.enRevision ? selectedEvent.lifecycle.enRevision.hora : (selectedEvent.estado === 'En Revisión' ? 'En proceso' : '—')}
                        </span>
                        <span className="stepper-step-ago">
                          {selectedEvent.lifecycle?.enRevision?.timeAgo || (selectedEvent.estado === 'En Revisión' ? 'Tomada por auditor' : 'En cola')}
                        </span>
                        <span className="stepper-step-user" title={selectedEvent.lifecycle?.enRevision?.usuario || 'Auditoría COVEPA'}>
                          🔍 {selectedEvent.lifecycle?.enRevision?.usuario || (selectedEvent.estado === 'En Revisión' ? selectedEvent.usuario : 'Auditor COVEPA')}
                        </span>
                      </div>
                    </div>

                    <div className="stepper-arrow-divider">
                      <ArrowRight size={14} color="#94a3b8" />
                    </div>

                    {/* Paso 3: Validada / Dictaminada */}
                    <div className={`stepper-step ${selectedEvent.lifecycle?.validado ? 'done-valid' : (selectedEvent.lifecycle?.rechazado ? 'done-reject' : (selectedEvent.estado === 'Validado' ? 'done-valid' : 'waiting'))}`}>
                      <div className="stepper-step-head">
                        <span className="stepper-step-badge">3</span>
                        <strong className="stepper-step-title">
                          {selectedEvent.lifecycle?.rechazado || selectedEvent.estado === 'Rechazado' ? 'Rechazada' : 'Validada'}
                        </strong>
                      </div>
                      <div className="stepper-step-body">
                        <span className="stepper-step-time">
                          {selectedEvent.lifecycle?.validado
                            ? selectedEvent.lifecycle.validado.hora
                            : selectedEvent.lifecycle?.rechazado
                            ? selectedEvent.lifecycle.rechazado.hora
                            : (selectedEvent.estado === 'Validado' ? selectedEvent.hora : '—')}
                        </span>
                        <span className="stepper-step-ago">
                          {selectedEvent.lifecycle?.validado?.timeAgo ||
                            selectedEvent.lifecycle?.rechazado?.timeAgo ||
                            (selectedEvent.estado === 'Validado' ? selectedEvent.timeAgo : 'Por dictaminar')}
                        </span>
                        <span className="stepper-step-user" title={selectedEvent.lifecycle?.validado?.usuario || selectedEvent.lifecycle?.rechazado?.usuario || 'Mesa de Calidad'}>
                          {selectedEvent.lifecycle?.validado || selectedEvent.estado === 'Validado' ? '✓ ' : selectedEvent.lifecycle?.rechazado ? '✕ ' : '⏳ '}
                          {selectedEvent.lifecycle?.validado?.usuario || selectedEvent.lifecycle?.rechazado?.usuario || (selectedEvent.estado === 'Validado' ? selectedEvent.usuario : 'Mesa de Control')}
                        </span>
                      </div>
                    </div>
                  </div>

                  {selectedEvent.detalle && (
                    <div style={{ marginTop: '0.5rem', fontSize: 'var(--text-xs)', color: 'var(--text-secondary)', background: '#ffffff', padding: '0.5rem 0.65rem', borderRadius: '6px', border: '1px solid #e2e8f0' }}>
                      <strong>Detalle:</strong> {selectedEvent.detalle}
                    </div>
                  )}

                  {selectedEvent.comentario && (
                    <div style={{ marginTop: '0.35rem', fontSize: 'var(--text-xs)', color: '#003060', background: '#f0f9ff', padding: '0.5rem 0.65rem', borderRadius: '6px', border: '1px solid #bae6fd' }}>
                      <strong>Comentario técnico:</strong> {selectedEvent.comentario}
                    </div>
                  )}
                </div>
              )}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}
