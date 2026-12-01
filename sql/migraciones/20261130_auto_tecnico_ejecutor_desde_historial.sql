-- =========================================================================================
-- MIGRACIÓN SQL: AUTO-COMPLETADO DE tecnico_ejecutor DESDE historial_estados_observaciones
--                Y PROTECCIÓN CONTRA SOBRESCRITURA CON CADENA VACÍA ''
-- Archivo: sql/migraciones/20261130_auto_tecnico_ejecutor_desde_historial.sql
-- Motivo:
--   1. Si un APK antiguo o Administrador envía PATCH con tecnico_ejecutor = '' (vacío),
--      evitar que borre un UUID válido que ya estaba guardado en public.observaciones.
--   2. Cada vez que App Fotos inserta en public.historial_estados_observaciones un evento
--      de 'Solicitando Revisión' o 'Documentación' (origen = 'app_fotos') con usuario_nombre,
--      resolver automáticamente su id_personal oficial y actualizar observaciones.tecnico_ejecutor.
-- =========================================================================================

-- 1. Helper: resuelve nombre de técnico de campo -> UUID oficial id_personal
CREATE OR REPLACE FUNCTION public.resolver_id_personal_desde_nombre(p_nombre TEXT)
RETURNS TEXT
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
  v_norm TEXT;
BEGIN
  IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
    RETURN NULL;
  END IF;

  -- Si ya es un UUID válido
  IF TRIM(p_nombre) ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN
    RETURN LOWER(TRIM(p_nombre));
  END IF;

  v_norm := UPPER(TRIM(p_nombre));

  -- Ignorar cuentas genéricas / auditores / oficina
  IF v_norm LIKE '%ADMINISTRADOR%' OR v_norm LIKE '%APP FOTOS%' OR v_norm LIKE '%SISTEMA%'
     OR v_norm LIKE '%GILAT%' OR v_norm LIKE '%CESAR ARIAS%' OR v_norm LIKE '%FLOR DURAN%'
     OR v_norm LIKE '%AMILCAR%' OR v_norm LIKE '%KARIN CEPEDA%' OR v_norm LIKE '%HELIO CAMAC%'
     OR v_norm LIKE '%THALIA URQUIZO%' THEN
    RETURN NULL;
  END IF;

  IF v_norm LIKE '%JHONATAN%' AND v_norm LIKE '%FLORES%' THEN RETURN '554a3a58-bf04-480a-8795-d85e055ee4c6'; END IF;
  IF v_norm LIKE '%CHAMBA%' THEN RETURN '4f9d2cc7-3a88-42f9-b9ac-e97eec0277fe'; END IF;
  IF v_norm LIKE '%JUAN%' AND v_norm LIKE '%CASTRO%' THEN RETURN '84444118-163f-4568-8040-e60e1824fd73'; END IF;
  IF v_norm LIKE '%WILLY%' AND (v_norm LIKE '%FERN%' OR v_norm LIKE '%AQUINO%') THEN RETURN '61d6e0fc-81ae-4e84-9841-1436795d27fd'; END IF;
  IF v_norm LIKE '%ALFONSO%' AND v_norm LIKE '%CURI%' THEN RETURN '4b56f618-981f-4f2a-a901-4a4de4543899'; END IF;
  IF v_norm LIKE '%WILLIAM%' AND v_norm LIKE '%AVILA%' THEN RETURN '19ff0cdf-7afc-4e50-94b2-f1a9998de148'; END IF;
  IF v_norm LIKE '%HUGO%' AND v_norm LIKE '%ESPINOZA%' THEN RETURN '98a85d5b-9514-43f6-ae29-6a8c2ef6d06c'; END IF;
  IF v_norm LIKE '%DANIEL%' AND v_norm LIKE '%JAVIER%' THEN RETURN '05db4c32-3c7a-42e4-a0aa-8ac33dd5c75f'; END IF;
  IF (v_norm LIKE '%DENIS%' OR v_norm LIKE '%DENNIS%') AND v_norm LIKE '%TORRES%' THEN RETURN '243a62bf-1424-4aad-ac99-4ceae9db421c'; END IF;
  IF v_norm LIKE '%ROGER%' AND v_norm LIKE '%VALDIVIA%' THEN RETURN 'dbaa3159-e4fc-4e85-8295-8bdff568ab1e'; END IF;
  IF v_norm LIKE '%PERCY%' AND v_norm LIKE '%ROJAS%' THEN RETURN 'aab1e7bf-6ed7-4d23-8871-b86b7eb3095a'; END IF;
  IF v_norm LIKE '%GABRIEL%' AND v_norm LIKE '%FARRO%' THEN RETURN '58bf102a-514f-4829-806b-1037856cadb1'; END IF;
  IF v_norm LIKE '%CRISTIAN%' AND v_norm LIKE '%ISLA%' THEN RETURN 'eebf3b9e-4923-47ce-9eee-8e9af86c9fea'; END IF;
  IF v_norm LIKE '%JHON%' AND v_norm LIKE '%HERRERA%' THEN RETURN '45cc3a1b-75f9-447f-af68-efec878d0abf'; END IF;
  IF v_norm LIKE '%MILTON%' AND v_norm LIKE '%ALAMO%' THEN RETURN 'f3b135e9-0446-4f88-8bbd-bdae257c1f15'; END IF;
  IF v_norm LIKE '%ROLAN%' AND v_norm LIKE '%ROJAS%' THEN RETURN 'a4295a11-646e-44ca-a855-abeac12cfaaa'; END IF;
  IF v_norm LIKE '%ELIO%' AND v_norm LIKE '%CHAVEZ%' THEN RETURN '0469c1c5-8900-462e-9712-2ca4c0a0ad0b'; END IF;
  IF v_norm LIKE '%JHONATAN%' AND v_norm LIKE '%RIOS%' THEN RETURN 'ef2433d5-67e5-4c81-80a6-ae0c808e3224'; END IF;
  IF v_norm LIKE '%RONAL%' AND v_norm LIKE '%NINAMAQUE%' THEN RETURN '06aef94f-cf84-438f-b6c5-f60658e70ba3'; END IF;
  IF v_norm LIKE '%CIRO%' AND v_norm LIKE '%FERN%' THEN RETURN '9ba60440-e8bf-45a4-b936-b4adb6b67632'; END IF;
  IF v_norm LIKE '%ANDRE%' AND v_norm LIKE '%RODRIGUEZ%' THEN RETURN '2ff9cada-c9da-442e-bbfd-d6a2d148b7ff'; END IF;

  RETURN NULL;
