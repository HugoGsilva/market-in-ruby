import { chromium } from 'playwright'
import { mkdirSync } from 'fs'
import { join } from 'path'

const FRONTEND = process.env.FRONTEND_URL || 'http://127.0.0.1:5173'
const OUT = process.env.SCREENSHOT_DIR || '/opt/cursor/artifacts/e2e-screenshots'

mkdirSync(OUT, { recursive: true })

const shots = []

async function shot(page, name) {
  const path = join(OUT, `${name}.png`)
  await page.screenshot({ path, fullPage: true })
  shots.push(path)
  console.log(`✓ ${name} -> ${path}`)
}

async function login(page, email, password) {
  await page.goto(`${FRONTEND}/login`)
  await page.fill('#email', email)
  await page.fill('#password', password)
  await page.click('button[type="submit"]')
  await page.waitForURL((url) => !url.pathname.includes('/login'), { timeout: 15000 })
}

async function main() {
  const browser = await chromium.launch({ headless: true })
  const context = await browser.newContext({
    viewport: { width: 1440, height: 900 },
    deviceScaleFactor: 1,
  })
  const page = await context.newPage()

  // Public: home
  await page.goto(FRONTEND)
  await page.waitForSelector('text=Indie', { timeout: 15000 }).catch(() => {})
  await page.waitForTimeout(1500)
  await shot(page, '01-home')

  // Public: login page
  await page.goto(`${FRONTEND}/login`)
  await page.waitForSelector('#email')
  await shot(page, '02-login')

  // Public: register page
  await page.goto(`${FRONTEND}/register`)
  await page.waitForTimeout(800)
  await shot(page, '03-register')

  // Game details (first card link if present)
  await page.goto(FRONTEND)
  await page.waitForTimeout(1200)
  const firstGame = page.locator('a[href*="/games/"]').first()
  if (await firstGame.count()) {
    await firstGame.click()
    await page.waitForTimeout(1500)
    await shot(page, '04-game-details')
  }

  // Gamer flow
  await login(page, 'gamer@indiegamestore.com', 'password123')
  await page.waitForTimeout(1000)
  await shot(page, '05-home-logged-gamer')

  await page.goto(`${FRONTEND}/library`)
  await page.waitForTimeout(1500)
  await shot(page, '06-library')

  await page.goto(`${FRONTEND}/profile`)
  await page.waitForTimeout(1000)
  await shot(page, '07-profile')

  // Developer flow
  await context.clearCookies()
  await page.evaluate(() => {
    localStorage.clear()
    sessionStorage.clear()
  })
  await login(page, 'dev@indiegamestore.com', 'password123')
  await page.waitForTimeout(1000)
  await page.goto(`${FRONTEND}/developer`)
  await page.waitForTimeout(1500)
  await shot(page, '08-developer-dashboard')

  await page.goto(`${FRONTEND}/developer/games`)
  await page.waitForTimeout(1500)
  await shot(page, '09-developer-games')

  // Admin flow
  await context.clearCookies()
  await page.evaluate(() => {
    localStorage.clear()
    sessionStorage.clear()
  })
  await login(page, 'admin@indiegamestore.com', 'password123')
  await page.waitForTimeout(1000)
  await page.goto(`${FRONTEND}/admin`)
  await page.waitForTimeout(1500)
  await shot(page, '10-admin-dashboard')

  await page.goto(`${FRONTEND}/admin/users`)
  await page.waitForTimeout(1500)
  await shot(page, '11-admin-users')

  await page.goto(`${FRONTEND}/admin/genres`)
  await page.waitForTimeout(1500)
  await shot(page, '12-admin-genres')

  await browser.close()
  console.log(`\nCaptured ${shots.length} screenshots in ${OUT}`)
}

main().catch((err) => {
  console.error(err)
  process.exit(1)
})
