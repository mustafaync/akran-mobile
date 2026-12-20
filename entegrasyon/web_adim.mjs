// Web sitesini gerçek tarayıcıda sürer. Kullanım: node web_adim.mjs adim1|adim3
import { chromium } from 'playwright'

const ADIM = process.argv[2]
const { TARIH, WEB_SAAT, MOBIL_SAAT } = process.env
const ADRES = 'http://localhost:3000'

const tarayici = await chromium.launch()
const sayfa = await (await tarayici.newContext({ locale: 'tr-TR', viewport: { width: 1280, height: 900 } })).newPage()
sayfa.on('dialog', (d) => d.accept())
sayfa.on('pageerror', (e) => { console.log('SAYFA HATASI:', e.message); process.exitCode = 1 })

const kontrol = (ad, kosul) => {
  console.log(`${kosul ? 'GEÇTİ' : 'KALDI'}  ${ad}`)
  if (!kosul) process.exitCode = 1
}

async function girisYap() {
  await sayfa.goto(`${ADRES}/login/`)
  await sayfa.fill('#email', 'musteri@akran.com')
  await sayfa.fill('#password', '123456')
  await sayfa.click('button[type=submit]')
  await sayfa.waitForURL('**/panel/', { timeout: 30000 })
  await sayfa.waitForSelector('text=Müşteri paneli', { timeout: 30000 })
}

const menu = (ad) => sayfa.locator('aside nav button', { hasText: ad }).click()

async function randevuEkraniAc() {
  await menu('İşletmeler')
  await sayfa.locator('button', { hasText: 'Makas Berber' }).first().click()
  await sayfa.locator('button', { hasText: 'Randevu Al' }).first().click()
  await sayfa.waitForSelector(`[data-date="${TARIH}"]`, { timeout: 30000 })
  await sayfa.click(`[data-date="${TARIH}"]`)
}

try {
  await girisYap()
  kontrol('Web: müşteri hesabıyla giriş yapıldı', true)

  if (ADIM === 'adim1') {
    await randevuEkraniAc()
    await sayfa.click(`[data-slot="${WEB_SAAT}"][data-state="free"]`)
    await sayfa.locator('button', { hasText: 'Randevuyu Onayla' }).click()
    await sayfa.waitForSelector('text=Yaklaşan', { timeout: 30000 })
    await sayfa.waitForSelector(`text=${WEB_SAAT}`, { timeout: 30000 })
    kontrol('Web: randevu alındı ve Randevularım listesinde görünüyor', true)
  }

  if (ADIM === 'adim3') {
    await menu('Randevularım')
    await sayfa.waitForSelector(`text=${MOBIL_SAAT}`, { timeout: 30000 })
    kontrol('Web: mobilden alınan randevu Randevularım listesinde görünüyor', true)

    await randevuEkraniAc()
    const durum = await sayfa.getAttribute(`[data-slot="${MOBIL_SAAT}"]`, 'data-state')
    kontrol('Web: mobilden alınan saat dolu görünüyor', durum === 'full')

    await menu('Randevularım')
    await sayfa.waitForSelector(`text=${MOBIL_SAAT}`)
    const kart = sayfa.locator('div', { hasText: MOBIL_SAAT }).filter({ has: sayfa.locator('button', { hasText: 'İptal Et' }) }).last()
    await kart.locator('button', { hasText: 'İptal Et' }).click()
    await sayfa.waitForFunction((s) => !document.body.innerText.includes(s), MOBIL_SAAT, { timeout: 30000 })
    kontrol('Web: mobilden alınan randevu webden iptal edildi', true)

    await sayfa.locator('button', { hasText: 'Geçmiş / İptal' }).click()
    await sayfa.waitForSelector(`text=${WEB_SAAT}`, { timeout: 30000 })
    kontrol('Web: mobilden iptal edilen randevu Geçmiş / İptal listesinde görünüyor', true)
  }
} catch (e) {
  console.log('KALDI  Web adımı hata verdi:', e.message.split('\n')[0])
  await sayfa.screenshot({ path: `web_hata_${ADIM}.png` })
  process.exitCode = 1
}
await tarayici.close()
