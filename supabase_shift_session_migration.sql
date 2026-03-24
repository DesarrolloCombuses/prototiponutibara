-- Migracion de seguridad para turnos de gestor
-- Ejecutar en Supabase SQL Editor

-- 1) Crear manager_profile_id con el mismo tipo de manager_profiles.id (si no existe)
DO $$
DECLARE
    v_profile_id_type text;
BEGIN
    SELECT format_type(a.atttypid, a.atttypmod)
    INTO v_profile_id_type
    FROM pg_attribute a
    JOIN pg_class c ON c.oid = a.attrelid
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public'
      AND c.relname = 'manager_profiles'
      AND a.attname = 'id'
      AND a.attnum > 0
      AND NOT a.attisdropped
    LIMIT 1;

    IF v_profile_id_type IS NULL THEN
        RAISE EXCEPTION 'No se encontro public.manager_profiles.id';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'manager_shifts'
          AND column_name = 'manager_profile_id'
    ) THEN
        EXECUTE format('ALTER TABLE public.manager_shifts ADD COLUMN manager_profile_id %s', v_profile_id_type);
    END IF;
END $$;

-- 2) Agregar session_token (si no existe)
ALTER TABLE public.manager_shifts
ADD COLUMN IF NOT EXISTS session_token text;

-- 3) Backfill de manager_profile_id para historicos (mejor esfuerzo por nombre)
UPDATE public.manager_shifts ms
SET manager_profile_id = (
    SELECT mp.id
    FROM public.manager_profiles mp
    WHERE mp.user_id = ms.user_id
      AND lower(trim(mp.full_name)) = lower(trim(ms.manager_name))
    ORDER BY mp.updated_at DESC NULLS LAST, mp.id DESC
    LIMIT 1
)
WHERE ms.manager_profile_id IS NULL
  AND EXISTS (
      SELECT 1
      FROM public.manager_profiles mp
      WHERE mp.user_id = ms.user_id
        AND lower(trim(mp.full_name)) = lower(trim(ms.manager_name))
  );

-- 4) Asegurar token en turnos activos existentes
UPDATE public.manager_shifts
SET session_token = md5(random()::text || clock_timestamp()::text || coalesce(id::text, ''))
WHERE end_time IS NULL
  AND session_token IS NULL;

-- 5) Constraint para exigir token cuando turno esta activo
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'manager_shifts_active_session_token_chk'
    ) THEN
        ALTER TABLE public.manager_shifts
        ADD CONSTRAINT manager_shifts_active_session_token_chk
        CHECK (end_time IS NOT NULL OR session_token IS NOT NULL);
    END IF;
END $$;

-- 6) Llave foranea (si no existe)
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'manager_shifts_manager_profile_fk'
    ) THEN
        ALTER TABLE public.manager_shifts
        ADD CONSTRAINT manager_shifts_manager_profile_fk
        FOREIGN KEY (manager_profile_id)
        REFERENCES public.manager_profiles(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT;
    END IF;
END $$;

-- 7) Indices recomendados
CREATE INDEX IF NOT EXISTS idx_manager_shifts_user_active
ON public.manager_shifts (user_id, end_time, start_time DESC);

CREATE INDEX IF NOT EXISTS idx_manager_shifts_profile
ON public.manager_shifts (manager_profile_id, start_time DESC);
