import os
from playwright.sync_api import sync_playwright
from pathlib import Path
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.getenv('CHROMIUM_PATH'))
 for w in (1280,390):
  t=b.new_page(viewport={'width':w,'height':900})
  t.goto(Path('demo/index.html').resolve().as_uri())
  assert t.locator('#free').inner_text()=='14'
  t.click('form button')
  assert t.locator('#free').inner_text()=='11'
  t.click('form button')
  assert 'overlap' in t.inner_text('#notice')
  t.click('#manager')
  t.locator('td .primary').first.click()
  assert t.inner_text('#used')=='7'
  t.get_by_text('Reject',exact=True).first.click()
  assert t.inner_text('#free')=='13'
  assert t.evaluate('document.body.scrollWidth<=innerWidth')
  t.click('#reset')
  print(w,'passed')
