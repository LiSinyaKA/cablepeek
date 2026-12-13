# Übersetzte Startseiten (13.12.2026). Läuft NACH site_build.py: nimmt site/index.html
# und ersetzt jeden englischen Text. Fehlt ein Text in der Vorlage, bricht das Skript ab (kein stiller Rest-Englisch).
import os, sys
os.chdir('/Users/diegobrugger/kabeltempo/site')
LANGS = ['de', 'fr', 'es', 'ja', 'ko', 'zh']
NAMES = {'en': 'English', 'de': 'Deutsch', 'fr': 'Français', 'es': 'Español', 'ja': '日本語', 'ko': '한국어', 'zh': '简体中文'}
HTML_LANG = {'de': 'de', 'fr': 'fr', 'es': 'es', 'ja': 'ja', 'ko': 'ko', 'zh': 'zh-Hans'}

# Englischer Originaltext -> (de, fr, es, ja, ko, zh)
T = {
'See the USB-C link speed next to the port when you plug in. Free for Mac.': (
 'Zeigt beim Einstecken das USB-C-Tempo direkt neben dem Anschluss. Gratis für Mac.',
 'Affiche la vitesse USB-C à côté du port dès que vous branchez. Gratuit pour Mac.',
 'Muestra la velocidad USB-C junto al puerto al conectar. Gratis para Mac.',
 'USB-Cをつないだ瞬間、ポートの横に実際の速度を表示。Mac用の無料アプリ。',
 'USB-C를 꽂는 순간 포트 옆에 실제 속도를 보여 줍니다. Mac용 무료 앱.',
 '插入时在接口旁显示 USB-C 实际速度。免费 Mac 应用。'),
'See the USB-C link speed next to the port when you plug in.': (
 'Zeigt beim Einstecken das USB-C-Tempo direkt neben dem Anschluss.',
 'Affiche la vitesse USB-C à côté du port dès que vous branchez.',
 'Muestra la velocidad USB-C junto al puerto al conectar.',
 'USB-Cをつないだ瞬間、ポートの横に実際の速度を表示。',
 'USB-C를 꽂는 순간 포트 옆에 실제 속도를 보여 줍니다.',
 '插入时在接口旁显示 USB-C 实际速度。'),
'Download for Mac': ('Für Mac herunterladen', 'Télécharger pour Mac', 'Descargar para Mac', 'Mac版をダウンロード', 'Mac용 다운로드', '下载 Mac 版'),
'>Download<': ('>Download<', '>Télécharger<', '>Descargar<', '>ダウンロード<', '>다운로드<', '>下载<'),
'How fast is that cable?': ('Wie schnell ist dieses Kabel?', 'Ce câble est-il vraiment rapide ?', '¿Qué tan rápido es ese cable?', 'そのケーブル、本当に速い？', '그 케이블, 정말 빠를까?', '这根线到底有多快？'),
'Plug it in. CablePeek shows the link speed<br class="d"> next to the port for four seconds.': (
 'Einstecken. CablePeek zeigt das Tempo<br class="d"> vier Sekunden lang neben dem Anschluss.',
 'Branchez-le. CablePeek affiche la vitesse<br class="d"> à côté du port pendant quatre secondes.',
 'Conéctalo. CablePeek muestra la velocidad<br class="d"> junto al puerto durante cuatro segundos.',
 'つなぐだけ。CablePeekがリンク速度を<br class="d">ポートの横に4秒間表示します。',
 '꽂기만 하세요. CablePeek이 연결 속도를<br class="d"> 포트 옆에 4초 동안 보여 줍니다.',
 '插上即可。CablePeek 会在接口旁<br class="d">显示连接速度四秒钟。'),
'Free for Apple Silicon. macOS 14 or later.': (
 'Gratis für Apple Silicon. macOS 14 oder neuer.', 'Gratuit pour Apple Silicon. macOS 14 ou ultérieur.', 'Gratis para Apple Silicon. macOS 14 o posterior.',
 'Apple Silicon用、無料。macOS 14以降。', 'Apple Silicon용 무료. macOS 14 이상.', '免费，适用于 Apple 芯片。macOS 14 或更高版本。'),
'100 GB, two cables.': ('100 GB, zwei Kabel.', '100 Go, deux câbles.', '100 GB, dos cables.', '100 GB、2本のケーブル。', '100 GB, 케이블 두 개.', '100 GB，两根线。'),
'Some USB-C cables only do USB 2. From the outside you often cannot tell.': (
 'Manche USB-C-Kabel können nur USB 2. Von aussen sieht man es meist nicht.',
 'Certains câbles USB-C ne font que de l’USB 2. De l’extérieur, impossible de le voir.',
 'Algunos cables USB-C solo funcionan a USB 2. Por fuera casi nunca se nota.',
 'USB-Cケーブルの中にはUSB 2の速度しか出ないものがあります。見た目ではほぼ区別できません。',
 '일부 USB-C 케이블은 USB 2 속도만 냅니다. 겉으로는 거의 구별할 수 없습니다.',
 '有些 USB-C 线只支持 USB 2。从外观上通常看不出来。'),
'>about 2 min<': ('>etwa 2 Min.<', '>environ 2 min<', '>unos 2 min<', '>約2分<', '>약 2분<', '>约 2 分钟<'),
'>about 42 min<': ('>etwa 42 Min.<', '>environ 42 min<', '>unos 42 min<', '>約42分<', '>약 42분<', '>约 42 分钟<'),
'100 GB in about 2 min': ('100 GB in etwa 2 Min.', '100 Go en 2 min environ', '100 GB en unos 2 min', '100 GBを約2分', '100 GB 약 2분', '100 GB 约 2 分钟'),
'100 GB in about 42 min': ('100 GB in etwa 42 Min.', '100 Go en 42 min environ', '100 GB en unos 42 min', '100 GBを約42分', '100 GB 약 42분', '100 GB 约 42 分钟'),
'Bottleneck: cable, plug or device': ('Bremse: Kabel, Stecker oder Gerät', 'Goulot : câble, prise ou appareil', 'Cuello de botella: cable, conector o dispositivo', 'ボトルネック：ケーブル、プラグ、機器', '병목: 케이블, 플러그 또는 기기', '瓶颈：线缆、插头或设备'),
'Best case, estimated from the link speed. Real drives can be slower.': (
 'Bestwert, geschätzt aus dem Verbindungstempo. Echte Laufwerke können langsamer sein.',
 'Meilleur cas, estimé à partir de la vitesse de liaison. Un vrai disque peut être plus lent.',
 'En el mejor caso, estimado a partir de la velocidad del enlace. Un disco real puede ser más lento.',
 'リンク速度から見積もった最良値です。実際のドライブはこれより遅いことがあります。',
 '연결 속도로 추정한 최적값입니다. 실제 드라이브는 더 느릴 수 있습니다.',
 '根据连接速度估算的最佳情况，实际硬盘可能更慢。'),
'>Details<': ('>Details<', '>Détails<', '>Detalles<', '>詳細<', '>자세히<', '>详细信息<'),
'<b>At the port</b><span>Plug in on the left and it shows on the left. Your Mac knows where its ports are.</span>': (
 '<b>Am Anschluss</b><span>Links eingesteckt, links angezeigt. Dein Mac weiss, wo seine Anschlüsse sind.</span>',
 '<b>Au bon endroit</b><span>Branché à gauche, affiché à gauche. Votre Mac sait où sont ses ports.</span>',
 '<b>Junto al puerto</b><span>Si conectas a la izquierda, aparece a la izquierda. Tu Mac sabe dónde están sus puertos.</span>',
 '<b>ポートの横に</b><span>左につなげば左に表示。Macは自分のポートの位置を知っています。</span>',
 '<b>포트 바로 옆</b><span>왼쪽에 꽂으면 왼쪽에 표시됩니다. Mac은 포트 위치를 알고 있습니다.</span>',
 '<b>就在接口旁</b><span>插在左边就显示在左边。Mac 知道每个接口的位置。</span>'),
'<b>Back on hover</b><span>Rest the pointer at the screen edge next to a port. The speed returns, with an eject button for drives. An eject is never forced. A small glass mark shows where to hover, and you can turn it off.</span>': (
 '<b>Zurück per Maus</b><span>Zeiger an den Bildschirmrand beim Anschluss halten, und das Tempo erscheint wieder, bei Laufwerken mit Auswerfen-Knopf. Auswerfen wird nie erzwungen. Eine kleine Glasmarke zeigt, wo, und lässt sich abschalten.</span>',
 '<b>Au survol</b><span>Placez le pointeur au bord de l’écran près d’un port : la vitesse réapparaît, avec un bouton d’éjection pour les disques. L’éjection n’est jamais forcée. Un petit repère en verre indique où pointer, et peut être désactivé.</span>',
 '<b>Al pasar el ratón</b><span>Deja el puntero en el borde de la pantalla junto a un puerto y la velocidad vuelve, con un botón de expulsar para discos. Nunca se fuerza la expulsión. Una pequeña marca de cristal indica dónde, y se puede desactivar.</span>',
 '<b>マウスで再表示</b><span>ポート横の画面の端にポインタを置くと速度が再表示され、ドライブには取り出しボタンも出ます。取り出しを強制することはありません。小さなガラスの目印で場所がわかり、オフにもできます。</span>',
 '<b>마우스로 다시 보기</b><span>포트 옆 화면 가장자리에 포인터를 두면 속도가 다시 나타나고, 드라이브는 꺼내기 버튼도 표시됩니다. 꺼내기를 강제하지 않습니다. 작은 유리 표시가 위치를 알려 주며 끌 수 있습니다.</span>',
 '<b>悬停再次查看</b><span>把指针停在接口旁的屏幕边缘，速度会再次出现，硬盘还会显示推出按钮。绝不强制推出。小小的玻璃标记提示位置，也可以关闭。</span>'),
'<b>The slow part</b><span>Speed depends on cable, plug and device. If the cable has a chip, CablePeek reads it. If it cannot tell, it says so.</span>': (
 '<b>Die Bremse</b><span>Das Tempo hängt von Kabel, Stecker und Gerät ab. Hat das Kabel einen Chip, liest CablePeek ihn. Weiss es nicht, was bremst, sagt es das.</span>',
 '<b>Le maillon lent</b><span>La vitesse dépend du câble, de la prise et de l’appareil. Si le câble a une puce, CablePeek la lit. S’il ne peut pas savoir, il le dit.</span>',
 '<b>La parte lenta</b><span>La velocidad depende del cable, el conector y el dispositivo. Si el cable tiene chip, CablePeek lo lee. Si no puede saberlo, lo dice.</span>',
 '<b>遅い原因</b><span>速度はケーブル、プラグ、機器で決まります。ケーブルにチップがあればCablePeekが読み取ります。判断できないときはそう表示します。</span>',
 '<b>느린 원인</b><span>속도는 케이블, 플러그, 기기에 따라 달라집니다. 케이블에 칩이 있으면 CablePeek이 읽습니다. 알 수 없을 때는 그렇다고 알려 줍니다.</span>',
 '<b>慢在哪里</b><span>速度取决于线缆、插头和设备。线缆有芯片时 CablePeek 会读取。无法判断时也会如实说明。</span>'),
'<b>Every port</b><span>The menu bar icon lists ports, devices and cable chips. It gets a dot when a drive runs at USB 2 speed.</span>': (
 '<b>Alle Anschlüsse</b><span>Das Menüleisten-Symbol listet Anschlüsse, Geräte und Kabelchips. Es bekommt einen Punkt, wenn ein Laufwerk nur mit USB-2-Tempo läuft.</span>',
 '<b>Tous les ports</b><span>L’icône de la barre des menus liste ports, appareils et puces de câble. Un point apparaît quand un disque tourne en USB 2.</span>',
 '<b>Todos los puertos</b><span>El icono de la barra de menús muestra puertos, dispositivos y chips de cable. Aparece un punto cuando un disco va a velocidad USB 2.</span>',
 '<b>すべてのポート</b><span>メニューバーのアイコンにポート、機器、ケーブルのチップを一覧表示。ドライブがUSB 2の速度だと点が付きます。</span>',
 '<b>모든 포트</b><span>메뉴 막대 아이콘에서 포트, 기기, 케이블 칩을 볼 수 있습니다. 드라이브가 USB 2 속도로 연결되면 점이 표시됩니다.</span>',
 '<b>所有接口</b><span>菜单栏图标列出接口、设备和线缆芯片。硬盘以 USB 2 速度运行时会显示一个小圆点。</span>'),
'<b>Hubs and docks</b><span>Hover the card to see every device behind a hub or dock, each with its own speed.</span>': (
 '<b>Hubs und Docks</b><span>Maus über die Karte, und du siehst jedes Gerät hinter einem Hub oder Dock mit seinem eigenen Tempo.</span>',
 '<b>Hubs et docks</b><span>Survolez la carte pour voir chaque appareil derrière un hub ou un dock, avec sa propre vitesse.</span>',
 '<b>Hubs y docks</b><span>Pasa el ratón por la tarjeta para ver cada dispositivo detrás de un hub o dock, cada uno con su velocidad.</span>',
 '<b>ハブとドック</b><span>カードにポインタを置くと、ハブやドックの先の機器をそれぞれの速度で表示します。</span>',
 '<b>허브와 독</b><span>카드에 포인터를 올리면 허브나 독 뒤의 모든 기기를 각각의 속도와 함께 볼 수 있습니다.</span>',
 '<b>扩展坞和集线器</b><span>悬停在卡片上，可查看扩展坞或集线器后的每个设备及其速度。</span>'),
'<b>Charging</b><span>With only a charger on the port, CablePeek shows the negotiated watts, for USB-C and MagSafe. If the cable holds the charger back, it says so.</span>': (
 '<b>Laden</b><span>Hängt nur ein Netzteil am Anschluss, zeigt CablePeek die ausgehandelten Watt, für USB-C und MagSafe. Bremst das Kabel das Netzteil, sagt es das.</span>',
 '<b>Charge</b><span>Avec seulement un chargeur sur le port, CablePeek affiche les watts négociés, en USB-C et MagSafe. Si le câble bride le chargeur, il le dit.</span>',
 '<b>Carga</b><span>Con solo un cargador en el puerto, CablePeek muestra los vatios negociados, para USB-C y MagSafe. Si el cable limita al cargador, lo dice.</span>',
 '<b>充電</b><span>充電器だけをつなぐと、USB-CとMagSafeでネゴシエートされたワット数を表示。ケーブルが充電を制限していればそれも表示します。</span>',
 '<b>충전</b><span>충전기만 연결하면 USB-C와 MagSafe에서 협상된 와트를 보여 줍니다. 케이블이 충전을 제한하면 알려 줍니다.</span>',
 '<b>充电</b><span>接口只接充电器时，CablePeek 显示协商的功率，支持 USB-C 和 MagSafe。线缆限制充电时也会提示。</span>'),
'<b>SD cards</b><span>Insert a card and CablePeek shows the speed of the slot connection, for example 100 MB/s, with a card icon so you can tell it from a cable.</span>': (
 '<b>SD-Karten</b><span>Karte rein, und CablePeek zeigt das Tempo des Kartenslots, zum Beispiel 100 MB/s, mit Kartensymbol, damit man es vom Kabel unterscheidet.</span>',
 '<b>Cartes SD</b><span>Insérez une carte : CablePeek affiche la vitesse du lecteur, par exemple 100 Mo/s, avec une icône de carte pour la distinguer d’un câble.</span>',
 '<b>Tarjetas SD</b><span>Inserta una tarjeta y CablePeek muestra la velocidad de la ranura, por ejemplo 100 MB/s, con un icono de tarjeta para distinguirla de un cable.</span>',
 '<b>SDカード</b><span>カードを入れると、スロットの接続速度（例：100 MB/s）をカードのアイコン付きで表示します。</span>',
 '<b>SD 카드</b><span>카드를 넣으면 슬롯 연결 속도(예: 100 MB/s)를 카드 아이콘과 함께 보여 줍니다.</span>',
 '<b>SD 卡</b><span>插入存储卡，CablePeek 显示读卡槽的连接速度，例如 100 MB/s，并带有卡片图标以便和线缆区分。</span>'),
'<b>Displays</b><span>Plug in a monitor and CablePeek shows its refresh rate. If it runs slower than it could, it tells you where to change that.</span>': (
 '<b>Bildschirme</b><span>Steck einen Monitor ein, und CablePeek zeigt seine Bildwiederholrate. Läuft er langsamer als möglich, sagt es dir, wo du das umstellst.</span>',
 '<b>Moniteurs</b><span>Branchez un moniteur et CablePeek affiche sa fréquence de rafraîchissement. S’il tourne plus lentement que possible, il vous dit où la changer.</span>',
 '<b>Pantallas</b><span>Conecta un monitor y CablePeek muestra su frecuencia de actualización. Si va más lento de lo que podría, te dice dónde cambiarlo.</span>',
 '<b>ディスプレイ</b><span>モニターをつなぐとリフレッシュレートを表示。本来より低い設定なら、どこで変えられるかを教えます。</span>',
 '<b>디스플레이</b><span>모니터를 연결하면 주사율을 보여 줍니다. 가능한 것보다 낮게 설정되어 있으면 어디서 바꾸는지 알려 줍니다.</span>',
 '<b>显示器</b><span>接上显示器，CablePeek 会显示它的刷新率。如果低于它能达到的速度，会告诉你在哪里更改。</span>'),
'<b>Thunderbolt</b><span>For Thunderbolt drives and docks it shows the negotiated link speed, for example 40 Gb/s, when macOS reports it.</span>': (
 '<b>Thunderbolt</b><span>Bei Thunderbolt-Laufwerken und -Docks zeigt es das ausgehandelte Tempo, zum Beispiel 40 Gb/s, wenn macOS es meldet.</span>',
 '<b>Thunderbolt</b><span>Pour les disques et docks Thunderbolt, il affiche la vitesse négociée, par exemple 40 Gb/s, quand macOS la fournit.</span>',
 '<b>Thunderbolt</b><span>Para discos y docks Thunderbolt muestra la velocidad negociada, por ejemplo 40 Gb/s, cuando macOS la informa.</span>',
 '<b>Thunderbolt</b><span>Thunderboltのドライブやドックでは、macOSが報告すればネゴシエートされた速度（例：40 Gb/s）を表示します。</span>',
 '<b>Thunderbolt</b><span>Thunderbolt 드라이브와 독은 macOS가 알려 주면 협상된 속도(예: 40 Gb/s)를 보여 줍니다.</span>',
 '<b>雷雳</b><span>对于雷雳硬盘和扩展坞，在 macOS 提供时显示协商的速度，例如 40 Gb/s。</span>'),
'<b>Your files</b><span>It reads port information and drive names. It does not open your files. Its only network use is checking GitHub for updates and installing them, which you can turn off in the menu.</span>': (
 '<b>Deine Dateien</b><span>Es liest Anschluss-Infos und Laufwerknamen, aber öffnet keine Dateien. Ins Netz geht es nur, um auf GitHub nach Updates zu schauen und sie zu installieren. Das lässt sich im Menü abschalten.</span>',
 '<b>Vos fichiers</b><span>Il lit les infos des ports et le nom des disques, sans ouvrir vos fichiers. Il ne va sur le réseau que pour chercher et installer les mises à jour sur GitHub, ce que vous pouvez désactiver dans le menu.</span>',
 '<b>Tus archivos</b><span>Lee la información de los puertos y el nombre de los discos, pero no abre tus archivos. Solo usa la red para buscar e instalar actualizaciones en GitHub, y puedes desactivarlo en el menú.</span>',
 '<b>ファイルについて</b><span>読み取るのはポート情報とドライブ名だけで、ファイルは開きません。ネットワークはGitHubでのアップデート確認とインストールにのみ使い、メニューでオフにできます。</span>',
 '<b>파일 보호</b><span>포트 정보와 드라이브 이름만 읽고 파일은 열지 않습니다. 네트워크는 GitHub에서 업데이트를 확인하고 설치할 때만 쓰며, 메뉴에서 끌 수 있습니다.</span>',
 '<b>你的文件</b><span>只读取接口信息和硬盘名称，不会打开你的文件。仅在 GitHub 检查并安装更新时联网，可在菜单中关闭。</span>'),
'<b>Your Mac</b><span>Apple Silicon, macOS 14 or later, Liquid Glass on macOS 26. Tested on a MacBook Pro with M2 Pro. Users report it working on a Mac mini with M4 Pro and a MacBook Pro with M6.</span>': (
 '<b>Dein Mac</b><span>Apple Silicon, macOS 14 oder neuer, Liquid Glass ab macOS 26. Getestet auf einem MacBook Pro mit M2 Pro. Laut Nutzern läuft es auch auf einem Mac mini mit M4 Pro und einem MacBook Pro mit M6.</span>',
 '<b>Votre Mac</b><span>Apple Silicon, macOS 14 ou ultérieur, Liquid Glass sous macOS 26. Testé sur un MacBook Pro M2 Pro. Des utilisateurs le font tourner sur un Mac mini M4 Pro et un MacBook Pro M6.</span>',
 '<b>Tu Mac</b><span>Apple Silicon, macOS 14 o posterior, Liquid Glass en macOS 26. Probado en un MacBook Pro con M2 Pro. Hay usuarios que lo usan en un Mac mini con M4 Pro y un MacBook Pro con M6.</span>',
 '<b>対応Mac</b><span>Apple Silicon、macOS 14以降、macOS 26ではLiquid Glass。M2 Pro搭載MacBook Proで動作確認済み。M4 Pro搭載Mac miniやM6搭載MacBook Proでの動作報告もあります。</span>',
 '<b>지원 Mac</b><span>Apple Silicon, macOS 14 이상, macOS 26에서는 Liquid Glass. M2 Pro MacBook Pro에서 테스트했습니다. M4 Pro Mac mini와 M6 MacBook Pro에서도 작동한다는 사용자 보고가 있습니다.</span>',
 '<b>你的 Mac</b><span>Apple 芯片，macOS 14 或更高版本，macOS 26 上为液态玻璃效果。已在 M2 Pro MacBook Pro 上测试。也有用户在 M4 Pro Mac mini 和 M6 MacBook Pro 上使用。</span>'),
'<b>First launch</b><span>The app is not notarized by Apple yet, so macOS warns you. If you still want to run it, open it once, then choose Open Anyway in System Settings under Privacy &amp; Security.</span>': (
 '<b>Erster Start</b><span>Die App ist noch nicht von Apple notarisiert, darum warnt macOS. Wenn du sie trotzdem willst: einmal öffnen, dann in den Systemeinstellungen unter Datenschutz &amp; Sicherheit «Trotzdem öffnen» wählen.</span>',
 '<b>Premier lancement</b><span>L’app n’est pas encore notarisée par Apple, donc macOS vous avertit. Pour la lancer quand même, ouvrez-la une fois, puis choisissez « Ouvrir quand même » dans Réglages Système, Confidentialité et sécurité.</span>',
 '<b>Primer arranque</b><span>La app aún no está notarizada por Apple, por eso macOS avisa. Si quieres usarla igualmente, ábrela una vez y elige «Abrir igualmente» en Ajustes del Sistema, Privacidad y seguridad.</span>',
 '<b>初回起動</b><span>まだAppleの公証を受けていないため、macOSが警告を出します。それでも使う場合は一度開き、システム設定の「プライバシーとセキュリティ」で「このまま開く」を選んでください。</span>',
 '<b>처음 실행</b><span>아직 Apple 공증을 받지 않아 macOS가 경고합니다. 그래도 사용하려면 한 번 연 뒤 시스템 설정의 개인정보 보호 및 보안에서 「그래도 열기」를 선택하세요.</span>',
 '<b>首次打开</b><span>本应用尚未经过 Apple 公证，因此 macOS 会发出警告。如仍要使用，请先打开一次，然后在系统设置的「隐私与安全性」中选择「仍要打开」。</span>'),
'<b>WhatCable</b><span>Also free, with far more detail. CablePeek is only the quick look when you plug in.</span>': (
 '<b>WhatCable</b><span>Auch gratis, mit viel mehr Details. CablePeek ist nur der schnelle Blick beim Einstecken.</span>',
 '<b>WhatCable</b><span>Gratuit aussi, avec bien plus de détails. CablePeek, c’est juste le coup d’œil au moment du branchement.</span>',
 '<b>WhatCable</b><span>También gratis, con mucho más detalle. CablePeek es solo el vistazo rápido al conectar.</span>',
 '<b>WhatCable</b><span>こちらも無料で、はるかに詳しい情報が見られます。CablePeekはつないだ瞬間にさっと確認するためのアプリです。</span>',
 '<b>WhatCable</b><span>역시 무료이며 훨씬 자세합니다. CablePeek은 꽂는 순간 빠르게 확인하는 용도입니다.</span>',
 '<b>WhatCable</b><span>同样免费，信息更详细。CablePeek 只是插入时的快速一瞥。</span>'),
'Free. No account, no email.': ('Gratis. Kein Konto, keine E-Mail.', 'Gratuit. Sans compte ni e-mail.', 'Gratis. Sin cuenta ni correo.', '無料。アカウントもメールも不要。', '무료. 계정도 이메일도 필요 없습니다.', '免费。无需账户，无需邮箱。'),
'Or with Homebrew:': ('Oder mit Homebrew:', 'Ou avec Homebrew :', 'O con Homebrew:', 'Homebrewでも：', 'Homebrew로도 설치:', '或使用 Homebrew：'),
'>Other ways to check a cable<': ('>Andere Wege, ein Kabel zu prüfen<', '>Autres façons de tester un câble<', '>Otras formas de comprobar un cable<', '>ケーブルを確認する他の方法<', '>케이블을 확인하는 다른 방법<', '>检查线缆的其他方法<'),
'>Slow external SSD<': ('>Langsame externe SSD<', '>SSD externe lent<', '>SSD externo lento<', '>外付けSSDが遅い<', '>외장 SSD가 느릴 때<', '>外置 SSD 很慢<'),
'>Slow charging<': ('>Langsames Laden<', '>Charge lente<', '>Carga lenta<', '>充電が遅い<', '>충전이 느릴 때<', '>充电很慢<'),
'>Thunderbolt or USB-C<': ('>Thunderbolt oder USB-C<', '>Thunderbolt ou USB-C<', '>Thunderbolt o USB-C<', '>ThunderboltとUSB-C<', '>Thunderbolt와 USB-C<', '>雷雳还是 USB-C<'),
'>Which cable to buy<': ('>Welches Kabel kaufen<', '>Quel câble acheter<', '>Qué cable comprar<', '>どのケーブルを買うか<', '>어떤 케이블을 살까<', '>该买哪根线<'),
'CablePeek is free. If it helps, you can ': ('CablePeek ist gratis. Wenn es dir hilft, kannst du ', 'CablePeek est gratuit. S’il vous aide, vous pouvez ', 'CablePeek es gratis. Si te ayuda, puedes ', 'CablePeekは無料です。役に立ったら', 'CablePeek은 무료입니다. 도움이 되었다면 ', 'CablePeek 免费。如果对你有帮助，可以'),
'>buy me a coffee</a>': ('>mir einen Kaffee spendieren</a>', '>m’offrir un café</a>', '>invitarme a un café</a>', '>コーヒーをおごってください</a>', '>커피 한 잔 사 주세요</a>', '>请我喝杯咖啡</a>'),
'Made in Switzerland. Not affiliated with Apple. This site counts visits and downloads without cookies or personal data.': (
 'Gemacht in der Schweiz. Nicht mit Apple verbunden. Diese Seite zählt Besuche und Downloads ohne Cookies und ohne persönliche Daten.',
 'Fait en Suisse. Sans lien avec Apple. Ce site compte visites et téléchargements sans cookies ni données personnelles.',
 'Hecho en Suiza. Sin relación con Apple. Este sitio cuenta visitas y descargas sin cookies ni datos personales.',
 'スイス製。Appleとは関係ありません。このサイトはCookieや個人データを使わずに訪問数とダウンロード数を数えています。',
 '스위스에서 만들었습니다. Apple과 관련이 없습니다. 이 사이트는 쿠키나 개인 정보 없이 방문과 다운로드 수만 셉니다.',
 '瑞士制作。与 Apple 无关。本站统计访问和下载次数，不使用 Cookie，不收集个人数据。'),
'Your download has started.': ('Der Download läuft.', 'Le téléchargement a commencé.', 'La descarga ha comenzado.', 'ダウンロードが始まりました。', '다운로드가 시작되었습니다.', '下载已开始。'),
'CablePeek is not notarized by Apple yet, so macOS warns you on first launch. To run it anyway:': (
 'CablePeek ist noch nicht von Apple notarisiert, darum warnt macOS beim ersten Start. So startest du es trotzdem:',
 'CablePeek n’est pas encore notarisé par Apple, donc macOS vous avertit au premier lancement. Pour l’ouvrir quand même :',
 'CablePeek aún no está notarizado por Apple, por eso macOS avisa la primera vez. Para abrirlo igualmente:',
 'CablePeekはまだAppleの公証を受けていないため、初回起動時にmacOSが警告します。それでも開くには：',
 'CablePeek은 아직 Apple 공증을 받지 않아 처음 실행할 때 macOS가 경고합니다. 그래도 열려면:',
 'CablePeek 尚未经过 Apple 公证，首次打开时 macOS 会警告。如仍要打开：'),
'Unzip it and open CablePeek once.': ('Entpacken und CablePeek einmal öffnen.', 'Décompressez et ouvrez CablePeek une fois.', 'Descomprime y abre CablePeek una vez.', '解凍してCablePeekを一度開きます。', '압축을 풀고 CablePeek을 한 번 엽니다.', '解压后打开一次 CablePeek。'),
'Go to System Settings, Privacy &amp; Security.': ('Systemeinstellungen öffnen, Datenschutz &amp; Sicherheit.', 'Allez dans Réglages Système, Confidentialité et sécurité.', 'Ve a Ajustes del Sistema, Privacidad y seguridad.', 'システム設定の「プライバシーとセキュリティ」を開きます。', '시스템 설정의 개인정보 보호 및 보안으로 갑니다.', '前往系统设置的「隐私与安全性」。'),
'Choose Open Anyway.': ('«Trotzdem öffnen» wählen.', 'Choisissez « Ouvrir quand même ».', 'Elige «Abrir igualmente».', '「このまま開く」を選びます。', '「그래도 열기」를 선택합니다.', '选择「仍要打开」。'),
'autofocus>Done<': ('autofocus>Fertig<', 'autofocus>OK<', 'autofocus>Listo<', 'autofocus>完了<', 'autofocus>완료<', 'autofocus>完成<'),
}

