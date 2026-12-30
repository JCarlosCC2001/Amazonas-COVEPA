import { useState, useEffect, useCallback, useRef, useMemo } from 'react'
import { useSearchParams } from 'react-router-dom'
import { supabase, handleSupabaseAuthError } from '../lib/supabase'
import {
  Search, Filter, RefreshCw, SlidersHorizontal, X, Eye, ChevronLeft,
  ChevronRight, ClipboardList, AlertCircle, CheckCircle2,
  AlertTriangle, FileText, Save, LayoutList, Table2,
  ChevronDown, ChevronUp, MapPin, Loader2, Calendar, Ban, UploadCloud, Layers, Clock,
  Users, User, Check, Info, History, CheckCheck, Send, Camera, AlertOctagon, Globe
} from 'lucide-react'
import HistorialEstadosTimeline from '../components/shared/HistorialEstadosTimeline'
import UltimoCambioBadge from '../components/shared/UltimoCambioBadge'
import TimeMaskInput, { diffTimeHHMM } from '../components/shared/TimeMaskInput'
import {
  fetchObservaciones, fetchObservacionesKPIs, fetchFiltrosObservaciones,
  updateObservacionCovepa, exportObservacionesCSV,
  fetchResumenPorSitio, fetchObservacionesPorSitio,
  pasarTodasSolicitudesAEnRevision,
  sincronizarEstadoConControlFotos,
  esRevisorGilat
} from '../services/observacionesService'
import {
  sincronizarAuditoriaObservacion,
  sincronizarComentarioObservacion,
  sincronizarJustificacionDemora,
  sincronizarTiemposEjecucion,
  resolverNombreAuditor,
  fetchUltimoCambioObservacion,
  esNombreGenerico
} from '../services/auditoriaSyncService'
import {
  resolveTecnicoAndCuadrilla,
  resolveCuadrillaDeSitio,
  resolverIdPersonalTecnico,
  resolverNombreTecnico,
  normalizarEstadoObservacion,
  ID_PERSONAL_POR_TECNICO
} from '../shared/reportesCore'
import { fetchPersonal } from '../services/personalService'
import { getPersonalActivo } from '../services/programacionService'
import { useAuth } from '../hooks/useAuth'
import { useNotifications } from '../context/NotificationContext'
import { getCachedSitiosAsignados, ASIGNACIONES_BASE } from '../services/sitiosService'
import MetricCard, { MetricGrid } from '../components/shared/MetricCard'
import ErpTable from '../components/shared/ErpTable'
import ModalConfirmacionEstado, { esEstadoProtegido, esEstadoRequiereConfirmacion } from '../components/shared/ModalConfirmacionEstado'
import ModalDetalleObservacion from '../components/shared/ModalDetalleObservacion'
import { resolverInfoProtocolo, construirFichaTecnicaEstructurada, resolverDatosGeograficosSitio } from '../utils/protocolosCatalogo'
import { estadoCovepaBadge, hasMeaningfulText, getPeruDateStr, getPeruISOString, formatPrimerNombrePrimerApellido } from '../utils/helpers'

// ────────────────────────────────────────────────────────────
// VISTA AGRUPADA POR SITIO — LAZY LOADING por acordeón
// ────────────────────────────────────────────────────────────
// Componente reutilizable para cabeceras ordenables
function TableHeaderSortable({ label, field, currentField, currentDirection, onSort, className = '', align = 'left' }) {
  const isSorted = currentField === field
  const isAsc = currentDirection === 'asc'

  return (
    <th
      className={`${className} th-sortable ${isSorted ? 'is-sorted' : ''}`}
      onClick={() => onSort(field)}
      style={{ textAlign: align }}
      title={`Ordenar por ${label} (${isSorted ? (isAsc ? 'Mayor a menor Z-A / 9-1' : 'Menor a mayor A-Z / 1-9') : 'Clic para ordenar A-Z'})`}
    >
      <div className={`sort-header-inner align-${align}`}>
        <span>{label}</span>
        <span className={`sort-indicator ${isSorted ? 'active' : 'inactive'}`}>
          {isSorted ? (isAsc ? '▲' : '▼') : '↕'}
        </span>
      </div>
    </th>
  )
}

