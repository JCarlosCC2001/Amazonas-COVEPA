import { useState, useEffect, useMemo, useCallback, useRef } from 'react'
import {
  Users, UserPlus, Search, Phone, MessageSquare, Edit2,
  Trash2, Shield, Wrench, Truck, MapPin, RefreshCw, X,
  LayoutGrid, List, PhoneCall, Eye, EyeOff, ChevronRight,
  KeyRound, Lock, CheckCircle2, AlertCircle, ShieldCheck,
  UserCheck, UserX, Mail, Fingerprint, Check, Copy, Sparkles, Building2,
  SlidersHorizontal, Filter
} from 'lucide-react'
import { useAuth } from '../hooks/useAuth'
import { usePresentationMode } from '../context/PresentationContext'
import {
  fetchPersonal,
  createPersonal,
  updatePersonal,
  deletePersonal,
  updateCuadrillaAssignments,
  toggleAccesoPersonal,
  assignUserAccount,
  getLocalCuadrillasMap,
  saveLocalCuadrillasMap,
  DEFAULT_CUADRILLAS_CONFIG
} from '../services/personalService'
import { getInitials, getCargoClass } from '../utils/helpers'
import ErpTable from '../components/shared/ErpTable'

// Helper para parsear hasta 2 teléfonos y operadores estructurados
function parsePhoneLines(telefono, operador) {
  if (!telefono) return []
  const phones = telefono.split('/').map(s => s.trim()).filter(Boolean)
  const ops = (operador || '').split('/').map(s => s.trim()).filter(Boolean)

  return phones.map((p, idx) => {
    const cleanMatch = p.match(/\d{9}/)
    const clean = cleanMatch ? cleanMatch[0] : p.replace(/\D/g, '')
    const op = ops[idx] || (ops.length === 1 && idx === 0 ? ops[0] : '')
    return {
      phone: p,
      clean,
      operator: op.toUpperCase()
    }
  })
}

// Helper para estilo del operador
function getOperatorClass(op) {
  const o = (op || '').toUpperCase()
  if (o.includes('BITEL')) return 'bitel'
  if (o.includes('CLARO')) return 'claro'
  if (o.includes('MOVISTAR')) return 'movistar'
  if (o.includes('ENTEL')) return 'entel'
  return 'otro'
}

