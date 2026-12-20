#!/usr/bin/env python3
"""Read-only JSON diagnostic collector for the Diablo II Console Pi."""

from collections import deque
import configparser
import grp
import hashlib
import io
import json
import os
from pathlib import Path
import platform
import pwd
import shutil
import stat
from string import Template
import subprocess

TARGET_USER = "jasilynn"
COMMAND_TIMEOUT_SECS = 10
LOG_TAIL_LINES = 100

HOME_TEMPLATE = Template("/home/$user")
ERROR_TEMPLATE = Template("$kind: $detail")
INI_WRAPPER_TEMPLATE = Template("[$section]\n$body\n")
PROPERTY_FLAG_TEMPLATE = Template("--property=$properties")
UNIT_FLAG_TEMPLATE = Template("--unit=$unit")
LINES_FLAG_TEMPLATE = Template("--lines=$count")

SYSTEMCTL_PROPERTIES = (
    "Id,LoadState,ActiveState,SubState,Result,NRestarts,"
    "ExecMainStatus,ExecMainCode,MainPID,FragmentPath,DropInPaths,UnitFileState"
)

JOURNAL_FIELDS = (
    "__REALTIME_TIMESTAMP",
    "_SYSTEMD_UNIT",
    "SYSLOG_IDENTIFIER",
    "PRIORITY",
    "MESSAGE",
)

WATCHED_UNITS = (
    "getty@tty1.service",
    "display-manager.service",
    "lightdm.service",
    "plymouth-start.service",
    "plymouth-quit.service",
    "plymouth-quit-wait.service",
    "keyd.service",
    "d2-patch.timer",
    "d2-patch.service",
    "systemd-binfmt.service",
)

WATCHED_PROCS = frozenset(
    {
        "agetty",
        "login",
        "bash",
        "startx",
        "xinit",
        "Xorg",
        "X",
        "launch.sh",
        "install.sh",
        "box64",
        "wine",
        "wineserver",
        "keyd",
        "plymouthd",
        "lightdm",
        "labwc",
        "wayfire",
        "openbox",
        "pipewire",
        "wireplumber",
        "sshd",
        "Diablo II.exe",
    }
)

WATCHED_BINARIES = (
    "startx",
    "Xorg",
    "xinit",
    "box64",
    "keyd",
    "curl",
    "unzip",
    "glxinfo",
    "vcgencmd",
)


def render(template: Template, **values: object) -> str:
    return template.substitute(**values)


def format_error(exc: BaseException) -> str:
    return render(ERROR_TEMPLATE, kind=type(exc).__name__, detail=str(exc))


def run_command(args: list[str], timeout: int = COMMAND_TIMEOUT_SECS) -> dict:
    try:
        proc = subprocess.run(
            args,
            capture_output=True,
            text=True,
            timeout=timeout,
            check=False,
        )
        return {
            "command": args,
            "returncode": proc.returncode,
            "stdout": proc.stdout,
            "stderr": proc.stderr,
            "error": None,
        }
    except (OSError, subprocess.SubprocessError) as exc:
        return {
            "command": args,
            "returncode": None,
            "stdout": None,
            "stderr": None,
            "error": format_error(exc),
        }


def run_json_command(args: list[str], timeout: int = COMMAND_TIMEOUT_SECS) -> dict:
    result = run_command(args, timeout=timeout)
    if result["error"] or not result["stdout"]:
        return {
            "command": args,
            "returncode": result["returncode"],
            "data": None,
            "stderr": result["stderr"],
            "error": result["error"],
        }
    try:
        data = json.loads(result["stdout"])
        parse_error = None
    except json.JSONDecodeError as exc:
        data = None
        parse_error = format_error(exc)
    return {
        "command": args,
        "returncode": result["returncode"],
        "data": data,
        "stderr": result["stderr"],
        "error": parse_error,
    }


