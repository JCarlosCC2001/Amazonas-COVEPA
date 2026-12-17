import { useState, useEffect, useCallback, useRef, useMemo } from 'react'
import { supabase } from '../../lib/supabase'
import {
  X, CheckCircle2, AlertTriangle, FileText, ChevronUp, Calendar,
  Users, User, Check, RefreshCw, Clock, ArrowLeft, Loader2
} from 'lucide-react'
import UltimoCambioBadge from './UltimoCambioBadge'
import TimeMaskInput, { diffTimeHHMM } from './TimeMaskInput'
import FichaTecnicaObservacion from './FichaTecnicaObservacion'
import ModalConfirmacionEstado, { esEstadoProtegido, esEstadoRequiereConfirmacion } from './ModalConfirmacionEstado'
import {
  updateObservacionCovepa,
  sincronizarEstadoConControlFotos,
  fetchObservacionDetalleCompleto,
  esRevisorGilat
} from '../../services/observacionesService'
import {
  sincronizarAuditoriaObservacion,
  sincronizarComentarioObservacion,
  sincronizarJustificacionDemora,
  sincronizarTiemposEjecucion,
  resolverNombreAuditor
} from '../../services/auditoriaSyncService'
import {
  resolveCuadrillaDeSitio,
  resolverIdPersonalTecnico,
  resolverNombreTecnico
} from '../../shared/reportesCore'
import { fetchPersonal } from '../../services/personalService'
import { useAuth } from '../../hooks/useAuth'
import { resolverDatosGeograficosSitio } from '../../utils/protocolosCatalogo'
import { getPeruDateStr, getPeruISOString, formatPrimerNombrePrimerApellido } from '../../utils/helpers'

// Fallback canónico con los 8 técnicos oficiales con cuadrilla designada
export const TECNICOS_CUADRILLA_BASE = [
  { id: '554a3a58-bf04-480a-8795-d85e055ee4c6', nombre: 'Jhonatan Flores', cargo: 'TÉCNICO', cuadrilla: 'CUADRILLA 1' },
  { id: '4f9d2cc7-3a88-42f9-b9ac-e97eec0277fe', nombre: 'Marco Chamba', cargo: 'TÉCNICO', cuadrilla: 'CUADRILLA 1' },
  { id: '84444118-163f-4568-8040-e60e1824fd73', nombre: 'Juan Castro', cargo: 'TÉCNICO', cuadrilla: 'CUADRILLA 2' },
  { id: '61d6e0fc-81ae-4e84-9841-1436795d27fd', nombre: 'Willy Fernández', cargo: 'TÉCNICO', cuadrilla: 'CUADRILLA 2' },
  { id: '4b56f618-981f-4f2a-a901-4a4de4543899', nombre: 'Alfonso Curi', cargo: 'TÉCNICO', cuadrilla: 'CUADRILLA 3' },
  { id: '19ff0cdf-7afc-4e50-94b2-f1a9998de148', nombre: 'William Avila', cargo: 'TÉCNICO', cuadrilla: 'CUADRILLA 3' },
  { id: '98a85d5b-9514-43f6-ae29-6a8c2ef6d06c', nombre: 'Hugo Espinoza', cargo: 'TÉCNICO', cuadrilla: 'CUADRILLA 4' },
  { id: '05db4c32-3c7a-42e4-a0aa-8ac33dd5c75f', nombre: 'Daniel Javier', cargo: 'TÉCNICO', cuadrilla: 'CUADRILLA 4' }
]