function SitioAcordeon({ sitio, stats, filtros, sitioInfo, onSelectObs, gilatOptions = [], defaultOpen = false, refreshTrigger = 0 }) {
  const [isOpen, setIsOpen] = useState(defaultOpen)
  const [obsData, setObsData] = useState(null)
  const [loadingObs, setLoadingObs] = useState(() => Boolean(defaultOpen))
  const [errorObs, setErrorObs] = useState(null)

  const localidad = sitioInfo?.localidad || sitioInfo?.nombre_nodo || ''
  const reqSeqRef = useRef(0)
  const filtrosSitioKey = JSON.stringify(filtros || {})

  const loadSitioObs = async () => {
    const reqId = ++reqSeqRef.current
    setLoadingObs(true)
    setErrorObs(null)
    try {
      const data = await fetchObservacionesPorSitio(sitio, filtros)
      if (reqId !== reqSeqRef.current) return
      setObsData(Array.isArray(data) ? data : [])
    } catch (err) {
      if (reqId !== reqSeqRef.current) return
      setErrorObs(err.message)
    } finally {
      if (reqId === reqSeqRef.current) setLoadingObs(false)
    }
  }

  // Auto-abrir si defaultOpen es true (la carga la realiza el efecto de abajo)
  useEffect(() => {
    if (defaultOpen) setIsOpen(true)
  }, [defaultOpen])

  const handleToggle = () => {
    setIsOpen(prev => !prev)
  }

  // Cargar/refrescar observaciones cuando el acordeón se abre, cambia cualquier filtro activo o se actualiza una observación
  useEffect(() => {
    if (isOpen) {
      loadSitioObs()
    } else {
      reqSeqRef.current++
      setObsData(null)
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [isOpen, filtrosSitioKey, refreshTrigger])

  return (
    <div className={`agrupada-card ${isOpen ? 'open' : ''}`}>
      {/* Cabecera clickeable responsiva */}
      <button className="agrupada-card-header" onClick={handleToggle} type="button">
        <div className="agrupada-site-info">
          <div className="agrupada-site-icon"><MapPin size={16} /></div>
          <div className="agrupada-site-headings">
            <div className="agrupada-site-title-line">
              <span className="agrupada-site-code">{sitio}</span>
              <span className="agrupada-site-loc"> · {localidad || 'Amazonas'}</span>
            </div>
            <div style={{ display: 'flex', gap: '6px', alignItems: 'center', marginTop: '3px', flexWrap: 'wrap' }}>
              {sitioInfo?.cuadrilla && (
                <span className="agrupada-site-zone-pill" style={{ background: 'rgba(0, 48, 96, 0.08)', color: '#003060', border: '1px solid rgba(0, 48, 96, 0.15)', fontWeight: 'var(--fw-bold)' }}>
                  {sitioInfo.cuadrilla}
                </span>
              )}
              {sitioInfo?.zona && (
                <span className="agrupada-site-zone-pill">{sitioInfo.zona}</span>
              )}
            </div>
          </div>
          <div className="agrupada-site-pills">
            {stats.pendientes > 0 && (
              <span className="pill pill-yellow">
                {stats.pendientes} {stats.pendientes === 1 ? 'pendiente' : 'pendientes'}
              </span>
            )}
            {stats.solicitando > 0 && (
              <span className="pill pill-orange">
                {stats.solicitando} solicitando revisión
              </span>
            )}
            {stats.enRevision > 0 && (
              <span className="pill pill-blue">
                {stats.enRevision} en revisión
              </span>
            )}
            {stats.documentacion > 0 && (
              <span className="pill pill-indigo">
                {stats.documentacion} documentación
              </span>
            )}
            {stats.prevalidadas > 0 && (
              <span className="pill pill-teal">
                {stats.prevalidadas} {stats.prevalidadas === 1 ? 'pre-validada' : 'pre-validadas'}
              </span>
            )}
            {stats.validadas > 0 && (
              <span className="pill pill-green">
                {stats.validadas} {stats.validadas === 1 ? 'validada' : 'validadas'}
              </span>
            )}
            {stats.rechazadas > 0 && (
              <span className="pill pill-red">
                {stats.rechazadas} {stats.rechazadas === 1 ? 'rechazada' : 'rechazadas'}
              </span>
            )}
            {stats.criticas > 0 && (
              <span className="pill pill-critico">
                {stats.criticas} {stats.criticas === 1 ? 'crítica' : 'críticas'}
              </span>
            )}
            {stats.descartadas > 0 && (
              <span className="pill pill-dark">
                {stats.descartadas} {stats.descartadas === 1 ? 'descartada' : 'descartadas'}
              </span>
            )}
          </div>
        </div>
        <div className="agrupada-site-meta">
          <span className="agrupada-total-pill">{stats.total} total</span>
          {loadingObs
            ? <Loader2 size={16} className="spinning" style={{ color: 'var(--primary-light)' }} />
            : isOpen ? <ChevronUp size={18} /> : <ChevronDown size={18} />}
        </div>
      </button>

      {/* Cuerpo: observaciones del sitio con el mismo formato que en la vista de tabla */}
      {isOpen && (
        <div className="agrupada-obs-list" style={{ padding: 0 }}>
          {loadingObs || obsData === null ? (
            <div className="agrupada-loading-row" style={{ padding: '1.5rem', textAlign: 'center' }}>
              <Loader2 size={16} className="spinning" />
              <span>Cargando observaciones de {sitio}{localidad ? ` (${localidad})` : ''}...</span>
            </div>
          ) : errorObs ? (
            <div className="agrupada-loading-row" style={{ color: '#dc2626', padding: '1.25rem' }}>
              <AlertCircle size={15} /> {errorObs}
            </div>
          ) : !obsData || obsData.length === 0 ? (
            <div className="agrupada-loading-row" style={{ color: 'var(--text-muted)', padding: '1.5rem' }}>
              Sin observaciones con los filtros actuales
            </div>
          ) : (
            <div style={{ overflowX: 'auto', width: '100%' }}>
              <table className="sitios-table" style={{ margin: 0, width: '100%' }}>
                <colgroup>
                  <col className="col-obs-cod" />
                  <col className="col-obs-tecnico" />
                  <col className="col-obs-sitio" />
                  <col className="col-obs-localidad" />
                  <col className="col-obs-estado" />
                  <col className="col-obs-fecha" />
                  <col className="col-obs-revisor" />
                </colgroup>
                <thead>
                  <tr>
                    <th className="col-obs-cod">Código</th>
                    <th className="col-obs-tecnico">Técnico Ejecutor</th>
                    <th className="col-obs-sitio">
                      <span className="col-header-full">Código de Sitio</span>
                      <span className="col-header-short">Sitio</span>
                    </th>
                    <th className="col-obs-localidad">Localidad</th>
                    <th className="col-obs-estado">
                      <span className="col-header-full">Estado COVEPA</span>
                      <span className="col-header-short">Estado</span>
                    </th>
                    <th className="col-obs-fecha">
                      <span className="col-header-full">Fecha de Revisión</span>
                      <span className="col-header-short">Fecha</span>
                    </th>
                    <th className="col-obs-revisor">Revisado por</th>
                  </tr>
                </thead>
                <tbody>
                  {(obsData || []).map(o => {
                    const revisorNombre = o.revisor || o.validado_por || ''
                    const tecEjecutorCod = resolverIdPersonalTecnico(o.tecnico_ejecutor) || o.tecnico_ejecutor || ''
                    const tecEjecutorNombre = formatPrimerNombrePrimerApellido(resolverNombreTecnico(o.tecnico_ejecutor) || o.tecnico_ejecutor) || ''
                    return (
                      <tr
                        key={o.id_obs}
                        className="sitio-row"
                        onClick={() => onSelectObs({ ...o, id_sitio: sitio })}
                      >
                        <td className="col-obs-cod"><span className="site-code-badge">{o.id_obs}</span></td>
                        <td className="col-obs-tecnico">
                          {tecEjecutorNombre ? (
                            <span className="obs-revisor-pill" style={{ background: '#f0fdf4', borderColor: '#bbf7d0', color: '#166534' }} title={tecEjecutorCod ? `${tecEjecutorNombre} (Cód: ${tecEjecutorCod})` : tecEjecutorNombre}>
                              <User size={12} color="#16a34a" style={{ flexShrink: 0 }} />
                              <span style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                                {tecEjecutorNombre}
                              </span>
                            </span>
                          ) : (
                            <span className="t-meta" style={{ color: 'var(--text-muted)' }}>—</span>
                          )}
                        </td>
                        <td className="col-obs-sitio">
                          <span className="site-code-badge" style={{ color: 'var(--accent)' }}>
                            {sitio}
                          </span>
                        </td>
                        <td className="col-obs-localidad">
                          <span className="obs-localidad-text" title={localidad || ''}>
                            {localidad || '—'}
                          </span>
                        </td>
                        <td className="col-obs-estado">
                          {(() => {
                            const estadoNorm = normalizarEstadoObservacion(o.estado_covepa, Boolean(o.fecha_subsanacion))
                            return (
                              <span className={`estado-badge ${estadoCovepaBadge(estadoNorm)}`}>
                                {estadoNorm}
                              </span>
                            )
                          })()}
                        </td>
                        <td className="col-obs-fecha">
                          <span style={{ fontSize: 'var(--text-sm)', color: o.fecha_subsanacion ? 'var(--accent)' : 'var(--text-muted)', whiteSpace: 'nowrap' }}>
                            {o.fecha_subsanacion ? getPeruDateStr(o.fecha_subsanacion) : '—'}
                          </span>
                        </td>
                        <td className="col-obs-revisor">
                          {(() => {
                            const stNorm = o.estado_covepa || ''
                            const isEnRev = stNorm === 'En Revisión' || stNorm === 'En Revision' || stNorm === 'Solicitando Revisión' || stNorm === 'Solicitando Revision' || stNorm === 'Pendiente'
                            const revNom = isEnRev ? '' : revisorNombre
                            return (!isEnRev && esRevisorGilat(revNom, gilatOptions)) ? (
                              <span className="obs-revisor-pill" title={revNom}>
                                <Users size={12} color="#2563eb" style={{ flexShrink: 0 }} />
                                <span style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                                  {revNom}
                                </span>
                              </span>
                            ) : (
                              <span style={{ fontSize: 'var(--text-xs)', color: 'var(--text-muted)' }}>—</span>
                            )
                          })()}
                        </td>
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </div>
          )}
        </div>
      )}
    </div>
  )
}

function GrupadaView({ resumen, loading, filtros, sitiosMap = {}, onSelectObs, gilatOptions = [], refreshTrigger = 0 }) {
  const sitios = Object.keys(resumen).sort()
  const isSearchActive = Boolean(filtros?.search && filtros.search.trim().length > 0)
  const shouldAutoOpen = isSearchActive && sitios.length <= 5

  if (loading) return (
    <div className="table-loading-state" style={{ background: '#ffffff', borderRadius: '16px', border: '1px solid var(--border)', padding: '3.5rem 1.5rem', textAlign: 'center', width: '100%', boxSizing: 'border-box' }}>
      <div className="loader-spinner" />
      <p>Cargando observaciones agrupadas por sitio...</p>
    </div>
  )
  if (sitios.length === 0) return (
    <div className="table-empty-state" style={{ background: '#ffffff', borderRadius: '16px', border: '1px solid var(--border)', padding: '3.5rem 1.5rem', textAlign: 'center', width: '100%', boxSizing: 'border-box' }}>
      <ClipboardList size={48} opacity={0.3} />
      <h3>Sin resultados</h3>
      <p>Ningún sitio tiene observaciones con los filtros aplicados.</p>
    </div>
  )

  const totalObs = Object.values(resumen).reduce((sum, s) => sum + (s.total || 0), 0)

  return (
    <div className="agrupada-container">
      <div className="agrupada-header">
        <span className="agrupada-total-label">
          <strong>{sitios.length}</strong> sitios con <strong>{totalObs.toLocaleString()}</strong> observaciones
        </span>
      </div>
      {sitios.map(sitio => (
        <SitioAcordeon
          key={sitio}
          sitio={sitio}
          sitioInfo={sitiosMap[sitio]}
          stats={resumen[sitio]}
          filtros={filtros}
          onSelectObs={onSelectObs}
          gilatOptions={gilatOptions}
          defaultOpen={shouldAutoOpen}
          refreshTrigger={refreshTrigger}
        />
      ))}
    </div>
  )
}

// ────────────────────────────────────────────────────────────
// PÁGINA PRINCIPAL: OBSERVACIONES
// ────────────────────────────────────────────────────────────
export default function Observaciones() {
  const [observaciones, setObservaciones] = useState([])
  const [totalCount, setTotalCount] = useState(0)
  const [kpis, setKpis] = useState({
    total: 0,
    pendientes: 0,
    solicitando: 0,
    enRevision: 0,
    documentacion: 0,
    prevalidadas: 0,
    validadas: 0,
    rechazadas: 0,
    criticas: 0,
    descartadas: 0
  })
  const [filtros, setFiltros] = useState({ protocolos: [], estadosCovepa: [], sitios: [] })
  const [loading, setLoading] = useState(true)
  const [loadingKpis, setLoadingKpis] = useState(true)
  const [loadingAgrupada, setLoadingAgrupada] = useState(false)
  const [error, setError] = useState(null)
  const [exporting, setExporting] = useState(false)
  const [selectedObs, setSelectedObs] = useState(null)
  const [gruposData, setGruposData] = useState({})
  const [agrupadaRefreshKey, setAgrupadaRefreshKey] = useState(0)
  const [sitiosMap, setSitiosMap] = useState(() => {
    const init = {}
    for (const s of (ASIGNACIONES_BASE || [])) {
      if (s?.id_site) init[s.id_site] = s
    }
    return init
  })
  const [tecnicos, setTecnicos] = useState([])
  const [showMetricsMobile, setShowMetricsMobile] = useState(true)

  // Personal auditor y revisor oficial de GILAT (100% desde la Base de Datos)
  const gilatOptions = useMemo(() => {
    return (tecnicos || [])
      .filter(t => {
        if (!t || !t.nombre_completo) return false
        const emp = (t.empresa || '').toUpperCase()
        return emp.includes('GILAT')
      })
      .sort((a, b) => a.nombre_completo.localeCompare(b.nombre_completo))
  }, [tecnicos])

  // Filtros activos (COVEPA)
  const [searchParams, setSearchParams] = useSearchParams()
  const initialSearch = searchParams.get('search') || ''
  const initialEstado = searchParams.get('estado') || ''
  const [search, setSearch] = useState(() => initialSearch)
  const [searchInputVal, setSearchInputVal] = useState(() => initialSearch)
  const [vista, setVista] = useState('tabla')
  const [protocolo, setProtocolo] = useState('')
  const [estadoCovepa, setEstadoCovepa] = useState(() => initialEstado)
  const [idSitio, setIdSitio] = useState('')
  const [cuadrilla, setCuadrilla] = useState('')
  const [filtroDemora, setFiltroDemora] = useState('')
  const [proyecto, setProyecto] = useState('todos') // 'todos' | 'original' | 'ampliacion'
  // Página ligada a la "firma" de filtros activos: si cambian los filtros, la página vuelve a 1 automáticamente
  const [pageState, setPageState] = useState({ key: '', page: 1 })
  const filtrosKeyRef = useRef('')
  const setPage = useCallback((p) => {
    setPageState(prev => {
      const cur = prev.key === filtrosKeyRef.current ? prev.page : 1
      const next = typeof p === 'function' ? p(cur) : p
      return { key: filtrosKeyRef.current, page: Math.max(1, Number(next) || 1) }
    })
  }, [])
  const pageSize = 20
  // Control de concurrencia: solo la respuesta de la última consulta lanzada puede pintar la tabla
  const loadSeqRef = useRef(0)
  const agrupadaSeqRef = useRef(0)
  const pendingOpenRef = useRef(initialSearch || '')

  // Ordenamiento interactivo por cabeceras de columna (por defecto: de la más reciente a la más antigua)
  const [sortField, setSortField] = useState('fecha')
  const [sortDirection, setSortDirection] = useState('desc')

  const { user, personalMember, isReadOnly } = useAuth()
  const { notificarPaseEnRevision } = useNotifications()
  const [batchLoading, setBatchLoading] = useState(false)

  // Pasar todas las observaciones que solicitan revisión a En Revisión (un solo clic, sin ventanas emergentes de navegador)
  const handlePasarTodasAEnRevision = async () => {
    if (batchLoading) return

    setBatchLoading(true)
    try {
      const nombreResponsable = resolverNombreAuditor(user, personalMember, 'Coordinador COVEPA')
      const res = await pasarTodasSolicitudesAEnRevision({
        nombre: nombreResponsable,
        email: user?.email,
        id: personalMember?.id_personal || user?.id
      })

      if (res.count > 0) {
        if (notificarPaseEnRevision) {
          await notificarPaseEnRevision(res)
        }
        await Promise.all([
          loadKpis(true),
          loadData(),
          vista === 'agrupada' ? loadAgrupada() : Promise.resolve()
        ])
      } else {
        if (notificarPaseEnRevision) {
          await notificarPaseEnRevision({ count: 0, items: [], codes: [] })
        }
        await loadKpis(true)
      }
    } catch (err) {
      console.error('[BATCH-REVISION] Error al pasar observaciones a En Revisión:', err)
    } finally {
      setBatchLoading(false)
    }
  }

  // Panel flotante superpuesto para filtros (Popover)
  const [filterPopoverOpen, setFilterPopoverOpen] = useState(false)
  const filterPopoverRef = useRef(null)

  useEffect(() => {
    if (!filterPopoverOpen) return
    const handleClickOutside = (e) => {
      if (filterPopoverRef.current && !filterPopoverRef.current.contains(e.target)) {
        setFilterPopoverOpen(false)
      }
    }
    const handleKeyDown = (e) => {
      if (e.key === 'Escape') setFilterPopoverOpen(false)
    }
    document.addEventListener('mousedown', handleClickOutside)
    document.addEventListener('keydown', handleKeyDown)
    return () => {
      document.removeEventListener('mousedown', handleClickOutside)
      document.removeEventListener('keydown', handleKeyDown)
    }
  }, [filterPopoverOpen])

  const handleProyectoChange = (nuevoProyecto) => {
    setProyecto(nuevoProyecto)
    setPage(1)
    if (idSitio) {
      const isAmex = String(idSitio).toUpperCase().startsWith('AMEX')
      if (nuevoProyecto === 'ampliacion' && !isAmex) setIdSitio('')
      if (nuevoProyecto === 'original' && isAmex) setIdSitio('')
    }
  }

  const activeFilterCount = useMemo(() => {
    let count = 0
    if (cuadrilla) count++
    if (protocolo) count++
    if (idSitio) count++
    if (estadoCovepa) count++
    if (filtroDemora) count++
    if (proyecto !== 'todos') count++
    return count
  }, [cuadrilla, protocolo, idSitio, estadoCovepa, filtroDemora, proyecto])

  const clearAdvancedFilters = () => {
    setCuadrilla('')
    setProtocolo('')
    setIdSitio('')
    setEstadoCovepa('')
    setFiltroDemora('')
    setProyecto('todos')
    setPage(1)
  }

  const handleSort = (field) => {
    if (sortField === field) {
      setSortDirection(prev => (prev === 'asc' ? 'desc' : 'asc'))
    } else {
      setSortField(field)
      setSortDirection('asc')
    }
  }

  const searchTimeout = useRef(null)

  // Sincronizar parámetros de URL provenientes de notificaciones o enlaces directos
  useEffect(() => {
    const q = searchParams.get('search')
    const est = searchParams.get('estado')
    if (q !== null && q !== undefined && q !== '') {
      setSearch(q)
      setSearchInputVal(q)
      setVista('tabla')
      pendingOpenRef.current = q
    }
    if (est !== null && est !== undefined && est !== '') {
      setEstadoCovepa(est)
      setVista('tabla')
    }
  }, [searchParams])

  const siteIdsForCuadrilla = useMemo(() => {
    if (!cuadrilla) return null
    const normCuad = (v) => String(v || '').toUpperCase().replace(/GRUPO/g, 'CUADRILLA').trim()
    const target = normCuad(cuadrilla)
    const ids = new Set()
    const fuente = Object.keys(sitiosMap || {}).length > 0
      ? Object.values(sitiosMap)
      : (ASIGNACIONES_BASE || []) // Respaldo mientras la BD externa aún no ha cargado
    fuente.forEach(s => {
      if (s?.id_site && normCuad(s.cuadrilla || s.grupo) === target) ids.add(s.id_site)
    })
    return Array.from(ids).sort()
  }, [cuadrilla, sitiosMap])

  const sitiosFiltradosPorProyecto = useMemo(() => {
    let all = filtros.sitios || []
    if (proyecto === 'ampliacion') {
      all = all.filter(s => String(s).toUpperCase().startsWith('AMEX'))
    } else if (proyecto === 'original') {
      all = all.filter(s => !String(s).toUpperCase().startsWith('AMEX'))
    }
    if (Array.isArray(siteIdsForCuadrilla)) {
      const cuadSet = new Set(siteIdsForCuadrilla)
      all = all.filter(s => cuadSet.has(s))
    }
    return all
  }, [filtros.sitios, proyecto, siteIdsForCuadrilla])

  // Resolver sitios que coincidan con la búsqueda por código, localidad o nombre de nodo
  const searchSitios = useMemo(() => {
    if (!search || !search.trim()) return []
    const clean = search.trim().toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '')
    if (clean.length < 2) return []

    const matches = new Set()
    for (const [id, s] of Object.entries(sitiosMap || {})) {
      const loc = (s.localidad || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '')
      const nodo = (s.nombre_nodo || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '')
      const siteId = (id || '').toLowerCase()
      if (loc.includes(clean) || nodo.includes(clean) || siteId.includes(clean)) {
        matches.add(id)
      }
    }
    // Fallback con ASIGNACIONES_BASE para disponibilidad inmediata antes o durante la carga de BD externa
    ASIGNACIONES_BASE.forEach(s => {
      const siteId = (s.id_site || '').toLowerCase()
      const loc = (s.localidad || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '')
      if (siteId.includes(clean) || (loc && loc.includes(clean))) {
        matches.add(s.id_site)
      }
    })
    return Array.from(matches).sort()
  }, [search, sitiosMap])

  // Resolver IDs de técnicos que coincidan con el texto buscado
  const searchTecnicos = useMemo(() => {
    if (!search || !search.trim()) return []
    const clean = search.trim().toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '')
    if (clean.length < 2) return []
    const ids = new Set()
    ;(tecnicos || []).forEach(t => {
      const full = String(t?.nombre_completo || `${t?.nombres || ''} ${t?.apellidos || ''}`).toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '')
      const tid = t?.id_personal || t?.id
      if (tid && full.includes(clean)) ids.add(String(tid))
    })
    return Array.from(ids).sort()
  }, [search, tecnicos])

  const filtrosActivos = useMemo(() => ({
    search,
    protocolo,
    estadoCovepa,
    idSitio,
    idSitios: siteIdsForCuadrilla,
    searchSitios,
    searchTecnicos,
    filtroDemora,
    proyecto
  }), [search, protocolo, estadoCovepa, idSitio, siteIdsForCuadrilla, searchSitios, searchTecnicos, filtroDemora, proyecto])

  // Firma estable de los filtros: evita recargas por referencias nuevas con el mismo contenido
  const filtrosKey = useMemo(() => JSON.stringify(filtrosActivos), [filtrosActivos])
  filtrosKeyRef.current = filtrosKey
  const page = pageState.key === filtrosKey ? pageState.page : 1

  const loadKpis = useCallback(async (forceRefresh = false) => {
    setLoadingKpis(true)
    try {
      const k = await fetchObservacionesKPIs(proyecto, Boolean(forceRefresh))
      setKpis(k)
    } catch (err) {
      if (err.message && (err.message.includes('JWT expired') || err.message.includes('jwt expired'))) {
        handleSupabaseAuthError(err)
        return
      }
      console.warn('Error al cargar KPIs de observaciones:', err)
    } finally {
      setLoadingKpis(false)
    }
  }, [proyecto])

  // Recalcular KPIs cuando cambia el ámbito del proyecto
  useEffect(() => {
    loadKpis()
  }, [loadKpis])

  // Carga de datos (tabla paginada) con descarte de respuestas obsoletas
  const loadData = useCallback(async () => {
    const reqId = ++loadSeqRef.current
    setLoading(true)
    setError(null)
    try {
      const result = await fetchObservaciones({
        ...filtrosActivos,
        page,
        pageSize,
        sortBy: sortField,
        sortOrder: sortDirection
      })
      if (reqId !== loadSeqRef.current) return // Llegó una consulta más reciente: ignorar esta respuesta
      setObservaciones(result.data)
      setTotalCount(result.count)

      // Si viene una observación específica por URL (desde notificación o enlace directo), abrir su modal una sola vez
      const targetQuery = pendingOpenRef.current
      if (targetQuery && result.data && result.data.length > 0) {
        const cleanTarget = targetQuery.trim().toLowerCase()
        const match = result.data.find(o => (o.id_obs || '').toLowerCase() === cleanTarget) || (result.data.length === 1 ? result.data[0] : null)
        if (match) {
          setSelectedObs(match)
        }
        pendingOpenRef.current = ''
      }
    } catch (err) {
      if (reqId !== loadSeqRef.current) return
      if (err.message && (err.message.includes('JWT expired') || err.message.includes('jwt expired'))) {
        handleSupabaseAuthError(err).then(refreshed => {
          if (refreshed) loadData()
        })
        return
      }
      setError(err.message)
    } finally {
      if (reqId === loadSeqRef.current) setLoading(false)
    }
  }, [filtrosActivos, page, pageSize, sortField, sortDirection])

  const loadAgrupada = useCallback(async () => {
    if (vista !== 'agrupada') return
    const reqId = ++agrupadaSeqRef.current
    setLoadingAgrupada(true)
    try {
      const resumen = await fetchResumenPorSitio(filtrosActivos)
      if (reqId !== agrupadaSeqRef.current) return
      setGruposData(resumen)
    } catch (err) {
      if (reqId !== agrupadaSeqRef.current) return
      if (err.message && (err.message.includes('JWT expired') || err.message.includes('jwt expired'))) {
        handleSupabaseAuthError(err)
        return
      }
      setError(err.message)
    } finally {
      if (reqId === agrupadaSeqRef.current) setLoadingAgrupada(false)
    }
  }, [vista, filtrosActivos])

  // Carga inicial coordinada: KPIs globales, catálogo de localidades, personal y opciones de filtros
  useEffect(() => {
    Promise.all([
      loadKpis(),
      fetchFiltrosObservaciones().then(setFiltros).catch(() => { }),
      getCachedSitiosAsignados().then(list => {
        if (!Array.isArray(list) || list.length === 0) return
        setSitiosMap(prev => {
          const map = { ...prev }
          for (const s of list) {
            if (s?.id_site) map[s.id_site] = { ...(prev[s.id_site] || {}), ...s }
          }
          return map
        })
      }).catch(() => { }),
      getPersonalActivo().then(list => setTecnicos(list || [])).catch(() => { })
    ])
  }, [loadKpis])

  // Una sola fuente de recarga para la tabla: cualquier cambio de filtros (incluye proyecto, cuadrilla y
  // búsqueda por localidad), página u ordenamiento dispara exactamente una consulta.
  useEffect(() => {
    if (vista === 'tabla') loadData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [vista, filtrosKey, page, sortField, sortDirection])
  useEffect(() => {
    loadAgrupada()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [vista, filtrosKey])

  const handleSearchChange = (val) => {
    setSearchInputVal(val)
    clearTimeout(searchTimeout.current)
    searchTimeout.current = setTimeout(() => {
      setSearch(val)
      setPage(1)
    }, 300)
  }

  const clearFilters = () => {
    setSearch('')
    setSearchInputVal('')
    setProtocolo('')
    setEstadoCovepa('')
    setIdSitio('')
    setCuadrilla('')
    setFiltroDemora('')
    setProyecto('todos')
    setPage(1)
    if (searchParams.get('search') || searchParams.get('estado')) {
      setSearchParams({}, { replace: true })
    }
  }

  const hasActiveFilters = Boolean(search || protocolo || estadoCovepa || idSitio || cuadrilla || filtroDemora || proyecto !== 'todos')

  const handleExport = async () => {
    setExporting(true)
    try {
      const data = await exportObservacionesCSV(filtrosActivos)
      const cols = [
        'id_obs', 'cuadrilla', 'tecnico_asignado', 'id_sitio', 'localidad', 'zona', 'hito', 'protocolo', 'subsistema', 'detalle', 'item', 'sub_item',
        'comentario_inicial', 'comentario_complementario', 'comentario_final',
        'acuerdo_subsanacion', 'estado_gilat', 'estado_pronatel', 'comentario_pronatel', 'ultimo_comentario_pronatel', 'estado_covepa', 'fecha_subsanacion', 'revisor', 'comentario_covepa', 'justificacion_demora'
      ]
      const header = cols.join(',')
      const rows = data.map(r => cols.map(c => {
        let v = r[c] ?? ''
        if (c === 'cuadrilla') v = resolveCuadrillaDeSitio(r.id_sitio, r.id_obs, sitiosMap)
        if (c === 'tecnico_asignado') v = formatPrimerNombrePrimerApellido(resolverNombreTecnico(r.tecnico_ejecutor) || r.tecnico_ejecutor || r.tecnico || '')
        if (c === 'localidad') v = sitiosMap[r.id_sitio]?.localidad || ''
        if (c === 'zona') v = sitiosMap[r.id_sitio]?.zona || ''
        if (c === 'revisor') {
          const st = r.estado_covepa || ''
          const isEnRev = st === 'En Revisión' || st === 'En Revision' || st === 'Solicitando Revisión' || st === 'Solicitando Revision' || st === 'Pendiente'
          v = (isEnRev || !esRevisorGilat(v, gilatOptions)) ? '' : v
        }
        const s = String(v).replace(/"/g, '""').replace(/\n/g, ' ')
        return `"${s}"`
      }).join(','))
      const csv = [header, ...rows].join('\n')
      const blob = new Blob(['\ufeff' + csv], { type: 'text/csv;charset=utf-8;' })
      const url = URL.createObjectURL(blob)
      const a = document.createElement('a')
      a.href = url
      a.download = `observaciones_covepa_${new Date().toISOString().split('T')[0]}.csv`
      document.body.appendChild(a)
      a.click()
      document.body.removeChild(a)
      URL.revokeObjectURL(url)
    } finally {
      setExporting(false)
    }
  }

  const handleObsSaved = (updated) => {
    setObservaciones(prev => prev.map(o => o.id_obs === updated.id_obs ? { ...o, ...updated } : o))
    if (selectedObs?.id_obs === updated.id_obs) setSelectedObs(prev => ({ ...prev, ...updated }))
    loadKpis(true)
    if (vista === 'agrupada') {
      loadAgrupada()
      setAgrupadaRefreshKey(prev => prev + 1)
    } else if (estadoCovepa || filtroDemora) {
      // Si hay filtro de estado o demora activo y la observación cambió, refrescar la lista filtrada
      loadData()
    }
  }

  const observacionesOrdenadas = useMemo(() => {
    if (!observaciones || observaciones.length === 0) return []
    // Las columnas propias de la tabla observaciones ya vienen ordenadas de forma determinística desde Supabase
    // (incluyendo desempate por id_obs y nulos al final). Solo ordenamos en cliente columnas enriquecidas en memoria.
    const clientOnlyFields = new Set(['cuadrilla', 'cuadrilla_ejecutora', 'tecnico', 'tecnico_ejecutor', 'localidad', 'zona'])
    if (!clientOnlyFields.has(sortField)) return observaciones

    const list = [...observaciones]
    const dir = sortDirection === 'asc' ? 1 : -1

    return list.sort((a, b) => {
      const sInfoA = sitiosMap[a.id_sitio] || {}
      const sInfoB = sitiosMap[b.id_sitio] || {}
      let valA = ''
      let valB = ''

      if (sortField === 'cuadrilla' || sortField === 'cuadrilla_ejecutora') {
        valA = resolveCuadrillaDeSitio(a.id_sitio, a.id_obs, sitiosMap) || sInfoA.cuadrilla || ''
        valB = resolveCuadrillaDeSitio(b.id_sitio, b.id_obs, sitiosMap) || sInfoB.cuadrilla || ''
      } else if (sortField === 'tecnico' || sortField === 'tecnico_ejecutor') {
        valA = formatPrimerNombrePrimerApellido(resolverNombreTecnico(a.tecnico_ejecutor) || a.tecnico_ejecutor) || ''
        valB = formatPrimerNombrePrimerApellido(resolverNombreTecnico(b.tecnico_ejecutor) || b.tecnico_ejecutor) || ''
      } else if (sortField === 'localidad') {
        valA = sInfoA.localidad || ''
        valB = sInfoB.localidad || ''
      } else if (sortField === 'zona') {
        valA = sInfoA.zona || ''
        valB = sInfoB.zona || ''
      }

      if (!valA && !valB) return 0
      if (!valA) return 1
      if (!valB) return -1
      return dir * valA.localeCompare(valB, undefined, { numeric: true, sensitivity: 'base' })
    })
  }, [observaciones, sortField, sortDirection, sitiosMap])

  const totalPages = Math.ceil(totalCount / pageSize) || 1
  const totalSitios = idSitio ? 1 : (sitiosFiltradosPorProyecto.length || (proyecto === 'ampliacion' ? 27 : (proyecto === 'original' ? 156 : 183)))

  const obsColumns = useMemo(() => [
    {
      key: 'codigo',
      label: 'Código',
      className: 'col-obs-cod',
      align: 'left',
      sortable: true,
      render: (o) => <span className="site-code-badge">{o.id_obs}</span>
    },
    {
      key: 'tecnico_ejecutor',
      label: (
        <>
          <span className="col-header-full">Técnico Ejecutor</span>
          <span className="col-header-short">Técnico</span>
        </>
      ),
      title: 'Técnico Ejecutor',
      className: 'col-obs-tecnico',
      align: 'left',
      sortable: true,
      render: (o) => {
        const tecCod = resolverIdPersonalTecnico(o.tecnico_ejecutor) || o.tecnico_ejecutor
        const tecNom = formatPrimerNombrePrimerApellido(resolverNombreTecnico(o.tecnico_ejecutor) || o.tecnico_ejecutor) || ''
        return tecNom ? (
          <span className="obs-revisor-pill" style={{ background: '#f0fdf4', borderColor: '#bbf7d0', color: '#166534' }} title={tecCod ? `${tecNom} (Cód: ${tecCod})` : tecNom}>
            <User size={12} color="#16a34a" style={{ flexShrink: 0 }} />
            <span style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
              {tecNom}
            </span>
          </span>
        ) : (
          <span className="t-meta" style={{ color: 'var(--text-muted)' }}>—</span>
        )
      }
    },
    {
      key: 'sitio',
      label: (
        <>
          <span className="col-header-full">Código de Sitio</span>
          <span className="col-header-short">Sitio</span>
        </>
      ),
      title: 'Código de Sitio',
      className: 'col-obs-sitio',
      align: 'left',
      sortable: true,
      render: (o) => (
        <span className="site-code-badge" style={{ color: 'var(--accent)' }}>
          {o.id_sitio}
        </span>
      )
    },
    {
      key: 'localidad',
      label: 'Localidad',
      className: 'col-obs-localidad',
      align: 'left',
      sortable: true,
      render: (o) => {
        const sInfo = sitiosMap[o.id_sitio] || {}
        return (
          <span className="obs-localidad-text" title={sInfo.localidad || ''}>
            {sInfo.localidad || '—'}
          </span>
        )
      }
    },
    {
      key: 'estado',
      label: (
        <>
          <span className="col-header-full">Estado COVEPA</span>
          <span className="col-header-short">Estado</span>
        </>
      ),
      title: 'Estado COVEPA',
      className: 'col-obs-estado',
      align: 'left',
      sortable: true,
      render: (o) => {
        const estadoNorm = normalizarEstadoObservacion(o.estado_covepa, Boolean(o.fecha_subsanacion))
        return (
          <span className={`estado-badge ${estadoCovepaBadge(estadoNorm)}`}>
            {estadoNorm}
          </span>
        )
      }
    },
    {
      key: 'fecha',
      label: (
        <>
          <span className="col-header-full">Fecha de Revisión</span>
          <span className="col-header-short">Fecha</span>
        </>
      ),
      title: 'Fecha de Revisión',
      className: 'col-obs-fecha',
      cellClassName: 'cell-obs-fecha',
      align: 'center',
      sortable: true,
      render: (o) => (
        <span className="t-meta" style={{ color: o.fecha_subsanacion ? 'var(--accent)' : 'var(--text-muted)', whiteSpace: 'nowrap', fontVariantNumeric: 'tabular-nums' }}>
          {o.fecha_subsanacion ? getPeruDateStr(o.fecha_subsanacion) : '—'}
        </span>
      )
    },
    {
      key: 'revisor',
      label: 'Revisado por',
      className: 'col-obs-revisor',
      align: 'left',
      sortable: true,
      render: (o) => {
        const stNorm = o.estado_covepa || ''
        const isEnRev = stNorm === 'En Revisión' || stNorm === 'En Revision' || stNorm === 'Solicitando Revisión' || stNorm === 'Solicitando Revision' || stNorm === 'Pendiente'
        const revisorNombre = isEnRev ? '' : (o.revisor || o.validado_por || '')
        return (!isEnRev && esRevisorGilat(revisorNombre, gilatOptions)) ? (
          <span className="obs-revisor-pill" title={revisorNombre}>
            <Users size={12} color="#2563eb" style={{ flexShrink: 0 }} />
            <span style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
              {revisorNombre}
            </span>
          </span>
        ) : (
          <span className="t-meta" style={{ color: 'var(--text-muted)' }}>—</span>
        )
      }
    },
    {
      key: 'ultimo_comentario_pronatel',
      label: (
        <>
          <span className="col-header-full">Último Comentario Pronatel</span>
          <span className="col-header-short">Últ. Pronatel</span>
        </>
      ),
      title: 'Último Comentario de Pronatel',
      className: 'col-obs-pronatel',
      align: 'left',
      sortable: false,
      render: (o) => {
        const txt = (o.ultimo_comentario_pronatel || '').trim()
        return txt ? (
          <span
            className="t-meta"
            title={txt}
            style={{
              display: 'block',
              maxWidth: '240px',
              overflow: 'hidden',
              textOverflow: 'ellipsis',
              whiteSpace: 'nowrap',
              color: 'var(--text-secondary)'
            }}
          >
            {txt}
          </span>
        ) : (
          <span className="t-meta" style={{ color: 'var(--text-muted)' }}>—</span>
        )
      }
    }
  ], [sitiosMap, gilatOptions])

  return (
    <div className="obs-container">
      {/* ── ZONA FIJA SUPERIOR: MEDIDORES + TOOLBAR + ERROR (PÁGINA ESTÁTICA) ── */}
      <div className="obs-fixed-top">
        {/* Barra compacta de control de medidores en móvil */}
        <div className="obs-metrics-mobile-bar">
          <span className="obs-metrics-mobile-title">
            Medidores ({loadingKpis ? '...' : (kpis.total || 0).toLocaleString()} obs)
          </span>
          <button
            type="button"
            className="obs-metrics-mobile-toggle-btn"
            onClick={() => setShowMetricsMobile(prev => !prev)}
            title={showMetricsMobile ? 'Ocultar medidores para ver más lista' : 'Mostrar medidores'}
          >
            <span>{showMetricsMobile ? 'Ocultar' : 'Ver medidores'}</span>
            {showMetricsMobile ? <ChevronUp size={13} /> : <ChevronDown size={13} />}
          </button>
        </div>

        {showMetricsMobile && (
          <MetricGrid columns={5} className="obs-metric-grid-5x2 obs-metrics-grid">
            {/* Fila 1: Total y Flujo de Gestión Operativa */}
            <MetricCard
              icon={<ClipboardList size={20} />}
              label="Total Observaciones"
              value={loadingKpis ? '—' : kpis.total.toLocaleString()}
              subtitle={
                loadingKpis ? 'Cargando...' :
                  proyecto === 'ampliacion' ? 'de 1,236 registros' :
                    proyecto === 'original' ? 'de 4,116 registros' :
                      'de 5,352 registros'
              }
              variant="navy"
              onClick={() => setEstadoCovepa('')}
              active={!estadoCovepa}
              title="Ver todas las observaciones registradas"
            />
            <MetricCard
              icon={<AlertCircle size={20} />}
              label="Pendientes"
              value={loadingKpis ? '—' : kpis.pendientes.toLocaleString()}
              subtitle="Por subsanar en campo"
              variant="amber"
              onClick={() => setEstadoCovepa(prev => prev === 'Pendiente' ? '' : 'Pendiente')}
              active={estadoCovepa === 'Pendiente'}
              title="Filtrar por observaciones pendientes de subsanar"
            />
            <MetricCard
              icon={<Clock size={20} />}
              label="Solicitando Revisión"
              value={loadingKpis ? '—' : (kpis.solicitando || 0).toLocaleString()}
              subtitle="En espera de revisión"
              variant="orange"
              onClick={() => setEstadoCovepa(prev => (prev === 'Solicitando Revisión' || prev === 'Solicitando Revision') ? '' : 'Solicitando Revisión')}
              active={estadoCovepa === 'Solicitando Revisión' || estadoCovepa === 'Solicitando Revision'}
              title="Filtrar por observaciones que solicitan revisión"
            />
            <MetricCard
              icon={<UploadCloud size={20} />}
              label="En Revisión"
              value={loadingKpis ? '—' : (kpis.enRevision || 0).toLocaleString()}
              subtitle="Auditoría en proceso"
              variant="sky"
              onClick={() => setEstadoCovepa(prev => (prev === 'En Revision' || prev === 'En Revisión') ? '' : 'En Revisión')}
              active={estadoCovepa === 'En Revision' || estadoCovepa === 'En Revisión'}
              title="Filtrar por observaciones en proceso de auditoría"
            />
            <MetricCard
              icon={<FileText size={20} />}
              label="Documentación"
              value={loadingKpis ? '—' : (kpis.documentacion || 0).toLocaleString()}
              subtitle="En proceso de informe"
              variant="indigo"
              onClick={() => setEstadoCovepa(prev => (prev === 'Documentación' || prev === 'Documentacion') ? '' : 'Documentación')}
              active={estadoCovepa === 'Documentación' || estadoCovepa === 'Documentacion'}
              title="Filtrar por observaciones en proceso de documentación"
            />

            {/* Fila 2: Pre-validación, Dictámenes y Cierres */}
            <MetricCard
              icon={<Camera size={20} />}
              label="Pre-validadas"
              value={loadingKpis ? '—' : (kpis.prevalidadas || 0).toLocaleString()}
              subtitle="Fotos pendientes"
              variant="teal"
              onClick={() => setEstadoCovepa(prev => (prev === 'Pre-validado' || prev === 'Prevalidado') ? '' : 'Pre-validado')}
              active={estadoCovepa === 'Pre-validado' || estadoCovepa === 'Prevalidado'}
              title="Filtrar por observaciones pre-validadas que requieren registro fotográfico"
            />
            <MetricCard
              icon={<CheckCircle2 size={20} />}
              label="Validadas"
              value={loadingKpis ? '—' : (kpis.validadas || 0).toLocaleString()}
              subtitle="Subsanación conforme"
              variant="emerald"
              onClick={() => setEstadoCovepa(prev => prev === 'Validado' ? '' : 'Validado')}
              active={estadoCovepa === 'Validado'}
              title="Filtrar por observaciones validadas formalmente"
            />
            <MetricCard
              icon={<AlertTriangle size={20} />}
              label="Rechazadas"
              value={loadingKpis ? '—' : (kpis.rechazadas || 0).toLocaleString()}
              subtitle="Observadas por calidad"
              variant="rose"
              onClick={() => setEstadoCovepa(prev => prev === 'Rechazado' ? '' : 'Rechazado')}
              active={estadoCovepa === 'Rechazado'}
              title="Filtrar por observaciones rechazadas que requieren corrección"
            />
            <MetricCard
              icon={<AlertOctagon size={20} />}
              label="Críticas"
              value={loadingKpis ? '—' : (kpis.criticas || 0).toLocaleString()}
              subtitle="Inviable recursos"
              variant="rose"
              onClick={() => setEstadoCovepa(prev => (prev === 'Crítico' || prev === 'Critico') ? '' : 'Crítico')}
              active={estadoCovepa === 'Crítico' || estadoCovepa === 'Critico'}
              title="Filtrar por observaciones críticas que no se ejecutarán por exceder recursos"
            />
            <MetricCard
              icon={<Ban size={20} />}
              label="Descartadas"
              value={loadingKpis ? '—' : (kpis.descartadas || 0).toLocaleString()}
              subtitle="Cerradas / no procede"
              variant="purple"
              onClick={() => setEstadoCovepa(prev => prev === 'Descartado' ? '' : 'Descartado')}
              active={estadoCovepa === 'Descartado'}
              title="Filtrar por observaciones descartadas"
            />
          </MetricGrid>
        )}

        {/* ── Toolbar Filtros — Fila 1: Buscador + Filtros | Fila 2: Acciones + Switch ── */}
        <div className="obs-toolbar">
          {/* Fila 1: Selector de Ámbito, Buscador y Filtros comparten el espacio */}
          <div className="obs-toolbar-row-search-filter">
            {/* Selector de Ámbito de Proyecto: Todos / Original / Ampliación (Solo en PC/Tablet grande para dar espacio prioritario al buscador en celular) */}
            <div className="obs-proyecto-toggle obs-proyecto-toggle-desktop" role="group" aria-label="Filtro de proyecto">
              <button
                type="button"
                className={`obs-proj-btn ${proyecto === 'todos' ? 'active' : ''}`}
                onClick={() => handleProyectoChange('todos')}
                title="Ver todo el proyecto consolidado (Original + Ampliación)"
              >
                <Globe size={13} />
                <span>Todos</span>
              </button>
              <button
                type="button"
                className={`obs-proj-btn ${proyecto === 'original' ? 'active' : ''}`}
                onClick={() => handleProyectoChange('original')}
                title="Filtrar solo Amazonas Original (sitios AM-...)"
              >
                <span>Original</span>
              </button>
              <button
                type="button"
                className={`obs-proj-btn ${proyecto === 'ampliacion' ? 'active' : ''}`}
                onClick={() => handleProyectoChange('ampliacion')}
                title="Filtrar solo Amazonas Ampliación (sitios AMEX-...)"
              >
                <span>Ampliación</span>
              </button>
            </div>

            <div className="obs-search-box">
              <Search size={16} className="obs-search-icon" />
              <input
                id="obs-search-input"
                type="text"
                placeholder="Buscar código, sitio, localidad, detalle..."
                className="obs-search-input"
                value={searchInputVal}
                onChange={e => handleSearchChange(e.target.value)}
              />
              {searchInputVal && (
                <button
                  type="button"
                  className="clear-search-btn"
                  onClick={() => {
                    setSearch('')
                    setSearchInputVal('')
                    if (searchParams.get('search')) {
                      const newParams = new URLSearchParams(searchParams)
                      newParams.delete('search')
                      setSearchParams(newParams, { replace: true })
                    }
                  }}
                  title="Borrar texto de búsqueda"
                >
                  <X size={15} />
                </button>
              )}
            </div>

            {/* Ancla y Tarjeta Superpuesta de Filtros (Popover) */}
            <div className="obs-filter-popover-anchor" ref={filterPopoverRef}>
              <button
                type="button"
                className={`obs-filter-trigger-btn ${activeFilterCount > 0 ? 'has-active' : ''}`}
                onClick={() => setFilterPopoverOpen(prev => !prev)}
                title="Filtros avanzados"
              >
                <SlidersHorizontal size={15} />
                <span>Filtros</span>
                {activeFilterCount > 0 && (
                  <span className="obs-filter-count-badge">{activeFilterCount}</span>
                )}
              </button>

              {filterPopoverOpen && (
                <div className="obs-filter-popover-card">
                  <div className="obs-filter-popover-header">
                    <div className="t-name flex items-center gap-1.5" style={{ color: 'var(--primary)' }}>
                      <Filter size={14} />
                      <span>Filtros de observaciones</span>
                    </div>
                    {activeFilterCount > 0 && (
                      <button
                        type="button"
                        className="obs-popover-clear-btn"
                        onClick={clearAdvancedFilters}
                        title="Restablecer filtros"
                      >
                        <X size={12} /> Limpiar ({activeFilterCount})
                      </button>
                    )}
                  </div>

                  <div className="obs-filter-popover-body">
                    {/* Ámbito de Proyecto */}
                    <div className="obs-popover-field">
                      <label className="obs-popover-label">
                        <Globe size={12} /> Ámbito del Proyecto
                      </label>
                      <select
                        className="popover-select"
                        value={proyecto}
                        onChange={e => handleProyectoChange(e.target.value)}
                      >
                        <option value="todos">🌐 Todo el Proyecto (Consolidado)</option>
                        <option value="original">🏛️ Amazonas Original (AM-...)</option>
                        <option value="ampliacion">🚀 Amazonas Ampliación (AMEX-...)</option>
                      </select>
                    </div>

                    {/* Cuadrilla */}
                    <div className="obs-popover-field">
                      <label className="obs-popover-label">
                        <Layers size={12} /> Cuadrilla
                      </label>
                      <select
                        className="popover-select"
                        value={cuadrilla}
                        onChange={e => {
                          const nuevaCuad = e.target.value
                          setCuadrilla(nuevaCuad)
                          if (nuevaCuad && idSitio) {
                            const sInfo = sitiosMap[idSitio]
                            const cuadSitio = String(sInfo?.cuadrilla || sInfo?.grupo || '').toUpperCase().replace(/GRUPO/g, 'CUADRILLA').trim()
                            if (cuadSitio && cuadSitio !== nuevaCuad) setIdSitio('')
                          }
                          setPage(1)
                        }}
                      >
                        <option value="">Todas las Cuadrillas (1 a 4)</option>
                        <option value="CUADRILLA 1">CUADRILLA 1 (Jhonatan Flores · Marco Chamba)</option>
                        <option value="CUADRILLA 2">CUADRILLA 2 (Juan Castro · Willy Fernández)</option>
                        <option value="CUADRILLA 3">CUADRILLA 3 (Alfonso Curi · William Ávila)</option>
                        <option value="CUADRILLA 4">CUADRILLA 4 (Hugo Espinoza · Daniel Javier)</option>
                      </select>
                    </div>

                    {/* Protocolo */}
                    <div className="obs-popover-field">
                      <label className="obs-popover-label">
                        <FileText size={12} /> Protocolo
                      </label>
                      <select
                        className="popover-select"
                        value={protocolo}
                        onChange={e => { setProtocolo(e.target.value); setPage(1) }}
                      >
                        <option value="">Todos los Protocolos</option>
                        {filtros.protocolos.map(p => (
                          <option key={p} value={p}>{p}</option>
                        ))}
                      </select>
                    </div>

                    {/* Sitio */}
                    <div className="obs-popover-field">
                      <label className="obs-popover-label">
                        <MapPin size={12} /> Sitio / Localidad
                      </label>
                      <select
                        className="popover-select"
                        value={idSitio}
                        onChange={e => { setIdSitio(e.target.value); setPage(1) }}
                      >
                        <option value="">Todos los Sitios ({sitiosFiltradosPorProyecto.length})</option>
                        {sitiosFiltradosPorProyecto.map(s => {
                          const loc = sitiosMap[s]?.localidad
                          return (
                            <option key={s} value={s}>
                              {s}{loc ? ` · ${loc}` : ''}
                            </option>
                          )
                        })}
                      </select>
                    </div>

                    {/* Estado COVEPA */}
                    <div className="obs-popover-field">
                      <label className="obs-popover-label">
                        <Filter size={12} /> Estado COVEPA
                      </label>
                      <select
                        className="popover-select"
                        value={estadoCovepa}
                        onChange={e => { setEstadoCovepa(e.target.value); setPage(1) }}
                      >
                        <option value="">Todos los Estados</option>
                        {filtros.estadosCovepa.map(s => (
                          <option key={s} value={s}>{s}</option>
                        ))}
                      </select>
                    </div>

                    {/* Demora / Incidentes */}
                    <div className="obs-popover-field">
                      <label className="obs-popover-label">
                        <AlertTriangle size={12} /> Demora / Incidentes
                      </label>
                      <select
                        className="popover-select"
                        value={filtroDemora}
                        onChange={e => { setFiltroDemora(e.target.value); setPage(1) }}
                      >
                        <option value="">Todas (Demora / Incidentes)</option>
                        <option value="CON_DEMORA">⚠️ Con Demora Justificada</option>
                        <option value="SIN_DEMORA">✓ Sin Demora (Normal)</option>
                      </select>
                    </div>
                  </div>

                  <div className="obs-filter-popover-footer">
                    <button
                      type="button"
                      className="obs-popover-apply-btn"
                      onClick={() => setFilterPopoverOpen(false)}
                    >
                      Listo
                    </button>
                  </div>
                </div>
              )}
            </div>

            {/* Botón Refrescar (en Fila 1 junto al buscador y filtros) */}
            <button
              className="refresh-btn"
              onClick={() => {
                loadData()
                loadKpis(true)
                loadAgrupada()
                if (vista === 'agrupada') setAgrupadaRefreshKey(prev => prev + 1)
              }}
              disabled={loading || loadingAgrupada}
              title="Refrescar datos"
            >
              <RefreshCw size={15} className={loading || loadingAgrupada ? 'spinning' : ''} />
            </button>
          </div>

          {/* Fila 2: Solo Botón Revisión a la izquierda y Switch a la derecha */}
          <div className="obs-toolbar-row-actions">
            {/* Botón Pasar a En Revisión (Oculto para modo solo lectura / Invitado) */}
            {!isReadOnly ? (
              <button
                type="button"
                className={`obs-batch-revision-btn ${(kpis.solicitando || 0) === 0 ? 'is-empty' : ''}`}
                onClick={handlePasarTodasAEnRevision}
                disabled={batchLoading}
                title={
                  (kpis.solicitando || 0) > 0
                    ? `Pasar las ${kpis.solicitando} observaciones en espera a 'En Revisión'`
                    : 'Pasar observaciones solicitando revisión a En Revisión'
                }
              >
                {batchLoading ? (
                  <RefreshCw size={14} className="spinning" />
                ) : (
                  <CheckCheck size={15} />
                )}
                <span className="obs-batch-text-desktop">
                  {batchLoading ? 'Procesando...' : 'Pasar a En Revisión'}
                </span>
                <span className="obs-batch-text-mobile">
                  {batchLoading ? 'Procesando...' : 'Revisar'}
                </span>
                <span className="obs-batch-count-badge">
                  {kpis.solicitando || 0}
                </span>
              </button>
            ) : (
              <div style={{ display: 'inline-flex', alignItems: 'center', gap: '6px', fontSize: 'var(--text-xs)', color: 'var(--text-muted)', fontWeight: 'var(--fw-medium)', padding: '0.4rem 0.6rem' }}>
                <span>👁️ Modo Solo Lectura</span>
              </div>
            )}

            {/* Toggle vista: Tabla (predeterminada) / Por sitio */}
            <div className="vista-toggle">
              <button
                className={`vista-toggle-btn ${vista === 'tabla' ? 'active' : ''}`}
                onClick={() => setVista('tabla')}
                title="Vista tabla detallada (predeterminada)"
              >
                <Table2 size={14} /> <span>Tabla</span>
              </button>
              <button
                className={`vista-toggle-btn ${vista === 'agrupada' ? 'active' : ''}`}
                onClick={() => setVista('agrupada')}
                title="Vista agrupada por sitio"
              >
                <LayoutList size={14} /> <span>Por sitio</span>
              </button>
            </div>
          </div>
        </div>

        {/* ── Error ── */}
        {error && (
          <div className="sitios-error-banner"><AlertCircle size={18} /> {error}</div>
        )}
      </div>

      {/* ── Vista Agrupada o Tabla ── */}
      {vista === 'agrupada' ? (
        <div className="obs-agrupada-wrapper">
          <GrupadaView
            resumen={gruposData}
            loading={loadingAgrupada}
            filtros={filtrosActivos}
            sitiosMap={sitiosMap}
            onSelectObs={obs => setSelectedObs(obs)}
            gilatOptions={gilatOptions}
            refreshTrigger={agrupadaRefreshKey}
          />
        </div>
      ) : (
        <ErpTable
          columns={obsColumns}
          data={observacionesOrdenadas}
          keyField="id_obs"
          loading={loading}
          loadingMessage="Cargando observaciones..."
          emptyIcon={<ClipboardList size={48} opacity={0.3} />}
          emptyTitle="Sin resultados"
          emptyDescription="No se encontraron observaciones con los filtros aplicados."
          sortField={sortField}
          sortDirection={sortDirection}
          onSort={handleSort}
          onRowClick={o => setSelectedObs(o)}
          rowClassName="sitio-row"
          page={page}
          pageSize={pageSize}
          totalCount={totalCount}
          onPageChange={setPage}
          hasActiveFilters={hasActiveFilters}
          entityName="observaciones"
          minWidth={null}
        />
      )}

      {/* VENTANA EMERGENTE — DETALLE COMPLETO DE OBSERVACIÓN */}
      {selectedObs && (
        <ModalDetalleObservacion
          obs={selectedObs}
          sitiosMap={sitiosMap}
          gilatOptions={gilatOptions}
          onClose={() => setSelectedObs(null)}
          onSaved={handleObsSaved}
        />
      )}
    </div>
  )
}