def run_ndjson_command(
    args: list[str],
    fields: tuple[str, ...],
    timeout: int = COMMAND_TIMEOUT_SECS,
) -> dict:
    result = run_command(args, timeout=timeout)
    if result["error"] or not result["stdout"]:
        return {
            "command": args,
            "returncode": result["returncode"],
            "entries": [],
            "stderr": result["stderr"],
            "error": result["error"],
        }
    entries = []
    parse_errors = []
    for line in io.StringIO(result["stdout"]):
        if line.isspace():
            continue
        try:
            record = json.loads(line)
            entries.append({key: record.get(key) for key in fields if key in record})
        except json.JSONDecodeError as exc:
            parse_errors.append(format_error(exc))
    return {
        "command": args,
        "returncode": result["returncode"],
        "entries": entries,
        "stderr": result["stderr"],
        "error": parse_errors or None,
    }


def parse_kv_text(text: str) -> dict:
    parser = configparser.ConfigParser(
        delimiters=("=",),
        interpolation=None,
        strict=False,
    )
    parser.optionxform = str
    try:
        parser.read_string(render(INI_WRAPPER_TEMPLATE, section="data", body=text))
        return dict(parser["data"])
    except configparser.Error as exc:
        return {"error": format_error(exc), "raw": text}


def read_lines(path: Path, max_lines: int | None = None) -> dict:
    if not path.exists():
        return {"path": str(path), "exists": False, "lines": [], "error": None}
    try:
        with path.open("r", encoding="utf-8", errors="replace") as handle:
            raw_lines = (
                list(deque(handle, maxlen=max_lines))
                if max_lines is not None
                else handle.readlines()
            )
        lines = [part for line in raw_lines for part in (line.splitlines() or [""])]
        return {"path": str(path), "exists": True, "lines": lines, "error": None}
    except OSError as exc:
        return {"path": str(path), "exists": True, "lines": [], "error": format_error(exc)}


def read_scalar_file(path: Path) -> str | None:
    if not path.exists():
        return None
    try:
        lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
        return lines[0] if lines else ""
    except OSError:
        return None


def resolve_owner(uid: int) -> str:
    try:
        return pwd.getpwuid(uid).pw_name
    except KeyError:
        return str(uid)


def resolve_group(gid: int) -> str:
    try:
        return grp.getgrgid(gid).gr_name
    except KeyError:
        return str(gid)


def inspect_path(
    path: Path,
    include_content: bool = False,
    list_dir: bool = False,
) -> dict:
    try:
        st = path.lstat()
    except FileNotFoundError:
        return {"path": str(path), "exists": False}
    except OSError as exc:
        return {"path": str(path), "exists": None, "error": format_error(exc)}

    is_symlink = stat.S_ISLNK(st.st_mode)
    info = {
        "path": str(path),
        "exists": True,
        "is_symlink": is_symlink,
        "symlink_target": str(path.readlink()) if is_symlink else None,
        "target_exists": path.exists(),
        "is_dir": path.is_dir(),
        "owner": resolve_owner(st.st_uid),
        "group": resolve_group(st.st_gid),
        "mode": oct(stat.S_IMODE(st.st_mode)),
        "size_bytes": st.st_size,
        "mtime_epoch": st.st_mtime,
    }

    if path.is_file():
        try:
            raw = path.read_bytes()
            info["sha256"] = hashlib.sha256(raw).hexdigest()
            info["has_crlf"] = b"\r\n" in raw
            if include_content:
                info["content_lines"] = raw.decode("utf-8", errors="replace").splitlines()
        except OSError as exc:
            info["read_error"] = format_error(exc)

    if list_dir and path.is_dir():
        try:
            info["entries"] = sorted(entry.name for entry in path.iterdir())
        except OSError as exc:
            info["entries_error"] = format_error(exc)

    return info


