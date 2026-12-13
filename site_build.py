import os
os.chdir('/Users/diegobrugger/kabeltempo/site')
wall='''<svg class="wall" viewBox="0 0 1600 1020" preserveAspectRatio="none" aria-hidden="true"><defs><linearGradient id="s" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8fb4cf"/><stop offset=".55" stop-color="#e9d9c6"/><stop offset=".7" stop-color="#f0c9a6"/></linearGradient></defs><rect width="1600" height="1020" fill="url(#s)"/><path d="M0 600C260 600 420 470 700 480S1180 640 1600 520V1020H0z" fill="#d9a988"/><path d="M0 720C260 560 520 620 760 700S1260 720 1600 610V1020H0z" fill="#b97f64"/><path d="M0 800C300 820 520 690 820 740S1300 860 1600 740V1020H0z" fill="#8e5a4a"/><path d="M0 930C260 800 520 830 800 890S1340 930 1600 850V1020H0z" fill="#5c3936"/></svg>'''
mac=f'''<div class="mw"><div class="mac" aria-hidden="true"><div class="scr">{wall}
<div class="pill p1"><b>10 Gb/s</b>Footage · 100 GB in about 2 min</div><div class="pill p2"><b>480 Mb/s</b>Bottleneck: cable, plug or device<br>Backup · 100 GB in about 42 min</div><div class="pill p3"><b>10 Gb/s</b>T7 Shield · 100 GB in about 2 min</div></div>
<div class="base"><i class="c l"></i><i class="c l b" style="top:1.2cqw"></i><i class="c r"></i></div></div></div>'''.replace(' style="top:1.2cqw"','')
fav="<link rel=\"icon\" href=\"data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24'%3E%3Crect width='24' height='24' rx='6' fill='%23111'/%3E%3Crect x='4' y='8.5' width='16' height='7' rx='3.5' fill='none' stroke='%23fff' stroke-width='1.7'/%3E%3Crect x='8' y='11.2' width='8' height='1.6' rx='.8' fill='%23fff'/%3E%3C/svg%3E\">"
L=[('At the port','Plug in on the left and it shows on the left. Your Mac knows where its ports are.'),
('Back on hover','Rest the pointer at the screen edge next to a port. The speed returns, with an eject button for drives. An eject is never forced. A small glass mark shows where to hover, and you can turn it off.'),
('The slow part','Speed depends on cable, plug and device. If the cable has a chip, CablePeek reads it. If it cannot tell, it says so.'),
('Every port','The menu bar icon lists ports, devices and cable chips. It gets a dot when a drive runs at USB 2 speed.'),
('Hubs and docks','Hover the card to see every device behind a hub or dock, each with its own speed.'),
('Charging','With only a charger on the port, CablePeek shows the negotiated watts, for USB-C and MagSafe. If the cable holds the charger back, it says so.'),
('SD cards','Insert a card and CablePeek shows the speed of the slot connection, for example 100 MB/s, with a card icon so you can tell it from a cable.'),
('Thunderbolt','For Thunderbolt drives and docks it shows the negotiated link speed, for example 40 Gb/s, when macOS reports it.'),
('Your files','It reads port information and drive names. It does not open your files. Its only network use is checking GitHub for updates and installing them, which you can turn off in the menu.'),
('Your Mac','Apple Silicon, macOS 14 or later, Liquid Glass on macOS 26. Tested on a MacBook Pro with M2 Pro. Users report it working on a Mac mini with M4 Pro and a MacBook Pro with M6.'),
('First launch','The app is not notarized by Apple yet, so macOS warns you. If you still want to run it, open it once, then choose Open Anyway in System Settings under Privacy &amp; Security.'),
('WhatCable','Also free, with far more detail. CablePeek is only the quick look when you plug in.')]
# Buy Me a Coffee: leer = Zeile erscheint nirgends. Sobald das Konto steht, hier z. B. 'https://buymeacoffee.com/cablepeek' eintragen.
BMC='https://buymeacoffee.com/diegoespresso'
pop_c=f'<p class="cf">CablePeek is free. If it helps, you can <a class="bmc" href="{BMC}" target="_blank" rel="noopener">buy me a coffee</a>.</p>' if BMC else ''
foot_c=f'CablePeek is free. If it helps, you can <a class="bmc" href="{BMC}" target="_blank" rel="noopener">buy me a coffee</a>.<br>' if BMC else ''
D='https://github.com/diegobruegger-prog/cablepeek/releases/latest/download/CablePeek.zip'
open('index.html','w').write(f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>CablePeek for Mac</title><link rel="stylesheet" href="styles.css?v=17">
<meta name="description" content="See the USB-C link speed next to the port when you plug in. Free for Mac."><meta property="og:title" content="CablePeek for Mac"><meta property="og:description" content="See the USB-C link speed next to the port when you plug in."><meta property="og:image" content="https://cablepeek.pages.dev/og.png?v=5"><meta name="twitter:card" content="summary_large_image">{fav}</head><body>
<nav><div class="w"><b>CablePeek</b><a class="btn" href="{D}">Download</a></div></nav>
<header class="hero"><div class="w"><h1>How fast is that cable?</h1><p>Plug it in. CablePeek shows the link speed<br class="d"> next to the port for four seconds.</p><a class="btn" href="{D}">Download for Mac</a><div class="g">Free for Apple Silicon. macOS 14 or later.</div></div>{mac}</header>
<section><div class="w"><h2>100 GB, two cables.</h2><p>Some USB-C cables only do USB 2. From the outside you often cannot tell.</p>
<div class="bar"><div><span>10 Gb/s</span><span>about 2 min</span></div><i style="width:4%"></i><div><span>480 Mb/s</span><span>about 42 min</span></div><i style="width:100%"></i></div><div class="g" style="margin:0">Best case, estimated from the link speed. Real drives can be slower.</div></div></section>
<section><div class="w"><h2>Details</h2><div class="list">{"".join(f"<div><b>{a}</b><span>{b}</span></div>" for a,b in L)}</div></div></section>
<section class="end"><div class="w"><h2>CablePeek for Mac</h2><p>Free. No account, no email.</p><a class="btn" href="{D}">Download</a><div class="g brew">Or with Homebrew: <code>brew install --cask diegobruegger-prog/tap/cablepeek</code></div><div class="g"><a href="check-usb-c-speed">Other ways to check a cable on a Mac</a> · <a href="usb-c-cable-for-mac">Which cable to buy</a></div></div></section>
<div class="w"><footer>{foot_c}Made in Switzerland. Not affiliated with Apple. This site counts visits and downloads without cookies or personal data.</footer></div>
<dialog id="dl" aria-labelledby="dlh"><h3 id="dlh">Your download has started.</h3><p>CablePeek is not notarized by Apple yet, so macOS warns you on first launch. To run it anyway:</p>
<ol><li>Unzip it and open CablePeek once.</li><li>Go to System Settings, Privacy &amp; Security.</li><li>Choose Open Anyway.</li></ol>{pop_c}<form method="dialog"><button class="btn" autofocus>Done</button></form></dialog>
<script>(function(){{var d=document.getElementById("dl");if(!d.showModal)return;document.querySelectorAll('a[href$="CablePeek.zip"]').forEach(function(a){{a.addEventListener("click",function(){{if(!d.open)setTimeout(function(){{d.showModal()}},300)}})}});d.addEventListener("click",function(e){{if(e.target==d)d.close()}})}})();
if(location.search=="?still")document.body.className="still";
(function(){{if(location.protocol!="https:"||location.search=="?still")return;var r="";try{{r=document.referrer?new URL(document.referrer).hostname:""}}catch(e){{}}if(r==location.hostname)r="";
var t=new URLSearchParams(location.search).get("ref")||"";var hs={{}};function h(e){{if(hs[e])return;hs[e]=1;navigator.sendBeacon("/api/hit",JSON.stringify({{e:e,ref:r.slice(0,100),tag:t.slice(0,20)}}))}}
h("view");document.querySelectorAll('a[href$="CablePeek.zip"]').forEach(function(a){{a.addEventListener("click",function(){{h("download")}})}});document.querySelectorAll("a.bmc").forEach(function(a){{a.addEventListener("click",function(){{h("coffee")}})}})}})()</script></body></html>''')
def g(n,b): open(f'graphics/{n}.html','w').write(f'<!doctype html><meta charset="utf-8"><link rel="stylesheet" href="../styles.css"><style>body{{overflow:hidden}}.mw{{width:100%;margin:0}}</style><body class="still">{b}')
g('og',f'<div style="width:1200px;height:630px;text-align:center;padding-top:56px"><h1 style="font-size:62px">How fast is that cable?</h1><div style="width:860px;margin:44px auto 0">{mac}</div></div>')
g('reddit',f'<div style="width:1600px;height:1200px;text-align:center;padding:84px 150px 0"><h1 style="font-size:92px">How fast is that cable?</h1><p style="font-size:30px;color:#d2d2d7;margin:20px 0 64px">CablePeek shows it at the port when you plug in.</p>{mac}</div>')
g('square',f'<div style="width:1080px;height:1080px;text-align:center;padding:110px 70px 0"><h1 style="font-size:76px;margin-bottom:80px">How fast is<br>that cable?</h1>{mac}<p style="font-size:26px;color:#d2d2d7;margin-top:70px">CablePeek for Mac</p></div>')

# Guide for people searching how to check a cable. Plain answer first, the app last.
G=f"""<section><div class="w"><h2>1. System Information</h2><p>Hold Option, click the Apple menu and choose System Information. Under Hardware, click USB or Thunderbolt/USB4 and select your drive. The speed shown there is what the connection negotiated.</p></div></section>
<section><div class="w"><h2>2. Terminal</h2><p>This lists every USB device with its speed:</p><div class="g brew"><code>system_profiler SPUSBHostDataType</code></div><p>And this shows what the charger delivers:</p><div class="g brew"><code>system_profiler SPPowerDataType | grep Wattage</code></div></div></section>
<section><div class="w"><h2>3. CablePeek</h2><p>A free app that shows the speed next to the port the moment you plug in, with how long 100 GB would take and the charger wattage. Hover the screen edge later to see it again or eject the drive.</p><a class="btn" href="{D}">Download for Mac</a><div class="g">Free for Apple Silicon. macOS 14 or later.</div></div></section>
<section><div class="w"><h2>What the numbers mean</h2><div class="list"><div><b>480 Mb/s</b><span>USB 2. About 42 minutes for 100 GB. Common on charging cables.</span></div><div><b>5 Gb/s</b><span>USB 3. About 4 minutes for 100 GB.</span></div><div><b>10 Gb/s</b><span>USB 3.2 Gen 2. About 2 minutes for 100 GB.</span></div><div><b>40 Gb/s</b><span>Thunderbolt or USB4. Faster than most single drives.</span></div></div><div class="g">Best case, estimated from the link speed. Real drives can be slower.</div></div></section>
<section><div class="w"><h2>Is it the cable?</h2><p>The speed is always the slowest of cable, port and device. Swap the cable first. If the speed stays low, the drive or the port is the limit. Many cables have a small chip that states what they can do, and CablePeek reads it when it is there. <a href="usb-c-cable-for-mac">Which cable to buy</a>.</p></div></section>"""
open('check-usb-c-speed.html','w').write(f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>How to check USB-C cable speed on a Mac</title><link rel="stylesheet" href="styles.css?v=17">
<meta name="description" content="Three ways to see how fast a USB-C cable really is on a Mac: System Information, Terminal and the free app CablePeek."><link rel="canonical" href="https://cablepeek.pages.dev/check-usb-c-speed">{fav}</head><body>
<nav><div class="w"><a href="/" style="color:inherit;text-decoration:none"><b>CablePeek</b></a><a class="btn" href="{D}">Download</a></div></nav>
<header class="hero"><div class="w"><h1>How fast is your USB-C cable?</h1><p>USB-C cables look the same, but some only do USB 2. Here is how to see the real speed on a Mac.</p></div></header>
{G}
<footer>Made in Switzerland. Not affiliated with Apple. This site counts visits and downloads without cookies or personal data.</footer>
<script>(function(){{if(location.protocol!="https:")return;var r="";try{{r=document.referrer?new URL(document.referrer).hostname:""}}catch(e){{}}if(r==location.hostname)r="";
var t=new URLSearchParams(location.search).get("ref")||"guide";var hs={{}};function h(e){{if(hs[e])return;hs[e]=1;navigator.sendBeacon("/api/hit",JSON.stringify({{e:e,ref:r.slice(0,100),tag:t.slice(0,20)}}))}}
h("view");document.querySelectorAll('a[href$="CablePeek.zip"]').forEach(function(a){{a.addEventListener("click",function(){{h("download")}})}})}})()</script></body></html>''')
# Kabelseite mit Amazon-Partnerlinks. AMZ_TAG = Partner-ID von Amazon (z. B. 'cablepeek-20'). Leer = Links ohne Provision.
AMZ_TAG=''
def amz(a): return 'https://www.amazon.com/dp/'+a+('?tag='+AMZ_TAG if AMZ_TAG else '')
# Produkt-IDs (ASIN) am 13.12.2026 auf amazon.com geprüft: Titel stimmt.
C=[('For a USB SSD','Elgato USB-C 3.2 cable, 10 Gb/s, 1.5 m','Enough for almost every portable SSD, like a Samsung T7 or SanDisk Extreme.','B0F3JJP6ZM'),
('For Thunderbolt drives and docks','OWC Thunderbolt 4, 0.7 m','40 Gb/s and 240 W charging. Also does everything the 10 Gb/s cable does.','B09KT17XQT'),
('For the fastest Macs','Cable Matters Thunderbolt 5, 1 m','80 Gb/s for Macs with Thunderbolt 5 ports, like recent MacBook Pro and Mac Studio models. Intel certified.','B0CP8K1C59'),
('If you need length','Cable Matters Thunderbolt 4 active, 2 m','Most fast cables stop at about 1 m. This one is active and keeps 40 Gb/s at 2 m. Intel certified.','B084Z65YJQ')]
rows=''.join(f'<div><b>{a}</b><span><a class="amz" href="{amz(q)}" target="_blank" rel="sponsored noopener">{n}</a><br>{t}</span></div>' for a,n,t,q in C)
open('usb-c-cable-for-mac.html','w').write(f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Which USB-C cable to buy for a Mac</title><link rel="stylesheet" href="styles.css?v=17">
<meta name="description" content="Some USB-C cables only do USB 2. Four cables that give a Mac full speed with SSDs, Thunderbolt drives and docks."><link rel="canonical" href="https://cablepeek.pages.dev/usb-c-cable-for-mac">{fav}<style>a.amz{{color:#f5f5f7;font-weight:600;text-decoration:underline;text-underline-offset:3px}}</style></head><body>
<nav><div class="w"><a href="/" style="color:inherit;text-decoration:none"><b>CablePeek</b></a><a class="btn" href="{D}">Download</a></div></nav>
<header class="hero"><div class="w"><h1>Which USB-C cable to buy</h1><p>If CablePeek shows 480 Mb/s, the cable is usually the reason. These give your Mac full speed.</p></div></header>
<section><div class="w"><div class="list">{rows}</div><div class="g">I have not tested these myself. They are picked for certification and specs. Plug yours in with CablePeek to see what it really does.</div></div></section>
<section><div class="w"><h2>Before you buy</h2><p>Buy the speed your drive needs, not more. A 10 Gb/s SSD is just as fast on a 10 Gb/s cable as on Thunderbolt 5. A cable that came with a phone or charger is often USB 2, even if it looks the same. <a href="check-usb-c-speed">How to check a cable</a>.</p></div></section>
<footer>As an Amazon Associate I earn from qualifying purchases. The price stays the same for you.<br>Made in Switzerland. Not affiliated with Apple. This site counts visits and downloads without cookies or personal data.</footer>
<script>(function(){{if(location.protocol!="https:")return;var r="";try{{r=document.referrer?new URL(document.referrer).hostname:""}}catch(e){{}}if(r==location.hostname)r="";
var t=new URLSearchParams(location.search).get("ref")||"cables";var hs={{}};function h(e){{if(hs[e])return;hs[e]=1;navigator.sendBeacon("/api/hit",JSON.stringify({{e:e,ref:r.slice(0,100),tag:t.slice(0,20)}}))}}
h("view");document.querySelectorAll('a[href$="CablePeek.zip"]').forEach(function(a){{a.addEventListener("click",function(){{h("download")}})}});document.querySelectorAll("a.amz").forEach(function(a){{a.addEventListener("click",function(){{h("cable")}})}})}})()</script></body></html>''')
open('robots.txt','w').write('User-agent: *\nAllow: /\nSitemap: https://cablepeek.pages.dev/sitemap.xml\n')
open('sitemap.xml','w').write('<?xml version="1.0" encoding="UTF-8"?><urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"><url><loc>https://cablepeek.pages.dev/</loc></url><url><loc>https://cablepeek.pages.dev/check-usb-c-speed</loc></url><url><loc>https://cablepeek.pages.dev/usb-c-cable-for-mac</loc></url></urlset>\n')
# IndexNow-Schlüssel (Bing/Yandex): site/eb27bdd7909592fd3486e3d8a6cfd9e6.txt