export default function Tecnicos() {
  const { user, isAdmin, canEditPersonal } = useAuth()
  const { presentationMode, togglePresentationMode } = usePresentationMode()
  const [personal, setPersonal] = useState([])
  const [loading, setLoading] = useState(true)
  const [search, setSearch] = useState('')
  const [apartado, setApartado] = useState('personal') // 'personal' | 'cuadrillas'
  const [filterCargo, setFilterCargo] = useState('TODOS')
  const [filterEmpresa, setFilterEmpresa] = useState('TODOS')
  const [filterCuenta, setFilterCuenta] = useState('TODOS') // 'TODOS' | 'CON_CUENTA' | 'SIN_CUENTA' | 'BLOQUEADO'
  const [viewMode, setViewMode] = useState('tarjetas') // 'tarjetas' | 'lista'
  const [filterPopoverOpen, setFilterPopoverOpen] = useState(false)
  const filterPopoverRef = useRef(null)

  // Estado para ordenamiento y paginación en Vista Lista
  const [listSortField, setListSortField] = useState('nombre_completo')
  const [listSortDirection, setListSortDirection] = useState('asc')
  const [listPage, setListPage] = useState(1)
  const listPageSize = 15

  const handleListSort = useCallback((field) => {
    if (listSortField === field) {
      setListSortDirection(prev => (prev === 'asc' ? 'desc' : 'asc'))
    } else {
      setListSortField(field)
      setListSortDirection('asc')
    }
    setListPage(1)
  }, [listSortField])

  // Resetear paginación al cambiar filtros o búsqueda
  useEffect(() => {
    setListPage(1)
  }, [search, filterCargo, filterEmpresa, filterCuenta])

  // Modales y Drawers
  const [modalOpen, setModalOpen] = useState(false)
  const [editingMember, setEditingMember] = useState(null)
  const [selectedDrawerPerson, setSelectedDrawerPerson] = useState(null)
  const [passwordModalOpen, setPasswordModalOpen] = useState(false)

  // Cerrar popover de filtros con clic afuera o Escape
  useEffect(() => {
    function handleClickOutside(e) {
      if (filterPopoverRef.current && !filterPopoverRef.current.contains(e.target)) {
        setFilterPopoverOpen(false)
      }
    }
    function handleKeyDown(e) {
      if (e.key === 'Escape') {
        setFilterPopoverOpen(false)
      }
    }
    if (filterPopoverOpen) {
      document.addEventListener('mousedown', handleClickOutside)
      document.addEventListener('keydown', handleKeyDown)
    }
    return () => {
      document.removeEventListener('mousedown', handleClickOutside)
      document.removeEventListener('keydown', handleKeyDown)
    }
  }, [filterPopoverOpen])

  const activeFilterCount = useMemo(() => {
    let count = 0
    if (filterEmpresa !== 'TODOS') count++
    if (filterCargo !== 'TODOS') count++
    if (filterCuenta !== 'TODOS') count++
    return count
  }, [filterEmpresa, filterCargo, filterCuenta])

  const clearFilters = useCallback(() => {
    setFilterEmpresa('TODOS')
    setFilterCargo('TODOS')
    setFilterCuenta('TODOS')
  }, [])

  const loadData = useCallback(async (force = false) => {
    setLoading(true)
    try {
      const data = await fetchPersonal(force)
      setPersonal(data)
    } catch (err) {
      console.error('Error cargando personal:', err)
    } finally {
      setLoading(false)
    }
  }, [])

  useEffect(() => {
    loadData()
  }, [loadData])

  // Mantener sincronizado el integrante abierto en el drawer
  useEffect(() => {
    if (selectedDrawerPerson) {
      const fresh = personal.find(p => p.id === selectedDrawerPerson.id)
      if (fresh) setSelectedDrawerPerson(fresh)
    }
  }, [personal])

  // Lista de cargos únicos para filtros
  const cargos = useMemo(() => {
    const list = [...new Set(personal.map(p => p.cargo).filter(Boolean))]
    return list.sort()
  }, [personal])

  // Lista de empresas oficiales permitidas en el proyecto
  const empresas = useMemo(() => {
    return ['SELNET S.A.C.', 'COVEPA S.A.C.', 'Gilat Networks']
  }, [])

  // Filtrado reactivo con soporte para DNI, nombre, apellido, email, cargo, empresa y cuenta
  const filteredPersonal = useMemo(() => {
    const q = search.toLowerCase().trim()
    return personal.filter(p => {
      const matchSearch =
        !q ||
        (p.nombre_completo && p.nombre_completo.toLowerCase().includes(q)) ||
        (p.nombre && p.nombre.toLowerCase().includes(q)) ||
        (p.apellido && p.apellido.toLowerCase().includes(q)) ||
        (p.dni && p.dni.includes(q)) ||
        (p.documento_identidad && p.documento_identidad.includes(q)) ||
        (p.email && p.email.toLowerCase().includes(q)) ||
        (p.telefono && p.telefono.includes(q)) ||
        (p.contacto_1 && p.contacto_1.includes(q)) ||
        (p.contacto_2 && p.contacto_2.includes(q)) ||
        (p.cargo && p.cargo.toLowerCase().includes(q)) ||
        (p.empresa && p.empresa.toLowerCase().includes(q))

      const matchCargo = filterCargo === 'TODOS' || (p.cargo || '').toUpperCase() === filterCargo.toUpperCase()
      const matchEmpresa = filterEmpresa === 'TODOS' || (p.empresa || '').toUpperCase() === filterEmpresa.toUpperCase()

      let matchCuenta = true
      if (filterCuenta === 'CON_CUENTA') {
        matchCuenta = !!p.cuenta_usuario
      } else if (filterCuenta === 'SIN_CUENTA') {
        matchCuenta = !p.cuenta_usuario
      } else if (filterCuenta === 'BLOQUEADO') {
        matchCuenta = p.cuenta_usuario && !p.cuenta_usuario.activo
      }

      return matchSearch && matchCargo && matchEmpresa && matchCuenta
    })
  }, [personal, search, filterCargo, filterEmpresa, filterCuenta])

  // Ordenamiento en memoria para la Vista Lista
  const sortedPersonal = useMemo(() => {
    const list = [...filteredPersonal]
    const dir = listSortDirection === 'asc' ? 1 : -1

    return list.sort((a, b) => {
      let valA = a[listSortField] ?? ''
      let valB = b[listSortField] ?? ''

      if (listSortField === 'nombre_completo') {
        valA = a.nombre_completo || a.nombre || ''
        valB = b.nombre_completo || b.nombre || ''
        return dir * valA.localeCompare(valB, 'es', { sensitivity: 'base' })
      }

      if (listSortField === 'documento_identidad') {
        valA = a.documento_identidad || a.dni || ''
        valB = b.documento_identidad || b.dni || ''
        return dir * valA.localeCompare(valB, undefined, { numeric: true })
      }

      if (listSortField === 'cuadrilla') {
        valA = a.cuadrilla || ''
        valB = b.cuadrilla || ''
        return dir * valA.localeCompare(valB, undefined, { numeric: true })
      }

      if (listSortField === 'cuenta') {
        valA = a.cuenta_usuario ? (a.cuenta_usuario.activo ? 2 : 1) : 0
        valB = b.cuenta_usuario ? (b.cuenta_usuario.activo ? 2 : 1) : 0
        return dir * (valA - valB)
      }

      if (listSortField === 'activo') {
        valA = a.activo ? 1 : 0
        valB = b.activo ? 1 : 0
        return dir * (valA - valB)
      }

      if (typeof valA === 'string') {
        return dir * valA.localeCompare(valB, 'es', { sensitivity: 'base' })
      }

      return dir * (valA > valB ? 1 : valA < valB ? -1 : 0)
    })
  }, [filteredPersonal, listSortField, listSortDirection])

  // Paginación para la Vista Lista
  const paginatedPersonal = useMemo(() => {
    const start = (listPage - 1) * listPageSize
    return sortedPersonal.slice(start, start + listPageSize)
  }, [sortedPersonal, listPage, listPageSize])

  // Definición de Columnas ERP Reutilizables (Idéntico a Observaciones)
  const personalColumns = useMemo(() => [
    {
      key: 'nombre_completo',
      label: 'Integrante',
      className: 'col-pers-avatar-name',
      align: 'left',
      sortable: true,
      render: (person) => {
        const cargoClass = getCargoClass(person.cargo)
        const isCarlos = (person.nombre_completo || '').includes('CARLOS CONDOR')
        return (
          <div style={{ display: 'flex', alignItems: 'center', gap: '0.65rem' }}>
            <div className={`person-avatar ${cargoClass}`} style={{ width: '32px', height: '32px' }}>
              <span className="t-badge">{getInitials(person.nombre_completo)}</span>
            </div>
            <div style={{ minWidth: 0, overflow: 'hidden' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '0.35rem', flexWrap: 'wrap' }}>
                <span style={{ color: '#003060', fontWeight: 'var(--fw-bold)' }} className="t-name">
                  {person.nombre_completo}
                </span>
                {isCarlos && (
                  <span className="person-special-role-pill">
                    SUPERVISOR COVEPA
                  </span>
                )}
              </div>
              {person.email && (
                <div style={{ color: 'var(--text-muted)' }} className="t-meta">
                  {person.email}
                </div>
              )}
            </div>
          </div>
        )
      }
    },
    {
      key: 'documento_identidad',
      label: 'DNI / Documento',
      className: 'col-pers-dni',
      align: 'left',
      sortable: true,
      render: (person) => person.documento_identidad ? (
        <span className="person-dni-badge">
          DNI {person.documento_identidad}
        </span>
      ) : (
        <span className="t-meta" style={{ color: 'var(--text-muted)' }}>—</span>
      )
    },
    {
      key: 'cargo',
      label: 'Cargo',
      className: 'col-pers-cargo',
      align: 'left',
      sortable: true,
      render: (person) => (
        <span className={`role-badge ${getCargoClass(person.cargo)}`}>
          {person.cargo}
        </span>
      )
    },
    {
      key: 'cuadrilla',
      label: 'Cuadrilla',
      className: 'col-pers-cuadrilla',
      cellClassName: 'cell-pers-cuadrilla',
      align: 'center',
      sortable: true,
      render: (person) => person.cuadrilla ? (
        <span className="prog-card-cuadrilla-badge">
          {person.cuadrilla}
        </span>
      ) : (
        <span className="t-meta" style={{ color: 'var(--text-muted)' }}>—</span>
      )
    },
    {
      key: 'empresa',
      label: 'Empresa',
      className: 'col-pers-empresa',
      align: 'left',
      sortable: true,
      render: (person) => (
        <span className="person-empresa-badge">
          {person.empresa || 'SELNET S.A.C.'}
        </span>
      )
    },
    {
      key: 'telefono',
      label: 'Contacto Directo',
      className: 'col-pers-telefono',
      align: 'left',
      sortable: true,
      render: (person) => {
        const phoneLines = parsePhoneLines(person.telefono, person.operador)
        const firstPhone = phoneLines[0]
        if (!firstPhone) {
          return <span className="t-meta" style={{ color: 'var(--text-muted)' }}>—</span>
        }
        return (
          <div style={{ display: 'flex', alignItems: 'center', gap: '0.45rem' }}>
            <span style={{ fontVariantNumeric: 'tabular-nums', fontWeight: 'var(--fw-semibold)' }} className="t-body">
              {firstPhone.phone}
            </span>
            {firstPhone.operator && (
              <span className={`phone-operator-tag ${getOperatorClass(firstPhone.operator)}`} style={{ padding: '0.05rem 0.3rem' }}>
                {firstPhone.operator}
              </span>
            )}
            {firstPhone.clean && (
              <div style={{ display: 'flex', gap: '3px', marginLeft: '2px' }} onClick={e => e.stopPropagation()}>
                <a href={`tel:${firstPhone.clean}`} className="action-btn-circle call" title={`Llamar a ${firstPhone.phone}`}>
                  <PhoneCall size={11} />
                </a>
                <a href={`https://wa.me/51${firstPhone.clean}`} target="_blank" rel="noreferrer" className="action-btn-circle wa" title={`WhatsApp con ${firstPhone.phone}`}>
                  <MessageSquare size={11} />
                </a>
              </div>
            )}
          </div>
        )
      }
    },
    {
      key: 'activo',
      label: 'Estado BD',
      className: 'col-pers-activo',
      cellClassName: 'cell-pers-activo',
      align: 'center',
      sortable: true,
      render: (person) => person.activo ? (
        <span className="covepa-access-badge active" title="Estado activo en base de datos externa">
          <ShieldCheck size={11} /> Activo
        </span>
      ) : (
        <span className="covepa-access-badge inactive" title="Estado inactivo en base de datos externa">
          <Lock size={11} /> Inactivo
        </span>
      )
    },
    {
      key: 'cuenta',
      label: 'Cuenta COVEPA',
      className: 'col-pers-cuenta',
      cellClassName: 'cell-pers-cuenta',
      align: 'center',
      sortable: true,
      render: (person) => person.cuenta_usuario ? (
        <span
          className={`person-account-pill ${person.cuenta_usuario.activo ? 'active' : 'blocked'}`}
          title={person.cuenta_usuario.activo ? `Cuenta COVEPA: ${person.cuenta_usuario.rol}` : 'Cuenta COVEPA Bloqueada'}
        >
          {person.cuenta_usuario.activo ? <ShieldCheck size={11} /> : <Lock size={11} />}
          <span>{person.cuenta_usuario.activo ? 'Con Acceso' : 'Bloqueado'}</span>
        </span>
      ) : (
        <span className="person-account-pill none" title="Sin cuenta de acceso asignada en este proyecto">
          <Lock size={11} />
          <span>Sin Cuenta</span>
        </span>
      )
    },
    {
      key: 'acciones',
      label: 'Acciones',
      className: 'col-pers-acciones',
      cellClassName: 'cell-pers-acciones',
      align: 'center',
      sortable: false,
      render: (person) => (
        <button
          type="button"
          className="btn-secondary-soft"
          style={{ padding: '0.3rem 0.65rem', display: 'inline-flex', alignItems: 'center', gap: '4px' }}
          onClick={e => {
            e.stopPropagation()
            setSelectedDrawerPerson(person)
          }}
          title="Ver ficha completa"
        >
          <Eye size={12} />
          <span className="t-meta">Ficha</span>
        </button>
      )
    }
  ], [])

  const handleToggleAccess = async (person) => {
    try {
      const newStatus = !person.activo
      await toggleAccesoPersonal(person.id, newStatus, person.email, person.cargo)
      setPersonal(prev => prev.map(p => p.id === person.id ? { ...p, activo: newStatus } : p))
      setSelectedDrawerPerson(prev => prev ? { ...prev, activo: newStatus } : null)
    } catch (err) {
      alert('Error al actualizar acceso: ' + err.message)
    }
  }

  const handleAssignAccount = async (personId, { email, rol, password, activo }) => {
    try {
      const updatedProf = await assignUserAccount({
        id_personal: personId,
        email,
        rol,
        password,
        activo
      })
      setPersonal(prev => prev.map(p => {
        if (p.id === personId) {
          return {
            ...p,
            email,
            cuenta_usuario: {
              id: updatedProf?.id || p.cuenta_usuario?.id,
              email,
              rol,
              activo
            }
          }
        }
        return p
      }))
      setSelectedDrawerPerson(prev => {
        if (prev && prev.id === personId) {
          return {
            ...prev,
            email,
            cuenta_usuario: {
              id: updatedProf?.id || prev.cuenta_usuario?.id,
              email,
              rol,
              activo
            }
          }
        }
        return prev
      })
      return true
    } catch (err) {
      alert('Error al vincular cuenta en BD local: ' + err.message)
      throw err
    }
  }

  const handleOpenEdit = member => {
    setEditingMember(member)
    setModalOpen(true)
  }

  const handleOpenCreate = () => {
    setEditingMember(null)
    setModalOpen(true)
  }

  const handleDelete = async (id, nombre) => {
    if (!window.confirm(`¿Seguro que deseas eliminar a ${nombre} del directorio de personal?`)) return
    try {
      await deletePersonal(id)
      setPersonal(prev => prev.filter(p => p.id !== id))
      if (selectedDrawerPerson?.id === id) {
        setSelectedDrawerPerson(null)
      }
    } catch (err) {
      alert('Error eliminando integrante: ' + err.message)
    }
  }

  // Si está activo el Modo Secreto / Presentación, bloquear acceso a la vista de Personal
  if (presentationMode) {
    return (
      <div className="personal-restricted-wrapper">
        <div className="personal-restricted-card">
          <div className="personal-restricted-icon-box">
            <Lock size={38} color="#003060" />
          </div>
          <h2 className="personal-restricted-title">Apartado Restringido</h2>
          <p className="personal-restricted-msg">
            Este apartado solo está disponible para la vista de administrador libre.
          </p>
          <div className="personal-restricted-banner">
            <ShieldCheck size={16} color="#b45309" />
            <span>El Modo Secreto / Presentación está activo para proteger la privacidad de los integrantes y sus números telefónicos.</span>
          </div>
          <button
            type="button"
            className="personal-restricted-btn"
            onClick={togglePresentationMode}
          >
            <Eye size={16} />
            <span>Desactivar Modo Secreto</span>
          </button>
        </div>
      </div>
    )
  }

  return (
    <div className="personal-container">
      {/* ── ZONA SUPERIOR FIJA: SUBPESTAÑAS DE APARTADOS + TOOLBAR ── */}
      <div className="personal-fixed-top">
        {/* Barra de Subpestañas (Apartados) */}
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: '0.75rem', flexWrap: 'wrap' }}>
          <div className="personal-subtabs-bar">
            <button
              type="button"
              className={`personal-subtab-btn ${apartado === 'personal' ? 'active' : ''}`}
              onClick={() => setApartado('personal')}
            >
              <Users size={14} />
              <span>Directorio de Personal</span>
              <span className="personal-subtab-badge">{personal.length}</span>
            </button>
            <button
              type="button"
              className={`personal-subtab-btn ${apartado === 'cuadrillas' ? 'active' : ''}`}
              onClick={() => setApartado('cuadrillas')}
            >
              <Truck size={14} />
              <span>Asignación de Cuadrillas</span>
            </button>
          </div>
        </div>

        {/* Barra de Herramientas Compacta (Fila Única, exclusiva de Directorio) */}
        {apartado === 'personal' && (
          <div className="personal-toolbar">
            {/* Buscador */}
            <div className="personal-search-box">
              <Search size={14} className="personal-search-icon" />
              <input
                type="text"
                className="personal-search-input"
                value={search}
                onChange={e => setSearch(e.target.value)}
                placeholder="Buscar por nombre, DNI, empresa, cargo..."
              />
              {search && (
                <button
                  type="button"
                  className="personal-search-clear-btn"
                  onClick={() => setSearch('')}
                  title="Limpiar búsqueda"
                >
                  <X size={12} />
                </button>
              )}
            </div>

            {/* Acciones y Filtros a la Derecha */}
            <div className="personal-toolbar-right">
              {/* Botón y Popover Desplegable de Filtros */}
              <div className="personal-filter-popover-anchor" ref={filterPopoverRef}>
                <button
                  type="button"
                  className={`personal-filter-trigger-btn ${activeFilterCount > 0 ? 'has-active' : ''}`}
                  onClick={() => setFilterPopoverOpen(prev => !prev)}
                  title="Filtros por Empresa, Cargo y Cuenta COVEPA"
                >
                  <SlidersHorizontal size={13} />
                  <span>Filtros</span>
                  {activeFilterCount > 0 && (
                    <span className="personal-filter-count-badge">{activeFilterCount}</span>
                  )}
                </button>

                {filterPopoverOpen && (
                  <div className="personal-filter-popover-card">
                    <div className="personal-popover-header">
                      <div style={{ display: 'flex', alignItems: 'center', gap: '0.45rem', fontWeight: 'var(--fw-bold)', fontSize: 'var(--text-sm)', color: '#003060' }}>
                        <Filter size={14} color="#003060" />
                        <span>Filtros de Directorio</span>
                      </div>
                      {activeFilterCount > 0 && (
                        <button
                          type="button"
                          className="personal-popover-clear-btn"
                          onClick={clearFilters}
                        >
                          Limpiar ({activeFilterCount})
                        </button>
                      )}
                    </div>

                    <div className="personal-popover-body">
                      {/* Filtro Empresa */}
                      <div className="personal-popover-field">
                        <label className="personal-popover-label">
                          <Building2 size={12} color="#0284c7" />
                          <span>Empresa Contratista</span>
                        </label>
                        <select
                          className="filter-select"
                          value={filterEmpresa}
                          onChange={e => setFilterEmpresa(e.target.value)}
                          style={{ width: '100%', fontSize: 'var(--text-sm)', padding: '0.45rem 0.6rem' }}
                        >
                          <option value="TODOS">Todas las Empresas ({personal.length})</option>
                          {empresas.map(emp => (
                            <option key={emp} value={emp}>{emp}</option>
                          ))}
                        </select>
                      </div>

                      {/* Filtro Cargo */}
                      <div className="personal-popover-field">
                        <label className="personal-popover-label">
                          <ShieldCheck size={12} color="#7e22ce" />
                          <span>Cargo / Especialidad</span>
                        </label>
                        <select
                          className="filter-select"
                          value={filterCargo}
                          onChange={e => setFilterCargo(e.target.value)}
                          style={{ width: '100%', fontSize: 'var(--text-sm)', padding: '0.45rem 0.6rem' }}
                        >
                          <option value="TODOS">Todos los Cargos ({cargos.length})</option>
                          {cargos.map(c => (
                            <option key={c} value={c}>{c}</option>
                          ))}
                        </select>
                      </div>

                      {/* Filtro Cuenta COVEPA */}
                      <div className="personal-popover-field">
                        <label className="personal-popover-label">
                          <Lock size={12} color="#b45309" />
                          <span>Estado Cuenta COVEPA</span>
                        </label>
                        <select
                          className="filter-select"
                          value={filterCuenta}
                          onChange={e => setFilterCuenta(e.target.value)}
                          style={{ width: '100%', fontSize: 'var(--text-sm)', padding: '0.45rem 0.6rem' }}
                        >
                          <option value="TODOS">Todas las Cuentas</option>
                          <option value="CON_CUENTA">Con Cuenta de Acceso</option>
                          <option value="SIN_CUENTA">Sin Cuenta Asignada</option>
                          <option value="BLOQUEADO">Bloqueadas / Inactivas</option>
                        </select>
                      </div>
                    </div>

                    <div className="personal-popover-footer">
                      <button
                        type="button"
                        className="personal-popover-apply-btn"
                        onClick={() => setFilterPopoverOpen(false)}
                      >
                        <Check size={13} />
                        <span>Listo</span>
                      </button>
                    </div>
                  </div>
                )}
              </div>

              {/* Botón Refrescar */}
              <button
                type="button"
                className="prog-btn-nav"
                onClick={() => loadData(true)}
                title="Refrescar directorio desde base externa"
              >
                <RefreshCw size={13} className={loading ? 'spin' : ''} />
              </button>

              {/* Conmutador de Vistas (Solo Tarjetas y Lista) */}
              <div className="prog-views-toggle">
                <button
                  type="button"
                  className={`prog-view-btn ${viewMode === 'tarjetas' ? 'active' : ''}`}
                  onClick={() => setViewMode('tarjetas')}
                  title="Vista de Tarjetas Individuales"
                >
                  <LayoutGrid size={13} />
                  <span>Tarjetas</span>
                </button>
                <button
                  type="button"
                  className={`prog-view-btn ${viewMode === 'lista' ? 'active' : ''}`}
                  onClick={() => setViewMode('lista')}
                  title="Vista de Lista General"
                >
                  <List size={13} />
                  <span>Lista</span>
                </button>
              </div>

              {/* Botón Nuevo Integrante (Solo Admin y Supervisor) */}
              {canEditPersonal && (
                <button
                  type="button"
                  className="personal-create-btn"
                  onClick={handleOpenCreate}
                  title="Registrar un nuevo integrante en el directorio"
                >
                  <UserPlus size={14} />
                  <span>Nuevo Integrante</span>
                </button>
              )}
            </div>
          </div>
        )}
      </div>

      {/* ── ZONA DE CONTENIDO ── */}
      {/* VISTA 1: TARJETAS DE PERSONAL */}
      {apartado === 'personal' && viewMode === 'tarjetas' && (
        <div className="personal-content-scroll">
          {apartado === 'personal' && viewMode === 'tarjetas' && (
          <div className="personal-grid">
            {filteredPersonal.length === 0 ? (
              <div style={{ gridColumn: '1 / -1', textAlign: 'center', padding: '3.5rem 1rem', background: '#ffffff', borderRadius: '14px', border: '1px solid var(--border)', color: 'var(--text-muted)' }}>
                <Users size={40} style={{ opacity: 0.3, margin: '0 auto 0.75rem auto' }} />
                <div style={{ fontWeight: 'var(--fw-semibold)', fontSize: 'var(--text-base)', color: '#003060' }}>No se encontró personal con los filtros aplicados</div>
                <div style={{ fontSize: 'var(--text-sm)', marginTop: '0.25rem' }}>Prueba ajustando el término de búsqueda o limpiando los filtros</div>
              </div>
            ) : (
              filteredPersonal.map(person => {
                const cargoClass = getCargoClass(person.cargo)
                const phoneLines = parsePhoneLines(person.telefono, person.operador)
                const firstPhone = phoneLines[0]
                const isCarlos = (person.nombre_completo || '').includes('CARLOS CONDOR')

                return (
                  <div
                    key={person.id}
                    className="person-card"
                    onClick={() => setSelectedDrawerPerson(person)}
                    title="Clic para ver ficha completa y permisos de acceso"
                  >
                    {/* Cabecera de Identidad */}
                    <div className="person-card-header">
                      <div className="person-identity">
                        <div className={`person-avatar ${cargoClass}`}>
                          {getInitials(person.nombre_completo)}
                        </div>
                        <div className="person-names-box">
                          <div className="person-name-line">
                            <span className="person-name">{person.nombre_completo}</span>
                            {isCarlos && (
                              <span className="person-special-role-pill">
                                SUPERVISOR COVEPA
                              </span>
                            )}
                          </div>

                          <div className="person-badges-wrap">
                            {person.documento_identidad ? (
                              <span className="person-dni-badge" title="Documento Nacional de Identidad">
                                DNI {person.documento_identidad}
                              </span>
                            ) : (
                              <span style={{ fontSize: 'var(--text-3xs)', color: 'var(--text-muted)' }}>
                                Sin DNI
                              </span>
                            )}

                            <span className={`role-badge ${cargoClass}`}>
                              {person.cargo}
                            </span>

                            <span className="person-empresa-badge">
                              {person.empresa || 'SELNET S.A.C.'}
                            </span>

                            {person.cuadrilla && (
                              <span className="prog-card-cuadrilla-badge">
                                {person.cuadrilla}
                              </span>
                            )}
                          </div>
                        </div>
                      </div>

                      <div className="person-header-right">
                        {person.cuenta_usuario ? (
                          <span
                            className={`person-account-pill ${person.cuenta_usuario.activo ? 'active' : 'blocked'}`}
                            title={person.cuenta_usuario.activo ? `Cuenta COVEPA: ${person.cuenta_usuario.rol}` : 'Cuenta COVEPA Bloqueada'}
                          >
                            {person.cuenta_usuario.activo ? <ShieldCheck size={11} /> : <Lock size={11} />}
                            <span>{person.cuenta_usuario.activo ? 'Con Acceso' : 'Bloqueado'}</span>
                          </span>
                        ) : (
                          <span className="person-account-pill none" title="Sin cuenta de acceso asignada en este proyecto">
                            <Lock size={11} />
                            <span>Sin Cuenta</span>
                          </span>
                        )}
                        <ChevronRight size={14} className="person-card-arrow" />
                      </div>
                    </div>

                    {/* Metadatos (Ubicación y Email) — omitir "Por asignar" vacío */}
                    {(person.origen || person.email) && (
                      <div className="person-meta-row">
                        {person.origen ? (
                          <span className="person-meta-item">
                            <MapPin size={12} color="#003060" />
                            <span>Base: <strong style={{ color: '#003060' }}>{person.origen}</strong></span>
                          </span>
                        ) : <span />}
                        {person.email && (
                          <span className="person-meta-item" title={person.email}>
                            <Mail size={12} color="#003060" />
                            <span className="person-email-text">{person.email}</span>
                          </span>
                        )}
                      </div>
                    )}

                    {/* Fila Teléfono directo con llamadas y WhatsApp */}
                    {firstPhone ? (
                      <div className="phone-line-card">
                        <div className="phone-left">
                          <Phone size={12} color="#003060" />
                          <span className="phone-number">{firstPhone.phone}</span>
                          {firstPhone.operator && (
                            <span className={`phone-operator-tag ${getOperatorClass(firstPhone.operator)}`}>
                              {firstPhone.operator}
                            </span>
                          )}
                        </div>
                        {firstPhone.clean && (
                          <div className="phone-actions" onClick={e => e.stopPropagation()}>
                            <a
                              href={`tel:${firstPhone.clean}`}
                              className="action-btn-circle call"
                              title={`Llamar a ${firstPhone.phone}`}
                            >
                              <PhoneCall size={12} />
                            </a>
                            <a
                              href={`https://wa.me/51${firstPhone.clean}`}
                              target="_blank"
                              rel="noreferrer"
                              className="action-btn-circle wa"
                              title={`Abrir WhatsApp con ${firstPhone.phone}`}
                            >
                              <MessageSquare size={12} />
                            </a>
                          </div>
                        )}
                      </div>
                    ) : (
                      <div style={{ fontSize: 'var(--text-3xs)', color: 'var(--text-muted)', fontStyle: 'italic', padding: '0.1rem 0' }}>
                        Sin teléfono registrado
                      </div>
                    )}
                  </div>
                )
              })
            )}
          </div>
        )}
        </div>
      )}

      {/* VISTA 2: LISTA GENERAL (REUTILIZANDO ErpTable COMO EN OBSERVACIONES) */}
      {apartado === 'personal' && viewMode === 'lista' && (
        <ErpTable
          columns={personalColumns}
          data={paginatedPersonal}
          keyField="id"
          loading={loading}
          loadingMessage="Cargando personal..."
          emptyIcon={<Users size={44} style={{ opacity: 0.3 }} />}
          emptyTitle="No se encontró personal con los filtros aplicados"
          emptyDescription="Prueba ajustando el término de búsqueda o seleccionando otro cargo"
          sortField={listSortField}
          sortDirection={listSortDirection}
          onSort={handleListSort}
          onRowClick={person => setSelectedDrawerPerson(person)}
          rowClassName="erp-row"
          page={listPage}
          pageSize={listPageSize}
          totalCount={filteredPersonal.length}
          onPageChange={setListPage}
          hasActiveFilters={activeFilterCount > 0 || !!search}
          entityName="integrantes"
          minWidth="980px"
        />
      )}

      {/* APARTADO 2: ASIGNACIÓN DE CUADRILLAS */}
      {apartado === 'cuadrillas' && (
        <div className="personal-content-scroll">
          <VistaCuadrillasPredefinidas
            personal={personal}
            onCuadrillasUpdated={() => loadData(true)}
            canEditPersonal={canEditPersonal}
          />
        </div>
      )}
      {/* ── VENTANITA LATERAL (DRAWER) DE DETALLE Y GESTIÓN ── */}
      {selectedDrawerPerson && (
        <DrawerPersonal
          person={selectedDrawerPerson}
          isAdmin={isAdmin}
          canEditPersonal={canEditPersonal}
          onToggleAccess={handleToggleAccess}
          onAssignAccount={handleAssignAccount}
          onOpenPasswordModal={() => setPasswordModalOpen(true)}
          onClose={() => setSelectedDrawerPerson(null)}
          onEdit={person => handleOpenEdit(person)}
          onDelete={(id, nombre) => handleDelete(id, nombre)}
        />
      )}

      {/* ── MODAL: NUEVO / EDITAR INTEGRANTE ── */}
      {modalOpen && (
        <ModalPersonal
          member={editingMember}
          onClose={() => setModalOpen(false)}
          onSaved={() => {
            setModalOpen(false)
            loadData(true)
          }}
        />
      )}

      {/* ── MODAL: CAMBIAR CONTRASEÑA (EXCLUSIVO ADMINISTRADOR) ── */}
      {passwordModalOpen && isAdmin && (
        <ModalCambiarPassword
          onClose={() => setPasswordModalOpen(false)}
          onPasswordUpdated={() => {
            // Callback opcional tras actualización
          }}
        />
      )}
    </div>
  )
}

