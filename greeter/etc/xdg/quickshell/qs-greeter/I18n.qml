pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Traducciones del greeter (español / inglés) según el idioma del sistema.
Singleton {
    id: root

    property string localeFileLang: ""

    readonly property string lang: {
        const raw = [
            Quickshell.env("LC_ALL"),
            Quickshell.env("LC_MESSAGES"),
            Quickshell.env("LANG"),
            Qt.locale().name,
            root.localeFileLang
        ];
        for (const c of raw) {
            const s = String(c || "").trim().toLowerCase();
            if (s === "" || s === "c" || s === "posix" || s.startsWith("c.") || s.startsWith("c_"))
                continue;
            return s.startsWith("es") ? "es" : "en";
        }
        return "en";
    }

    readonly property bool isSpanish: root.lang === "es"

    FileView {
        path: "/etc/locale.conf"
        watchChanges: false
        printErrors: false
        onLoaded: {
            const m = String(text()).match(/^\s*LANG\s*=\s*"?([^\s"\n]+)"?/m);
            if (m && m[1])
                root.localeFileLang = m[1];
        }
    }

    readonly property var en: ({
        "Sin conexión con greetd (GREETD_SOCK)": "No connection to greetd (GREETD_SOCK)",
        "Cuenta local": "Local account",
        "greetd no está disponible (falta GREETD_SOCK)": "greetd is not available (GREETD_SOCK missing)",
        "No se encontró ningún usuario disponible": "No available user was found",
        "Introduce tu contraseña para continuar": "Enter your password to continue",
        "Inicio de sesión cancelado": "Sign-in cancelled",
        "No hay ninguna sesión gráfica disponible": "No graphical session available",
        "Iniciando %1…": "Starting %1…",
        "sesión": "session",
        "Se requiere una respuesta adicional no disponible": "An additional response is required but not available",
        "Contraseña incorrecta. Inténtalo de nuevo.": "Incorrect password. Try again.",
        "No se pudo iniciar la sesión: %1": "Could not start the session: %1",
        "error de greetd": "greetd error",
        "QUICKSHELL · INICIO DE SESIÓN": "QUICKSHELL · SIGN IN",
        "Elige tu sesión e inicia sesión": "Choose your session and sign in",
        "CUENTA": "ACCOUNT",
        "No se encontraron usuarios locales": "No local users found",
        "SESIÓN": "SESSION",
        "No se encontraron sesiones gráficas": "No graphical sessions found",
        "Contraseña": "Password",
        "Esc para cancelar": "Esc to cancel",
        "Intro para entrar  ·  ↑ ↓ cambia de sesión": "Enter to sign in  ·  ↑ ↓ change session",
        "Quickshell · Sesión gráfica": "Quickshell · Graphical session",
        "No se pudo interpretar la lista de usuarios/sesiones": "Could not parse the user/session list",
        "No se pudieron cargar usuarios y sesiones": "Could not load users and sessions"
    })

    function t(key) {
        let out = root.isSpanish ? String(key) : (root.en[key] !== undefined ? root.en[key] : String(key));
        if (arguments.length > 1) {
            for (let i = 1; i < arguments.length; i++)
                out = out.replace("%" + i, String(arguments[i]));
        }
        return out;
    }

    readonly property var months: root.isSpanish
        ? ["enero", "febrero", "marzo", "abril", "mayo", "junio",
            "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"]
        : ["January", "February", "March", "April", "May", "June",
            "July", "August", "September", "October", "November", "December"]

    readonly property var daysLong: root.isSpanish
        ? ["domingo", "lunes", "martes", "miércoles", "jueves", "viernes", "sábado"]
        : ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]

    function capitalize(s) {
        const str = String(s || "");
        return str.length > 0 ? str.charAt(0).toUpperCase() + str.slice(1) : str;
    }

    function longDate(d) {
        const day = root.daysLong[d.getDay()] || "";
        const month = root.months[d.getMonth()] || "";
        const label = root.isSpanish
            ? day + ", " + d.getDate() + " de " + month
            : root.capitalize(day) + ", " + root.capitalize(month) + " " + d.getDate();
        return root.capitalize(label);
    }

    function greeting(hour) {
        if (root.isSpanish) {
            if (hour < 6)
                return "Buenas noches";
            if (hour < 12)
                return "Buenos días";
            if (hour < 21)
                return "Buenas tardes";
            return "Buenas noches";
        }
        if (hour < 12)
            return "Good morning";
        if (hour < 18)
            return "Good afternoon";
        if (hour < 22)
            return "Good evening";
        return "Good night";
    }
}
