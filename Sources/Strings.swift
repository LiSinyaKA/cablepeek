import Foundation

/// French, Spanish, Japanese and Korean texts, looked up by the English text.
/// Texts with values use %@ for each value, in the order they appear in English.
/// A text that is missing here stays English.
enum Extra {
    static let langs: Set<String> = ["fr", "es", "ja", "ko"]
    private static let order = ["fr", "es", "ja", "ko"]

    // English: [fr, es, ja, ko]
    private static let table: [(String, [String])] = [
        ("Eject: ", ["Éjecter : ", "Expulsar: ", "取り出す：", "꺼내기: "]),
        ("Eject", ["Éjecter", "Expulsar", "取り出す", "꺼내기"]),
        ("Ejecting …", ["Éjection …", "Expulsando …", "取り出し中…", "꺼내는 중…"]),
        ("Ejected, safe to unplug", ["Éjecté, vous pouvez débrancher", "Expulsado, ya puedes desconectar", "取り出し完了。抜いても安全です", "꺼냈습니다. 안전하게 분리할 수 있습니다"]),
        ("In use, not ejected", ["En cours d’utilisation, non éjecté", "En uso, no se ha expulsado", "使用中のため取り出せません", "사용 중이라 꺼내지 않았습니다"]),
        ("No data", ["Aucune donnée", "Sin datos", "データなし", "데이터 없음"]),
        ("Detecting …", ["Détection …", "Detectando …", "検出中…", "감지 중…"]),
        (", ", [", ", ", ", "、", ", "]),
        ("active", ["actif", "activo", "アクティブ", "액티브"]),
        ("passive", ["passif", "pasivo", "パッシブ", "패시브"]),
        ("about %@ m", ["environ %@ m", "unos %@ m", "約%@ m", "약 %@ m"]),
        ("over 7 m", ["plus de 7 m", "más de 7 m", "7 m以上", "7 m 이상"]),
        ("Can do %@ Hz. Change it in System Settings > Displays", ["Peut faire %@ Hz. À changer dans Réglages Système > Moniteurs", "Admite %@ Hz. Cámbialo en Ajustes del Sistema > Pantallas", "%@ Hzに対応。システム設定 > ディスプレイで変更できます", "%@Hz 지원. 시스템 설정 > 디스플레이에서 변경하세요"]),
        ("Display", ["Moniteur", "Pantalla", "ディスプレイ", "디스플레이"]),
        ("Glad CablePeek caught that.", ["Content que CablePeek l’ait repéré.", "Qué bien que CablePeek lo haya detectado.", "CablePeekが見つけられてよかったです。", "CablePeek이 찾아내서 다행입니다."]),
        ("CablePeek is free, with no ads and no tracking. If it helps, you can buy me a coffee. I'll only ask this once.", [
            "CablePeek est gratuit, sans publicité ni pistage. S’il vous aide, vous pouvez m’offrir un café. Je ne le demande qu’une fois.",
            "CablePeek es gratis, sin anuncios y sin rastreo. Si te ayuda, puedes invitarme a un café. Solo te lo pregunto esta vez.",
            "CablePeekは無料で、広告もトラッキングもありません。役に立ったらコーヒーをおごってください。お願いするのはこの一度だけです。",
            "CablePeek은 무료이며 광고도 추적도 없습니다. 도움이 되었다면 커피 한 잔 사 주세요. 이번 한 번만 여쭙니다."]),
        ("and %@ more", ["et %@ de plus", "y %@ más", "ほか%@件", "외 %@개"]),
        ("CablePeek: slow connection", ["CablePeek : connexion lente", "CablePeek: conexión lenta", "CablePeek：低速接続", "CablePeek: 느린 연결"]),
        ("You've been using CablePeek for a week.", ["Vous utilisez CablePeek depuis une semaine.", "Llevas una semana usando CablePeek.", "CablePeekを使い始めて1週間になりました。", "CablePeek을 사용한 지 일주일이 되었습니다."]),
        ("Buy me a coffee", ["M’offrir un café", "Invitarme a un café", "コーヒーをおごる", "커피 사 주기"]),
        ("No thanks", ["Non merci", "No, gracias", "今回はやめておく", "괜찮습니다"]),
        ("Diagnostics copied", ["Diagnostic copié", "Diagnóstico copiado", "診断情報をコピーしました", "진단 정보를 복사했습니다"]),
        ("Paste it into a GitHub issue. It contains the ports, device names and your Mac model, no serial numbers.", [
            "Collez-le dans une issue GitHub. Il contient les ports, le nom des appareils et le modèle de votre Mac, sans numéro de série.",
            "Pégalo en una issue de GitHub. Contiene los puertos, los nombres de los dispositivos y el modelo de tu Mac, sin números de serie.",
            "GitHubのissueに貼り付けてください。ポート、機器名、Macの機種が含まれます。シリアル番号は含まれません。",
            "GitHub 이슈에 붙여 넣으세요. 포트, 기기 이름, Mac 모델이 들어 있으며 일련번호는 없습니다."]),
        ("Open issue", ["Ouvrir une issue", "Abrir issue", "issueを開く", "이슈 열기"]),
        ("OK", ["OK", "OK", "OK", "확인"]),
        ("CablePeek %@ is up to date.", ["CablePeek %@ est à jour.", "CablePeek %@ está actualizado.", "CablePeek %@ は最新です。", "CablePeek %@은(는) 최신 버전입니다."]),
        ("Could not update.", ["Mise à jour impossible.", "No se pudo actualizar.", "アップデートできませんでした。", "업데이트하지 못했습니다."]),
        ("You can get the latest version from the website.", ["Vous trouverez la dernière version sur le site.", "Puedes descargar la última versión desde la web.", "最新版はWebサイトから入手できます。", "최신 버전은 웹사이트에서 받을 수 있습니다."]),
        ("Open page", ["Ouvrir la page", "Abrir página", "ページを開く", "페이지 열기"]),
        ("Cancel", ["Annuler", "Cancelar", "キャンセル", "취소"]),
        (": ", [" : ", ": ", "：", ": "]),
        ("no data", ["aucune donnée", "sin datos", "データなし", "데이터 없음"]),
        ("empty", ["libre", "libre", "空き", "비어 있음"]),
        (", charger up to %@ W", [", chargeur jusqu’à %@ W", ", cargador hasta %@ W", "、充電器は最大%@ W", ", 충전기 최대 %@ W"]),
        ("Charging", ["Charge", "Carga", "充電", "충전"]),
        ("Cable chip", ["Puce du câble", "Chip del cable", "ケーブルのチップ", "케이블 칩"]),
        ("No cable chip found", ["Aucune puce de câble trouvée", "No se encontró chip en el cable", "ケーブルのチップが見つかりません", "케이블 칩을 찾지 못했습니다"]),
        ("Show now", ["Afficher maintenant", "Mostrar ahora", "今すぐ表示", "지금 보기"]),
        ("Launch at login", ["Ouvrir à la connexion", "Abrir al iniciar sesión", "ログイン時に起動", "로그인 시 실행"]),
        ("Automatic updates", ["Mises à jour automatiques", "Actualizaciones automáticas", "自動アップデート", "자동 업데이트"]),
        ("Show edge markers", ["Afficher les repères au bord", "Mostrar marcas en el borde", "画面端の目印を表示", "가장자리 표시 보기"]),
        ("Check for updates (you have %@)", ["Rechercher des mises à jour (version %@)", "Buscar actualizaciones (tienes la %@)", "アップデートを確認（現在 %@）", "업데이트 확인 (현재 %@)"]),
        ("Copy diagnostics", ["Copier le diagnostic", "Copiar diagnóstico", "診断情報をコピー", "진단 정보 복사"]),
        ("Quit", ["Quitter", "Salir", "終了", "종료"]),
        ("SD card · %@ · 100 GB in about %@", ["Carte SD · %@ · 100 Go en %@ environ", "Tarjeta SD · %@ · 100 GB en unos %@", "SDカード · %@ · 100 GBを約%@", "SD 카드 · %@ · 100 GB 약 %@"]),
        ("SD card", ["Carte SD", "Tarjeta SD", "SDカード", "SD 카드"]),
        ("Port %@", ["Port %@", "Puerto %@", "ポート %@", "포트 %@"]),
        ("left", ["gauche", "izquierda", "左", "왼쪽"]),
        ("right", ["droite", "derecha", "右", "오른쪽"]),
        ("back", ["arrière", "detrás", "奥", "뒤"]),
        ("front", ["avant", "delante", "手前", "앞"]),
        ("middle", ["milieu", "centro", "中央", "가운데"]),
        (" ", [" ", " ", "", " "]),
        ("s", ["s", "s", "秒", "초"]),
        ("min", ["min", "min", "分", "분"]),
        ("h", ["h", "h", "時間", "시간"]),
        (" · charging at %@ W", [" · charge à %@ W", " · cargando a %@ W", " · %@ Wで充電中", " · %@ W로 충전 중"]),
        ("%@ · 100 GB in about %@", ["%@ · 100 Go en %@ environ", "%@ · 100 GB en unos %@", "%@ · 100 GBを約%@", "%@ · 100 GB 약 %@"]),
        ("Thunderbolt / USB4 connected", ["Thunderbolt / USB4 connecté", "Thunderbolt / USB4 conectado", "Thunderbolt / USB4 接続中", "Thunderbolt / USB4 연결됨"]),
        ("PD charger", ["Chargeur PD", "Cargador PD", "PD充電器", "PD 충전기"]),
        ("Slow charger", ["Chargeur lent", "Cargador lento", "低速の充電器", "느린 충전기"]),
        (" · cable limits it to %@ W", [" · le câble limite à %@ W", " · el cable lo limita a %@ W", " · ケーブルが%@ Wに制限", " · 케이블이 %@ W로 제한"]),
        ("Cable or power only · cable up to %@", ["Câble ou alimentation seule · câble jusqu’à %@", "Solo cable o alimentación · cable hasta %@", "ケーブルまたは電源のみ · ケーブルは最大%@", "케이블 또는 전원만 · 케이블 최대 %@"]),
        ("No data device detected", ["Aucun appareil de données détecté", "No se detectó ningún dispositivo de datos", "データ機器は検出されません", "데이터 기기가 감지되지 않았습니다"]),
        ("This cable is USB 2 only", ["Ce câble ne fait que de l’USB 2", "Este cable solo es USB 2", "このケーブルはUSB 2のみ", "이 케이블은 USB 2 전용입니다"]),
        ("Cable can do more. Check plug or device", ["Le câble peut faire mieux. Vérifiez la prise ou l’appareil", "El cable puede dar más. Revisa el conector o el dispositivo", "ケーブルはもっと速く使えます。プラグか機器を確認してください", "케이블은 더 빠를 수 있습니다. 플러그나 기기를 확인하세요"]),
        ("Bottleneck: cable, plug or device", ["Goulot : câble, prise ou appareil", "Cuello de botella: cable, conector o dispositivo", "ボトルネック：ケーブル、プラグ、機器", "병목: 케이블, 플러그 또는 기기"]),
        ("USB device", ["Appareil USB", "Dispositivo USB", "USB機器", "USB 기기"]),
    ]

    private static let exact: [String: [String]] = Dictionary(table.filter { !$0.0.contains("%@") }, uniquingKeysWith: { a, _ in a })
    private static let patterns: [(NSRegularExpression, [String])] = table.filter { $0.0.contains("%@") }.compactMap { key, t in
        let parts = key.components(separatedBy: "%@").map(NSRegularExpression.escapedPattern(for:))
        guard let re = try? NSRegularExpression(pattern: "^" + parts.joined(separator: "(.*?)") + "$", options: [.dotMatchesLineSeparators]) else { return nil }
        return (re, t)
    }

    static func translate(_ en: String, _ lang: String) -> String {
        guard let i = order.firstIndex(of: lang) else { return en }
        if let t = exact[en] { return t[i] }
        let range = NSRange(en.startIndex..., in: en)
        for (re, t) in patterns {
            guard let m = re.firstMatch(in: en, range: range) else { continue }
            var out = t[i]
            for g in 1..<m.numberOfRanges {
                guard let r = Range(m.range(at: g), in: en), let p = out.range(of: "%@") else { break }
                out.replaceSubrange(p, with: en[r])
            }
            return out
        }
        return en
    }
}