// ────────────────────────────────────────────────────────────
// SUBCOMPONENTE: Vista de Armado de Cuadrillas Predefinidas
// ────────────────────────────────────────────────────────────

// Helpers para normalizar comparación de cuadrillas y cargos de forma robusta e insensible a tildes
function normalizeCargoClean(str) {
  if (!str) return ''
  return str.toUpperCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').trim()
}

function matchCuadrillaClean(pCuad, cName) {
  if (!pCuad || !cName) return false
  const c1 = normalizeCargoClean(pCuad).replace(/GRUPO/gi, 'CUADRILLA').replace(/\s+/g, ' ')
  const c2 = normalizeCargoClean(cName).replace(/GRUPO/gi, 'CUADRILLA').replace(/\s+/g, ' ')
  return c1 === c2
}

function isTecnicoCargo(cargo) {
  const c = normalizeCargoClean(cargo)
  return c.includes('TECN') || c.includes('SUPERVISOR')
}

function isConductorCargo(cargo) {
  const c = normalizeCargoClean(cargo)
  return c.includes('CONDUCTOR') || c.includes('CHOFER')
}

function VistaCuadrillasPredefinidas({ personal = [], onCuadrillasUpdated, canEditPersonal = true }) {
  const defaultList = useMemo(() => [
    'CUADRILLA 1', 'CUADRILLA 2', 'CUADRILLA 3', 'CUADRILLA 4'
  ], [])

  // Candidatos COVEPA para Técnico (técnicos y supervisores de campo)
  const candidatosTecnicos = useMemo(() => {
    return personal.filter(p => {
      if (p.empresa && p.empresa.toUpperCase() === 'GILAT') return false
      return isTecnicoCargo(p.cargo) || !isConductorCargo(p.cargo)
    }).sort((a, b) => (a.nombre_completo || '').localeCompare(b.nombre_completo || ''))
  }, [personal])

  // Todas las cuadrillas disponibles
  const allCuadrillas = useMemo(() => {
    const set = new Set(defaultList)
    personal.forEach(p => {
      if (p.cuadrilla && (!p.empresa || !p.empresa.toUpperCase().includes('GILAT'))) {
        const cUp = p.cuadrilla.trim().toUpperCase()
        if (cUp && cUp !== 'SIN CUADRILLA') {
          set.add(cUp)
        }
      }
    })
    return Array.from(set).sort((a, b) => a.localeCompare(b, undefined, { numeric: true }))
  }, [personal, defaultList])

  // Estado local para edición de cada cuadrilla: { idTecnico1, idTecnico2, proyecto }
  const [cuadrillasForm, setCuadrillasForm] = useState({})
  const [savingCuadrilla, setSavingCuadrilla] = useState(null)
  const [savedCuadrilla, setSavedCuadrilla] = useState(null)
  const [newCuadrillaName, setNewCuadrillaName] = useState('')
  const [newCuadrillaProyecto, setNewCuadrillaProyecto] = useState('Amazonas Original')
  const [showAddForm, setShowAddForm] = useState(false)
  const [customList, setCustomList] = useState(() => {
    try {
      const raw = localStorage.getItem('covepa_custom_cuadrillas')
      return raw ? JSON.parse(raw) : []
    } catch {
      return []
    }
  })

  // Sincronizar estado inicial al recibir personal
  useEffect(() => {
    const form = {}
    const fullList = Array.from(new Set([...allCuadrillas, ...customList]))
    const hayAsignacionesEnBD = personal.some(p => !!p.cuadrilla)
    const localMap = getLocalCuadrillasMap()
    fullList.forEach(cName => {
      // 1. Buscar técnicos asignados por coincidencia de cuadrilla
      const miembrosCuad = personal.filter(p => matchCuadrillaClean(p.cuadrilla, cName) && !isConductorCargo(p.cargo))

      let idTecnico1 = miembrosCuad[0]?.id || ''
      let idTecnico2 = miembrosCuad[1]?.id || ''
      const proyecto = miembrosCuad.find(m => m.cuadrilla_proyecto)?.cuadrilla_proyecto || localMap[cName]?.proyecto || 'Amazonas Original'

      // Solo usar valores predeterminados si todavía no existen asignaciones guardadas en BD
      if (!hayAsignacionesEnBD) {
        const defCfg = DEFAULT_CUADRILLAS_CONFIG[cName]
        if (!idTecnico1 && defCfg?.idTecnico) {
          const defTec1 = personal.find(p => p.id === defCfg.idTecnico || p.id_personal === defCfg.idTecnico)
          if (defTec1) idTecnico1 = defTec1.id
        }
        if (!idTecnico2 && defCfg?.idTecnico2) {
          const defTec2 = personal.find(p => p.id === defCfg.idTecnico2 || p.id_personal === defCfg.idTecnico2)
          if (defTec2) idTecnico2 = defTec2.id
        }
      }

      form[cName] = {
        idTecnico1,
        idTecnico2,
        proyecto
      }
    })
    setCuadrillasForm(form)
  }, [personal, allCuadrillas, customList])

  const handleSelect = (cName, field, value) => {
    setCuadrillasForm(prev => ({
      ...prev,
      [cName]: {
        ...(prev[cName] || {}),
        [field]: value
      }
    }))
  }

  const handleSave = async (cName) => {
    setSavingCuadrilla(cName)
    try {
      const { idTecnico1, idTecnico2, proyecto } = cuadrillasForm[cName] || {}
      await updateCuadrillaAssignments(cName, { idTecnico1, idTecnico2, proyecto: proyecto || 'Amazonas Original' }, personal)
      setSavedCuadrilla(cName)
      setTimeout(() => setSavedCuadrilla(null), 2500)
      if (onCuadrillasUpdated) onCuadrillasUpdated()
    } catch (err) {
      alert('Error guardando asignación de cuadrilla: ' + err.message)
    } finally {
      setSavingCuadrilla(null)
    }
  }

  const handleCreateCuadrilla = (e) => {
    e.preventDefault()
    const clean = newCuadrillaName.trim().toUpperCase()
    if (!clean) return
    if (!customList.includes(clean) && !allCuadrillas.includes(clean)) {
      const next = [...customList, clean]
      setCustomList(next)
      try { localStorage.setItem('covepa_custom_cuadrillas', JSON.stringify(next)) } catch {}
    }
    const localMap = getLocalCuadrillasMap()
    localMap[clean] = { ...(localMap[clean] || {}), proyecto: newCuadrillaProyecto }
    saveLocalCuadrillasMap(localMap)
    setCuadrillasForm(prev => ({
      ...prev,
      [clean]: { ...(prev[clean] || { idTecnico1: '', idTecnico2: '' }), proyecto: newCuadrillaProyecto }
    }))
    setNewCuadrillaName('')
    setShowAddForm(false)
  }

  const displayCuadrillas = Array.from(new Set([...allCuadrillas, ...customList]))

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '1rem', width: '100%' }}>
      {/* Banner Informativo */}
      <div className="cuadrillas-banner">
        <div className="cuadrillas-banner-icon">
          <Users size={18} color="#818cf8" />
        </div>
        <div className="cuadrillas-banner-text">
          <strong>Nueva Distribución Operativa por Cuadrillas:</strong> Cada cuadrilla está conformada por una <strong>pareja de 2 técnicos</strong> (sin conductor asignado). Puedes reasignar los técnicos en cualquier momento. Al programar en el calendario, se auto-seleccionarán los dos integrantes de la cuadrilla con <strong>1 solo clic</strong>.
        </div>
      </div>

      {/* Grid de Tarjetas de Cuadrilla */}
      <div className="cuadrillas-grid">
        {displayCuadrillas.map(cName => {
          const form = cuadrillasForm[cName] || { idTecnico1: '', idTecnico2: '' }
          const tec1Selected = candidatosTecnicos.find(t => t.id === form.idTecnico1)
          const tec2Selected = candidatosTecnicos.find(t => t.id === form.idTecnico2)

          const isCompleta = !!form.idTecnico1 && !!form.idTecnico2
          const isParcial = (!!form.idTecnico1 && !form.idTecnico2) || (!form.idTecnico1 && !!form.idTecnico2)
          const isSaving = savingCuadrilla === cName
          const isSaved = savedCuadrilla === cName
          const defCfg = DEFAULT_CUADRILLAS_CONFIG[cName]

          return (
            <div key={cName} className="cuadrilla-config-card">
              {/* Encabezado de la Tarjeta */}
              <div className="cuadrilla-card-header">
                <div>
                  <div className="cuadrilla-card-title">
                    <Users size={17} color="#003060" />
                    <span>{cName}</span>
                  </div>
                  {defCfg?.subtitulo && (
                    <div style={{ fontSize: 'var(--text-2xs)', color: 'var(--text-muted)', marginTop: '0.15rem' }}>
                      {defCfg.subtitulo}
                    </div>
                  )}
                </div>
                <span className={`cuadrilla-badge-status ${isCompleta ? 'completa' : isParcial ? 'parcial' : 'vacia'}`}>
                  {isCompleta ? '✓ Pareja Completa (2 Téc)' : isParcial ? '1 Técnico' : 'Sin asignar'}
                </span>
              </div>

              {/* Selector de Proyecto (Amazonas Original / Amazonas Ampliación) */}
              <div className="cuadrilla-field-group">
                <label className="cuadrilla-field-label">
                  <span>Proyecto Asignado</span>
                </label>
                <select
                  className="cuadrilla-field-select"
                  value={form.proyecto || 'Amazonas Original'}
                  disabled={!canEditPersonal}
                  onChange={e => handleSelect(cName, 'proyecto', e.target.value)}
                >
                  <option value="Amazonas Original">Amazonas Original</option>
                  <option value="Amazonas Ampliación">Amazonas Ampliación</option>
                </select>
              </div>

              {/* Selector de Técnico 1 */}
              <div className="cuadrilla-field-group">
                <label className="cuadrilla-field-label">
                  <Wrench size={11} color="#003060" />
                  <span>Técnico 1 (Titular A)</span>
                </label>
                <select
                  className="cuadrilla-field-select"
                  value={form.idTecnico1 || ''}
                  disabled={!canEditPersonal}
                  onChange={e => handleSelect(cName, 'idTecnico1', e.target.value)}
                >
                  <option value="">-- Sin técnico 1 asignado --</option>
                  {candidatosTecnicos.map(t => {
                    const enOtra = t.cuadrilla && t.cuadrilla !== cName ? ` · (Actualmente en ${t.cuadrilla})` : ''
                    return (
                      <option key={t.id} value={t.id}>
                        {t.nombre_completo} ({t.cargo || 'Técnico'}){enOtra}
                      </option>
                    )
                  })}
                </select>
                {tec1Selected && (
                  <div className="cuadrilla-member-preview">
                    <span>{tec1Selected.nombre_completo}</span>
                    <span style={{ color: '#0284c7', fontWeight: 'var(--fw-semibold)' }}>{tec1Selected.telefono || 'Sin telf.'}</span>
                  </div>
                )}
              </div>

              {/* Selector de Técnico 2 */}
              <div className="cuadrilla-field-group">
                <label className="cuadrilla-field-label">
                  <UserCheck size={11} color="#0284c7" />
                  <span>Técnico 2 (Titular B)</span>
                </label>
                <select
                  className="cuadrilla-field-select"
                  value={form.idTecnico2 || ''}
                  disabled={!canEditPersonal}
                  onChange={e => handleSelect(cName, 'idTecnico2', e.target.value)}
                >
                  <option value="">-- Sin técnico 2 asignado --</option>
                  {candidatosTecnicos.map(t => {
                    const enOtra = t.cuadrilla && t.cuadrilla !== cName ? ` · (Actualmente en ${t.cuadrilla})` : ''
                    return (
                      <option key={t.id} value={t.id}>
                        {t.nombre_completo} ({t.cargo || 'Técnico'}){enOtra}
                      </option>
                    )
                  })}
                </select>
                {tec2Selected && (
                  <div className="cuadrilla-member-preview">
                    <span>{tec2Selected.nombre_completo}</span>
                    <span style={{ color: '#0284c7', fontWeight: 'var(--fw-semibold)' }}>{tec2Selected.telefono || 'Sin telf.'}</span>
                  </div>
                )}
              </div>

              {/* Botón Guardar Cuadrilla (Solo Admin y Supervisor) */}
              {canEditPersonal && (
                <button
                  type="button"
                  className={`cuadrilla-save-btn ${isSaved ? 'saved' : ''}`}
                  onClick={() => handleSave(cName)}
                  disabled={isSaving}
                >
                  {isSaving ? (
                    <>Guardando cambios...</>
                  ) : isSaved ? (
                    <>
                      <CheckCircle2 size={15} />
                      <span>¡Cuadrilla Actualizada!</span>
                    </>
                  ) : (
                    <>
                      <Check size={14} />
                      <span>Guardar {cName}</span>
                    </>
                  )}
                </button>
              )}
            </div>
          )
        })}
      </div>

      {/* Botón para añadir otra cuadrilla si se requiere (Solo Admin y Supervisor) */}
      {canEditPersonal && (
        <div style={{ marginTop: '0.5rem', display: 'flex', alignItems: 'center', gap: '0.75rem' }}>
          {!showAddForm ? (
            <button
              type="button"
              className="btn-secondary"
              style={{ fontSize: 'var(--text-sm)', padding: '0.45rem 0.85rem' }}
              onClick={() => setShowAddForm(true)}
            >
              + Agregar Otra Cuadrilla
            </button>
          ) : (
            <form onSubmit={handleCreateCuadrilla} style={{ display: 'flex', alignItems: 'center', flexWrap: 'wrap', gap: '0.5rem' }}>
              <input
                type="text"
                placeholder="Ej: CUADRILLA 5"
                value={newCuadrillaName}
                onChange={e => setNewCuadrillaName(e.target.value)}
                className="prog-form-control"
                style={{ padding: '0.35rem 0.65rem', fontSize: 'var(--text-sm)', width: '180px' }}
                autoFocus
              />
              <select
                value={newCuadrillaProyecto}
                onChange={e => setNewCuadrillaProyecto(e.target.value)}
                className="prog-form-control"
                style={{ padding: '0.35rem 0.65rem', fontSize: 'var(--text-sm)', width: '190px' }}
              >
                <option value="Amazonas Original">Amazonas Original</option>
                <option value="Amazonas Ampliación">Amazonas Ampliación</option>
              </select>
              <button type="submit" className="btn-primary" style={{ fontSize: 'var(--text-sm)', padding: '0.4rem 0.75rem' }}>
                Crear
              </button>
              <button
                type="button"
                className="btn-secondary"
                style={{ fontSize: 'var(--text-sm)', padding: '0.4rem 0.65rem' }}
                onClick={() => setShowAddForm(false)}
              >
                Cancelar
              </button>
            </form>
          )}
        </div>
      )}
    </div>
  )
}

