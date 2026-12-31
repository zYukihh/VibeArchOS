pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Internacionalización del shell (español / inglés). Detecta el idioma del
// sistema (LC_ALL/LC_MESSAGES/LANG, Qt.locale() y /etc/locale.conf) y expone
// t(clave, ...args): las claves son el texto en español y el diccionario EN
// contiene su traducción. Si el idioma del sistema es español, se devuelve la
// propia clave; si es cualquier otro, inglés.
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

    // ------------------------------------------------------------------
    // Diccionario español (clave) -> inglés
    // ------------------------------------------------------------------
    readonly property var en: ({
        // Paneles / títulos
        "Centro de control": "Control Center",
        "Ajustes": "Settings",
        "Ajustes del shell": "Shell Settings",
        "Reproductor": "Player",
        "Notificaciones": "Notifications",
        "Notificación": "Notification",
        "Portapapeles": "Clipboard",
        "Sesión": "Session",
        "Ventanas": "Windows",
        "Notas": "Notes",
        "Monitor": "Monitor",
        "Monitor del sistema": "System Monitor",
        "Fondos de pantalla": "Wallpapers",
        "Fondos": "Wallpapers",
        "CALENDARIO": "CALENDAR",
        "AUDIO": "AUDIO",
        "RED WI-FI": "WI-FI",
        "BLUETOOTH": "BLUETOOTH",
        "APARIENCIA": "APPEARANCE",
        "SISTEMA": "SYSTEM",
        "ATAJOS": "SHORTCUTS",
        "QUICKSHELL": "QUICKSHELL",

        // Centro de control
        "Wi-Fi": "Wi-Fi",
        "Bluetooth": "Bluetooth",
        "No molestar": "Do not disturb",
        "Sonido": "Sound",
        "Silencio": "Muted",
        "Mezclador": "Mixer",
        "Redes": "Network",
        "Redes…": "Networks…",
        "Dispositivos…": "Devices…",
        "Audio": "Audio",
        "Wi-Fi desactivado": "Wi-Fi is off",
        "Conectado a %1": "Connected to %1",
        "Conectada": "Connected",
        "Guardada": "Saved",
        "Conectado": "Connected",
        "Desconectar": "Disconnect",
        "Conectar": "Connect",
        "Emparejado": "Paired",
        "Disponible": "Available",
        "Dispositivo": "Device",
        "Sin adaptador Bluetooth": "No Bluetooth adapter",
        "Activado · %1": "On · %1",
        "Desactivado": "Off",
        "Contraseña de «%1»": "Password for “%1”",
        "No se pudo conectar: %1": "Could not connect: %1",
        "Cancelar": "Cancel",

        // Sistema / monitor
        "CPU": "CPU",
        "MEMORIA": "MEMORY",
        "TEMPERATURA": "TEMPERATURE",
        "CPU · 70 S": "CPU · 70S",
        "RAM · 70 S": "RAM · 70S",
        "CARGA 1 MIN": "LOAD 1 MIN",
        "SWAP": "SWAP",
        "PROCESOS": "PROCESSES",
        "NÚCLEOS": "CORES",
        "EN VIVO": "LIVE",
        "encendido %1": "up %1",

        // Reproductor
        "REPRODUCIENDO": "PLAYING",
        "EN PAUSA": "PAUSED",
        "Sin reproducción": "Nothing playing",
        "Compatible con cualquier reproductor MPRIS": "Works with any MPRIS player",
        "Sin título": "Untitled",
        "Acción": "Action",
        "Hoy": "Today",

        // Portapapeles / notas / notificaciones
        "Limpiar": "Clear",
        "Buscar en el historial…": "Search history…",
        "Historial vacío": "History is empty",
        "Sin resultados": "No results",
        "%1 elementos": "%1 items",
        "Imagen · ": "Image · ",
        "No molestar está activado": "Do not disturb is on",
        "Sin notificaciones": "No notifications",
        "Vaciar": "Clear all",
        "%1 nota": "%1 note",
        "%1 notas": "%1 notes",
        "Escribe una nota y pulsa Intro…": "Write a note and press Enter…",
        "Editar nota…": "Edit note…",
        "Guardar": "Save",
        "Añadir": "Add",
        "Editando nota #%1 · Esc para cancelar": "Editing note #%1 · Esc to cancel",
        "Sin notas guardadas": "No saved notes",
        "CLIC EN UNA NOTA PARA COPIARLA": "CLICK A NOTE TO COPY IT",

        // Sesión
        "USUARIO · %1": "USER · %1",
        "Bloquear": "Lock",
        "Suspender": "Suspend",
        "bloquea": "locks",
        "Cerrar sesión": "Log out",
        "Reiniciar": "Restart",
        "Apagar": "Power off",
        "%1 en %2 s…": "%1 in %2 s…",

        // Ajustes
        "Paleta del fondo": "Wallpaper palette",
        "Regenerar tema": "Regenerate theme",
        "Elegir fondo…": "Choose wallpaper…",
        "Mostrar barra": "Show bar",
        "Lanzador (Fuzzel)": "Launcher (Fuzzel)",
        "Recargar el shell": "Reload shell",
        "Mostrar/ocultar barra": "Toggle bar",
        "Bloquear pantalla": "Lock screen",
        "Captura completa": "Full screenshot",
        "Captura de área": "Area screenshot",
        "Selector de color": "Color picker",
        "Selector de fondos": "Wallpaper picker",
        "Grabar pantalla": "Record screen",

        // Selector de ventanas
        "↑ ↓ MOVER  ·  INTRO ENFOCAR  ·  ESC CERRAR": "↑ ↓ MOVE  ·  ENTER FOCUS  ·  ESC CLOSE",
        "No hay ventanas abiertas": "No open windows",

        // Fondos
        "Aleatorio": "Random",
        "Añadir…": "Add…",
        "Buscando fondos y generando miniaturas…": "Scanning wallpapers and generating thumbnails…",
        "No hay fondos en esta categoría": "No wallpapers in this category",
        "Usa «Añadir…» o copia vídeos/imágenes a ~/.config/wallpapers/custom": "Use “Add…” or copy videos/images to ~/.config/wallpapers/custom",
        "Aplicando…": "Applying…",
        "Aplicar fondo": "Apply wallpaper",
        "Elegir fondo(s)": "Choose wallpaper(s)",
        "Fondos | *.mp4 *.webm *.mkv *.mov *.jpg *.jpeg *.png *.webp *.gif *.bmp *.avif": "Wallpapers | *.mp4 *.webm *.mkv *.mov *.jpg *.jpeg *.png *.webp *.gif *.bmp *.avif",
        "el monitor actual": "current display",
        "Clic en una miniatura para aplicarla a %1 y regenerar la paleta": "Click a thumbnail to apply it to %1 and regenerate the palette",
        "%1 fondo": "%1 wallpaper",
        "%1 fondos": "%1 wallpapers",
        " · monitor %1": " · display %1",
        " · aplicando y generando paleta…": " · applying and generating palette…",
        "PALETA · ": "PALETTE · ",

        // OSD
        "VOLUMEN": "VOLUME",
        "BRILLO": "BRIGHTNESS",
        "MICRÓFONO": "MICROPHONE",
        "SILENCIO": "MUTED",

        // Bloqueo
        "Contraseña": "Password",
        "Comprobando…": "Checking…",
        "Desbloquear": "Unlock",
        "Contraseña incorrecta": "Incorrect password",
        "Error de autenticación": "Authentication error",
        "Esc para cancelar el bloqueo · Intro para desbloquear": "Esc to cancel lock · Enter to unlock",
        "Intro para desbloquear · Esc para borrar": "Enter to unlock · Esc to clear",

        // Polkit
        "Se requiere autenticación": "Authentication required",
        "Aceptar": "Accept",
        "Autenticación fallida. Inténtalo de nuevo.": "Authentication failed. Try again.",
        "No se pudo enviar la respuesta": "Could not send response",

        // Errores de servicios
        "No se pudo leer la lista de fondos": "Could not read the wallpaper list",
        "No se pudo aplicar el fondo": "Could not apply the wallpaper"
    })

    function t(key) {
        let out = root.isSpanish ? String(key) : (root.en[key] !== undefined ? root.en[key] : String(key));
        if (arguments.length > 1) {
            for (let i = 1; i < arguments.length; i++)
                out = out.replace("%" + i, String(arguments[i]));
        }
        return out;
    }

    // ------------------------------------------------------------------
    // Fechas / meses / días según idioma
    // ------------------------------------------------------------------
    readonly property var months: root.isSpanish
        ? ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio",
            "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"]
        : ["January", "February", "March", "April", "May", "June",
            "July", "August", "September", "October", "November", "December"]

    readonly property var monthsShort: root.isSpanish
        ? ["ene", "feb", "mar", "abr", "may", "jun", "jul", "ago", "sep", "oct", "nov", "dic"]
        : ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

    readonly property var daysLong: root.isSpanish
        ? ["domingo", "lunes", "martes", "miércoles", "jueves", "viernes", "sábado"]
        : ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]

    readonly property var daysShort: root.isSpanish
        ? ["dom", "lun", "mar", "mié", "jue", "vie", "sáb"]
        : ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    readonly property var weekInitials: root.isSpanish
        ? ["L", "M", "X", "J", "V", "S", "D"]
        : ["M", "T", "W", "T", "F", "S", "S"]

    function capitalize(s) {
        const str = String(s || "");
        return str.length > 0 ? str.charAt(0).toUpperCase() + str.slice(1) : str;
    }

    function shortDate(d) {
        const day = root.daysShort[d.getDay()] || "";
        const month = root.monthsShort[d.getMonth()] || "";
        return root.capitalize(day + " " + d.getDate() + " " + month);
    }

    function longDate(d) {
        const day = root.daysLong[d.getDay()] || "";
        const month = (root.months[d.getMonth()] || "").toLowerCase();
        const label = root.isSpanish
            ? day + ", " + d.getDate() + " de " + month
            : root.capitalize(day) + ", " + root.capitalize(month) + " " + d.getDate();
        return root.capitalize(label);
    }

    function monthYear(year, month) {
        return (root.months[month] || "") + " " + year;
    }

    function dateFooter(d) {
        const month = (root.months[d.getMonth()] || "").toLowerCase();
        return root.isSpanish
            ? root.capitalize(root.daysLong[d.getDay()] + ", " + d.getDate() + " de " + month + " de " + d.getFullYear())
            : root.capitalize(root.daysLong[d.getDay()]) + ", " + root.capitalize(month) + " " + d.getDate() + ", " + d.getFullYear();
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
