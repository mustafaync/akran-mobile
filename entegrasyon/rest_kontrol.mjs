// Veritabanı güvenlik (RLS) ve çakışma testleri. Kullanım: node rest_kontrol.mjs temizle|guvenlik|dogrula
import { giris, rest } from './ortak.mjs'

const mod = process.argv[2]
const TARIH = process.env.TARIH
let hata = 0
const kontrol = (ad, kosul, ek = '') => {
  console.log(`${kosul ? 'GEÇTİ' : 'KALDI'}  ${ad} ${kosul ? '' : ek}`)
  if (!kosul) hata++
}

const musteri = await giris('musteri@akran.com', '123456')

async function temizle() {
  await rest(musteri.token, `appointments?customer_id=eq.${musteri.id}&date=eq.${TARIH}&status=neq.cancelled`, {
    method: 'PATCH',
    body: JSON.stringify({ status: 'cancelled' }),
  })
}

if (mod === 'temizle') {
  await temizle()
  console.log('Test gününün eski randevuları temizlendi:', TARIH)
}

if (mod === 'guvenlik') {
  await temizle()
  const anonRandevu = await rest(null, 'appointments?select=*')
  kontrol('Giriş yapmayan kullanıcı randevuları okuyamaz', anonRandevu.durum >= 400 || (Array.isArray(anonRandevu.veri) && anonRandevu.veri.length === 0), JSON.stringify(anonRandevu).slice(0, 120))
  const anonProfil = await rest(null, 'profiles?select=*')
  kontrol('Giriş yapmayan kullanıcı profilleri okuyamaz', anonProfil.durum >= 400 || (Array.isArray(anonProfil.veri) && anonProfil.veri.length === 0))
  const anonIsletme = await rest(null, 'businesses?select=id')
  kontrol('İşletme listesi herkese açık', anonIsletme.durum === 200 && anonIsletme.veri.length >= 4)

  const randevular = await rest(musteri.token, 'appointments?select=*')
  kontrol('Müşteri yalnızca kendi randevularını görür', randevular.durum === 200 && randevular.veri.length >= 1 && randevular.veri.every((r) => r.customer_id === musteri.id))
  const profiller = await rest(musteri.token, 'profiles?select=*')
  kontrol('Müşteri yalnızca kendi profilini görür', profiller.durum === 200 && profiller.veri.length === 1 && profiller.veri[0].id === musteri.id)
  const dolu = await rest(musteri.token, 'rpc/dolu_saatler', { method: 'POST', body: JSON.stringify({ p_business: 'b1' }) })
  kontrol('Dolu saatler kişisel bilgi içermeden gelir', dolu.durum === 200 && dolu.veri.length >= 3 && dolu.veri.every((r) => !('customer_name' in r)))

  const baskasi = await rest(musteri.token, 'appointments?customer_id=is.null', { method: 'PATCH', body: JSON.stringify({ status: 'cancelled' }) })
  kontrol('Başkasının randevusu değiştirilemez', baskasi.durum < 400 && Array.isArray(baskasi.veri) && baskasi.veri.length === 0, JSON.stringify(baskasi).slice(0, 120))
  const rol = await rest(musteri.token, `profiles?id=eq.${musteri.id}`, { method: 'PATCH', body: JSON.stringify({ role: 'admin' }) })
  kontrol('Müşteri kendini yönetici yapamaz', rol.durum >= 400, JSON.stringify(rol).slice(0, 120))
  const isletme = await rest(musteri.token, 'businesses?id=eq.b1', { method: 'PATCH', body: JSON.stringify({ name: 'Hack' }) })
  kontrol('Müşteri işletme bilgisini değiştiremez', isletme.durum >= 400 || (Array.isArray(isletme.veri) && isletme.veri.length === 0))
  const sahte = await rest(musteri.token, 'appointments', {
    method: 'POST',
    body: JSON.stringify({ business_id: 'b1', business_name: 'x', customer_id: '00000000-0000-0000-0000-000000000001', customer_name: 'x', service_id: 's1', service_name: 'x', employee_id: 'e2', employee_name: 'x', date: TARIH, start_time: '16:00', end_time: '16:30' }),
  })
  kontrol('Başkası adına randevu oluşturulamaz', sahte.durum >= 400)

  const yeni = { business_id: 'b1', business_name: 'Makas Berber', customer_id: musteri.id, customer_name: 'Ali Yılmaz', service_id: 's1', service_name: 'Saç Kesimi', price: 300, employee_id: 'e2', employee_name: 'Emre Kaya', date: TARIH, start_time: '16:00', end_time: '16:30' }
  const ilk = await rest(musteri.token, 'appointments', { method: 'POST', body: JSON.stringify(yeni) })
  kontrol('Boş saate randevu alınabilir', ilk.durum === 201, JSON.stringify(ilk).slice(0, 160))
  const ayni = await rest(musteri.token, 'appointments', { method: 'POST', body: JSON.stringify(yeni) })
  kontrol('Aynı saate ikinci randevu veritabanında reddedilir', ayni.durum === 409 && ayni.veri?.code === '23P01', JSON.stringify(ayni).slice(0, 160))
  const ortusen = await rest(musteri.token, 'appointments', { method: 'POST', body: JSON.stringify({ ...yeni, start_time: '16:15', end_time: '16:45' }) })
  kontrol('Örtüşen saat veritabanında reddedilir', ortusen.durum === 409, JSON.stringify(ortusen).slice(0, 160))
  const id = ilk.veri?.[0]?.id
  if (id) {
    const onay = await rest(musteri.token, `appointments?id=eq.${id}`, { method: 'PATCH', body: JSON.stringify({ status: 'approved' }) })
    kontrol('Müşteri kendi randevusunu onaylayamaz', onay.durum >= 400, JSON.stringify(onay).slice(0, 160))
    const iptal = await rest(musteri.token, `appointments?id=eq.${id}`, { method: 'PATCH', body: JSON.stringify({ status: 'cancelled' }) })
    kontrol('Müşteri kendi randevusunu iptal edebilir', iptal.durum === 200 && iptal.veri[0]?.status === 'cancelled')
    const tekrar = await rest(musteri.token, 'appointments', { method: 'POST', body: JSON.stringify(yeni) })
    kontrol('İptal edilen saate yeniden randevu alınabilir', tekrar.durum === 201, JSON.stringify(tekrar).slice(0, 160))
    const id2 = tekrar.veri?.[0]?.id
    if (id2) await rest(musteri.token, `appointments?id=eq.${id2}`, { method: 'PATCH', body: JSON.stringify({ status: 'cancelled' }) })
  }
}

if (mod === 'dogrula') {
  const r = await rest(musteri.token, `appointments?date=eq.${TARIH}&status=neq.cancelled&select=id`)
  kontrol('Test gününde açık randevu kalmadı (web ve mobil iptalleri veritabanına işlendi)', r.durum === 200 && r.veri.length === 0, JSON.stringify(r.veri))
}

if (hata > 0) {
  console.log(`${hata} kontrol başarısız`)
  process.exit(1)
}