// ────────────────────────────────────────────────────────────
// SUBCOMPONENTE: Ventana Lateral (Drawer) de Revisión y Gestión
// ────────────────────────────────────────────────────────────
function DrawerPersonal({ person, isAdmin, canEditPersonal = true, onToggleAccess, onAssignAccount, onOpenPasswordModal, onClose, onEdit, onDelete }) {
  // M1: Hooks antes del guard — persona nula se maneja en el JSX con un guard al final
  // NO hay early return aquí para cumplir con las reglas de hooks de React
  const cargoClass = getCargoClass(person?.cargo)
  const isTecnico = cargoClass === 'tecnico' || (person?.cargo || '').includes('SUPERVISOR')
  const phoneLines = parsePhoneLines(person?.telefono, person?.operador)
  const [copiedDni, setCopiedDni] = useState(false)
  const [togglingAccess, setTogglingAccess] = useState(false)

  // Estado para asignación de cuenta y rol en la base de datos de este proyecto
  const [showAssignForm, setShowAssignForm] = useState(false)
  const [accountEmail, setAccountEmail] = useState(person.cuenta_usuario?.email || person.email || '')
  const [accountRol, setAccountRol] = useState(person.cuenta_usuario?.rol || (person.cargo?.toUpperCase().includes('SUPERVISOR') ? 'supervisor' : 'tecnico'))
  const [accountPassword, setAccountPassword] = useState('')
  const [showAccountPassword, setShowAccountPassword] = useState(false)
  const [accountActivo, setAccountActivo] = useState(person.cuenta_usuario ? person.cuenta_usuario.activo : true)
  const [savingAccount, setSavingAccount] = useState(false)
  const [savedSuccess, setSavedSuccess] = useState(false)

  // Cerrar drawer con tecla Escape
  useEffect(() => {
    const handleKeyDown = e => {
      if (e.key === 'Escape') onClose()
    }
    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [onClose])

  // Mantener actualizado el formulario al cambiar de integrante
  useEffect(() => {
    setAccountEmail(person.cuenta_usuario?.email || person.email || '')
    setAccountRol(person.cuenta_usuario?.rol || (person.cargo?.toUpperCase().includes('SUPERVISOR') ? 'supervisor' : 'tecnico'))
    setAccountActivo(person.cuenta_usuario ? person.cuenta_usuario.activo : true)
    setAccountPassword('')
    setShowAccountPassword(false)
    setShowAssignForm(false)
    setSavedSuccess(false)
  }, [person])

  const handleCopyDni = (e) => {
    e.stopPropagation()
    const doc = person.dni || person.documento_identidad
    if (!doc) return
    navigator.clipboard.writeText(doc)
    setCopiedDni(true)
    setTimeout(() => setCopiedDni(false), 2000)
  }

  const handleToggle = async () => {
    setTogglingAccess(true)
    try {
      if (onToggleAccess) {
        await onToggleAccess(person)
      }
    } finally {
      setTogglingAccess(false)
    }
  }

  const handleSaveAccount = async (e) => {
    e.preventDefault()
    if (!accountEmail.trim()) {
      alert('Ingresa un correo electrónico para asignar la cuenta.')
      return
    }
    const hasExisting = Boolean(person.cuenta_usuario)
    if (!hasExisting && (!accountPassword.trim() || accountPassword.trim().length < 6)) {
      alert('Para habilitar una cuenta nueva debes ingresar una contraseña de al menos 6 caracteres.')
      return
    }
    if (accountPassword.trim() && accountPassword.trim().length < 6) {
      alert('La contraseña debe tener al menos 6 caracteres.')
      return
    }
    setSavingAccount(true)
    try {
      if (onAssignAccount) {
        await onAssignAccount(person.id, {
          email: accountEmail.trim(),
          rol: accountRol,
          password: accountPassword.trim() || null,
          activo: accountActivo
        })
      }
      setSavedSuccess(true)
      setAccountPassword('')
      setTimeout(() => setSavedSuccess(false), 3000)
      setShowAssignForm(false)
    } catch (err) {
      alert(err.message || 'Error al guardar la cuenta.')
    } finally {
      setSavingAccount(false)
    }
  }

  const isCarlos = (person.nombre_completo || '').includes('CARLOS CONDOR')
  const hasAccount = !!person.cuenta_usuario

  // Guard después de todos los hooks — cumple reglas de hooks
  if (!person) return null
  return (
    <div className="obs-drawer-overlay">
      <div className="obs-drawer" style={{ maxWidth: '480px' }}>
        {/* Cabecera del Drawer */}
        <div className="obs-drawer-header">
          <div style={{ display: 'flex', alignItems: 'center', gap: '0.85rem' }}>
            <div className={`person-avatar ${cargoClass}`} style={{ width: '48px', height: '48px', fontSize: 'var(--text-lg)' }}>
              {getInitials(person.nombre_completo)}
            </div>
            <div>
              <h2 style={{ fontSize: 'var(--text-lg)', margin: 0, color: '#003060', fontWeight: 'var(--fw-bold)' }}>
                {person.nombre_completo}
              </h2>
              <div style={{ display: 'flex', alignItems: 'center', gap: '0.4rem', marginTop: '0.25rem', flexWrap: 'wrap' }}>
                <span className={`role-badge ${cargoClass}`}>
                  {person.cargo}
                </span>
                <span style={{ fontSize: 'var(--text-2xs)', fontWeight: 'var(--fw-bold)', padding: '0.12rem 0.4rem', borderRadius: '4px', background: 'rgba(0, 48, 96, 0.08)', color: '#003060', border: '1px solid rgba(0, 48, 96, 0.2)' }}>
                  {person.empresa || 'SELNET S.A.C.'}
                </span>
                {person.cuadrilla && (
                  <span className="prog-card-cuadrilla-badge">
                    {person.cuadrilla}
                  </span>
                )}
              </div>
            </div>
          </div>
          <button className="obs-close-btn" onClick={onClose} title="Cerrar ventana">
            <X size={18} />
          </button>
        </div>

        {/* Cuerpo del Drawer */}
        <div className="obs-drawer-body" style={{ gap: '1.1rem', padding: '1.25rem' }}>

          {/* ── SECCIÓN 1: ASIGNACIÓN DE CUENTA Y ROL EN ESTE PROYECTO (COVEPA) ── */}
          <div className={`drawer-access-metric-card ${hasAccount && person.cuenta_usuario.activo ? 'is-active' : ''}`}>
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                {hasAccount && person.cuenta_usuario.activo ? (
                  <ShieldCheck size={20} color="#059669" />
                ) : (
                  <Lock size={20} color="#64748b" />
                )}
                <span style={{ fontSize: 'var(--text-sm)', fontWeight: 'var(--fw-black)', color: '#003060', textTransform: 'uppercase', letterSpacing: '0.03em' }}>
                  Cuenta y Rol en este Proyecto
                </span>
              </div>

              {hasAccount ? (
                <div style={{ display: 'flex', alignItems: 'center', gap: '0.35rem' }}>
                  <span className={`role-tag-covepa ${person.cuenta_usuario.rol}`}>
                    {person.cuenta_usuario.rol}
                  </span>
                  <span className={`covepa-access-badge ${person.cuenta_usuario.activo ? 'active' : 'inactive'}`}>
                    {person.cuenta_usuario.activo ? 'Habilitada' : 'Bloqueada'}
                  </span>
                </div>
              ) : (
                <span className="covepa-access-badge inactive">
                  <AlertCircle size={11} /> Sin Cuenta en COVEPA
                </span>
              )}
            </div>

            <div style={{ fontSize: 'var(--text-sm)', color: hasAccount ? 'var(--text-secondary)' : 'var(--text-muted)', lineHeight: 1.45 }}>
              {hasAccount
                ? `Este integrante tiene una cuenta configurada con el rol de ${person.cuenta_usuario.rol.toUpperCase()} en esta base de datos.`
                : 'Este integrante proviene de la base de datos externa y aún no tiene una cuenta ni rol asignado en este proyecto. Puedes asignárselo a continuación.'}
            </div>

            {/* Si el formulario de asignación está abierto */}
            {showAssignForm ? (
              <form onSubmit={handleSaveAccount} className="account-form-box">
                <div style={{ fontSize: 'var(--text-xs)', fontWeight: 'var(--fw-bold)', color: '#003060', display: 'flex', alignItems: 'center', gap: '5px' }}>
                  <Sparkles size={13} color="#0284c7" />
                  Asignar / Modificar Cuenta y Rol
                </div>

                <div className="prog-form-group" style={{ marginBottom: '0.4rem' }}>
                  <label style={{ fontSize: 'var(--text-xs)', color: '#003060', fontWeight: 'var(--fw-semibold)' }}>Correo Electrónico de Ingreso *</label>
                  <input
                    type="email"
                    className="prog-form-control"
                    placeholder="usuario@covepa.com"
                    value={accountEmail}
                    onChange={e => setAccountEmail(e.target.value)}
                    required
                    style={{ fontSize: 'var(--text-sm)', padding: '0.4rem 0.6rem' }}
                  />
                </div>

                <div className="prog-form-group" style={{ marginBottom: '0.4rem' }}>
                  <label style={{ fontSize: 'var(--text-xs)', color: '#003060', fontWeight: 'var(--fw-semibold)' }}>Rol en este Programa *</label>
                  <select
                    className="prog-form-control"
                    value={accountRol}
                    onChange={e => setAccountRol(e.target.value)}
                    style={{ fontSize: 'var(--text-sm)', padding: '0.4rem 0.6rem' }}
                  >
                    <option value="admin">Administrador General (Acceso Total)</option>
                    <option value="supervisor">Supervisor (Operación y Validación)</option>
                    <option value="coordinador">Coordinador (Programación y Reportes)</option>
                    <option value="asistente_calidad">Asistente de Calidad (Calidad y Campo)</option>
                    <option value="invitado">Invitado (Solo Lectura, sin descargas)</option>
                    <option value="tecnico">Técnico (Consulta y Campo)</option>
                  </select>
                </div>

                <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0.4rem 0' }}>
                  <span style={{ fontSize: 'var(--text-xs)', color: '#003060', fontWeight: 'var(--fw-semibold)' }}>Habilitar Inicio de Sesión</span>
                  <input
                    type="checkbox"
                    checked={accountActivo}
                    onChange={e => setAccountActivo(e.target.checked)}
                    style={{ width: '16px', height: '16px', cursor: 'pointer', accentColor: '#003060' }}
                  />
                </div>

                {/* Campo de Contraseña de Acceso */}
                <div className="prog-form-group" style={{ marginBottom: '0.4rem' }}>
                  <label style={{ fontSize: 'var(--text-xs)', color: '#003060', fontWeight: 'var(--fw-semibold)' }}>
                    {hasAccount ? 'Nueva Contraseña (opcional)' : 'Contraseña de Acceso *'}
                  </label>
                  <div style={{ position: 'relative', display: 'flex', alignItems: 'center' }}>
                    <input
                      type={showAccountPassword ? 'text' : 'password'}
                      className="prog-form-control"
                      placeholder={hasAccount ? 'Dejar en blanco para conservar actual' : 'Mínimo 6 caracteres'}
                      value={accountPassword}
                      onChange={e => setAccountPassword(e.target.value)}
                      required={!hasAccount}
                      style={{ fontSize: 'var(--text-sm)', padding: '0.4rem 2.2rem 0.4rem 0.6rem', width: '100%' }}
                    />
                    <button
                      type="button"
                      onClick={() => setShowAccountPassword(prev => !prev)}
                      tabIndex={-1}
                      style={{
                        position: 'absolute',
                        right: '8px',
                        background: 'none',
                        border: 'none',
                        cursor: 'pointer',
                        color: 'var(--text-muted)',
                        padding: '2px',
                        display: 'flex',
                        alignItems: 'center'
                      }}
                      title={showAccountPassword ? 'Ocultar contraseña' : 'Ver contraseña'}
                    >
                      {showAccountPassword ? <EyeOff size={15} /> : <Eye size={15} />}
                    </button>
                  </div>
                </div>

                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.5rem', marginTop: '0.3rem' }}>
                  <button
                    type="submit"
                    className="btn-primary"
                    disabled={savingAccount}
                    style={{ fontSize: 'var(--text-sm)', padding: '0.45rem', justifyContent: 'center' }}
                  >
                    {savingAccount ? 'Guardando...' : 'Guardar Cuenta'}
                  </button>
                  <button
                    type="button"
                    className="btn-secondary"
                    onClick={() => setShowAssignForm(false)}
                    disabled={savingAccount}
                    style={{ fontSize: 'var(--text-sm)', padding: '0.45rem', justifyContent: 'center' }}
                  >
                    Cancelar
                  </button>
                </div>
              </form>
            ) : (
              <>
                {/* Resumen de credenciales */}
                <div style={{ background: '#f8fbfe', border: '1px solid var(--border)', borderRadius: '8px', padding: '0.75rem', display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.6rem' }}>
                  <div>
                    <div style={{ fontSize: 'var(--text-2xs)', color: 'var(--text-muted)' }}>Identificador / DNI</div>
                    <div style={{ fontSize: 'var(--text-sm)', fontFamily: 'var(--font-sans)', fontVariantNumeric: 'tabular-nums', fontWeight: 'var(--fw-bold)', color: '#003060' }}>
                      {person.dni || person.documento_identidad || 'Sin DNI'}
                    </div>
                  </div>

                  <div>
                    <div style={{ fontSize: 'var(--text-2xs)', color: 'var(--text-muted)' }}>Rol Asignado</div>
                    <div style={{ fontSize: 'var(--text-sm)', fontWeight: 'var(--fw-bold)', color: '#0284c7' }}>
                      {hasAccount ? (
                        <span className={`role-tag-covepa ${person.cuenta_usuario.rol}`}>
                          {person.cuenta_usuario.rol}
                        </span>
                      ) : (
                        <span style={{ color: 'var(--text-muted)' }}>Sin asignar</span>
                      )}
                    </div>
                  </div>

                  <div style={{ gridColumn: '1 / -1' }}>
                    <div style={{ fontSize: 'var(--text-2xs)', color: 'var(--text-muted)' }}>Correo Electrónico de Ingreso</div>
                    <div style={{ fontSize: 'var(--text-sm)', fontWeight: 'var(--fw-semibold)', color: (person.cuenta_usuario?.email || person.email) ? '#003060' : 'var(--text-muted)' }}>
                      {person.cuenta_usuario?.email || person.email || 'Sin correo asociado'}
                    </div>
                  </div>
                </div>

                {savedSuccess && (
                  <div style={{ background: 'rgba(16, 185, 129, 0.12)', border: '1px solid rgba(16, 185, 129, 0.3)', color: '#059669', padding: '0.5rem 0.75rem', borderRadius: '6px', fontSize: 'var(--text-xs)', display: 'flex', alignItems: 'center', gap: '5px' }}>
                    <CheckCircle2 size={14} /> ¡Cuenta y rol asignados exitosamente en la BD del proyecto!
                  </div>
                )}

                {isAdmin && (
                  <div style={{ display: 'flex', flexDirection: 'column', gap: '0.5rem' }}>
                    <button
                      type="button"
                      className="btn-secondary"
                      onClick={() => setShowAssignForm(true)}
                      style={{ fontSize: 'var(--text-sm)', padding: '0.5rem', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '6px' }}
                    >
                      <KeyRound size={14} color="#003060" />
                      <span>{hasAccount ? 'Modificar Cuenta y Rol en COVEPA' : 'Asignar Cuenta y Rol a este Personal'}</span>
                    </button>

                    {hasAccount && (
                      <button
                        type="button"
                        className={`btn-access-toggle ${person.cuenta_usuario.activo ? 'disable' : 'enable'}`}
                        onClick={handleToggle}
                        disabled={togglingAccess}
                      >
                        {togglingAccess ? (
                          <RefreshCw size={14} className="spin" />
                        ) : person.cuenta_usuario.activo ? (
                          <>
                            <Lock size={14} />
                            <span>Deshabilitar Cuenta de Acceso</span>
                          </>
                        ) : (
                          <>
                            <ShieldCheck size={14} />
                            <span>Habilitar Cuenta de Acceso</span>
                          </>
                        )}
                      </button>
                    )}
                  </div>
                )}
              </>
            )}
          </div>

          {/* ── SECCIÓN 2: IDENTIFICACIÓN Y DATOS PERSONALES ── */}
          <div style={{
            background: '#ffffff',
            border: '1px solid var(--border)',
            borderRadius: '12px',
            padding: '1rem',
            display: 'flex',
            flexDirection: 'column',
            gap: '0.75rem'
          }}>
            <div style={{ fontSize: 'var(--text-xs)', fontWeight: 'var(--fw-bold)', color: '#003060', textTransform: 'uppercase', letterSpacing: '0.04em' }}>
              Identificación Oficial
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.75rem' }}>
              <div>
                <div style={{ fontSize: 'var(--text-2xs)', color: 'var(--text-muted)' }}>DNI / Documento</div>
                <div style={{ display: 'flex', alignItems: 'center', gap: '6px', marginTop: '2px' }}>
                  <span className="person-dni-badge" style={{ fontSize: 'var(--text-sm)' }}>
                    {person.documento_identidad || 'Sin DNI'}
                  </span>
                  {person.documento_identidad && (
                    <button
                      type="button"
                      onClick={handleCopyDni}
                      style={{ background: 'none', border: 'none', cursor: 'pointer', color: copiedDni ? '#10b981' : '#0284c7', display: 'flex', alignItems: 'center' }}
                      title="Copiar DNI"
                    >
                      {copiedDni ? <Check size={14} /> : <Copy size={13} />}
                    </button>
                  )}
                </div>
              </div>

              <div>
                <div style={{ fontSize: 'var(--text-2xs)', color: 'var(--text-muted)' }}>Cargo Oficial</div>
                <div style={{ fontSize: 'var(--text-sm)', fontWeight: 'var(--fw-semibold)', color: '#003060' }}>
                  {person.cargo}
                </div>
              </div>

              <div>
                <div style={{ fontSize: 'var(--text-2xs)', color: 'var(--text-muted)' }}>Empresa Contratante</div>
                <div style={{ fontSize: 'var(--text-sm)', fontWeight: 'var(--fw-semibold)', color: '#003060' }}>
                  {person.empresa || 'SELNET S.A.C.'}
                </div>
              </div>

              <div>
                <div style={{ fontSize: 'var(--text-2xs)', color: 'var(--text-muted)' }}>Ciudad Base / Origen</div>
                <div style={{ fontSize: 'var(--text-sm)', fontWeight: 'var(--fw-semibold)', color: '#003060', display: 'flex', alignItems: 'center', gap: '4px' }}>
                  <MapPin size={12} color="#0284c7" />
                  {person.origen || 'No registrada'}
                </div>
              </div>
            </div>
          </div>

          {/* ── SECCIÓN 3: CANALES TELEFÓNICOS DE CONTACTO ── */}
          <div style={{
            background: '#ffffff',
            border: '1px solid var(--border)',
            borderRadius: '12px',
            padding: '1rem',
            display: 'flex',
            flexDirection: 'column',
            gap: '0.75rem'
          }}>
            <div style={{ fontSize: 'var(--text-xs)', fontWeight: 'var(--fw-bold)', color: '#003060', textTransform: 'uppercase', letterSpacing: '0.04em' }}>
              Canales Telefónicos y WhatsApp
            </div>

            {phoneLines.length === 0 ? (
              <div style={{ fontSize: 'var(--text-sm)', color: 'var(--text-muted)' }}>
                No tiene números de teléfono registrados.
              </div>
            ) : (
              phoneLines.map((line, idx) => (
                <div
                  key={idx}
                  style={{
                    background: '#f8fbfe',
                    border: '1px solid var(--border-light)',
                    borderRadius: '10px',
                    padding: '0.75rem 0.85rem',
                    display: 'flex',
                    flexDirection: 'column',
                    gap: '0.55rem'
                  }}
                >
                  <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                      <Phone size={14} color="#003060" />
                      <span style={{ fontFamily: 'var(--font-sans)', fontVariantNumeric: 'tabular-nums', fontSize: 'var(--text-base)', fontWeight: 'var(--fw-bold)', color: '#003060' }}>
                        {line.phone}
                      </span>
                    </div>
                    {line.operator && (
                      <span className={`phone-operator-tag ${getOperatorClass(line.operator)}`}>
                        {line.operator}
                      </span>
                    )}
                  </div>

                  {line.clean && (
                    <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.5rem', marginTop: '0.2rem' }}>
                      <a
                        href={`tel:${line.clean}`}
                        style={{
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'center',
                          gap: '0.4rem',
                          padding: '0.45rem',
                          borderRadius: '6px',
                          background: 'rgba(16, 185, 129, 0.12)',
                          border: '1px solid rgba(16, 185, 129, 0.3)',
                          color: '#059669',
                          fontSize: 'var(--text-sm)',
                          fontWeight: 'var(--fw-semibold)',
                          textDecoration: 'none'
                        }}
                      >
                        <PhoneCall size={13} />
                        Llamar
                      </a>
                      <a
                        href={`https://wa.me/51${line.clean}`}
                        target="_blank"
                        rel="noreferrer"
                        style={{
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'center',
                          gap: '0.4rem',
                          padding: '0.45rem',
                          borderRadius: '6px',
                          background: 'rgba(37, 211, 102, 0.12)',
                          border: '1px solid rgba(37, 211, 102, 0.3)',
                          color: '#15803d',
                          fontSize: 'var(--text-sm)',
                          fontWeight: 'var(--fw-semibold)',
                          textDecoration: 'none'
                        }}
                      >
                        <MessageSquare size={13} />
                        WhatsApp
                      </a>
                    </div>
                  )}
                </div>
              ))
            )}
          </div>

          {/* Seguridad de Acceso (Exclusivo Administrador para cambiar clave) */}
          {isAdmin && (
            <div style={{
              background: 'rgba(0, 48, 96, 0.04)',
              border: '1px solid rgba(0, 48, 96, 0.15)',
              borderRadius: '10px',
              padding: '0.75rem 0.9rem',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              gap: '0.6rem'
            }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                <KeyRound size={15} color="#003060" />
                <div>
                  <div style={{ fontSize: 'var(--text-sm)', fontWeight: 'var(--fw-bold)', color: '#003060' }}>
                    Seguridad y Contraseña
                  </div>
                  <div style={{ fontSize: 'var(--text-2xs)', color: 'var(--text-muted)' }}>
                    Acceso de Administrador Principal
                  </div>
                </div>
              </div>
              <button
                type="button"
                onClick={onOpenPasswordModal}
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '0.35rem',
                  padding: '0.35rem 0.65rem',
                  borderRadius: '6px',
                  background: '#003060',
                  border: '1px solid #003060',
                  color: '#ffffff',
                  fontSize: 'var(--text-xs)',
                  fontWeight: 'var(--fw-semibold)',
                  cursor: 'pointer'
                }}
              >
                <span>Cambiar Mi Clave</span>
              </button>
            </div>
          )}

          {/* Acciones de gestión en el Drawer (Solo Admin y Supervisor) */}
          {canEditPersonal && (
            <div style={{
              display: 'grid',
              gridTemplateColumns: '1.2fr 1fr',
              gap: '0.75rem',
              marginTop: 'auto',
              paddingTop: '1rem',
              borderTop: '1px solid var(--border-color)'
            }}>
              <button
                type="button"
                className="btn-secondary"
                style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '0.45rem', padding: '0.65rem', fontSize: 'var(--text-sm)' }}
                onClick={() => {
                  onClose()
                  onEdit(person)
                }}
              >
                <Edit2 size={14} color="#003060" />
                Editar Integrante
              </button>

              <button
                type="button"
                className="btn-danger-soft"
                style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '0.45rem', padding: '0.65rem', fontSize: 'var(--text-sm)' }}
                onClick={() => {
                  onDelete(person.id, person.nombre_completo)
                }}
              >
                <Trash2 size={14} />
                Eliminar
              </button>
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

// ────────────────────────────────────────────────────────────
// SUBCOMPONENTE: Modal Registrar / Editar Personal
// Soporta 2 líneas telefónicas y asignación de cuadrilla SOLO para técnicos
// ────────────────────────────────────────────────────────────
function ModalPersonal({ member, onClose, onSaved }) {
  const isEditing = !!member
  const [nombre, setNombre] = useState(member?.nombre || (member?.nombre_completo ? member.nombre_completo.split(' ')[0] : ''))
  const [apellido, setApellido] = useState(member?.apellido || (member?.nombre_completo ? member.nombre_completo.split(' ').slice(1).join(' ') : ''))
  const [dni, setDni] = useState(member?.dni || member?.documento_identidad || '')
  const [email, setEmail] = useState(member?.email || member?.correo || '')
  const [email2, setEmail2] = useState(member?.email_2 || '')
  const [cargo, setCargo] = useState(member?.cargo || 'Supervisor')
  const [empresa, setEmpresa] = useState(() => {
    if (!member?.empresa) return 'SELNET S.A.C.'
    const emp = member.empresa.toUpperCase()
    if (emp.includes('COVEPA')) return 'COVEPA S.A.C.'
    if (emp.includes('GILAT')) return 'Gilat Networks'
    return 'SELNET S.A.C.'
  })

  const [estado, setEstado] = useState(member?.estado || 'Activo')
  const [ciudadOrigen, setCiudadOrigen] = useState(member?.ciudad_origen || member?.origen || '')

  const initialPhones = (member?.telefono || '').split('/').map(s => s.trim())
  const initialOps = (member?.operador || '').split('/').map(s => s.trim())

  const [tel1, setTel1] = useState(member?.contacto_1 || initialPhones[0] || '')
  const [op1, setOp1] = useState(member?.operador_1 || initialOps[0] || 'Claro')
  const [tel2, setTel2] = useState(member?.contacto_2 || initialPhones[1] || '')
  const [op2, setOp2] = useState(member?.operador_2 || initialOps[1] || 'Movistar')

  // Asignación de cuenta en la base de datos de este proyecto (COVEPA)
  const [asignarCuenta, setAsignarCuenta] = useState(!!member?.cuenta_usuario || !!member?.email)
  const [rolCuenta, setRolCuenta] = useState(member?.cuenta_usuario?.rol || (member?.cargo?.toUpperCase().includes('SUPERVISOR') ? 'supervisor' : 'tecnico'))
  const [cuentaActiva, setCuentaActiva] = useState(member?.cuenta_usuario ? member.cuenta_usuario.activo : true)
  const [passwordCuenta, setPasswordCuenta] = useState('')
  const [showPassCuenta, setShowPassCuenta] = useState(false)

  const [saving, setSaving] = useState(false)
  const [errorMsg, setErrorMsg] = useState('')

  // Cerrar modal con tecla Escape
  useEffect(() => {
    const handleKeyDown = e => {
      if (e.key === 'Escape') onClose()
    }
    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [onClose])

  const handleSubmit = async e => {
    e.preventDefault()
    setErrorMsg('')

    if (!nombre.trim()) {
      setErrorMsg('El nombre es obligatorio.')
      return
    }

    setSaving(true)
    try {
      const payload = {
        nombre: nombre.trim(),
        apellido: apellido.trim() || null,
        dni: dni.trim() || null,
        empresa: empresa || 'SELNET S.A.C.',
        cargo: cargo.trim() || 'Tecnico',
        contacto_1: tel1.trim() || null,
        operador_1: tel1.trim() ? op1 : null,
        contacto_2: tel2.trim() || null,
        operador_2: tel2.trim() ? op2 : null,
        email: email ? email.trim().toLowerCase() : null,
        email_2: email2 ? email2.trim().toLowerCase() : null,
        estado: estado || 'Activo',
        activo: estado === 'Activo',
        ciudad_origen: ciudadOrigen.trim() || null,
        // Cuenta de acceso en BD local del proyecto
        rol_cuenta: asignarCuenta ? rolCuenta : null,
        cuenta_activa: asignarCuenta ? cuentaActiva : false,
        password_cuenta: asignarCuenta && passwordCuenta ? passwordCuenta.trim() : null,
        asignar_cuenta: asignarCuenta
      }

      if (isEditing) {
        await updatePersonal(member.id, payload)
      } else {
        await createPersonal(payload)
      }
      onSaved()
    } catch (err) {
      setErrorMsg(err.message)
      setSaving(false)
    }
  }

  return (
    <div className="prog-modal-overlay">
      <div className="prog-modal" style={{ maxWidth: '580px', maxHeight: '90vh', display: 'flex', flexDirection: 'column', overflow: 'hidden' }}>
        <div className="prog-modal-header" style={{ flexShrink: 0 }}>
          <h3>
            <Users size={18} color="#003060" />
            {isEditing ? 'Editar Integrante de Personal' : 'Nuevo Integrante de Personal'}
          </h3>
          <button className="btn-close" onClick={onClose}><X size={18} /></button>
        </div>

        <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', flex: 1, minHeight: 0, overflow: 'hidden' }}>
          <div className="prog-modal-body" style={{ flex: 1, minHeight: 0, overflowY: 'auto', padding: '1.2rem 1.4rem', display: 'flex', flexDirection: 'column', gap: '0.85rem' }}>
            {errorMsg && (
              <div style={{
                background: 'rgba(239, 68, 68, 0.15)',
                border: '1px solid rgba(239, 68, 68, 0.3)',
                color: '#dc2626',
                padding: '0.65rem 0.85rem',
                borderRadius: '6px',
                fontSize: 'var(--text-sm)',
                display: 'flex',
                alignItems: 'center',
                gap: '0.5rem'
              }}>
                <AlertCircle size={16} />
                {errorMsg}
              </div>
            )}

            {/* Fila 1: Nombre y Apellido */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.8rem' }}>
              <div className="prog-form-group">
                <label>Nombres *</label>
                <input
                  type="text"
                  className="prog-form-control"
                  placeholder="Ej: Carlos"
                  value={nombre}
                  onChange={e => setNombre(e.target.value)}
                  required
                />
              </div>

              <div className="prog-form-group">
                <label>Apellidos</label>
                <input
                  type="text"
                  className="prog-form-control"
                  placeholder="Ej: Cóndor"
                  value={apellido}
                  onChange={e => setApellido(e.target.value)}
                />
              </div>
            </div>

            {/* Fila 2: DNI y Ciudad de Origen */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.8rem' }}>
              <div className="prog-form-group">
                <label>DNI / Documento (8 dígitos)</label>
                <input
                  type="text"
                  className="prog-form-control"
                  placeholder="Ej: 73144613"
                  maxLength={8}
                  value={dni}
                  onChange={e => setDni(e.target.value.replace(/\D/g, ''))}
                />
              </div>

              <div className="prog-form-group">
                <label>Ciudad de Origen / Base</label>
                <input
                  type="text"
                  className="prog-form-control"
                  placeholder="ej: CHACHAPOYAS, BAGUA..."
                  value={ciudadOrigen}
                  onChange={e => setCiudadOrigen(e.target.value)}
                />
              </div>
            </div>

            {/* Fila 3: Correos Electrónicos 1 y 2 (Ambos en 1 fila) */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.8rem' }}>
              <div className="prog-form-group">
                <label>Correo Electrónico 1 (Principal)</label>
                <input
                  type="email"
                  className="prog-form-control"
                  placeholder="principal@covepa.pe"
                  value={email}
                  onChange={e => setEmail(e.target.value)}
                />
              </div>

              <div className="prog-form-group">
                <label>Correo Electrónico 2 (Secundario)</label>
                <input
                  type="email"
                  className="prog-form-control"
                  placeholder="secundario@gmail.com"
                  value={email2}
                  onChange={e => setEmail2(e.target.value)}
                />
              </div>
            </div>

            {/* Fila 4: Empresa y Cargo */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.8rem' }}>
              <div className="prog-form-group">
                <label>Empresa *</label>
                <select
                  className="prog-form-control"
                  value={empresa}
                  onChange={e => setEmpresa(e.target.value)}
                  required
                >
                  <option value="SELNET S.A.C.">SELNET S.A.C.</option>
                  <option value="COVEPA S.A.C.">COVEPA S.A.C.</option>
                  <option value="Gilat Networks">Gilat Networks</option>
                </select>
              </div>

              <div className="prog-form-group">
                <label>Cargo *</label>
                <select
                  className="prog-form-control"
                  value={cargo}
                  onChange={e => setCargo(e.target.value)}
                  required
                >
                  <option value="Supervisor">Supervisor</option>
                  <option value="Coordinador">Coordinador</option>
                  <option value="Calidad">Calidad</option>
                  <option value="Empresa">Empresa</option>
                  <option value="Tecnico">Tecnico</option>
                  <option value="Conductor">Conductor</option>
                  {cargo && !['Supervisor', 'Coordinador', 'Calidad', 'Empresa', 'Tecnico', 'Conductor'].includes(cargo) && (
                    <option value={cargo}>{cargo}</option>
                  )}
                </select>
              </div>
            </div>

            {/* Fila 5: Estado en Base Externa */}
            <div className="prog-form-group">
              <label>Estado en BD Externa *</label>
              <select
                className="prog-form-control"
                value={estado}
                onChange={e => setEstado(e.target.value)}
                required
              >
                <option value="Activo">Activo (Disponible en operación)</option>
                <option value="Inactivo">Inactivo (Deshabilitado)</option>
              </select>
            </div>

            {/* Fila 5: Teléfono 1 y Operador */}
            <div style={{
              background: '#f8fbfe',
              border: '1px solid var(--border)',
              borderRadius: '8px',
              padding: '0.75rem',
              display: 'flex',
              flexDirection: 'column',
              gap: '0.4rem'
            }}>
              <div style={{ fontSize: 'var(--text-xs)', fontWeight: 'var(--fw-semibold)', color: '#003060', display: 'flex', alignItems: 'center', gap: '4px' }}>
                <Phone size={13} />
                Línea Telefónica Principal (contacto_1)
              </div>
              <div style={{ display: 'grid', gridTemplateColumns: '1.4fr 1fr', gap: '0.6rem' }}>
                <input
                  type="text"
                  className="prog-form-control"
                  placeholder="Número (ej: 958086874)"
                  value={tel1}
                  onChange={e => setTel1(e.target.value)}
                />
                <select
                  className="prog-form-control"
                  value={op1}
                  onChange={e => setOp1(e.target.value)}
                >
                  <option value="Claro">Claro</option>
                  <option value="Movistar">Movistar</option>
                  <option value="Entel">Entel</option>
                  <option value="Bitel">Bitel</option>
                  <option value="Otro">Otro</option>
                </select>
              </div>
            </div>

            {/* Fila 6: Teléfono 2 y Operador */}
            <div style={{
              background: '#f8fbfe',
              border: '1px solid var(--border)',
              borderRadius: '8px',
              padding: '0.75rem',
              display: 'flex',
              flexDirection: 'column',
              gap: '0.4rem'
            }}>
              <div style={{ fontSize: 'var(--text-xs)', fontWeight: 'var(--fw-semibold)', color: '#0284c7', display: 'flex', alignItems: 'center', gap: '4px' }}>
                <Phone size={13} />
                Segunda Línea Telefónica (contacto_2)
              </div>
              <div style={{ display: 'grid', gridTemplateColumns: '1.4fr 1fr', gap: '0.6rem' }}>
                <input
                  type="text"
                  className="prog-form-control"
                  placeholder="Número 2 (opcional)"
                  value={tel2}
                  onChange={e => setTel2(e.target.value)}
                />
                <select
                  className="prog-form-control"
                  value={op2}
                  onChange={e => setOp2(e.target.value)}
                >
                  <option value="Movistar">Movistar</option>
                  <option value="Claro">Claro</option>
                  <option value="Entel">Entel</option>
                  <option value="Bitel">Bitel</option>
                  <option value="Otro">Otro</option>
                </select>
              </div>
            </div>

            {/* SECCIÓN ESPECIAL: Asignar Cuenta y Rol en ESTE PROYECTO (COVEPA) */}
            <div style={{
              background: '#f0fdf4',
              border: '1px solid #bbf7d0',
              borderRadius: '10px',
              padding: '0.85rem',
              display: 'flex',
              flexDirection: 'column',
              gap: '0.6rem',
              marginTop: '0.3rem'
            }}>
              <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                <div style={{ fontSize: 'var(--text-sm)', fontWeight: 'var(--fw-bold)', color: '#166534', display: 'flex', alignItems: 'center', gap: '5px' }}>
                  <ShieldCheck size={16} color="#16a34a" />
                  Asignar Cuenta y Rol en este Proyecto (COVEPA)
                </div>
                <input
                  type="checkbox"
                  checked={asignarCuenta}
                  onChange={e => setAsignarCuenta(e.target.checked)}
                  style={{ width: '17px', height: '17px', cursor: 'pointer', accentColor: '#16a34a' }}
                />
              </div>

              {asignarCuenta && (
                <>
                  <div style={{ fontSize: 'var(--text-xs)', color: '#15803d' }}>
                    Se vinculará este personal en <code>perfiles_usuario</code> de esta base de datos local con el rol seleccionado.
                  </div>

                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.6rem' }}>
                    <div className="prog-form-group">
                      <label style={{ color: '#166534', fontWeight: 'var(--fw-semibold)' }}>Rol Asignado *</label>
                      <select
                        className="prog-form-control"
                        value={rolCuenta}
                        onChange={e => setRolCuenta(e.target.value)}
                        style={{ borderColor: '#86efac' }}
                      >
                        <option value="admin">Administrador (admin)</option>
                        <option value="supervisor">Supervisor (supervisor)</option>
                        <option value="coordinador">Coordinador (coordinador)</option>
                        <option value="asistente_calidad">Asistente de Calidad (asistente_calidad)</option>
                        <option value="invitado">Invitado (invitado)</option>
                        <option value="tecnico">Técnico (tecnico)</option>
                      </select>
                    </div>

                    <div style={{ display: 'flex', flexDirection: 'column', justifyContent: 'center' }}>
                      <label style={{ fontSize: 'var(--text-xs)', color: '#166534', fontWeight: 'var(--fw-semibold)', marginBottom: '0.3rem' }}>
                        Permiso de Acceso
                      </label>
                      <label style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: 'var(--text-sm)', color: '#14532d', cursor: 'pointer' }}>
                        <input
                          type="checkbox"
                          checked={cuentaActiva}
                          onChange={e => setCuentaActiva(e.target.checked)}
                          style={{ accentColor: '#16a34a' }}
                        />
                        Inicio de sesión habilitado
                      </label>
                    </div>

                    <div className="prog-form-group" style={{ gridColumn: '1 / -1', marginTop: '0.2rem' }}>
                      <label style={{ fontSize: 'var(--text-xs)', color: '#166534', fontWeight: 'var(--fw-semibold)' }}>
                        {isEditing && member?.cuenta_usuario ? 'Nueva Contraseña (dejar en blanco para conservar actual)' : 'Contraseña de Acceso (mínimo 6 caracteres) *'}
                      </label>
                      <div style={{ position: 'relative', display: 'flex', alignItems: 'center' }}>
                        <input
                          type={showPassCuenta ? 'text' : 'password'}
                          className="prog-form-control"
                          placeholder={isEditing && member?.cuenta_usuario ? 'Conservar contraseña actual' : 'Contraseña para iniciar sesión'}
                          value={passwordCuenta}
                          onChange={e => setPasswordCuenta(e.target.value)}
                          style={{ borderColor: '#86efac', paddingRight: '2.2rem' }}
                        />
                        <button
                          type="button"
                          onClick={() => setShowPassCuenta(prev => !prev)}
                          tabIndex={-1}
                          style={{
                            position: 'absolute',
                            right: '8px',
                            background: 'none',
                            border: 'none',
                            cursor: 'pointer',
                            color: '#166534',
                            display: 'flex',
                            alignItems: 'center'
                          }}
                          title={showPassCuenta ? 'Ocultar contraseña' : 'Ver contraseña'}
                        >
                          {showPassCuenta ? <EyeOff size={15} /> : <Eye size={15} />}
                        </button>
                      </div>
                    </div>
                  </div>
                </>
              )}
            </div>

          </div>

          <div className="prog-modal-footer" style={{ flexShrink: 0, background: '#ffffff', borderTop: '1px solid var(--border)' }}>
            <button type="button" className="btn-secondary" onClick={onClose} disabled={saving}>
              Cancelar
            </button>
            <button type="submit" className="btn-primary" disabled={saving}>
              {saving ? 'Guardando...' : isEditing ? 'Guardar Cambios' : 'Registrar Integrante'}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}

// ────────────────────────────────────────────────────────────
// SUBCOMPONENTE: Modal Cambiar Contraseña (Exclusivo Administrador)
// ────────────────────────────────────────────────────────────
function ModalCambiarPassword({ onClose, onPasswordUpdated }) {
  const { user, updatePassword } = useAuth()
  const [newPassword, setNewPassword] = useState('')
  const [confirmPassword, setConfirmPassword] = useState('')
  const [showPass, setShowPass] = useState(false)
  const [loading, setLoading] = useState(false)
  const [errorMsg, setErrorMsg] = useState('')
  const [successMsg, setSuccessMsg] = useState('')

  // Cerrar modal con tecla Escape
  useEffect(() => {
    const handleKeyDown = e => {
      if (e.key === 'Escape') onClose()
    }
    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [onClose])

  const handleSubmit = async e => {
    e.preventDefault()
    setErrorMsg('')
    setSuccessMsg('')

    if (!newPassword || newPassword.length < 6) {
      setErrorMsg('La contraseña debe tener al menos 6 caracteres.')
      return
    }

    if (newPassword !== confirmPassword) {
      setErrorMsg('Las contraseñas no coinciden. Por favor verifica ambos campos.')
      return
    }

    setLoading(true)
    try {
      const { error } = await updatePassword(newPassword)
      if (error) throw error

      setSuccessMsg('¡Contraseña actualizada exitosamente en Supabase!')
      setNewPassword('')
      setConfirmPassword('')
      setTimeout(() => {
        if (onPasswordUpdated) onPasswordUpdated()
        onClose()
      }, 1600)
    } catch (err) {
      console.error('Error al cambiar contraseña:', err)
      setErrorMsg(err.message || 'Error al actualizar la contraseña.')
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="prog-modal-overlay">
      <div className="prog-modal" style={{ maxWidth: '440px' }}>
        <div className="prog-modal-header" style={{ borderBottom: '1px solid rgba(255, 255, 255, 0.08)' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '0.65rem' }}>
            <div style={{
              width: '34px',
              height: '34px',
              borderRadius: '8px',
              background: 'rgba(99, 102, 241, 0.15)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              border: '1px solid rgba(99, 102, 241, 0.35)'
            }}>
              <KeyRound size={17} color="#818cf8" />
            </div>
            <div>
              <h3 style={{ margin: 0, fontSize: 'var(--text-md)', fontWeight: 'var(--fw-bold)' }}>Seguridad de Administrador</h3>
              <span style={{ fontSize: 'var(--text-xs)', color: 'var(--text-muted)' }}>Cambiar contraseña de acceso</span>
            </div>
          </div>
          <button className="btn-close" onClick={onClose}><X size={18} /></button>
        </div>

        <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column' }}>
          <div className="prog-modal-body" style={{ gap: '1rem', padding: '1.25rem' }}>
            {/* Indicador de cuenta actual */}
            <div style={{
              background: 'rgba(99, 102, 241, 0.08)',
              border: '1px solid rgba(99, 102, 241, 0.2)',
              borderRadius: '8px',
              padding: '0.65rem 0.85rem',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between'
            }}>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '2px' }}>
                <span style={{ fontSize: 'var(--text-2xs)', color: '#a5b4fc', textTransform: 'uppercase', fontWeight: 'var(--fw-bold)' }}>
                  Cuenta Administradora
                </span>
                <span style={{ fontSize: 'var(--text-sm)', fontWeight: 'var(--fw-semibold)', color: 'var(--text-primary)' }}>
                  {user?.email || 'jcarloscc1101@gmail.com'}
                </span>
              </div>
              <span style={{
                background: 'rgba(16, 185, 129, 0.15)',
                color: '#34d399',
                border: '1px solid rgba(16, 185, 129, 0.3)',
                padding: '0.15rem 0.5rem',
                borderRadius: '6px',
                fontSize: 'var(--text-2xs)',
                fontWeight: 'var(--fw-bold)',
                textTransform: 'uppercase'
              }}>
                Admin
              </span>
            </div>

            {errorMsg && (
              <div style={{
                background: 'rgba(239, 68, 68, 0.12)',
                border: '1px solid rgba(239, 68, 68, 0.3)',
                color: '#fca5a5',
                padding: '0.65rem 0.85rem',
                borderRadius: '8px',
                fontSize: 'var(--text-sm)',
                display: 'flex',
                alignItems: 'center',
                gap: '0.5rem'
              }}>
                <AlertCircle size={16} />
                <span>{errorMsg}</span>
              </div>
            )}

            {successMsg && (
              <div style={{
                background: 'rgba(16, 185, 129, 0.15)',
                border: '1px solid rgba(16, 185, 129, 0.35)',
                color: '#34d399',
                padding: '0.75rem 0.85rem',
                borderRadius: '8px',
                fontSize: 'var(--text-sm)',
                display: 'flex',
                alignItems: 'center',
                gap: '0.5rem'
              }}>
                <CheckCircle2 size={16} />
                <span>{successMsg}</span>
              </div>
            )}

            <div className="prog-form-group">
              <label style={{ fontSize: 'var(--text-sm)', fontWeight: 'var(--fw-semibold)', color: 'var(--text-secondary)' }}>
                Nueva Contraseña *
              </label>
              <div style={{ position: 'relative' }}>
                <input
                  type={showPass ? 'text' : 'password'}
                  className="prog-form-control"
                  placeholder="Mínimo 6 caracteres"
                  value={newPassword}
                  onChange={e => setNewPassword(e.target.value)}
                  style={{ paddingRight: '2.5rem' }}
                  required
                />
                <button
                  type="button"
                  onClick={() => setShowPass(!showPass)}
                  style={{
                    position: 'absolute',
                    right: '0.6rem',
                    top: '50%',
                    transform: 'translateY(-50%)',
                    background: 'none',
                    border: 'none',
                    color: 'var(--text-muted)',
                    cursor: 'pointer',
                    display: 'flex'
                  }}
                  tabIndex={-1}
                >
                  {showPass ? <EyeOff size={16} /> : <Eye size={16} />}
                </button>
              </div>
            </div>

            <div className="prog-form-group">
              <label style={{ fontSize: 'var(--text-sm)', fontWeight: 'var(--fw-semibold)', color: 'var(--text-secondary)' }}>
                Confirmar Nueva Contraseña *
              </label>
              <input
                type={showPass ? 'text' : 'password'}
                className="prog-form-control"
                placeholder="Repite la nueva contraseña"
                value={confirmPassword}
                onChange={e => setConfirmPassword(e.target.value)}
                required
              />
            </div>
          </div>

          <div className="prog-modal-footer" style={{ borderTop: '1px solid rgba(255, 255, 255, 0.08)' }}>
            <button type="button" className="btn-secondary" onClick={onClose} disabled={loading}>
              Cancelar
            </button>
            <button
              type="submit"
              className="btn-primary"
              disabled={loading || !newPassword}
              style={{
                display: 'flex',
                alignItems: 'center',
                gap: '0.45rem',
                background: 'linear-gradient(135deg, #6366f1, #0ea5e9)'
              }}
            >
              {loading ? (
                <>
                  <RefreshCw size={14} className="spin" />
                  <span>Actualizando...</span>
                </>
              ) : (
                <>
                  <Lock size={14} />
                  <span>Actualizar Contraseña</span>
                </>
              )}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