def collect_user_info(username: str) -> dict:
    try:
        entry = pwd.getpwnam(username)
    except KeyError as exc:
        return {"username": username, "exists": False, "error": format_error(exc)}

    groups = sorted(
        group.gr_name
        for group in grp.getgrall()
        if username in group.gr_mem or group.gr_gid == entry.pw_gid
    )
    return {
        "username": username,
        "exists": True,
        "uid": entry.pw_uid,
        "gid": entry.pw_gid,
        "home": entry.pw_dir,
        "shell": entry.pw_shell,
        "groups": groups,
    }


def collect_system_info(target_user: str) -> dict:
    try:
        os_release = platform.freedesktop_os_release()
    except OSError as exc:
        os_release = {"error": format_error(exc)}

    usage = shutil.disk_usage("/")
    default_target = run_command(["systemctl", "get-default"])
    system_state = run_command(["systemctl", "is-system-running"])

    return {
        "uname": platform.uname()._asdict(),
        "os_release": os_release,
        "python_version": platform.python_version(),
        "current_euid": os.geteuid(),
        "target_user": collect_user_info(target_user),
        "proc_cmdline": read_scalar_file(Path("/proc/cmdline")),
        "uptime": read_scalar_file(Path("/proc/uptime")),
        "default_target": (
            default_target["stdout"].splitlines()[0]
            if default_target["stdout"]
            else None
        ),
        "system_state": (
            system_state["stdout"].splitlines()[0]
            if system_state["stdout"]
            else None
        ),
        "disk_root": {
            "total_bytes": usage.total,
            "used_bytes": usage.used,
            "free_bytes": usage.free,
        },
    }


def collect_drm_connectors() -> list[dict]:
    drm_root = Path("/sys/class/drm")
    if not drm_root.exists():
        return []
    connectors = []
    for entry in sorted(drm_root.glob("card*-*")):
        status_path = entry / "status"
        if not status_path.exists():
            continue
        edid_path = entry / "edid"
        edid_size = 0
        if edid_path.exists():
            try:
                edid_size = len(edid_path.read_bytes())
            except OSError:
                edid_size = -1
        connectors.append(
            {
                "name": entry.name,
                "status": read_scalar_file(status_path),
                "enabled": read_scalar_file(entry / "enabled"),
                "dpms": read_scalar_file(entry / "dpms"),
                "modes": read_lines(entry / "modes")["lines"],
                "edid_bytes": edid_size,
            }
        )
    return connectors


def collect_framebuffers() -> list[dict]:
    fb_root = Path("/sys/class/graphics")
    if not fb_root.exists():
        return []
    devices = []
    for entry in sorted(fb_root.glob("fb*")):
        if not entry.is_dir():
            continue
        devices.append(
            {
                "name": entry.name,
                "driver": read_scalar_file(entry / "name"),
                "virtual_size": read_scalar_file(entry / "virtual_size"),
                "modes": read_lines(entry / "modes")["lines"],
                "blank": read_scalar_file(entry / "blank"),
            }
        )
    return devices


def collect_display_info() -> dict:
    x11_dir = Path("/tmp/.X11-unix")
    x11_sockets = sorted(p.name for p in x11_dir.iterdir()) if x11_dir.exists() else []
    return {
        "active_vt": read_scalar_file(Path("/sys/class/tty/tty0/active")),
        "drm_connectors": collect_drm_connectors(),
        "framebuffers": collect_framebuffers(),
        "x11_sockets": x11_sockets,
    }


def collect_unit_properties(unit: str) -> dict:
    prop_flag = render(PROPERTY_FLAG_TEMPLATE, properties=SYSTEMCTL_PROPERTIES)
    result = run_command(["systemctl", "show", "--no-pager", prop_flag, unit])
    if result["error"] or not result["stdout"]:
        return {"unit": unit, "error": result["error"], "stderr": result["stderr"]}
    return parse_kv_text(result["stdout"])


def collect_systemd_info() -> dict:
    return {
        "failed_units": run_json_command(
            ["systemctl", "list-units", "--failed", "--output=json", "--no-pager"]
        ),
        "watched_units": {unit: collect_unit_properties(unit) for unit in WATCHED_UNITS},
        "sessions": run_json_command(
            ["loginctl", "list-sessions", "--output=json", "--no-pager"]
        ),
    }


