const {chromium}=require('playwright'),fs=require('fs'),os=require('os'),path=require('path'),assert=require('node:assert/strict');
(async()=>{
 const root=path.resolve(__dirname,'..'),dir=fs.mkdtempSync(path.join(os.tmpdir(),'fmp-download-')),file=path.join(dir,'FMP-Profile-Preview.html');
 fs.copyFileSync(path.join(root,'profile-preview.html'),file);
 const browser=await chromium.launch({executablePath:'/usr/bin/chromium',args:['--no-sandbox']});
 try{
  const page=await browser.newPage({viewport:{width:1366,height:768}}),errors=[],failed=[];
  page.on('pageerror',e=>errors.push(e.message));
  await page.route('https://**/*',r=>r.abort());
  await page.route('http://download.test/**',r=>{if(new URL(r.request().url()).pathname!=='/'){failed.push(r.request().url());return r.fulfill({status:404})}return r.fulfill({path:file,contentType:'text/html'})});
  await page.goto('http://download.test/');
  await page.evaluate(()=>{document.getElementById('loadingScreen').style.display='none';fmpProfileTest.showScreen('generator')});
  assert((await page.locator('#statPanel').evaluate(e=>getComputedStyle(e,'::before').backgroundImage)).includes('data:image/png'));
  assert.equal(await page.locator('#statPanel').evaluate(e=>getComputedStyle(e,'::before').borderImageSource),'none');
  await page.screenshot({path:'/workspace/exports/fmp-counter-native.png'});
  await page.locator('#menuNavBtn').click();await page.waitForTimeout(450);
  assert(await page.locator('#menuScreen').evaluate(e=>e.classList.contains('active')));
  assert.equal(await page.locator('#fadeOverlay').evaluate(e=>getComputedStyle(e).pointerEvents),'none');
  await page.locator('.fmpSelfCard').click();await page.waitForTimeout(450);
  assert(await page.locator('.fmpIdentity').isVisible());
  await page.locator('[data-lobby=settings]').click();await page.waitForTimeout(450);
  assert.equal(await page.locator('.fmpSettingTab').count(),3);
  await page.getByRole('button',{name:'Practice',exact:true}).last().click();
  await page.setViewportSize({width:500,height:900});await page.waitForTimeout(100);
  await page.setViewportSize({width:1366,height:768});await page.waitForTimeout(100);
  assert.equal(await page.locator('#lobbyDialog').evaluate(e=>e.inert),false);
  await page.locator('.fmpSelfCard').click();await page.waitForTimeout(450);
  assert(await page.locator('.fmpIdentity').isVisible());
  await page.getByRole('button',{name:'Close menu',exact:true}).click();await page.waitForTimeout(400);assert.equal(await page.locator('#lobbyDialog').evaluate(e=>e.open),false);
  assert.deepEqual(errors,[]);assert.deepEqual(failed,[]);
  console.log('PASS isolated downloaded HTML: no sibling assets, puzzle Menu clicks, profile/settings, orientation recovery, no JS/local-resource failures (isolated HTTP fixture; managed browser blocks file URLs)');
 }finally{await browser.close();fs.rmSync(dir,{recursive:true,force:true})}
})().catch(e=>{console.error(e);process.exit(1)});
