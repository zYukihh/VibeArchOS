#!/usr/bin/env python3
"""VibeArchOS: instalador todo-en-uno para Arch Linux / CachyOS.

Uso:
  # Desde el repo clonado:
  python3 install.py

  # Instalación en un comando (con el repo público):
  python3 <(curl -fsSL https://raw.githubusercontent.com/zYukihh/VibeArchOS/main/install.py)

Opciones:
  --dry-run        Muestra lo que haría sin modificar nada.
  --skip-packages  No instala paquetes del sistema (ya instalados).
  --skip-greeter   No instala/activa el greeter propio (qs-greeter).
  --repo-dir DIR   Clona/actualiza el repo en DIR (por defecto ~/.local/share/VibeArchOS).

El script se ejecuta como tu usuario normal: solo pide sudo para pacman y para
el greeter del sistema. Instala dependencias oficiales, enlaza los dotfiles con
GNU Stow, crea el comando `vibe-update` y deja qs-greeter como greeter de greetd.
"""
from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
from pathlib import Path

REPO_URL = os.environ.get("VIBE_REPO_URL", "https://github.com/zYukihh/VibeArchOS.git")
BRANCH = os.environ.get("VIBE_BRANCH", "main")


def _detect_spanish() -> bool:
    raw = os.environ.get("LC_ALL") or os.environ.get("LC_MESSAGES") or os.environ.get("LANG") or ""
    return raw.strip().lower().startswith("es")


SPANISH = _detect_spanish()


def tr(es: str, en: str) -> str:
    """Devuelve el mensaje en español o inglés según el locale del sistema."""
    return es if SPANISH else en

PACKAGES = [
    # Base / Hyprland
    "hyprland",
    "quickshell",
    "greetd",
    "dbus",
    # Fuentes e iconos
    "adwaita-fonts",
    "ttf-jetbrains-mono-nerd",
    "noto-fonts-emoji",
    # Apps del escritorio
    "kitty",
    "fuzzel",
    "btop",
    "qt6ct",
    "stow",
    # Fondos y temas
    "mpvpaper",
    "ffmpeg",
    "ffmpegthumbnailer",
    "imagemagick",
    "jq",
    "python-pillow",
    # Capturas, grabación y portapapeles
    "grim",
    "slurp",
    "swash",
    "gpu-screen-recorder",
    "wl-clipboard",
    # Audio, brillo, red, notificaciones y polkit
    "wireplumber",
    "playerctl",
    "ddcutil",
    "polkit",
    "libnotify",
    "zenity",
    "network-manager-applet",
    "nm-connection-editor",
    "blueman",
    "pavucontrol",
    # Utilidades
    "git",
    "curl",
]

OPTIONAL_AUR = ["helium-browser-bin", "legcord"]


class Ctx:
    def __init__(self, args: argparse.Namespace):
        self.args = args
        self.dry = bool(args.dry_run)

    def say(self, msg: str = ""):
        print(msg, flush=True)

    def step(self, title: str):
        self.say()
        self.say(f"\033[1;31m▸\033[0m \033[1m{title}\033[0m")

    def run(self, cmd: list[str], cwd: Path | None = None, check: bool = True, dry_echo: bool = True):
        printable = " ".join(str(c) for c in cmd)
        if self.dry and dry_echo:
            self.say(f"  [dry-run] $ {printable}")
            return 0
        if dry_echo:
            self.say(f"  $ {printable}")
        try:
            proc = subprocess.run(cmd, cwd=str(cwd) if cwd else None)
        except FileNotFoundError:
            if check:
                self.say(f"Error: no se encontró el comando '{cmd[0]}'.")
                sys.exit(1)
            return 127
        if check and proc.returncode != 0:
            self.say(f"Error: el comando terminó con código {proc.returncode}.")
            sys.exit(proc.returncode)
        return proc.returncode


def is_arch() -> bool:
    try:
        text = Path("/etc/os-release").read_text(encoding="utf-8", errors="replace").lower()
    except OSError:
        return False
    return ("id=arch" in text) or ("id_like=" in text and "arch" in text)


def inside_repo(path: Path) -> bool:
    return (path / "install.sh").is_file() and (path / "hypr").is_dir() and (path / "quickshell").is_dir()


def current_repo_dir() -> Path | None:
    raw = globals().get("__file__")
    candidates: list[Path] = []
    if raw:
        try:
            candidates.append(Path(raw).resolve().parent)
        except (OSError, RuntimeError):
            pass
    candidates.append(Path.cwd())
    for cand in candidates:
        if inside_repo(cand):
            return cand
    return None