def collect_processes() -> dict:
    proc_root = Path("/proc")
    total_count = 0
    matched = []
    for entry in proc_root.iterdir():
        if not entry.name.isdigit():
            continue
        total_count += 1
        try:
            comm = read_scalar_file(entry / "comm")
            raw_cmdline = (entry / "cmdline").read_bytes()
            uid = entry.stat().st_uid
        except OSError:
            continue
        argv = [
            chunk.decode("utf-8", errors="replace")
            for chunk in raw_cmdline.split(b"\x00")
            if chunk
        ]
        is_match = (comm in WATCHED_PROCS) or any(
            token in arg for arg in argv for token in WATCHED_PROCS
        )
        if is_match:
            matched.append(
                {
                    "pid": int(entry.name),
                    "uid": uid,
                    "user": resolve_owner(uid),
                    "comm": comm,
                    "argv": argv,
                }
            )
    matched.sort(key=lambda item: item["pid"])
    return {"total_process_count": total_count, "matched": matched}


def collect_files_audit(home_dir: Path) -> dict:
    wine_prefix = home_dir / ".wine-d2"
    d2_dir = wine_prefix / "drive_c" / "Diablo II"

    content_paths = (
        Path("/boot/firmware/config.txt"),
        Path("/boot/firmware/cmdline.txt"),
        Path("/etc/systemd/system/getty@tty1.service.d/override.conf"),
        Path("/etc/keyd/default.conf"),
        Path("/etc/systemd/system/d2-patch.service"),
        Path("/etc/systemd/system/d2-patch.timer"),
        Path("/etc/sudoers.d/jasilynn-poweroff"),
        home_dir / ".bash_profile",
        home_dir / ".xinitrc",
        home_dir / "launch.sh",
        d2_dir / "ddraw.ini",
    )

    metadata_paths = (
        home_dir / ".bashrc",
        home_dir / "bootstrap.sh",
        home_dir / "install.sh",
        home_dir / "update.sh",
        d2_dir / "Diablo II.exe",
    )

    dir_paths = (
        home_dir,
        wine_prefix,
        d2_dir,
    )

    return {
        "configs": [inspect_path(path, include_content=True) for path in content_paths],
        "scripts_and_binaries": [inspect_path(path) for path in metadata_paths],
        "directories": [inspect_path(path, list_dir=True) for path in dir_paths],
    }


def collect_logs(home_dir: Path) -> dict:
    file_logs = (
        home_dir / "xorg.log",
        home_dir / "d2-crash.log",
        Path("/var/log/Xorg.0.log"),
        home_dir / ".local" / "share" / "xorg" / "Xorg.0.log",
    )

    journals = {
        "getty_tty1": run_ndjson_command(
            [
                "journalctl",
                "-b",
                render(UNIT_FLAG_TEMPLATE, unit="getty@tty1.service"),
                render(LINES_FLAG_TEMPLATE, count=50),
                "-o",
                "json",
                "--no-pager",
            ],
            JOURNAL_FIELDS,
        ),
        "display_manager": run_ndjson_command(
            [
                "journalctl",
                "-b",
                render(UNIT_FLAG_TEMPLATE, unit="display-manager.service"),
                render(UNIT_FLAG_TEMPLATE, unit="lightdm.service"),
                render(LINES_FLAG_TEMPLATE, count=30),
                "-o",
                "json",
                "--no-pager",
            ],
            JOURNAL_FIELDS,
        ),
        "plymouth": run_ndjson_command(
            [
                "journalctl",
                "-b",
                render(UNIT_FLAG_TEMPLATE, unit="plymouth-start.service"),
                render(UNIT_FLAG_TEMPLATE, unit="plymouth-quit.service"),
                render(UNIT_FLAG_TEMPLATE, unit="plymouth-quit-wait.service"),
                render(LINES_FLAG_TEMPLATE, count=30),
                "-o",
                "json",
                "--no-pager",
            ],
            JOURNAL_FIELDS,
        ),
        "keyd": run_ndjson_command(
            [
                "journalctl",
                "-b",
                render(UNIT_FLAG_TEMPLATE, unit="keyd.service"),
                render(LINES_FLAG_TEMPLATE, count=20),
                "-o",
                "json",
                "--no-pager",
            ],
            JOURNAL_FIELDS,
        ),
        "kernel_drm": run_ndjson_command(
            [
                "journalctl",
                "-k",
                "-b",
                "-g",
                "drm|vc4|hdmi|edid|kms|fb0",
                render(LINES_FLAG_TEMPLATE, count=50),
                "-o",
                "json",
                "--no-pager",
            ],
            JOURNAL_FIELDS,
        ),
        "kernel_warnings": run_ndjson_command(
            [
                "journalctl",
                "-k",
                "-b",
                "-p",
                "warning",
                render(LINES_FLAG_TEMPLATE, count=50),
                "-o",
                "json",
                "--no-pager",
            ],
            JOURNAL_FIELDS,
        ),
    }

    return {
        "files": [read_lines(path, max_lines=LOG_TAIL_LINES) for path in file_logs],
        "journals": journals,
    }


