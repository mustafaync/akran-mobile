export const ADRES = 'https://ansygndkzjrvrjuxiloc.supabase.co'
export const ANAHTAR = 'sb_publishable_oUES1vA9K5M4JUUWjkuqKA_D_m4hpx-'

export async function giris(eposta, sifre) {
  const r = await fetch(`${ADRES}/auth/v1/token?grant_type=password`, {
    method: 'POST',
    headers: { apikey: ANAHTAR, 'content-type': 'application/json' },
    body: JSON.stringify({ email: eposta, password: sifre }),
  })
  const j = await r.json()
  if (!j.access_token) throw new Error('Giriş yapılamadı: ' + eposta)
  return { token: j.access_token, id: j.user.id }
}

export async function rest(token, yol, secenek = {}) {
  const r = await fetch(`${ADRES}/rest/v1/${yol}`, {
    ...secenek,
    headers: {
      apikey: ANAHTAR,
      Authorization: `Bearer ${token || ANAHTAR}`,
      'content-type': 'application/json',
      Prefer: 'return=representation',
    },
  })
  let veri = null
  try { veri = await r.json() } catch { veri = null }
  return { durum: r.status, veri }
}
