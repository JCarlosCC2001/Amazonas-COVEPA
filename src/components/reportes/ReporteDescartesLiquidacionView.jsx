import React, { useState, useEffect, useMemo } from 'react'
import {
  fetchDatosDescartesLiquidacion,
  exportarExcelDescartesLiquidacion
} from '../../services/descartesLiquidacionService'

export default function ReporteDescartesLiquidacionView({ onVolver, showNotification }) {
  const [datos, setDatos] = useState(null)
  const [loading, setLoading] = useState(true)
  const [descargando, setDescargando] = useState(false)
  const [tabActiva, setTabActiva] = useState('CONTEO') // 'CONTEO' | 'ORIGINAL' | 'AMPLIACION'
  const [busqueda, setBusqueda] = useState('')

  const cargarDatos = async () => {
    setLoading(true)
    try {
      const res = await fetchDatosDescartesLiquidacion()
      setDatos(res)
    } catch (err) {
      console.error('Error cargando datos de Descartes para Liquidación:', err)
      if (showNotification) {
        showNotification(`Error al cargar descartes: ${err.message}`, 'error')
      }
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    cargarDatos()
  }, [])

  const handleDescargarExcel = async () => {
    setDescargando(true)
    try {
      const datosFrescos = await fetchDatosDescartesLiquidacion()
      setDatos(datosFrescos)
      const res = await exportarExcelDescartesLiquidacion(datosFrescos)
      if (showNotification) {
        showNotification(
          `✅ Excel generado correctamente (${res.totalGeneral} descartes en 3 pestañas con fórmulas).`,
          'success'
        )
      }
    } catch (err) {
      console.error('Error exportando Excel de Descartes para Liquidación:', err)
      if (showNotification) {
        showNotification(`Error al generar el archivo Excel: ${err.message}`, 'error')
      }
    } finally {
      setDescargando(false)
    }
  }

  const listaDetalleActiva = useMemo(() => {
    if (!datos) return []
    return tabActiva === 'AMPLIACION' ? datos.ampliacion : datos.original
  }, [datos, tabActiva])

  const listaDetalleFiltrada = useMemo(() => {
    if (!busqueda.trim()) return listaDetalleActiva
    const q = busqueda.toLowerCase().trim()
    return listaDetalleActiva.filter(item => (
      String(item.id_sitio || '').toLowerCase().includes(q) ||
      String(item.provincia || '').toLowerCase().includes(q) ||
      String(item.distrito || '').toLowerCase().includes(q) ||
      String(item.localidad || '').toLowerCase().includes(q) ||
      String(item.zona || '').toLowerCase().includes(q) ||
      String(item.id_obs || '').toLowerCase().includes(q) ||
      String(item.revisor || '').toLowerCase().includes(q) ||
      String(item.fecha_subsanacion || '').toLowerCase().includes(q)
    ))
  }, [listaDetalleActiva, busqueda])

  const sitiosResumenFiltrados = useMemo(() => {
    if (!datos?.resumenSitios) return []
    if (!busqueda.trim()) return datos.resumenSitios
    const q = busqueda.toLowerCase().trim()
    return datos.resumenSitios.filter(s => (
      String(s.id_sitio || '').toLowerCase().includes(q) ||
      String(s.provincia || '').toLowerCase().includes(q) ||
      String(s.distrito || '').toLowerCase().includes(q) ||
      String(s.localidad || '').toLowerCase().includes(q) ||
      String(s.zona || '').toLowerCase().includes(q) ||
      String(s.ambito || '').toLowerCase().includes(q)
    ))
  }, [datos, busqueda])

  const tabularStyle = { fontVariantNumeric: 'tabular-nums' }

  return (
    <>
      {/* Botón Volver al Hub */}
      <div>
        <button
          type="button"
          className="btn-back-hub"
          onClick={onVolver}
        >
          <span>← Volver a Selección de Reportes</span>
        </button>
      </div>

      {/* Cabecera Principal */}
      <header className="reportes-header">
        <div className="reportes-title-group">
          <h1 className="reportes-main-title t-title-page">
            <span>📑</span>
            <span>Informe de Descartes para Liquidación</span>
          </h1>
          <p className="reportes-subtitle t-subtitle">
            Libro Excel oficial de liquidación estructurado en 3 pestañas: <strong>Conteo General</strong> (con fórmulas dinámicas), <strong>Amazonas Original</strong> y <strong>Amazonas Ampliacion</strong> (con formato de tabla corporativa azul).
          </p>
        </div>

        <div style={{ display: 'flex', gap: '0.75rem', flexWrap: 'wrap', alignItems: 'center' }}>
          <button
            type="button"
            className="btn-reportes-action"
            onClick={cargarDatos}
            disabled={loading || descargando}
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              gap: '0.4rem',
              background: '#f8fafc',
              color: '#003060',
              borderColor: '#cbd5e1'
            }}
          >
            <span>🔄</span>
            <span>{loading ? 'Cargando...' : 'Actualizar Datos'}</span>
          </button>

          <button
            type="button"
            className="btn-reportes-action btn-reportes-primary"
            onClick={handleDescargarExcel}
            disabled={descargando || loading}
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              gap: '0.5rem',
              background: '#003060',
              color: '#ffffff'
            }}
          >
            <span>{descargando ? '⏳' : '📥'}</span>
            <span>{descargando ? 'Generando Excel...' : 'Descargar Excel para Liquidación (.xlsx)'}</span>
          </button>
        </div>
      </header>

      {/* Tarjetas KPI de Resumen */}
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(240px, 1fr))',
          gap: '1rem',
          margin: '0.5rem 0'
        }}
      >
        <div className="reporte-card" style={{ padding: '1.25rem' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <span className="t-meta" style={{ color: 'var(--text-secondary)' }}>Total Descartes</span>
            <span className="t-badge" style={{ background: '#dbeafe', color: '#003060' }}>Pestaña 1 · Fórmulas</span>
          </div>
          <div className="t-metric-kpi" style={{ color: '#003060', margin: '0.4rem 0', ...tabularStyle }}>
            {loading ? '—' : (datos?.totalGeneral ?? 0).toLocaleString('es-PE')}
          </div>
          <span className="t-caption" style={{ color: 'var(--text-secondary)' }}>
            {loading ? 'Calculando sitios...' : `Distribuidos en ${datos?.totalSitiosConDescartes ?? 0} sitios`}
          </span>
        </div>

        <div className="reporte-card" style={{ padding: '1.25rem' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <span className="t-meta" style={{ color: 'var(--text-secondary)' }}>Amazonas Original</span>
            <span className="t-badge" style={{ background: '#e0f2fe', color: '#0369a1' }}>Pestaña 2 · Tabla</span>
          </div>
          <div className="t-metric-kpi" style={{ color: '#003060', margin: '0.4rem 0', ...tabularStyle }}>
            {loading ? '—' : (datos?.totalOriginal ?? 0).toLocaleString('es-PE')}
          </div>
          <span className="t-caption" style={{ color: 'var(--text-secondary)' }}>
            {loading ? '—' : `${datos?.sitiosOriginalCount ?? 0} sitios con descartes (AM)`}
          </span>
        </div>

        <div className="reporte-card" style={{ padding: '1.25rem' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <span className="t-meta" style={{ color: 'var(--text-secondary)' }}>Amazonas Ampliación</span>
            <span className="t-badge" style={{ background: '#fef3c7', color: '#92400e' }}>Pestaña 3 · Tabla</span>
          </div>
          <div className="t-metric-kpi" style={{ color: '#003060', margin: '0.4rem 0', ...tabularStyle }}>
            {loading ? '—' : (datos?.totalAmpliacion ?? 0).toLocaleString('es-PE')}
          </div>
          <span className="t-caption" style={{ color: 'var(--text-secondary)' }}>
            {loading ? '—' : `${datos?.sitiosAmpliacionCount ?? 0} sitios con descartes (AMEX)`}
          </span>
        </div>

        <div className="reporte-card" style={{ padding: '1.25rem' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <span className="t-meta" style={{ color: 'var(--text-secondary)' }}>Formato del Archivo</span>
            <span className="t-badge" style={{ background: '#dcfce7', color: '#15803d' }}>● Listo</span>
          </div>
          <div className="t-name" style={{ color: '#003060', margin: '0.4rem 0', fontWeight: 'var(--fw-bold)' }}>
            Tablas Azules + Fórmulas
          </div>
          <span className="t-caption" style={{ color: 'var(--text-secondary)' }}>
            COUNTIF / COUNTIFS / SUM dinámicos
          </span>
        </div>
      </div>

      {/* Contenedor Principal de Vista Previa de las 3 Pestañas */}
      <div className="reporte-card" style={{ padding: '1.5rem', display: 'flex', flexDirection: 'column', gap: '1.15rem' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '0.85rem' }}>
          {/* Selector de las 3 pestañas del Excel */}
          <div style={{ display: 'flex', gap: '0.5rem', flexWrap: 'wrap' }}>
            <button
              type="button"
              onClick={() => setTabActiva('CONTEO')}
              className="t-meta"
              style={{
                padding: '0.5rem 1rem',
                borderRadius: '8px',
                border: tabActiva === 'CONTEO' ? '1px solid #003060' : '1px solid var(--border)',
                background: tabActiva === 'CONTEO' ? '#003060' : '#ffffff',
                color: tabActiva === 'CONTEO' ? '#ffffff' : '#003060',
                fontWeight: 'var(--fw-semibold)',
                cursor: 'pointer'
              }}
            >
              1. Conteo General
            </button>
            <button
              type="button"
              onClick={() => setTabActiva('ORIGINAL')}
              className="t-meta"
              style={{
                padding: '0.5rem 1rem',
                borderRadius: '8px',
                border: tabActiva === 'ORIGINAL' ? '1px solid #003060' : '1px solid var(--border)',
                background: tabActiva === 'ORIGINAL' ? '#003060' : '#ffffff',
                color: tabActiva === 'ORIGINAL' ? '#ffffff' : '#003060',
                fontWeight: 'var(--fw-semibold)',
                cursor: 'pointer',
                ...tabularStyle
              }}
            >
              2. Amazonas Original ({datos?.totalOriginal ?? 0})
            </button>
            <button
              type="button"
              onClick={() => setTabActiva('AMPLIACION')}
              className="t-meta"
              style={{
                padding: '0.5rem 1rem',
                borderRadius: '8px',
                border: tabActiva === 'AMPLIACION' ? '1px solid #003060' : '1px solid var(--border)',
                background: tabActiva === 'AMPLIACION' ? '#003060' : '#ffffff',
                color: tabActiva === 'AMPLIACION' ? '#ffffff' : '#003060',
                fontWeight: 'var(--fw-semibold)',
                cursor: 'pointer',
                ...tabularStyle
              }}
            >
              3. Amazonas Ampliacion ({datos?.totalAmpliacion ?? 0})
            </button>
          </div>

          {/* Buscador rápido */}
          <div style={{ minWidth: '280px', flex: '0 1 360px' }}>
            <input
              type="text"
              value={busqueda}
              onChange={(e) => setBusqueda(e.target.value)}
              placeholder="Filtrar por sitio, localidad, provincia, código o revisor..."
              className="t-body"
              style={{
                width: '100%',
                padding: '0.5rem 0.85rem',
                borderRadius: '8px',
                border: '1px solid var(--border)',
                outline: 'none'
              }}
            />
          </div>
        </div>

        {loading ? (
          <div style={{ padding: '2.5rem', textAlign: 'center' }}>
            <span className="t-body" style={{ color: 'var(--text-secondary)' }}>
              Consultando observaciones descartadas y catálogo territorial...
            </span>
          </div>
        ) : tabActiva === 'CONTEO' ? (
          <div style={{ display: 'flex', flexDirection: 'column', gap: '1.5rem' }}>
            {/* Grid superior: Resumen por Ámbito, Zona y Revisor */}
            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(320px, 1fr))', gap: '1.25rem' }}>
              {/* Tabla Por Zona */}
              <div style={{ border: '1px solid var(--border)', borderRadius: '10px', overflow: 'hidden' }}>
                <div style={{ background: '#003060', color: '#ffffff', padding: '0.6rem 0.9rem' }}>
                  <span className="t-meta" style={{ fontWeight: 'var(--fw-bold)', color: '#ffffff' }}>
                    Conteo por Zona (Fórmula COUNTIF)
                  </span>
                </div>
                <table style={{ width: '100%', borderCollapse: 'collapse' }}>
                  <thead>
                    <tr style={{ background: '#eff6ff', borderBottom: '1px solid #bfdbfe' }}>
                      <th className="t-caption" style={{ padding: '0.5rem 0.7rem', textAlign: 'left', color: '#003060' }}>ZONA</th>
                      <th className="t-caption" style={{ padding: '0.5rem 0.7rem', textAlign: 'right', color: '#003060' }}>ORIGINAL</th>
                      <th className="t-caption" style={{ padding: '0.5rem 0.7rem', textAlign: 'right', color: '#003060' }}>AMPLIACIÓN</th>
                      <th className="t-caption" style={{ padding: '0.5rem 0.7rem', textAlign: 'right', color: '#003060' }}>TOTAL</th>
                    </tr>
                  </thead>
                  <tbody>
                    {(datos?.resumenZonas || []).map((z, idx) => (
                      <tr key={z.zona} style={{ background: idx % 2 === 0 ? '#ffffff' : '#f8fafc', borderBottom: '1px solid var(--border)' }}>
                        <td className="t-meta" style={{ padding: '0.45rem 0.7rem', fontWeight: 'var(--fw-semibold)', color: '#003060' }}>{z.zona}</td>
                        <td className="t-meta" style={{ padding: '0.45rem 0.7rem', textAlign: 'right', ...tabularStyle }}>{z.original}</td>
                        <td className="t-meta" style={{ padding: '0.45rem 0.7rem', textAlign: 'right', ...tabularStyle }}>{z.ampliacion}</td>
                        <td className="t-meta" style={{ padding: '0.45rem 0.7rem', textAlign: 'right', fontWeight: 'var(--fw-bold)', color: '#003060', ...tabularStyle }}>{z.total}</td>
                      </tr>
                    ))}
                    <tr style={{ background: '#dbeafe' }}>
                      <td className="t-meta" style={{ padding: '0.5rem 0.7rem', fontWeight: 'var(--fw-bold)', color: '#003060' }}>TOTAL</td>
                      <td className="t-meta" style={{ padding: '0.5rem 0.7rem', textAlign: 'right', fontWeight: 'var(--fw-bold)', color: '#003060', ...tabularStyle }}>{datos?.totalOriginal ?? 0}</td>
                      <td className="t-meta" style={{ padding: '0.5rem 0.7rem', textAlign: 'right', fontWeight: 'var(--fw-bold)', color: '#003060', ...tabularStyle }}>{datos?.totalAmpliacion ?? 0}</td>
                      <td className="t-meta" style={{ padding: '0.5rem 0.7rem', textAlign: 'right', fontWeight: 'var(--fw-bold)', color: '#003060', ...tabularStyle }}>{datos?.totalGeneral ?? 0}</td>
                    </tr>
                  </tbody>
                </table>
              </div>

              {/* Tabla Por Revisor */}
              <div style={{ border: '1px solid var(--border)', borderRadius: '10px', overflow: 'hidden' }}>
                <div style={{ background: '#003060', color: '#ffffff', padding: '0.6rem 0.9rem' }}>
                  <span className="t-meta" style={{ fontWeight: 'var(--fw-bold)', color: '#ffffff' }}>
                    Conteo por Revisor (Fórmula COUNTIF)
                  </span>
                </div>
                <table style={{ width: '100%', borderCollapse: 'collapse' }}>
                  <thead>
                    <tr style={{ background: '#eff6ff', borderBottom: '1px solid #bfdbfe' }}>
                      <th className="t-caption" style={{ padding: '0.5rem 0.7rem', textAlign: 'left', color: '#003060' }}>REVISOR</th>
                      <th className="t-caption" style={{ padding: '0.5rem 0.7rem', textAlign: 'right', color: '#003060' }}>ORIGINAL</th>
                      <th className="t-caption" style={{ padding: '0.5rem 0.7rem', textAlign: 'right', color: '#003060' }}>AMPLIACIÓN</th>
                      <th className="t-caption" style={{ padding: '0.5rem 0.7rem', textAlign: 'right', color: '#003060' }}>TOTAL</th>
                    </tr>
                  </thead>
                  <tbody>
                    {(datos?.resumenRevisores || []).map((r, idx) => (
                      <tr key={r.revisor} style={{ background: idx % 2 === 0 ? '#ffffff' : '#f8fafc', borderBottom: '1px solid var(--border)' }}>
                        <td className="t-meta" style={{ padding: '0.45rem 0.7rem', fontWeight: 'var(--fw-semibold)' }}>{r.revisor}</td>
                        <td className="t-meta" style={{ padding: '0.45rem 0.7rem', textAlign: 'right', ...tabularStyle }}>{r.original}</td>
                        <td className="t-meta" style={{ padding: '0.45rem 0.7rem', textAlign: 'right', ...tabularStyle }}>{r.ampliacion}</td>
                        <td className="t-meta" style={{ padding: '0.45rem 0.7rem', textAlign: 'right', fontWeight: 'var(--fw-bold)', color: '#003060', ...tabularStyle }}>{r.total}</td>
                      </tr>
                    ))}
                    <tr style={{ background: '#dbeafe' }}>
                      <td className="t-meta" style={{ padding: '0.5rem 0.7rem', fontWeight: 'var(--fw-bold)', color: '#003060' }}>TOTAL</td>
                      <td className="t-meta" style={{ padding: '0.5rem 0.7rem', textAlign: 'right', fontWeight: 'var(--fw-bold)', color: '#003060', ...tabularStyle }}>{datos?.totalOriginal ?? 0}</td>
                      <td className="t-meta" style={{ padding: '0.5rem 0.7rem', textAlign: 'right', fontWeight: 'var(--fw-bold)', color: '#003060', ...tabularStyle }}>{datos?.totalAmpliacion ?? 0}</td>
                      <td className="t-meta" style={{ padding: '0.5rem 0.7rem', textAlign: 'right', fontWeight: 'var(--fw-bold)', color: '#003060', ...tabularStyle }}>{datos?.totalGeneral ?? 0}</td>
                    </tr>
                  </tbody>
                </table>
              </div>
            </div>

            {/* Tabla Consolidada por Sitio */}
            <div style={{ border: '1px solid var(--border)', borderRadius: '10px', overflow: 'hidden' }}>
              <div style={{ background: '#003060', color: '#ffffff', padding: '0.65rem 0.9rem', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <span className="t-meta" style={{ fontWeight: 'var(--fw-bold)', color: '#ffffff' }}>
                  Conteo Detallado por Sitio para Liquidación ({sitiosResumenFiltrados.length} sitios)
                </span>
                <span className="t-caption" style={{ color: '#dbeafe' }}>
                  Fórmula Excel: =COUNTIF(&apos;Amazonas ...&apos;!$B$2:$B$N, Sitio)
                </span>
              </div>
              <div style={{ maxHeight: '420px', overflowY: 'auto' }}>
                <table style={{ width: '100%', borderCollapse: 'collapse' }}>
                  <thead>
                    <tr style={{ background: '#eff6ff', borderBottom: '1px solid #bfdbfe', position: 'sticky', top: 0 }}>
                      <th className="t-caption" style={{ padding: '0.5rem 0.65rem', textAlign: 'center', color: '#003060' }}>#</th>
                      <th className="t-caption" style={{ padding: '0.5rem 0.65rem', textAlign: 'left', color: '#003060' }}>CÓDIGO DE SITIO</th>
                      <th className="t-caption" style={{ padding: '0.5rem 0.65rem', textAlign: 'left', color: '#003060' }}>PROVINCIA</th>
                      <th className="t-caption" style={{ padding: '0.5rem 0.65rem', textAlign: 'left', color: '#003060' }}>DISTRITO</th>
                      <th className="t-caption" style={{ padding: '0.5rem 0.65rem', textAlign: 'left', color: '#003060' }}>LOCALIDAD</th>
                      <th className="t-caption" style={{ padding: '0.5rem 0.65rem', textAlign: 'center', color: '#003060' }}>ZONA</th>
                      <th className="t-caption" style={{ padding: '0.5rem 0.65rem', textAlign: 'center', color: '#003060' }}>ÁMBITO</th>
                      <th className="t-caption" style={{ padding: '0.5rem 0.65rem', textAlign: 'right', color: '#003060' }}>CANT. DESCARTES</th>
                    </tr>
                  </thead>
                  <tbody>
                    {sitiosResumenFiltrados.map((s, idx) => (
                      <tr key={`${s.ambito}-${s.id_sitio}`} style={{ background: idx % 2 === 0 ? '#ffffff' : '#f8fafc', borderBottom: '1px solid var(--border)' }}>
                        <td className="t-caption" style={{ padding: '0.45rem 0.65rem', textAlign: 'center', ...tabularStyle }}>{idx + 1}</td>
                        <td className="t-meta" style={{ padding: '0.45rem 0.65rem', fontWeight: 'var(--fw-bold)', color: '#003060', ...tabularStyle }}>{s.id_sitio}</td>
                        <td className="t-caption" style={{ padding: '0.45rem 0.65rem' }}>{s.provincia}</td>
                        <td className="t-caption" style={{ padding: '0.45rem 0.65rem' }}>{s.distrito}</td>
                        <td className="t-caption" style={{ padding: '0.45rem 0.65rem' }}>{s.localidad}</td>
                        <td className="t-caption" style={{ padding: '0.45rem 0.65rem', textAlign: 'center' }}>{s.zona}</td>
                        <td className="t-caption" style={{ padding: '0.45rem 0.65rem', textAlign: 'center' }}>{s.ambito}</td>
                        <td className="t-meta" style={{ padding: '0.45rem 0.65rem', textAlign: 'right', fontWeight: 'var(--fw-bold)', color: '#003060', ...tabularStyle }}>{s.cantidad}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          </div>
        ) : (
          /* Vista Previa de Pestaña 2 (Amazonas Original) o Pestaña 3 (Amazonas Ampliacion) */
          <div>
            <div style={{ border: '1px solid #bfdbfe', borderRadius: '10px', overflow: 'hidden' }}>
              <div style={{ maxHeight: '520px', overflowY: 'auto', overflowX: 'auto' }}>
                <table style={{ width: '100%', borderCollapse: 'collapse', minWidth: '960px' }}>
                  <thead>
                    <tr style={{ background: '#003060', color: '#ffffff', position: 'sticky', top: 0, zIndex: 1 }}>
                      <th className="t-caption" style={{ padding: '0.6rem 0.65rem', textAlign: 'center', color: '#ffffff' }}>#</th>
                      <th className="t-caption" style={{ padding: '0.6rem 0.65rem', textAlign: 'center', color: '#ffffff' }}>CÓDIGO DE SITIO</th>
                      <th className="t-caption" style={{ padding: '0.6rem 0.65rem', textAlign: 'left', color: '#ffffff' }}>PROVINCIA</th>
                      <th className="t-caption" style={{ padding: '0.6rem 0.65rem', textAlign: 'left', color: '#ffffff' }}>DISTRITO</th>
                      <th className="t-caption" style={{ padding: '0.6rem 0.65rem', textAlign: 'left', color: '#ffffff' }}>LOCALIDAD</th>
                      <th className="t-caption" style={{ padding: '0.6rem 0.65rem', textAlign: 'center', color: '#ffffff' }}>ZONA</th>
                      <th className="t-caption" style={{ padding: '0.6rem 0.65rem', textAlign: 'center', color: '#ffffff' }}>CÓDIGO DE OBSERVACIÓN</th>
                      <th className="t-caption" style={{ padding: '0.6rem 0.65rem', textAlign: 'center', color: '#ffffff' }}>ESTADO COVEPA</th>
                      <th className="t-caption" style={{ padding: '0.6rem 0.65rem', textAlign: 'left', color: '#ffffff' }}>REVISOR</th>
                      <th className="t-caption" style={{ padding: '0.6rem 0.65rem', textAlign: 'center', color: '#ffffff' }}>FECHA DE SUBSANACIÓN</th>
                    </tr>
                  </thead>
                  <tbody>
                    {listaDetalleFiltrada.length === 0 ? (
                      <tr>
                        <td colSpan={10} className="t-body" style={{ padding: '2rem', textAlign: 'center', color: 'var(--text-secondary)' }}>
                          No se encontraron registros con el criterio buscado.
                        </td>
                      </tr>
                    ) : (
                      listaDetalleFiltrada.slice(0, 300).map((item, idx) => (
                        <tr
                          key={item.id_obs || idx}
                          style={{
                            background: idx % 2 === 0 ? '#ffffff' : '#eff6ff',
                            borderBottom: '1px solid #dbeafe'
                          }}
                        >
                          <td className="t-caption" style={{ padding: '0.45rem 0.65rem', textAlign: 'center', ...tabularStyle }}>{item.numero}</td>
                          <td className="t-meta" style={{ padding: '0.45rem 0.65rem', textAlign: 'center', fontWeight: 'var(--fw-bold)', color: '#003060', ...tabularStyle }}>{item.id_sitio}</td>
                          <td className="t-caption" style={{ padding: '0.45rem 0.65rem' }}>{item.provincia}</td>
                          <td className="t-caption" style={{ padding: '0.45rem 0.65rem' }}>{item.distrito}</td>
                          <td className="t-caption" style={{ padding: '0.45rem 0.65rem' }}>{item.localidad}</td>
                          <td className="t-caption" style={{ padding: '0.45rem 0.65rem', textAlign: 'center' }}>{item.zona}</td>
                          <td className="t-meta" style={{ padding: '0.45rem 0.65rem', textAlign: 'center', fontWeight: 'var(--fw-semibold)', color: '#003060', ...tabularStyle }}>{item.id_obs}</td>
                          <td className="t-caption" style={{ padding: '0.45rem 0.65rem', textAlign: 'center' }}>
                            <span
                              className="t-badge"
                              style={{
                                padding: '0.15rem 0.5rem',
                                borderRadius: '6px',
                                background: '#dbeafe',
                                color: '#003060'
                              }}
                            >
                              {item.estado_covepa}
                            </span>
                          </td>
                          <td className="t-caption" style={{ padding: '0.45rem 0.65rem' }}>{item.revisor}</td>
                          <td className="t-caption" style={{ padding: '0.45rem 0.65rem', textAlign: 'center', ...tabularStyle }}>{item.fecha_subsanacion}</td>
                        </tr>
                      ))
                    )}
                  </tbody>
                </table>
              </div>
            </div>
            <div style={{ marginTop: '0.5rem', display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '0.5rem' }}>
              <span className="t-caption" style={{ color: 'var(--text-secondary)' }}>
                El archivo Excel exporta el 100% de las filas como Tabla nativa azul con autofiltros activados.
              </span>
              <span className="t-caption" style={{ color: 'var(--text-secondary)', ...tabularStyle }}>
                Mostrando {Math.min(listaDetalleFiltrada.length, 300)} de {listaDetalleFiltrada.length} registros en {tabActiva === 'AMPLIACION' ? 'Amazonas Ampliacion' : 'Amazonas Original'}
              </span>
            </div>
          </div>
        )}
      </div>
    </>
  )
}