src = open('index.html').read()
if 'hreflang' in src: sys.exit('index.html ist schon übersetzt verlinkt: erst site_build.py laufen lassen')
missing = [k for k in T if k not in src]
if missing:
    sys.exit('FEHLT in index.html (Englisch geändert?): ' + ' | '.join(m[:60] for m in missing))

def alt(cur):
    links = ''.join(f'<link rel="alternate" hreflang="{HTML_LANG.get(l, "en")}" href="https://cablepeek.pages.dev/{"" if l == "en" else l + "/"}">' for l in ['en'] + LANGS)
    return links + '<link rel="alternate" hreflang="x-default" href="https://cablepeek.pages.dev/">' + f'<link rel="canonical" href="https://cablepeek.pages.dev/{"" if cur == "en" else cur + "/"}">'
def switch(cur):
    return '<div class="g">' + ' · '.join(NAMES[l] if l == cur else f'<a href="/{"" if l == "en" else l + "/"}">{NAMES[l]}</a>' for l in ['en'] + LANGS) + '</div>'

def finish(h, cur):
    for a in ['styles.css', 'check-usb-c-speed', 'usb-c-cable-for-mac', 'external-ssd-slow-mac', 'mac-charging-slowly', 'thunderbolt-vs-usb-c']:
        h = h.replace(f'href="{a}', f'href="/{a}')
    h = h.replace('</head>', alt(cur) + '</head>', 1)
    h = h.replace('<div class="w"><footer>', '<div class="w">' + switch(cur) + '<footer>', 1)
    return h

for i, l in enumerate(LANGS):
    h = src
    for k in sorted(T, key=len, reverse=True):
        h = h.replace(k, T[k][i])
    h = h.replace('<html lang="en">', f'<html lang="{HTML_LANG[l]}">', 1)
    os.makedirs(l, exist_ok=True)
    open(f'{l}/index.html', 'w').write(finish(h, l))
open('index.html', 'w').write(finish(src, 'en'))
print('ok', LANGS)
