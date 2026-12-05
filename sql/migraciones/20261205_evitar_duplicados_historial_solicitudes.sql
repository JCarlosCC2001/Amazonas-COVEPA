-- =========================================================================================
-- MIGRACIÓN SQL: FUSIÓN Y BLOQUEO DE DUPLICADOS EN historial_estados_observaciones
-- Archivo: sql/migraciones/20261205_evitar_duplicados_historial_solicitudes.sql
--
-- Diagnóstico de Causa Raíz en Base de Datos:
--   Cuando el aplicativo de campo (App Fotos) solicita revisión de una observación:
--   1. Primero ejecuta `UPDATE public.observaciones SET estado_covepa = 'Solicitando Revisión'`.
--      Eso dispara el trigger `trg_observaciones_solicitud_revision`, el cual inserta una fila #1
--      en `historial_estados_observaciones` con `usuario_nombre = 'Técnico de Campo (App Fotos)'`
--      (o con el UUID crudo de `OLD.tecnico_ejecutor`) y el comentario sintético
--      `'Solicitud de revisión técnica enviada desde campo'`.
--   2. Segundos después (3 a 10 s), App Fotos ejecuta directamente un `INSERT` en
--      `public.historial_estados_observaciones` (fila #2) con el nombre real del técnico
--      (ej. `'Daniel Javier Antonio'`) y `estado_anterior = NULL`.
--
-- Solución Estructural en PostgreSQL:
--   1. Helper `public.resolver_nombre_desde_id_personal(p_val)` para nunca guardar UUIDs crudos
--      en `usuario_nombre`.
--   2. Trigger `BEFORE INSERT` en `public.historial_estados_observaciones`: si el último evento
--      de esa misma observación (`id_obs`) en los últimos 15 minutos ya es el mismo `estado_nuevo`
--      (`Solicitando Revisión` sin transición intermedia), actualiza la fila existente con el
--      nombre real del técnico, preserva `estado_anterior`, actualiza `observaciones.tecnico_ejecutor`
--      y cancela el `INSERT` duplicado (`RETURN NULL`).
--   3. Limpieza retroactiva de las filas duplicadas existentes en `historial_estados_observaciones`.
-- =========================================================================================

-- 1. Helper: traduce UUID de personal -> Nombre legible (si recibe nombre, lo devuelve intacto)
CREATE OR REPLACE FUNCTION public.resolver_nombre_desde_id_personal(p_valor TEXT)
RETURNS TEXT
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
  v_clean TEXT;
BEGIN
  IF p_valor IS NULL OR TRIM(p_valor) = '' THEN
    RETURN NULL;
  END IF;
  v_clean := LOWER(TRIM(p_valor));

  CASE v_clean
    WHEN '554a3a58-bf04-480a-8795-d85e055ee4c6' THEN RETURN 'Jhonatan Flores';
    WHEN '4f9d2cc7-3a88-42f9-b9ac-e97eec0277fe' THEN RETURN 'Marco Chamba';
    WHEN '84444118-163f-4568-8040-e60e1824fd73' THEN RETURN 'Juan Castro';
    WHEN '61d6e0fc-81ae-4e84-9841-1436795d27fd' THEN RETURN 'Willy Fernández';
    WHEN '4b56f618-981f-4f2a-a901-4a4de4543899' THEN RETURN 'Alfonso Curi';
    WHEN '19ff0cdf-7afc-4e50-94b2-f1a9998de148' THEN RETURN 'William Avila';
    WHEN '98a85d5b-9514-43f6-ae29-6a8c2ef6d06c' THEN RETURN 'Hugo Espinoza';
    WHEN '05db4c32-3c7a-42e4-a0aa-8ac33dd5c75f' THEN RETURN 'Daniel Javier';
    WHEN '243a62bf-1424-4aad-ac99-4ceae9db421c' THEN RETURN 'Denis Torres';
    WHEN 'dbaa3159-e4fc-4e85-8295-8bdff568ab1e' THEN RETURN 'Roger Valdivia';
    WHEN 'aab1e7bf-6ed7-4d23-8871-b86b7eb3095a' THEN RETURN 'Percy Rojas';
    WHEN '58bf102a-514f-4829-806b-1037856cadb1' THEN RETURN 'Gabriel Farro';
    WHEN 'eebf3b9e-4923-47ce-9eee-8e9af86c9fea' THEN RETURN 'Cristian Isla';
    WHEN '8359c281-33ce-423e-9823-0e9e09663889' THEN RETURN 'Carlos Condor';
    WHEN '45cc3a1b-75f9-447f-af68-efec878d0abf' THEN RETURN 'Jhon Miler Herrera';
    WHEN 'f3b135e9-0446-4f88-8bbd-bdae257c1f15' THEN RETURN 'Milton Alamo';
    WHEN 'a4295a11-646e-44ca-a855-abeac12cfaaa' THEN RETURN 'Rolan Rojas';
    WHEN '0469c1c5-8900-462e-9712-2ca4c0a0ad0b' THEN RETURN 'Elio Chavez';
    WHEN 'ef2433d5-67e5-4c81-80a6-ae0c808e3224' THEN RETURN 'Jhonatan Rios';
    WHEN '06aef94f-cf84-438f-b6c5-f60658e70ba3' THEN RETURN 'Ronal Ninamaque';
    WHEN '9ba60440-e8bf-45a4-b936-b4adb6b67632' THEN RETURN 'Ciro Fernandez';
    WHEN '2ff9cada-c9da-442e-bbfd-d6a2d148b7ff' THEN RETURN 'Andre Rodriguez';
    WHEN '1878517b-e5b6-4d29-8748-59c183b3c5a7' THEN RETURN 'Higinio Ventocilla';
    WHEN 'ba901617-8c7b-4894-b5db-401c41582c02' THEN RETURN 'Jhonatan Vilcas';
    WHEN '2280822c-7fd6-4e2f-89a0-ff01ba4c296a' THEN RETURN 'Kevin Quispe';
    WHEN 'bd4cb573-d087-45ed-b0db-274333718a24' THEN RETURN 'Manuel Ventocilla';
    WHEN '6a7e0e18-b6b2-4120-8ee7-e355717c76b1' THEN RETURN 'Pedro Yurivilca';
    ELSE
      IF v_clean ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN
        RETURN 'Técnico de Campo (App Fotos)';
      END IF;
      RETURN TRIM(p_valor);
  END CASE;
END;
$$;

-- 2. Actualizar trigger en public.observaciones para traducir UUIDs y ampliar ventana anti-duplicado
CREATE OR REPLACE FUNCTION public.trg_trazabilidad_solicitud_revision()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_tecnico_nombre TEXT;
  v_ultimo_estado TEXT;
  v_ultima_fecha TIMESTAMPTZ;
  v_cand_revisor TEXT;
BEGIN
  IF (NEW.estado_covepa IN ('Solicitando Revisión', 'Solicitando Revision')) AND
     (OLD.estado_covepa IS NULL OR OLD.estado_covepa NOT IN ('Solicitando Revisión', 'Solicitando Revision')) THEN

    v_cand_revisor := NULLIF(TRIM(NEW.revisor), '');
    IF v_cand_revisor IS NOT NULL AND (
      LOWER(v_cand_revisor) LIKE '%gilat%' OR
      LOWER(v_cand_revisor) IN (
        'amilcar hander', 'flor duran', 'helio camac', 'karin cepeda',
        'thalia urquizo', 'carlos condor', 'hans ventocilla', 'auditor gilat', 'revisor gilat'
      )
    ) THEN
      v_cand_revisor := NULL;
    END IF;

    v_tecnico_nombre := COALESCE(
      public.resolver_nombre_desde_id_personal(NULLIF(TRIM(NEW.tecnico_ejecutor), '')),
      public.resolver_nombre_desde_id_personal(NULLIF(TRIM(OLD.tecnico_ejecutor), '')),
      v_cand_revisor,
      'Técnico de Campo (App Fotos)'
    );

    SELECT estado_nuevo, created_at
      INTO v_ultimo_estado, v_ultima_fecha
      FROM public.historial_estados_observaciones
     WHERE id_obs = NEW.id_obs
     ORDER BY created_at DESC
     LIMIT 1;

    -- Solo insertar si el último evento de esta observación en los últimos 15 min no es ya Solicitando Revisión
    IF v_ultimo_estado IS NULL
       OR v_ultimo_estado NOT IN ('Solicitando Revisión', 'Solicitando Revision')
       OR v_ultima_fecha < (NOW() - INTERVAL '15 minutes') THEN
      INSERT INTO public.historial_estados_observaciones (
        id_obs,
        id_sitio,
        estado_anterior,
        estado_nuevo,
        usuario_nombre,
        comentario,
        origen,
        created_at
      ) VALUES (
        NEW.id_obs,
        NEW.id_sitio,
        COALESCE(OLD.estado_covepa, 'Pendiente'),
        'Solicitando Revisión',
        v_tecnico_nombre,
        NULL,
        'app_fotos',
        COALESCE(NEW.fecha_subsanacion, NOW())
      );
    END IF;

    IF NEW.revisor IS NOT NULL AND LOWER(NEW.revisor) NOT LIKE '%gilat%' AND LOWER(NEW.revisor) NOT IN (
      'revisor gilat', 'auditor gilat', 'carlos condor', 'hans ventocilla', 'gilat',
      'amilcar hander', 'flor duran', 'helio camac', 'karin cepeda', 'thalia urquizo'
    ) THEN
      NEW.revisor := NULL;
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

-- 3. Trigger BEFORE INSERT en public.historial_estados_observaciones:
--    Fusiona el INSERT de App Fotos (con nombre real) sobre la fila recién creada por el trigger
--    y bloquea reintentos duplicados de 'Solicitando Revisión' sin cambio de estado intermedio.
CREATE OR REPLACE FUNCTION public.trg_fusionar_duplicados_historial()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_prev RECORD;
  v_nuevo_es_generico BOOLEAN;
  v_prev_es_generico BOOLEAN;
  v_id_personal TEXT;
BEGIN
  IF NEW.id_obs IS NULL THEN
    RETURN NEW;
  END IF;

  -- Normalizar UUID en usuario_nombre si llegara un UUID crudo
  NEW.usuario_nombre := public.resolver_nombre_desde_id_personal(NEW.usuario_nombre);

  IF NEW.estado_nuevo IN ('Solicitando Revisión', 'Solicitando Revision') THEN
    NEW.estado_nuevo := 'Solicitando Revisión';
    IF NEW.comentario = 'Solicitud de revisión técnica enviada desde campo' THEN
      NEW.comentario := NULL;
    END IF;

    SELECT id, estado_anterior, estado_nuevo, usuario_nombre, comentario, created_at
      INTO v_prev
      FROM public.historial_estados_observaciones
     WHERE id_obs = NEW.id_obs
     ORDER BY created_at DESC
     LIMIT 1;

    IF v_prev.id IS NOT NULL
       AND v_prev.estado_nuevo IN ('Solicitando Revisión', 'Solicitando Revision')
       AND ABS(EXTRACT(EPOCH FROM (COALESCE(NEW.created_at, NOW()) - v_prev.created_at))) <= 900 THEN

      v_nuevo_es_generico := (
        NEW.usuario_nombre IS NULL OR TRIM(NEW.usuario_nombre) = '' OR
        LOWER(TRIM(NEW.usuario_nombre)) IN ('técnico de campo (app fotos)', 'tecnico de campo (app fotos)', 'técnico de campo', 'tecnico de campo', 'app fotos')
      );
      v_prev_es_generico := (
        v_prev.usuario_nombre IS NULL OR TRIM(v_prev.usuario_nombre) = '' OR
        LOWER(TRIM(v_prev.usuario_nombre)) IN ('técnico de campo (app fotos)', 'tecnico de campo (app fotos)', 'técnico de campo', 'tecnico de campo', 'app fotos')
      );

      UPDATE public.historial_estados_observaciones
         SET usuario_nombre = CASE
               WHEN NOT v_nuevo_es_generico THEN NEW.usuario_nombre
               ELSE v_prev.usuario_nombre
             END,
             estado_anterior = COALESCE(v_prev.estado_anterior, NEW.estado_anterior),
             comentario = COALESCE(
               NULLIF(NEW.comentario, 'Solicitud de revisión técnica enviada desde campo'),
               NULLIF(v_prev.comentario, 'Solicitud de revisión técnica enviada desde campo')
             )
       WHERE id = v_prev.id;

      -- Asegurar auto-asignación de tecnico_ejecutor en observaciones aunque el INSERT se fusione
      IF NOT v_nuevo_es_generico THEN
        v_id_personal := public.resolver_id_personal_desde_nombre(NEW.usuario_nombre);
        IF v_id_personal IS NOT NULL THEN
          UPDATE public.observaciones
             SET tecnico_ejecutor = v_id_personal
           WHERE id_obs = NEW.id_obs
             AND (NEW.id_sitio IS NULL OR id_sitio = NEW.id_sitio);
        END IF;
      END IF;

      RETURN NULL; -- Cancelar inserción de fila duplicada
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_00_fusionar_duplicados_historial ON public.historial_estados_observaciones;
CREATE TRIGGER trg_00_fusionar_duplicados_historial
BEFORE INSERT ON public.historial_estados_observaciones
FOR EACH ROW
EXECUTE FUNCTION public.trg_fusionar_duplicados_historial();

-- 4. Limpieza retroactiva: transferir estado_anterior a la fila con técnico real y purgar duplicados consecutivos de Solicitando Revisión (<= 15 min)
WITH ordenados AS (
  SELECT
    id,
    id_obs,
    estado_anterior,
    estado_nuevo,
    usuario_nombre,
    created_at,
    LAG(id) OVER (PARTITION BY id_obs ORDER BY created_at ASC) AS prev_id,
    LAG(estado_nuevo) OVER (PARTITION BY id_obs ORDER BY created_at ASC) AS prev_estado,
    LAG(estado_anterior) OVER (PARTITION BY id_obs ORDER BY created_at ASC) AS prev_estado_ant,
    LAG(created_at) OVER (PARTITION BY id_obs ORDER BY created_at ASC) AS prev_created_at
  FROM public.historial_estados_observaciones
),
transferir_ant AS (
  UPDATE public.historial_estados_observaciones h
     SET estado_anterior = o.prev_estado_ant
    FROM ordenados o
   WHERE h.id = o.id
     AND h.estado_anterior IS NULL
     AND o.prev_estado_ant IS NOT NULL
     AND h.estado_nuevo IN ('Solicitando Revisión', 'Solicitando Revision')
     AND o.prev_estado IN ('Solicitando Revisión', 'Solicitando Revision')
     AND EXTRACT(EPOCH FROM (o.created_at - o.prev_created_at)) <= 900
  RETURNING h.id
)
DELETE FROM public.historial_estados_observaciones d
 WHERE d.estado_nuevo IN ('Solicitando Revisión', 'Solicitando Revision')
   AND EXISTS (
     SELECT 1
       FROM public.historial_estados_observaciones r
      WHERE r.id_obs = d.id_obs
        AND r.id <> d.id
        AND r.estado_nuevo IN ('Solicitando Revisión', 'Solicitando Revision')
        AND ABS(EXTRACT(EPOCH FROM (r.created_at - d.created_at))) <= 900
        AND NOT EXISTS (
          SELECT 1
            FROM public.historial_estados_observaciones mid
           WHERE mid.id_obs = d.id_obs
             AND mid.estado_nuevo NOT IN ('Solicitando Revisión', 'Solicitando Revision')
             AND mid.created_at > LEAST(r.created_at, d.created_at)
             AND mid.created_at < GREATEST(r.created_at, d.created_at)
        )
        AND (
          -- Si d es genérico/UUID y r tiene nombre real, eliminar d
          (
            (d.usuario_nombre IS NULL OR LOWER(TRIM(d.usuario_nombre)) LIKE '%técnico de campo%' OR LOWER(TRIM(d.usuario_nombre)) LIKE '%tecnico de campo%' OR d.usuario_nombre ~* '^[0-9a-f]{8}-')
            AND NOT (r.usuario_nombre IS NULL OR LOWER(TRIM(r.usuario_nombre)) LIKE '%técnico de campo%' OR LOWER(TRIM(r.usuario_nombre)) LIKE '%tecnico de campo%' OR r.usuario_nombre ~* '^[0-9a-f]{8}-')
          )
          OR
          -- Si ambos tienen el mismo tipo de nombre, conservar el primero y eliminar el posterior
          (
            (
              (d.usuario_nombre IS NULL OR LOWER(TRIM(d.usuario_nombre)) LIKE '%técnico de campo%' OR LOWER(TRIM(d.usuario_nombre)) LIKE '%tecnico de campo%' OR d.usuario_nombre ~* '^[0-9a-f]{8}-')
              =
              (r.usuario_nombre IS NULL OR LOWER(TRIM(r.usuario_nombre)) LIKE '%técnico de campo%' OR LOWER(TRIM(r.usuario_nombre)) LIKE '%tecnico de campo%' OR r.usuario_nombre ~* '^[0-9a-f]{8}-')
            )
            AND d.created_at > r.created_at
          )
        )
   );

-- Traducir UUIDs históricos restantes en usuario_nombre a su nombre legible
UPDATE public.historial_estados_observaciones
   SET usuario_nombre = public.resolver_nombre_desde_id_personal(usuario_nombre)
 WHERE usuario_nombre ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$';

NOTIFY pgrst, 'reload schema';