END;
$$;

-- 2. Trigger en public.observaciones: nunca permitir que '' borre un tecnico_ejecutor válido previo
CREATE OR REPLACE FUNCTION public.trg_proteger_tecnico_ejecutor()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  IF NEW.estado_covepa <> 'Descartado'
     AND (NEW.tecnico_ejecutor IS NULL OR TRIM(NEW.tecnico_ejecutor) = '')
     AND OLD.tecnico_ejecutor IS NOT NULL
     AND TRIM(OLD.tecnico_ejecutor) <> '' THEN
    NEW.tecnico_ejecutor := OLD.tecnico_ejecutor;
  ELSIF NEW.tecnico_ejecutor IS NOT NULL AND TRIM(NEW.tecnico_ejecutor) = '' THEN
    NEW.tecnico_ejecutor := NULL;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_proteger_tecnico_ejecutor_obs ON public.observaciones;
CREATE TRIGGER trg_proteger_tecnico_ejecutor_obs
BEFORE UPDATE ON public.observaciones
FOR EACH ROW
EXECUTE FUNCTION public.trg_proteger_tecnico_ejecutor();

-- 3. Trigger en public.historial_estados_observaciones: al llegar usuario_nombre desde campo, completar tecnico_ejecutor
CREATE OR REPLACE FUNCTION public.trg_auto_tecnico_ejecutor_desde_historial()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_id_personal TEXT;
BEGIN
  IF NEW.id_obs IS NULL THEN
    RETURN NEW;
  END IF;

  IF NEW.estado_nuevo IN ('Solicitando Revisión', 'Solicitando Revision', 'Documentación', 'Documentacion')
     OR NEW.origen = 'app_fotos' THEN
    v_id_personal := public.resolver_id_personal_desde_nombre(NEW.usuario_nombre);
    IF v_id_personal IS NOT NULL THEN
      IF NEW.id_sitio IS NOT NULL AND TRIM(NEW.id_sitio) <> '' THEN
        UPDATE public.observaciones
        SET tecnico_ejecutor = v_id_personal
        WHERE id_obs = NEW.id_obs
          AND id_sitio = NEW.id_sitio
          AND (
            NEW.estado_nuevo IN ('Solicitando Revisión', 'Solicitando Revision')
            OR tecnico_ejecutor IS NULL
            OR TRIM(tecnico_ejecutor) = ''
          );
      ELSE
        UPDATE public.observaciones
        SET tecnico_ejecutor = v_id_personal
        WHERE id_obs = NEW.id_obs
          AND (
            NEW.estado_nuevo IN ('Solicitando Revisión', 'Solicitando Revision')
            OR tecnico_ejecutor IS NULL
            OR TRIM(tecnico_ejecutor) = ''
          );
      END IF;
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_auto_tecnico_ejecutor_historial ON public.historial_estados_observaciones;
CREATE TRIGGER trg_auto_tecnico_ejecutor_historial
AFTER INSERT ON public.historial_estados_observaciones
FOR EACH ROW
EXECUTE FUNCTION public.trg_auto_tecnico_ejecutor_desde_historial();

NOTIFY pgrst, 'reload schema';
