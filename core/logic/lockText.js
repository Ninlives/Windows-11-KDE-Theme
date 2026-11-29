// SPDX-License-Identifier: GPL-3.0-or-later
.pragma library

// The session greeter and post-login splash can start before user locale catalogs
// are loaded. Prefer any already-translated KDE string, and otherwise supply the
// official Windows 11 translation for mainstream system languages.
const catalogs = {
    zh_cn: {
        "Unlocking failed": "密码不正确，请再试一次。",
        "Caps Lock is on": "大写锁定已开启",
        "Sleep": "睡眠",
        "Hibernate": "休眠",
        "Shut down": "关机",
        "Restart": "重启",
        "Power": "电源",
        "Password": "密码",
        "Show password": "显示密码",
        "Sign in": "登录",
        "Welcome": "欢迎",
        "(or scan your fingerprint on the reader)": "（或扫描你的指纹）",
        "(or scan your smartcard)": "（或扫描你的智能卡）",
        "Accessibility": "辅助功能",
        "Network": "网络"
    },
    zh_tw: {
        "Unlocking failed": "密碼不正確，請再試一次。",
        "Caps Lock is on": "Caps Lock 已開啟",
        "Sleep": "睡眠",
        "Hibernate": "休眠",
        "Shut down": "關機",
        "Restart": "重新啟動",
        "Power": "電源",
        "Password": "密碼",
        "Show password": "顯示密碼",
        "Sign in": "登入",
        "Welcome": "歡迎",
        "(or scan your fingerprint on the reader)": "（或掃描你的指紋）",
        "(or scan your smartcard)": "（或掃描你的智慧卡）",
        "Accessibility": "協助工具",
        "Network": "網路"
    },
    ja: {
        "Unlocking failed": "パスワードが正しくありません。もう一度入力してください。",
        "Caps Lock is on": "Caps Lock がオンになっています",
        "Sleep": "スリープ",
        "Hibernate": "休止状態",
        "Shut down": "シャットダウン",
        "Restart": "再起動",
        "Power": "電源",
        "Password": "パスワード",
        "Show password": "パスワードを表示",
        "Sign in": "サインイン",
        "Welcome": "ようこそ",
        "(or scan your fingerprint on the reader)": "（または指紋リーダーをスキャンしてください）",
        "(or scan your smartcard)": "（またはスマート カードをスキャンしてください）",
        "Accessibility": "アクセシビリティ",
        "Network": "ネットワーク"
    },
    ko: {
        "Unlocking failed": "암호가 올바르지 않습니다. 다시 시도하세요.",
        "Caps Lock is on": "Caps Lock이 켜져 있습니다",
        "Sleep": "절전",
        "Hibernate": "최대 절전 모드",
        "Shut down": "시스템 종료",
        "Restart": "다시 시작",
        "Power": "전원",
        "Password": "암호",
        "Show password": "암호 표시",
        "Sign in": "로그인",
        "Welcome": "환영합니다",
        "(or scan your fingerprint on the reader)": "(또는 지문 인식기에 지문을 스캔하세요)",
        "(or scan your smartcard)": "(또는 스마트 카드를 스캔하세요)",
        "Accessibility": "접근성",
        "Network": "네트워크"
    },
    de: {
        "Unlocking failed": "Das Kennwort ist falsch. Wiederholen Sie den Vorgang.",
        "Caps Lock is on": "Feststelltaste ist aktiviert",
        "Sleep": "Energie sparen",
        "Hibernate": "Ruhezustand",
        "Shut down": "Herunterfahren",
        "Restart": "Neu starten",
        "Power": "Ein/Aus",
        "Password": "Kennwort",
        "Show password": "Kennwort anzeigen",
        "Sign in": "Anmelden",
        "Welcome": "Willkommen",
        "Accessibility": "Barrierefreiheit",
        "Network": "Netzwerk"
    },
    fr: {
        "Unlocking failed": "Le mot de passe est incorrect. Réessayez.",
        "Caps Lock is on": "Verr. maj est activé",
        "Sleep": "Mettre en veille",
        "Hibernate": "Mettre en veille prolongée",
        "Shut down": "Arrêter",
        "Restart": "Redémarrer",
        "Power": "Marche/Arrêt",
        "Password": "Mot de passe",
        "Show password": "Afficher le mot de passe",
        "Sign in": "Se connecter",
        "Welcome": "Bienvenue",
        "Accessibility": "Accessibilité",
        "Network": "Réseau"
    },
    es: {
        "Unlocking failed": "La contraseña no es correcta. Inténtalo de nuevo.",
        "Caps Lock is on": "Bloq Mayús está activado",
        "Sleep": "Suspender",
        "Hibernate": "Hibernar",
        "Shut down": "Apagar",
        "Restart": "Reiniciar",
        "Power": "Inicio/apagado",
        "Password": "Contraseña",
        "Show password": "Mostrar contraseña",
        "Sign in": "Iniciar sesión",
        "Welcome": "Te damos la bienvenida",
        "Accessibility": "Accesibilidad",
        "Network": "Red"
    },
    ru: {
        "Unlocking failed": "Неправильный пароль. Повторите попытку.",
        "Caps Lock is on": "Включен Caps Lock",
        "Sleep": "Спящий режим",
        "Hibernate": "Гибернация",
        "Shut down": "Завершение работы",
        "Restart": "Перезагрузка",
        "Power": "Питание",
        "Password": "Пароль",
        "Show password": "Показать пароль",
        "Sign in": "Войти",
        "Welcome": "Добро пожаловать",
        "Accessibility": "Специальные возможности",
        "Network": "Сеть"
    },
    pt: {
        "Unlocking failed": "A senha está incorreta. Tente novamente.",
        "Caps Lock is on": "Caps Lock está ativado",
        "Sleep": "Suspender",
        "Hibernate": "Hibernar",
        "Shut down": "Desligar",
        "Restart": "Reiniciar",
        "Power": "Ligar/Desligar",
        "Password": "Senha",
        "Show password": "Mostrar senha",
        "Sign in": "Entrar",
        "Welcome": "Bem-vindo",
        "Accessibility": "Acessibilidade",
        "Network": "Rede"
    },
    it: {
        "Unlocking failed": "La password non è corretta. Riprova.",
        "Caps Lock is on": "BLOC MAIUSC è attivo",
        "Sleep": "Sospendi",
        "Hibernate": "Ibernazione",
        "Shut down": "Arresta il sistema",
        "Restart": "Riavvia il sistema",
        "Power": "Arresta",
        "Password": "Password",
        "Show password": "Mostra password",
        "Sign in": "Accedi",
        "Welcome": "Ti diamo il benvenuto",
        "Accessibility": "Accessibilità",
        "Network": "Rete"
    }
};

function resolveCatalogKey(raw) {
    const lang = String(raw || "").trim().toLowerCase().replace("-", "_");
    if (/^zh_(tw|hk|mo|hant)/.test(lang)) return "zh_tw";
    if (/^zh(?:_|$)/.test(lang)) return "zh_cn";
    const base = lang.split("_")[0];
    return catalogs[base] ? base : "";
}

function tr(source, translated, uiLanguage, localeName) {
    if (translated && translated !== source) return translated;
    const key = resolveCatalogKey(uiLanguage || localeName || "");
    return key && catalogs[key][source] ? catalogs[key][source] : source;
}