def locate_repo(ctx: Ctx) -> Path:
    repo = current_repo_dir()
    if repo is not None and not ctx.args.repo_dir:
        ctx.say(tr(f"Usando el repositorio local: {repo}", f"Using local repository: {repo}"))
        return repo

    target = Path(ctx.args.repo_dir).expanduser() if ctx.args.repo_dir else (Path.home() / ".local/share/VibeArchOS")
    if inside_repo(target):
        ctx.say(tr(f"Repositorio ya presente en {target}", f"Repository already present at {target}"))
        if (target / ".git").exists():
            ctx.say(tr("Actualizando repositorio…", "Updating repository…"))
            if not ctx.dry:
                subprocess.run(["git", "-C", str(target), "pull", "--ff-only"], check=False)
        return target

    if target.exists() and any(target.iterdir()):
        ctx.say(tr(f"Error: {target} existe y no es un repositorio de VibeArchOS.", f"Error: {target} exists and is not a VibeArchOS repository."))
        ctx.say(tr("Muévelo o usa --repo-dir con otra ruta.", "Move it or use --repo-dir with another path."))
        sys.exit(1)

    ctx.step(tr("Descargando VibeArchOS", "Downloading VibeArchOS"))
    target.parent.mkdir(parents=True, exist_ok=True)
    if ctx.dry:
        ctx.run(["git", "clone", "--depth", "1", "--branch", BRANCH, REPO_URL, str(target)], check=False)
        return target
    rc = ctx.run(["git", "clone", "--depth", "1", "--branch", BRANCH, REPO_URL, str(target)], check=False)
    if rc != 0 or not inside_repo(target):
        ctx.say()
        ctx.say(tr("No se pudo clonar el repositorio.", "Could not clone the repository."))
        ctx.say(tr("Si el repo aún es privado, autentica Git primero (por ejemplo: sudo pacman -S github-cli && gh auth login)", "If the repo is still private, authenticate Git first (for example: sudo pacman -S github-cli && gh auth login)"))
        ctx.say(tr("o clónalo a mano y ejecuta: python3 <ruta>/VibeArchOS/install.py", "or clone it manually and run: python3 <path>/VibeArchOS/install.py"))
        sys.exit(1)
    return target


def installed_packages() -> set[str]:
    if not shutil.which("pacman"):
        return set()
    proc = subprocess.run(["pacman", "-Qq"], capture_output=True, text=True)
    return set(proc.stdout.split())


def missing_packages() -> list[str]:
    missing = []
    for pkg in PACKAGES:
        # pacman -T comprueba también paquetes que "provides" (p. ej. blueman-git).
        rc = subprocess.run(["pacman", "-T", pkg], capture_output=True).returncode
        if rc != 0:
            missing.append(pkg)
    return missing


def install_packages(ctx: Ctx):
    ctx.step(tr("Dependencias del sistema", "System dependencies"))
    if ctx.args.skip_packages:
        ctx.say(tr("Omitido (--skip-packages).", "Skipped (--skip-packages)."))
        return
    if not shutil.which("pacman"):
        ctx.say(tr("Aviso: no se encontró pacman; instala las dependencias a mano (ver README).", "Warning: pacman not found; install the dependencies manually (see README)."))
        return
    missing = missing_packages()
    if not missing:
        ctx.say(tr("Todas las dependencias oficiales ya están instaladas.", "All official dependencies are already installed."))
    else:
        ctx.say(tr(f"Faltan {len(missing)} paquetes: {' '.join(missing)}", f"Missing {len(missing)} packages: {' '.join(missing)}"))
        if not shutil.which("sudo"):
            ctx.say(tr("Error: hace falta sudo para instalar los paquetes con pacman.", "Error: sudo is required to install packages with pacman."))
            sys.exit(1)
        ctx.run(["sudo", "pacman", "-S", "--needed", "--noconfirm", *missing])

    # Apps opcionales de AUR (Helium, Legcord): solo si hay helper y no es dry-run.
    aur = shutil.which("yay") or shutil.which("paru")
    if aur:
        have = installed_packages()
        optional_missing = [p for p in OPTIONAL_AUR if p not in have]
        if optional_missing:
            ctx.say(tr(f"Instalando apps opcionales con {Path(aur).name}: {' '.join(optional_missing)} (mejor esfuerzo)…", f"Installing optional apps with {Path(aur).name}: {' '.join(optional_missing)} (best effort)…"))
            ctx.run([aur, "-S", "--needed", "--noconfirm", *optional_missing], check=False)
    else:
        ctx.say(tr("Apps opcionales (Helium, Legcord): instálalas cuando quieras con tu helper de AUR (yay -S helium-browser-bin legcord).", "Optional apps (Helium, Legcord): install them anytime with your AUR helper (yay -S helium-browser-bin legcord)."))


