# i18n.sh: ayuda para mensajes bilingües (español / inglés) en los scripts.
# Uso: vibe_msg "texto en español" "text in English"
vibe_msg() {
    _vibe_lang="${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}"
    case "$_vibe_lang" in
        es|es_*|ES|ES_*) printf '%s' "$1" ;;
        *) printf '%s' "$2" ;;
    esac
}