def collect_tooling(home_dir: Path) -> dict:
    resolved = {name: shutil.which(name) for name in WATCHED_BINARIES}
    versions = {}
    if resolved["box64"]:
        versions["box64"] = run_command([resolved["box64"], "--version"])
    if resolved["Xorg"]:
        versions["Xorg"] = run_command([resolved["Xorg"], "-version"])
    if resolved["keyd"]:
        versions["keyd"] = run_command([resolved["keyd"], "--version"])

    binfmt_dir = Path("/proc/sys/fs/binfmt_misc")
    binfmt_entries = (
        sorted(entry.name for entry in binfmt_dir.iterdir())
        if binfmt_dir.exists()
        else []
    )

    return {
        "binaries": resolved,
        "wine_binary": inspect_path(home_dir / "wine" / "bin" / "wine"),
        "versions": versions,
        "binfmt_misc": binfmt_entries,
    }


def collect_usb_devices() -> list[dict]:
    usb_root = Path("/sys/bus/usb/devices")
    if not usb_root.exists():
        return []
    devices = []
    for entry in sorted(usb_root.iterdir()):
        vendor_path = entry / "idVendor"
        if not vendor_path.exists():
            continue
        devices.append(
            {
                "bus_id": entry.name,
                "id_vendor": read_scalar_file(vendor_path),
                "id_product": read_scalar_file(entry / "idProduct"),
                "manufacturer": read_scalar_file(entry / "manufacturer"),
                "product": read_scalar_file(entry / "product"),
                "device_class": read_scalar_file(entry / "bDeviceClass"),
            }
        )
    return devices


def collect_hardware() -> dict:
    vcgencmd_path = shutil.which("vcgencmd")
    vcgencmd_data = {}
    if vcgencmd_path:
        for subcommand in ("get_throttled", "measure_temp", "measure_volts"):
            vcgencmd_data[subcommand] = run_command([vcgencmd_path, subcommand])

    return {
        "block_devices": run_json_command(["lsblk", "-J"]),
        "usb_devices": collect_usb_devices(),
        "audio_cards": read_lines(Path("/proc/asound/cards")),
        "vcgencmd": vcgencmd_data,
    }


def build_report(target_user: str) -> dict:
    home_dir = Path(render(HOME_TEMPLATE, user=target_user))
    return {
        "system": collect_system_info(target_user),
        "display": collect_display_info(),
        "systemd": collect_systemd_info(),
        "processes": collect_processes(),
        "files": collect_files_audit(home_dir),
        "logs": collect_logs(home_dir),
        "tooling": collect_tooling(home_dir),
        "hardware": collect_hardware(),
    }


def main() -> None:
    report = build_report(TARGET_USER)
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()