def run_dotfiles(ctx: Ctx, repo: Path):
    ctx.step(tr("Enlazando dotfiles (GNU Stow)", "Linking dotfiles (GNU Stow)"))
    if not ctx.dry:
        (repo / "update.sh").chmod(0o755)
    ctx.run(["bash", str(repo / "install.sh")], cwd=repo)

    # Comando de actualización: ~/.local/bin/vibe-update -> repo/update.sh
    ctx.say(tr("  Creando comando de actualización: vibe-update", "  Creating update command: vibe-update"))
    if not ctx.dry:
        link = Path.home() / ".local/bin/vibe-update"
        link.parent.mkdir(parents=True, exist_ok=True)
        target = repo / "update.sh"
        if link.is_symlink() or not link.exists():
            if link.is_symlink():
                link.unlink()
            link.symlink_to(target)
        else:
            ctx.say(tr(f"  Aviso: {link} ya existe y no es un enlace; no se sobrescribe.", f"  Warning: {link} already exists and is not a symlink; leaving it untouched."))


def run_greeter(ctx: Ctx, repo: Path):
    ctx.step(tr("Greeter propio (qs-greeter) y greetd", "Built-in greeter (qs-greeter) and greetd"))
    if ctx.args.skip_greeter:
        ctx.say(tr("Omitido (--skip-greeter).", "Skipped (--skip-greeter)."))
        return
    if not shutil.which("sudo"):
        ctx.say(tr("Error: hace falta sudo para instalar el greeter del sistema.", "Error: sudo is required to install the system greeter."))
        sys.exit(1)
    ctx.run(["sudo", "bash", str(repo / "greeter/install.sh")], cwd=repo)
    ctx.run(["sudo", "systemctl", "enable", "greetd.service"], check=False)


def main():
    parser = argparse.ArgumentParser(
        description=tr("Instalador todo-en-uno de VibeArchOS (Arch/CachyOS + Hyprland + Quickshell).", "VibeArchOS all-in-one installer (Arch/CachyOS + Hyprland + Quickshell)."),
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    parser.add_argument("--dry-run", action="store_true", help=tr("Muestra las acciones sin ejecutarlas.", "Show actions without running them."))
    parser.add_argument("--skip-packages", action="store_true", help=tr("No instala paquetes con pacman.", "Do not install packages with pacman."))
    parser.add_argument("--skip-greeter", action="store_true", help=tr("No instala el greeter del sistema.", "Do not install the system greeter."))
    parser.add_argument("--repo-dir", help=tr("Directorio donde clonar/actualizar VibeArchOS.", "Directory where VibeArchOS is cloned/updated."))
    args = parser.parse_args()
    ctx = Ctx(args)

    if os.geteuid() == 0:
        ctx.say(tr("No ejecutes este instalador como root. Usa tu usuario normal; él pedirá sudo cuando haga falta.", "Do not run this installer as root. Use your normal user; it will ask for sudo when needed."))
        sys.exit(1)

    ctx.say(tr("\033[1mVibeArchOS\033[0m · instalador todo-en-uno", "\033[1mVibeArchOS\033[0m · all-in-one installer"))
    if not is_arch():
        ctx.say(tr("Aviso: este instalador está pensado para Arch Linux / CachyOS. Continúo, pero algunas cosas pueden fallar.", "Warning: this installer targets Arch Linux / CachyOS. Continuing, but some things may fail."))

    repo = locate_repo(ctx)
    install_packages(ctx)
    run_dotfiles(ctx, repo)
    run_greeter(ctx, repo)

    ctx.say()
    ctx.say(tr("\033[1;32m✓ VibeArchOS instalado.\033[0m", "\033[1;32m✓ VibeArchOS installed.\033[0m"))
    ctx.say()
    ctx.say(tr("Siguientes pasos:", "Next steps:"))
    ctx.say(tr("  1. Reinicia el equipo para entrar desde el greeter propio (qs-greeter).", "  1. Reboot to sign in through the built-in greeter (qs-greeter)."))
    ctx.say(tr("  2. Al entrar en Hyprland se aplican fondos y paleta automáticamente.", "  2. Wallpapers and palette are applied automatically when Hyprland starts."))
    ctx.say(tr("     Si no, ejecuta: ~/.local/bin/wallpaper-apply --all", "     Otherwise run: ~/.local/bin/wallpaper-apply --all"))
    ctx.say(tr("  3. Prueba: Super+W (fondos), Super+R (centro de control), Super+Z (ajustes).", "  3. Try: Super+W (wallpapers), Super+R (control center), Super+Z (settings)."))
    ctx.say(tr("  4. Para actualizar más adelante: vibe-update", "  4. To update later: vibe-update"))
    ctx.say(tr("  5. Documentación completa: " + str(repo / "README.md") + " y DOCUMENTACION.txt", "  5. Full documentation: " + str(repo / "README.md") + " and DOCUMENTACION.txt"))
    ctx.say()


if __name__ == "__main__":
    main()
