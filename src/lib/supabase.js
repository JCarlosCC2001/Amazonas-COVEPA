// Cliente Supabase — Base de datos PROPIA (lectura y escritura)
import { createClient } from '@supabase/supabase-js'

const getEnv = (key) => {
  if (typeof import.meta !== 'undefined' && import.meta.env && import.meta.env[key]) {
    return import.meta.env[key]
  }
  if (typeof process !== 'undefined' && process.env && process.env[key]) {
    return process.env[key]
  }
  return ''
}

const supabaseUrl = getEnv('VITE_SUPABASE_URL') || getEnv('SUPABASE_URL')
const supabaseAnonKey = getEnv('VITE_SUPABASE_ANON_KEY') || getEnv('SUPABASE_ANON_KEY') || getEnv('SUPABASE_SERVICE_ROLE_KEY')

if (!supabaseUrl || !supabaseAnonKey) {
  console.warn('⚠️ Supabase (proyecto propio): variables de entorno no configuradas.')
}

export const supabase = createClient(supabaseUrl || '', supabaseAnonKey || '', {
  auth: {
    autoRefreshToken: true,
    persistSession: true,
    detectSessionInUrl: true
  }
})

// Cliente Supabase — Base de Datos Aplicativo (Control Fotos)
// URL: https://byywikicdvmmmndhkooe.supabase.co
export const supabaseAplicativo = supabase

// Cliente Supabase — Base de datos EXTERNA (Amazonas-SELNET)
const supabaseExtUrl = getEnv('VITE_SUPABASE_EXT_URL')
const supabaseExtKey = getEnv('VITE_SUPABASE_EXT_ANON_KEY')

if (!supabaseExtUrl || !supabaseExtKey) {
  console.warn('⚠️ Supabase (base externa): variables de entorno no configuradas.')
}

export const supabaseExt = createClient(supabaseExtUrl || '', supabaseExtKey || '', {
  auth: {
    persistSession: false
  }
})

// Helper para detectar expiración de sesión, intentar refrescar y limpiar credenciales inválidas
export async function handleSupabaseAuthError(error) {
  if (error && (
    error.message?.includes('JWT expired') ||
    error.message?.includes('jwt expired') ||
    error.message?.includes('invalid claim') ||
    error.code === 'PGRST301' ||
    error.code === '401'
  )) {
    console.warn('⚠️ Token de sesión expirado. Intentando refrescar sesión en segundo plano...')
    try {
      const { data, error: refErr } = await supabase.auth.refreshSession()
      if (!refErr && data?.session) {
        console.log('✅ Sesión refrescada exitosamente con nuevo token.')
        return true
      }
    } catch {}

    console.warn('⚠️ No se pudo refrescar la sesión. Cerrando sesión limpia y redirigiendo al login...')
    supabase.auth.signOut().finally(() => {
      if (typeof window !== 'undefined' && window.location.pathname !== '/login') {
        window.location.href = '/login?expired=true'
      }
    })
    return false
  }
  return false
}