export default function ModalDetalleObservacion({ obs, sitiosMap = {}, gilatOptions = [], onClose, onSaved }) {
  const { user, personalMember, canEditDemoras, isAdmin, isReadOnly } = useAuth()
  const [obsLocal, setObsLocal] = useState(obs)
  const [navHistory, setNavHistory] = useState([])
  const [navLoading, setNavLoading] = useState(false)
  const [updating, setUpdating] = useState(false)
  const [commentVal, setCommentVal] = useState(obs?.comentario_covepa || '')
  const [savingComment, setSavingComment] = useState(false)
  const [savedComment, setSavedComment] = useState(false)
  const [delayVal, setDelayVal] = useState(obs?.justificacion_demora || '')
  const [savingDelay, setSavingDelay] = useState(false)
  const [savedDelay, setSavedDelay] = useState(false)
  const [realTimeVal, setRealTimeVal] = useState(obs?.tiempo_ejecucion_real || '')
  const [delayTimeVal, setDelayTimeVal] = useState(obs?.tiempo_ejecucion_demora || '')
  const [savingTime, setSavingTime] = useState(false)
  const [savedTime, setSavedTime] = useState(false)
  const [showDemoraBox, setShowDemoraBox] = useState(false)
  const [showHistorial] = useState(false)
  const [historialRefreshKey, setHistorialRefreshKey] = useState(0)
  const [confirmModalData, setConfirmModalData] = useState(null)
  const [personalList, setPersonalList] = useState([])

  const modalBodyRef = useRef(null)

  useEffect(() => {
    let mounted = true
    fetchPersonal().then(list => {
      if (mounted) setPersonalList(list || [])
    }).catch(() => { })
    return () => { mounted = false }
  }, [])

  const isDirtyCommentRef = useRef(false)
  const commentValRef = useRef(commentVal)
  commentValRef.current = commentVal
  const isDirtyDelayRef = useRef(false)
  const delayValRef = useRef(delayVal)
  delayValRef.current = delayVal
  const isDirtyTimeRef = useRef(false)
  const realTimeRef = useRef(realTimeVal)
  realTimeRef.current = realTimeVal
  const delayTimeRef = useRef(delayTimeVal)
  delayTimeRef.current = delayTimeVal

  const sitioInfo = resolverDatosGeograficosSitio(obsLocal?.id_sitio, sitiosMap)
  const localidad = sitioInfo.localidad || sitioInfo.nombre_nodo || ''
  const cuadrilla = sitioInfo.cuadrilla || ''
  const zona = sitioInfo.zona || ''

  const aplicarObservacionEnModal = useCallback((targetObs) => {
    if (!targetObs) return
    setObsLocal(targetObs)
    setCommentVal(targetObs.comentario_covepa || '')
    setDelayVal(targetObs.justificacion_demora || '')
    setRealTimeVal(targetObs.tiempo_ejecucion_real || '')
    setDelayTimeVal(targetObs.tiempo_ejecucion_demora || '')
    isDirtyCommentRef.current = false
    isDirtyDelayRef.current = false
    isDirtyTimeRef.current = false
    setShowDemoraBox(Boolean(
      (targetObs.justificacion_demora && targetObs.justificacion_demora.trim()) ||
      (targetObs.tiempo_ejecucion_real && targetObs.tiempo_ejecucion_real.trim()) ||
      (targetObs.tiempo_ejecucion_demora && targetObs.tiempo_ejecucion_demora.trim())
    ))

    if (
      targetObs.comentario_final === undefined ||
      targetObs.comentario_pronatel === undefined ||
      targetObs.comentario_inicial === undefined
    ) {
      supabase
        .from('observaciones')
        .select('comentario_inicial, comentario_complementario, comentario_final, comentario_pronatel, acuerdo_subsanacion')
        .eq('id_obs', targetObs.id_obs)
        .maybeSingle()
        .then(({ data }) => {
          if (data) {
            setObsLocal(prev => (prev?.id_obs === targetObs.id_obs ? { ...prev, ...data } : prev))
          }
        })
        .catch(err => console.warn('Advertencia cargando textos bajo demanda:', err))
    }
  }, [])

  useEffect(() => {
    if (obs) {
      setNavHistory([])
      aplicarObservacionEnModal(obs)
    }
  }, [obs?.id_obs, aplicarObservacionEnModal])

  const currentEstado = obsLocal?.estado_covepa || (obsLocal?.fecha_subsanacion ? 'Validado' : 'Pendiente')
  const isEnRevCurrent = currentEstado === 'Pendiente' || currentEstado === 'Solicitando Revisión' || currentEstado === 'Solicitando Revision' || currentEstado === 'En Revision' || currentEstado === 'En Revisión' || currentEstado === 'Documentación' || currentEstado === 'Documentacion' || currentEstado === 'Crítico' || currentEstado === 'Critico'
  const currentRevisor = isEnRevCurrent ? '' : (obsLocal?.revisor || obsLocal?.validado_por || '')
  const currentFecha = isEnRevCurrent ? '' : (obsLocal?.fecha_subsanacion || '')
  const showRevisorYFecha = !isEnRevCurrent
  const isProtectedCurrent = esEstadoProtegido(currentEstado)
  const isLockedForNonAdmin = !isAdmin && isProtectedCurrent

  // Guardado de comentario en tiempo real (COVEPA)
  const saveCommentNow = useCallback(async () => {
    if (!isDirtyCommentRef.current || !obsLocal?.id_obs) return
    setSavingComment(true)
    try {
      const val = commentValRef.current || ''
      const responsableSesion = resolverNombreAuditor(user, personalMember)
      await sincronizarComentarioObservacion(obsLocal.id_obs, val, obsLocal.id_sitio, {
        usuarioNombre: responsableSesion,
        usuarioEmail: user?.email,
        usuarioId: user?.id,
        origen: 'observaciones',
        estadoActual: obsLocal.estado_covepa || 'Pendiente'
      })
      setHistorialRefreshKey(k => k + 1)
      isDirtyCommentRef.current = false
      setSavedComment(true)
      setTimeout(() => setSavedComment(false), 2500)
      if (onSaved) {
        onSaved({ ...obsLocal, comentario_covepa: val })
      }
    } catch (err) {
      console.error('Error al guardar comentario COVEPA:', err)
    } finally {
      setSavingComment(false)
    }
  }, [obsLocal, onSaved, user, personalMember])

  // Guardado de justificación de demora en tiempo real (COVEPA)
  const saveDelayNow = useCallback(async () => {
    if (!isDirtyDelayRef.current || !obsLocal?.id_obs) return
    setSavingDelay(true)
    try {
      const val = delayValRef.current || ''
      const justificacionLimpia = val.trim() !== '' ? val.trim() : null
      const responsableSesion = resolverNombreAuditor(user, personalMember)
      await sincronizarJustificacionDemora(obsLocal.id_obs, justificacionLimpia, obsLocal.id_sitio, {
        usuarioNombre: responsableSesion,
        usuarioEmail: user?.email,
        usuarioId: user?.id,
        origen: 'observaciones',
        estadoActual: obsLocal.estado_covepa || 'Pendiente'
      })
      isDirtyDelayRef.current = false
      setSavedDelay(true)
      setTimeout(() => setSavedDelay(false), 2500)
      setHistorialRefreshKey(k => k + 1)
      const ahoraIso = justificacionLimpia ? new Date().toISOString() : null
      setObsLocal(prev => ({ ...prev, justificacion_demora: justificacionLimpia, fecha_registro_demora: ahoraIso }))
      if (onSaved) {
        onSaved({ ...obsLocal, justificacion_demora: justificacionLimpia, fecha_registro_demora: ahoraIso })
      }
    } catch (err) {
      console.error('Error al guardar justificación de demora:', err)
    } finally {
      setSavingDelay(false)
    }
  }, [obsLocal, onSaved, user, personalMember])

  // Guardado de tiempos de ejecución en tiempo real (COVEPA)
  const saveTimeNow = useCallback(async () => {
    if (!isDirtyTimeRef.current || !obsLocal?.id_obs) return
    setSavingTime(true)
    try {
      const tReal = realTimeRef.current ? realTimeRef.current.trim() : null
      const tDemora = delayTimeRef.current ? delayTimeRef.current.trim() : null
      const responsableSesion = resolverNombreAuditor(user, personalMember)
      await sincronizarTiemposEjecucion(obsLocal.id_obs, { tiempoReal: tReal, tiempoDemora: tDemora }, obsLocal.id_sitio, {
        usuarioNombre: responsableSesion,
        usuarioEmail: user?.email,
        usuarioId: user?.id,
        origen: 'observaciones',
        estadoActual: obsLocal.estado_covepa || 'Pendiente'
      })
      isDirtyTimeRef.current = false
      setSavedTime(true)
      setTimeout(() => setSavedTime(false), 2500)
      setHistorialRefreshKey(k => k + 1)
      if (onSaved) {
        onSaved({ ...obsLocal, tiempo_ejecucion_real: tReal, tiempo_ejecucion_demora: tDemora })
      }
    } catch (err) {
      console.error('Error al guardar tiempos de ejecución:', err)
    } finally {
      setSavingTime(false)
    }
  }, [obsLocal, onSaved, user, personalMember])

  const flushDirtyFields = useCallback(async () => {
    if (isDirtyCommentRef.current) await saveCommentNow()
    if (isDirtyDelayRef.current) await saveDelayNow()
    if (isDirtyTimeRef.current) await saveTimeNow()
  }, [saveCommentNow, saveDelayNow, saveTimeNow])

  // Navegar a una observación relacionada desde Ficha Técnica
  const handleSelectRelacionada = useCallback(async (relItem) => {
    if (!relItem?.id_obs || navLoading) return
    setNavLoading(true)
    try {
      await flushDirtyFields()
      const fullObs = await fetchObservacionDetalleCompleto(relItem.id_obs, relItem.id_sitio)
      if (!fullObs) return
      setNavHistory(prev => [...prev, obsLocal])
      aplicarObservacionEnModal(fullObs)
      setHistorialRefreshKey(k => k + 1)
      if (modalBodyRef.current) {
        modalBodyRef.current.scrollTo({ top: 0, behavior: 'smooth' })
      }
    } catch (err) {
      console.error('Error cargando observación relacionada:', err)
    } finally {
      setNavLoading(false)
    }
  }, [navLoading, flushDirtyFields, obsLocal, aplicarObservacionEnModal])

  // Volver a la observación anterior en el historial de navegación del modal
  const handleVolverAnterior = useCallback(async () => {
    if (navHistory.length === 0 || navLoading) return
    setNavLoading(true)
    try {
      await flushDirtyFields()
      const prevObs = navHistory[navHistory.length - 1]
      setNavHistory(prev => prev.slice(0, -1))
      aplicarObservacionEnModal(prevObs)
      setHistorialRefreshKey(k => k + 1)
      if (modalBodyRef.current) {
        modalBodyRef.current.scrollTo({ top: 0, behavior: 'smooth' })
      }
    } finally {
      setNavLoading(false)
    }
  }, [navHistory, navLoading, flushDirtyFields, aplicarObservacionEnModal])

  const diffInfo = useMemo(() => diffTimeHHMM(realTimeVal, delayTimeVal), [realTimeVal, delayTimeVal])
  const hasDelayData = Boolean((delayVal && delayVal.trim()) || (realTimeVal && realTimeVal.trim()) || (delayTimeVal && delayTimeVal.trim()))
  const isDemoraExpanded = hasDelayData || showDemoraBox

  const handleCommentChange = (e) => {
    setCommentVal(e.target.value)
    isDirtyCommentRef.current = true
  }

  const handleBlurComment = () => {
    saveCommentNow()
  }

  const handleDelayChange = (e) => {
    setDelayVal(e.target.value)
    isDirtyDelayRef.current = true
  }

  const handleBlurDelay = () => {
    saveDelayNow()
  }

  const handleCloseWithAutoSave = useCallback(async () => {
    await flushDirtyFields()
    onClose()
  }, [flushDirtyFields, onClose])

  // Cerrar con tecla Escape
  useEffect(() => {
    const handleKeyDown = (e) => {
      if (e.key === 'Escape') {
        handleCloseWithAutoSave()
      }
    }
    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [handleCloseWithAutoSave])

  const handleRequestEstadoChange = (targetValue) => {
    if (targetValue === currentEstado) return

    if (!isAdmin && esEstadoProtegido(currentEstado)) {
      alert(`Esta observación se encuentra en estado "${currentEstado}". Solo un Administrador tiene autorización para modificar su estado.`)
      return
    }

    if (!isAdmin && esEstadoProtegido(targetValue)) {
      alert('Solo el administrador tiene autorización para asignar los estados Pre-validado, Crítico o Descartado.')
      return
    }

    if (esEstadoRequiereConfirmacion(currentEstado) || esEstadoRequiereConfirmacion(targetValue)) {
      setConfirmModalData({
        nuevoEstado: targetValue
      })
      return
    }

    handleSetEstado(targetValue)
  }

  // 1. Cambio de Estado — Flujo idéntico a Programación (sincronización con Control Fotos + Historial)
  const handleSetEstado = async (nuevoEstado, designacion = null) => {
    if (!isAdmin && (esEstadoProtegido(currentEstado) || esEstadoProtegido(nuevoEstado))) {
      alert('Solo el administrador tiene autorización para modificar observaciones en estados protegidos (Pre-validado, Crítico o Descartado).')
      return
    }
    setUpdating(true)
    try {
      const responsableSesion = resolverNombreAuditor(user, personalMember)
      const esEnRev = nuevoEstado === 'En Revisión' || nuevoEstado === 'En Revision' || nuevoEstado === 'Solicitando Revisión' || nuevoEstado === 'Solicitando Revision' || nuevoEstado === 'Documentación' || nuevoEstado === 'Documentacion'
      const revisorGilatActual = esEnRev ? null : (esRevisorGilat(obsLocal.revisor, gilatOptions) ? obsLocal.revisor : null)

      let comentarioActual = commentValRef.current ?? obsLocal.comentario_covepa ?? null
      const fechaIso = getPeruISOString()

      const cuadDelSitio = resolveCuadrillaDeSitio(obsLocal.id_sitio, obsLocal.id_obs, sitiosMap)

      let tecFinal = (designacion && 'tecnico' in designacion)
        ? (designacion.tecnico || null)
        : (obsLocal.tecnico_ejecutor || null)
      if (tecFinal) tecFinal = resolverIdPersonalTecnico(tecFinal) || tecFinal
      let cuadFinal = cuadDelSitio

      if (nuevoEstado === 'Descartado') {
        tecFinal = null
        cuadFinal = cuadDelSitio
      }

      await sincronizarEstadoConControlFotos(
        obsLocal.id_obs,
        nuevoEstado,
        revisorGilatActual,
        comentarioActual,
        {
          idSitio: obsLocal.id_sitio,
          fechaSubsanacionPrevia: obsLocal.fecha_subsanacion,
          estadoAnterior: obsLocal.estado_covepa || (obsLocal.fecha_subsanacion ? 'Validado' : 'Pendiente'),
          usuarioNombre: responsableSesion,
          usuarioEmail: user?.email,
          usuarioId: personalMember?.id_personal || user?.id,
          origen: 'observaciones',
          tecnicoDesignado: tecFinal,
          cuadrillaDesignada: cuadFinal
        }
      )

      const updatedRow = {
        ...obsLocal,
        estado_covepa: nuevoEstado,
        fecha_subsanacion: fechaIso,
        revisor: revisorGilatActual,
        comentario_covepa: comentarioActual,
        tecnico_ejecutor: tecFinal
      }

      setObsLocal(updatedRow)
      setHistorialRefreshKey(k => k + 1)
      if (onSaved) onSaved(updatedRow)
    } catch (err) {
      alert('Error actualizando estado de observación: ' + err.message)
    } finally {
      setUpdating(false)
    }
  }

  // 2. Modificar Revisor — Flujo idéntico a Programación
  const handleUpdateRevisor = async (newRevisor) => {
    setUpdating(true)
    try {
      const st = obsLocal?.estado_covepa || ''
      if (st === 'En Revisión' || st === 'En Revision' || st === 'Solicitando Revisión' || st === 'Solicitando Revision') {
        alert('Una observación con estado En Revisión no puede tener revisor asignado.')
        return
      }
      const val = (newRevisor && esRevisorGilat(newRevisor, gilatOptions)) ? newRevisor : null
      await updateObservacionCovepa(obsLocal.id_obs, { revisor: val, id_sitio: obsLocal.id_sitio })
      const updatedRow = { ...obsLocal, revisor: val }
      setObsLocal(updatedRow)
      if (onSaved) onSaved(updatedRow)
    } catch (err) {
      alert('Error actualizando revisor: ' + err.message)
    } finally {
      setUpdating(false)
    }
  }

  // 3. Modificar Fecha — Flujo idéntico a Programación
  const handleUpdateFecha = async (newFecha) => {
    setUpdating(true)
    try {
      const valFecha = newFecha ? getPeruISOString(newFecha) : null
      await updateObservacionCovepa(obsLocal.id_obs, { fecha_subsanacion: valFecha, id_sitio: obsLocal.id_sitio })
      const updatedRow = { ...obsLocal, fecha_subsanacion: valFecha }
      setObsLocal(updatedRow)
      if (onSaved) onSaved(updatedRow)
    } catch (err) {
      alert('Error actualizando fecha: ' + err.message)
    } finally {
      setUpdating(false)
    }
  }

  // 4. Modificar Técnico Ejecutor directamente desde la lista desplegable
  const handleUpdateTecnico = async (newTecId) => {
    setUpdating(true)
    try {
      const val = newTecId || null
      await updateObservacionCovepa(obsLocal.id_obs, { tecnico_ejecutor: val, id_sitio: obsLocal.id_sitio })
      const updatedRow = { ...obsLocal, tecnico_ejecutor: val }
      setObsLocal(updatedRow)
      if (onSaved) onSaved(updatedRow)
    } catch (err) {
      alert('Error actualizando técnico ejecutor: ' + err.message)
    } finally {
      setUpdating(false)
    }
  }

  const tecnicoDisplayNombre = useMemo(() => {
    if (!obsLocal?.tecnico_ejecutor) return ''
    const nom = resolverNombreTecnico(obsLocal.tecnico_ejecutor) || obsLocal.tecnico_ejecutor
    return formatPrimerNombrePrimerApellido(nom) || nom
  }, [obsLocal?.tecnico_ejecutor])

  const { conCuadrilla, sinCuadrilla } = useMemo(() => {
    const list = (personalList.length > 0 ? personalList : TECNICOS_CUADRILLA_BASE).filter(p => p.activo !== false)
    const seen = new Set()
    const conC = []
    const sinC = []

    const merged = [...list]
    TECNICOS_CUADRILLA_BASE.forEach(fb => {
      if (!merged.some(p => (p.id && p.id === fb.id) || (p.nombre_completo && p.nombre_completo.toLowerCase() === fb.nombre.toLowerCase()))) {
        merged.push({ id: fb.id, nombre_completo: fb.nombre, cargo: fb.cargo, cuadrilla: fb.cuadrilla })
      }
    })

    merged.forEach(p => {
      const key = (p.id || p.nombre_completo || p.nombre || '').toLowerCase().trim()
      if (!key || seen.has(key)) return
      seen.add(key)

      const c = String(p.cuadrilla || p.cuadrilla_asignada || '').trim().toUpperCase()
      const hasCuad = c.startsWith('CUADRILLA')
      const formatted = formatPrimerNombrePrimerApellido(p.nombre_completo || p.nombre) || (p.nombre_completo || p.nombre)

      const item = {
        id: p.id || ID_PERSONAL_POR_TECNICO[formatted] || key,
        nombre: formatted,
        cargo: p.cargo || (hasCuad ? 'TÉCNICO' : 'PERSONAL'),
        cuadrilla: hasCuad ? c : null
      }

      if (hasCuad) conC.push(item)
      else sinC.push(item)
    })

    conC.sort((a, b) => {
      const cComp = (a.cuadrilla || '').localeCompare(b.cuadrilla || '')
      if (cComp !== 0) return cComp
      return a.nombre.localeCompare(b.nombre)
    })
    sinC.sort((a, b) => a.nombre.localeCompare(b.nombre))

    return { conCuadrilla: conC, sinCuadrilla: sinC }
  }, [personalList])

  const currentTecnicoValue = useMemo(() => {
    if (!obsLocal?.tecnico_ejecutor) return ''
    const raw = String(obsLocal.tecnico_ejecutor).trim()
    const id = resolverIdPersonalTecnico(raw)
    return id || raw
  }, [obsLocal?.tecnico_ejecutor])

  const allKnownTecnicoIds = useMemo(() => {
    const s = new Set()
    conCuadrilla.forEach(t => {
      if (t.id) s.add(String(t.id).toLowerCase())
      if (t.nombre) s.add(String(t.nombre).toLowerCase())
    })
    sinCuadrilla.forEach(t => {
      if (t.id) s.add(String(t.id).toLowerCase())
      if (t.nombre) s.add(String(t.nombre).toLowerCase())
    })
    return s
  }, [conCuadrilla, sinCuadrilla])

  if (!obsLocal) return null

  const prevNavObs = navHistory.length > 0 ? navHistory[navHistory.length - 1] : null

  return (
    <div className="prog-details-modal-overlay">
      <div className="prog-details-modal" style={{ maxWidth: '920px', width: '95%' }} onClick={e => e.stopPropagation()}>
        {/* Cabecera de la Ventana Emergente */}
        <div className="prog-details-modal-header">
          <div className="prog-details-header-main">
            <div className="prog-details-site-title-row">
              <div className="prog-details-site-badge-icon">
                <FileText size={20} />
              </div>
              <div className="prog-details-site-texts">
                <div className="prog-details-title-line">
                  <span className="prog-details-site-title">{obsLocal.id_obs}</span>
                  <span className="prog-details-site-loc">
                    · {obsLocal.id_sitio}{localidad ? ` · ${localidad}` : ''}{zona ? ` · ${zona}` : ''}{cuadrilla ? ` · ${cuadrilla}` : ''}
                  </span>
                </div>
              </div>
            </div>
          </div>

          <div className="prog-details-modal-actions">
            {prevNavObs && (
              <button
                type="button"
                className="modal-nav-back-btn"
                onClick={handleVolverAnterior}
                disabled={navLoading}
                title={`Regresar a ${prevNavObs.id_obs}`}
              >
                <ArrowLeft size={14} />
                <span>Volver a {prevNavObs.id_obs}</span>
              </button>
            )}
            {navLoading && <Loader2 size={16} className="spinning" color="#0284c7" />}
            <button
              type="button"
              className="prog-modal-close-btn"
              onClick={handleCloseWithAutoSave}
              title="Cerrar ventana emergente (Esc)"
              aria-label="Cerrar"
            >
              <X size={16} />
            </button>
          </div>
        </div>

        {/* Cuerpo con Scroll de la Ventana Emergente */}
        <div className="prog-details-modal-body" ref={modalBodyRef}>
          {/* 1. SECCIÓN PRINCIPAL: GESTIÓN DE AUDITORÍA COVEPA */}
          <div className="prog-obs-card-item" style={{ border: '1px solid #bae6fd', background: '#f8fbfe', borderRadius: '12px', padding: '1rem' }}>
            {isAdmin && (
              <div style={{ marginBottom: '0.85rem' }}>
                <UltimoCambioBadge
                  idObs={obsLocal.id_obs}
                  refreshKey={historialRefreshKey}
                  initialOpen={showHistorial}
                />
              </div>
            )}

            <div className="prog-obs-audit-fields-grid">
              {/* Cuadro 1: Auditoría COVEPA / Estado */}
              <div className="prog-obs-audit-field-card">
                <div className="prog-obs-audit-field-header">
                  <span className="prog-obs-audit-field-label">
                    <CheckCircle2 size={12} color="#0284c7" />
                    Auditoría COVEPA
                  </span>
                  {isLockedForNonAdmin && (
                    <span
                      className="meta-pill modal-solo-admin-pill"
                      title="Esta observación está en un estado protegido (Pre-validado, Crítico o Descartado). Solo un Administrador puede modificarla."
                    >
                      🔒 Solo Admin
                    </span>
                  )}
                </div>
                <div className="prog-obs-status-select-wrap modal-audit-control-wrap">
                  <select
                    value={currentEstado}
                    disabled={updating || isReadOnly || isLockedForNonAdmin}
                    onChange={(e) => handleRequestEstadoChange(e.target.value)}
                    className={`prog-obs-status-select prog-obs-audit-field-select status-${(currentEstado || '').toLowerCase().replace(/\s+/g, '-')}`}
                    style={(isReadOnly || isLockedForNonAdmin) ? { cursor: 'not-allowed', opacity: 0.85 } : undefined}
                    title={isLockedForNonAdmin ? `Esta observación está en estado "${currentEstado}". Solo un Administrador puede modificarla.` : undefined}
                  >
                    <option value="Validado">✓ Validado</option>
                    <option value="Rechazado">✕ Rechazado</option>
                    <option value="Documentación">📄 Documentación</option>
                    <option value="En Revisión">🔍 En Revisión</option>
                    <option value="Solicitando Revisión">⏳ Solicitando Revisión</option>
                    <option value="Pendiente">● Pendiente</option>
                    {(isAdmin || currentEstado === 'Pre-validado') && (
                      <option value="Pre-validado">📸 Pre-validado</option>
                    )}
                    {(isAdmin || currentEstado === 'Crítico' || currentEstado === 'Critico') && (
                      <option value="Crítico">⚠️ Crítico</option>
                    )}
                    {(isAdmin || currentEstado === 'Descartado') && (
                      <option value="Descartado">🚫 Descartado</option>
                    )}
                  </select>
                </div>
              </div>

              {/* Cuadro 2: Revisado por (GILAT) */}
              <div className="prog-obs-audit-field-card">
                <div className="prog-obs-audit-field-header">
                  <span className="prog-obs-audit-field-label">
                    <Users size={12} color="#0284c7" />
                    Revisado por
                  </span>
                </div>
                <div className="modal-audit-control-wrap">
                  <select
                    value={esRevisorGilat(currentRevisor, gilatOptions) ? currentRevisor : ''}
                    disabled={updating || isReadOnly || !showRevisorYFecha}
                    onChange={(e) => handleUpdateRevisor(e.target.value)}
                    className="audit-select modal-audit-control"
                    style={{
                      background: !showRevisorYFecha ? 'rgba(0, 48, 96, 0.04)' : '#ffffff',
                      color: !showRevisorYFecha ? '#94a3b8' : '#003060',
                      cursor: (!showRevisorYFecha || isReadOnly) ? 'not-allowed' : 'pointer'
                    }}
                    title={!showRevisorYFecha ? 'No aplica revisor en estado En Revisión o Pendiente' : 'Persona de GILAT que revisó esta observación'}
                  >
                    <option value="">{!showRevisorYFecha ? '-- No Aplica --' : '-- Seleccionar Revisor (GILAT) --'}</option>
                    {gilatOptions.map(p => (
                      <option key={p.id || p.nombre_completo} value={p.nombre_completo}>
                        {p.nombre_completo} {p.cargo && p.cargo !== 'Empresa' ? `(${p.cargo})` : ''}
                      </option>
                    ))}
                  </select>
                </div>
              </div>

              {/* Cuadro 3: Técnico Ejecutor */}
              <div className="prog-obs-audit-field-card">
                <div className="prog-obs-audit-field-header">
                  <span className="prog-obs-audit-field-label">
                    <User size={12} color="#0284c7" />
                    Técnico Ejecutor
                  </span>
                </div>
                <div className="modal-audit-control-wrap">
                  <select
                    value={currentTecnicoValue}
                    disabled={updating || isReadOnly}
                    onChange={(e) => handleUpdateTecnico(e.target.value)}
                    className="audit-select modal-audit-control"
                    style={{
                      background: obsLocal.tecnico_ejecutor ? '#f0fdf4' : '#ffffff',
                      color: obsLocal.tecnico_ejecutor ? '#166534' : '#003060',
                      cursor: isReadOnly ? 'not-allowed' : 'pointer'
                    }}
                    title={obsLocal.tecnico_ejecutor ? `Técnico: ${tecnicoDisplayNombre || obsLocal.tecnico_ejecutor}` : 'Seleccionar técnico ejecutor'}
                  >
                    <option value="">-- Sin Asignar --</option>
                    {currentTecnicoValue && !allKnownTecnicoIds.has(String(currentTecnicoValue).toLowerCase()) && (
                      <option value={currentTecnicoValue}>
                        {tecnicoDisplayNombre || currentTecnicoValue}
                      </option>
                    )}
                    <optgroup label="CON CUADRILLA DESIGNADA">
                      {conCuadrilla.map(t => (
                        <option key={t.id} value={t.id}>
                          {t.nombre} ({t.cuadrilla})
                        </option>
                      ))}
                    </optgroup>
                    <optgroup label="RESTO DEL PERSONAL">
                      {sinCuadrilla.map(t => (
                        <option key={t.id} value={t.id}>
                          {t.nombre} {t.cargo && t.cargo !== 'PERSONAL' ? `(${t.cargo})` : ''}
                        </option>
                      ))}
                    </optgroup>
                  </select>
                </div>
              </div>

              {/* Cuadro 4: Fecha de Actualización */}
              <div className="prog-obs-audit-field-card">
                <div className="prog-obs-audit-field-header">
                  <span className="prog-obs-audit-field-label">
                    <Clock size={12} color="#0284c7" />
                    Fecha de Actualización
                  </span>
                </div>
                <div className="modal-audit-control-wrap">
                  <input
                    type="date"
                    value={currentFecha ? getPeruDateStr(currentFecha) : ''}
                    disabled={updating || isReadOnly || !showRevisorYFecha}
                    onChange={(e) => handleUpdateFecha(e.target.value)}
                    className="audit-date-input modal-audit-control"
                    style={{
                      background: !showRevisorYFecha ? 'rgba(0, 48, 96, 0.04)' : '#ffffff',
                      color: !showRevisorYFecha ? '#94a3b8' : '#003060',
                      cursor: (!showRevisorYFecha || isReadOnly) ? 'not-allowed' : 'pointer'
                    }}
                    title={!showRevisorYFecha ? 'No aplica fecha en estado En Revisión o Pendiente' : 'Modificar fecha de actualización'}
                  />
                </div>
              </div>
            </div>

            {/* Caja de Comentario COVEPA con autoguardado */}
            <div className="obs-content-box box-covepa" style={{ margin: 0 }}>
              <div className="box-covepa-top">
                <span className="box-label">💬 Comentario / Evidencias COVEPA:</span>
                <div className="covepa-save-cluster">
                  {savingComment && (
                    <span className="save-tag saving">
                      <RefreshCw size={11} className="spin" /> Guardando...
                    </span>
                  )}
                  {savedComment && (
                    <span className="save-tag saved">
                      <Check size={12} /> Guardado
                    </span>
                  )}
                </div>
              </div>
              <textarea
                value={commentVal}
                readOnly={isReadOnly}
                onChange={isReadOnly ? undefined : handleCommentChange}
                onBlur={isReadOnly ? undefined : handleBlurComment}
                placeholder={isReadOnly ? 'Sin comentarios COVEPA registrados (Solo lectura).' : 'Escribe comentarios de subsanación, evidencias o notas técnicas COVEPA...'}
                className="covepa-comment-textarea"
                rows={3}
                style={isReadOnly ? { background: '#f8fafc', cursor: 'default' } : undefined}
              />
            </div>

            {/* Caja de Justificación de Demora y Tiempos de Ejecución Colapsable */}
            {!isDemoraExpanded ? (
              canEditDemoras ? (
                <div style={{ marginTop: '0.85rem' }}>
                  <button
                    type="button"
                    className="btn-add-demora"
                    onClick={() => setShowDemoraBox(true)}
                  >
                    <AlertTriangle size={13} color="#d97706" />
                    <span>+ Agregar Demora / Tiempos</span>
                  </button>
                </div>
              ) : null
            ) : (
              <div className="obs-content-box box-demora" style={{ margin: '0.85rem 0 0 0', borderLeft: '4px solid #f59e0b', background: '#fffdf5', border: '1px solid #fde68a', borderLeftWidth: '4px', borderRadius: '8px', padding: '0.75rem' }}>
                <div className="box-covepa-top" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '0.4rem' }}>
                  <span className="box-label" style={{ color: '#b45309', fontWeight: 'var(--fw-bold)', display: 'inline-flex', alignItems: 'center', gap: '5px' }}>
                    <AlertTriangle size={13} color="#d97706" /> Tiempos de Ejecución y Control de Demoras:
                  </span>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                    <div className="covepa-save-cluster">
                      {(savingDelay || savingTime) && (
                        <span className="save-tag saving">
                          <RefreshCw size={11} className="spin" /> Guardando...
                        </span>
                      )}
                      {(savedDelay || savedTime) && (
                        <span className="save-tag saved">
                          <Check size={12} /> Guardado
                        </span>
                      )}
                    </div>
                    {!hasDelayData && canEditDemoras && (
                      <button
                        type="button"
                        className="btn-collapse-demora"
                        onClick={() => setShowDemoraBox(false)}
                        title="Ocultar sección de demoras"
                      >
                        <ChevronUp size={13} />
                        <span>Ocultar</span>
                      </button>
                    )}
                  </div>
                </div>

                <div className="time-cluster-grid">
                  <TimeMaskInput
                    label="⏱️ Tiempo Real de Ejecución:"
                    value={realTimeVal}
                    placeholder="00:00"
                    disabled={!canEditDemoras}
                    title="Tiempo neto/real trabajado en la subsanación (HH:MM)"
                    onChange={(val) => {
                      if (!canEditDemoras) return
                      setRealTimeVal(val)
                      isDirtyTimeRef.current = true
                    }}
                    onBlur={canEditDemoras ? saveTimeNow : undefined}
                  />
                  <TimeMaskInput
                    label="⏳ Tiempo de Ejecución con Demoras:"
                    value={delayTimeVal}
                    placeholder="00:00"
                    variant="warning"
                    disabled={!canEditDemoras}
                    title="Tiempo total considerando demoras o incidentes (HH:MM)"
                    onChange={(val) => {
                      if (!canEditDemoras) return
                      setDelayTimeVal(val)
                      isDirtyTimeRef.current = true
                    }}
                    onBlur={canEditDemoras ? saveTimeNow : undefined}
                  />
                </div>

                {diffInfo && (
                  <div style={{ display: 'flex', gap: '8px', alignItems: 'center', marginBottom: '0.45rem' }}>
                    {diffInfo.hasDelay && (
                      <span className="time-diff-badge delay">
                        ⚠️ Retraso neto: +{diffInfo.formatted} ({diffInfo.diffMins} min adicionales)
                      </span>
                    )}
                    {diffInfo.isEqual && (
                      <span className="time-diff-badge ontime">
                        ✓ Ejecutado dentro del plazo regular estimado
                      </span>
                    )}
                    {diffInfo.isFaster && (
                      <span className="time-diff-badge faster">
                        ⚡ Finalizado {diffInfo.formatted} antes del tiempo estimado
                      </span>
                    )}
                  </div>
                )}

                <textarea
                  value={delayVal}
                  readOnly={!canEditDemoras}
                  onChange={canEditDemoras ? handleDelayChange : undefined}
                  onBlur={canEditDemoras ? handleBlurDelay : undefined}
                  placeholder={!canEditDemoras ? 'Sin justificación de demora registrada.' : 'Si esta observación tomó más tiempo del debido o tuvo incidentes, redacta aquí el sustento técnico (dejar vacío si no hubo problemas de demora)...'}
                  className="covepa-comment-textarea"
                  rows={2}
                  style={{ borderColor: '#fde68a', background: !canEditDemoras ? '#fafafa' : undefined, cursor: !canEditDemoras ? 'default' : undefined }}
                />
                {obsLocal?.fecha_registro_demora && (
                  <div className="modal-demora-fecha">
                    <Calendar size={11} color="#b45309" />
                    <span>Demora registrada: {getPeruDateStr(obsLocal.fecha_registro_demora)}</span>
                  </div>
                )}
                <div className="modal-demora-estado">
                  {delayVal && delayVal.trim() ? (
                    <span style={{ color: '#b45309', fontWeight: 'var(--fw-medium)' }}>
                      ⚠️ Incidente registrado: observación con retraso justificado
                    </span>
                  ) : (
                    <span style={{ color: '#059669', fontWeight: 'var(--fw-medium)' }}>
                      ✓ Sin incidentes de demora (subsanación en plazo regular)
                    </span>
                  )}
                </div>
              </div>
            )}
          </div>

          {/* 2. FICHA TÉCNICA COMPLETA Y OBSERVACIONES RELACIONADAS */}
          <FichaTecnicaObservacion
            obs={obsLocal}
            sitioInfo={sitioInfo}
            sitiosMap={sitiosMap}
            onSelectRelacionada={handleSelectRelacionada}
            showSectionTitle
          />
        </div>

        {/* Ventanita Emergente de Confirmación de Estados Protegidos */}
        <ModalConfirmacionEstado
          isOpen={Boolean(confirmModalData)}
          onClose={() => setConfirmModalData(null)}
          onConfirm={async () => {
            const target = confirmModalData?.nuevoEstado
            setConfirmModalData(null)
            if (target) {
              await handleSetEstado(target)
            }
          }}
          idObs={obsLocal?.id_obs}
          idSitio={obsLocal?.id_sitio}
          localidad={localidad}
          estadoAnterior={currentEstado}
          estadoNuevo={confirmModalData?.nuevoEstado}
          loading={updating}
        />
      </div>
    </div>
  )
}
