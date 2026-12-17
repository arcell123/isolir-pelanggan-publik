#!/bin/sh
# ============================================================
# Isolir Pelanggan - installer dari terminal OpenWrt
#
# Pasang / update / reinstall / uninstall langsung dari
# terminal router, tanpa menyalin file .ipk manual:
#
#   wget -O - https://raw.githubusercontent.com/arcell123/isolir-pelanggan-publik/main/install.sh | sh
#   wget -O - https://raw.githubusercontent.com/arcell123/isolir-pelanggan-publik/main/install.sh | sh -s install
#   wget -O - https://raw.githubusercontent.com/arcell123/isolir-pelanggan-publik/main/install.sh | sh -s update
#   wget -O - https://raw.githubusercontent.com/arcell123/isolir-pelanggan-publik/main/install.sh | sh -s reinstall
#   wget -O - https://raw.githubusercontent.com/arcell123/isolir-pelanggan-publik/main/install.sh | sh -s uninstall
#
# Tanpa argumen: menu pilihan bila terminal interaktif,
# selain itu langsung install.
#
# Cara kerja: arsitektur router terdeteksi otomatis
# (x86_64 atau aarch64_generic/STB HG680P) dan file .ipk
# yang cocok dipilih sendiri, pengguna tidak perlu memilih
# manual. Lalu ambil Release terbaru dari
# GitHub arcell123/isolir-pelanggan-publik, unduh .ipk yang
# cocok ke /tmp, verifikasi SHA-256 terhadap digest GitHub
# bila tersedia, lalu pasang dengan opkg. Data pelanggan
# tetap utuh karena file konfigurasi (conffiles)
# dipertahankan opkg. Gagal unduh/SHA/opkg: berhenti dan
# versi lama tetap jalan. Aman dijalankan berulang.
# Bila pada jalur unduhan (update/reinstall/install yang
# mengunduh .ipk Release) versi paket sama sehingga opkg
# menjawab "up to date", isi paket yang baru diunduh dan
# terverifikasi SHA tetap dipasang ulang dengan
# --force-reinstall: nomor versi sama belum tentu isinya
# sama, karena isi .ipk Release bisa diperbarui tanpa
# ganti nomor versi. Dengan begitu isi terbaru benar-
# benar diterapkan dan postinst jalan lagi, termasuk
# logo shortcut atas; data pelanggan tetap utuh lewat
# conffiles. Bila --force-reinstall gagal, pemasangan
# berhenti dengan pesan jujur bahwa isi baru belum
# terpasang dan versi lama tetap jalan.
# Jalur install saat sudah terpasang TANPA unduhan tidak
# memasang ulang paket: hanya logo shortcut atas yang
# dipastikan memakai navbar-shortcut.sh milik isolir
# yang idempoten, lalu pengguna diarahkan ke update.
#
# Hanya memakai wget + opkg bawaan OpenWrt (ash/BusyBox).
# Bahan yang dibutuhkan installer + isolir (wget-ssl,
# ca-bundle, jsonfilter, sha256sum, nftables, ip-full,
# uhttpd, luci-base, coreutils-base64 untuk logo shortcut) diperiksa dulu sebelum memasang;
# yang belum ada diunduh dan dipasang otomatis dengan
# opkg update + opkg install, hanya yang kurang saja.
# Bila bahan gagal dipasang (mis. tidak ada internet
# atau feed tidak cocok), pemasangan berhenti dengan
# pesan jujur dan versi lama tetap jalan.
# Bila wget tetap gagal karena sertifikat TLS, unduhan
# dicoba lagi dengan --no-check-certificate dan diberi
# peringatan; file .ipk tetap diverifikasi SHA-256
# terhadap digest GitHub.
# ============================================================

REPO="arcell123/isolir-pelanggan-publik"
API_URL="https://api.github.com/repos/$REPO/releases/latest"
PKG="isolasi"
UA="Isolir-Pelanggan-installer"
RELEASE_FILE="${ISOLIR_RELEASE_FILE:-/etc/openwrt_release}"
TTY_DEV="${ISOLIR_INSTALLER_TTY:-/dev/tty}"
# Bahan yang dibutuhkan: pasangan perintah:paket opkg.
# Hanya yang perintahnya belum ada yang dipasang.
DEPS="${ISOLIR_INSTALLER_DEPS:-wget:wget-ssl sha256sum:coreutils-sha256sum jsonfilter:jsonfilter nft:nftables ip:ip-full uhttpd:uhttpd base64:coreutils-base64}"
CA_FILE="${ISOLIR_CA_FILE:-/etc/ssl/certs/ca-certificates.crt}"
LUCI_DIR="${ISOLIR_LUCI_DIR:-/usr/lib/lua/luci}"
NAVBAR_SHORTCUT="${ISOLIR_NAVBAR_SHORTCUT:-/usr/lib/isolir/navbar-shortcut.sh}"

TAG=""; ASSET=""; DL_URL=""; DIGEST=""; ARCH=""
TMP_JSON=""; TMP_IPK=""; TTY_OK=0

say() { printf '%s\n' "$*"; }
err() { printf '%s\n' "$*" >&2; }
die() { err "GAGAL: $*"; exit 1; }

cleanup() {
    [ -n "$TMP_JSON" ] && rm -f "$TMP_JSON"
    [ -n "$TMP_IPK" ] && rm -f "$TMP_IPK"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

usage() {
    say "Isolir Pelanggan - installer terminal OpenWrt"
    say ""
    say "Pakai: sh install.sh [install|update|reinstall|uninstall]"
    say ""
    say "  install    pasang versi terbaru (bila sudah terpasang, diarahkan ke update)"
    say "  update     pasang Release terbaru menimpa yang lama, data pelanggan utuh"
    say "  reinstall  uninstall lalu install lagi"
    say "  uninstall  hapus paket (data konfigurasi tidak dihapus paksa)"
    say ""
    say "Tanpa argumen: menu pilihan bila interaktif, selain itu install."
}

# --- terminal interaktif (stdin bisa pipa dari wget) ---
ensure_tty() {
    [ "$TTY_OK" = "1" ] && return 0
    # Probe di subshell dulu: membuka /dev/tty tanpa sesi
    # terminal gagal, dan kegagalan redirect pada exec di
    # ash bisa menghentikan skrip.
    [ -e "$TTY_DEV" ] || return 1
    if (exec 3<>"$TTY_DEV") 2>/dev/null; then
        exec 3<>"$TTY_DEV"
        TTY_OK=1
        return 0
    fi
    return 1
}

ask() { # <pertanyaan> -> jawaban di ASK_REPLY; 1 bila tidak interaktif
    ASK_REPLY=""
    ensure_tty || return 1
    printf '%s' "$1" >&3
    IFS= read -r ASK_REPLY <&3 || return 1
    return 0
}

confirm() { # <pertanyaan> -> 0 ya / 1 tidak; non-interaktif dianggap ya
    if ask "$1 [y/N] "; then
        case "$ASK_REPLY" in
            y|Y|ya|Ya|YA) return 0 ;;
            *) return 1 ;;
        esac
    fi
    return 0
}

# --- pemeriksaan dasar ---
check_env() {
    [ "$(id -u 2>/dev/null)" = "0" ] || \
        die "jalankan sebagai root di terminal OpenWrt."
    command -v opkg >/dev/null 2>&1 || \
        die "opkg tidak ditemukan. Skrip ini untuk OpenWrt dengan opkg."
    # wget dan bahan lain yang kurang dipasang otomatis
    # oleh ensure_deps sebelum memasang.
}

# base64 dipakai menulis logo shortcut atas; perintahnya
# bisa ada tetapi tidak bisa decode (mis. applet BusyBox
# mati / hanya openssl), jadi diuji fungsinya, bukan
# hanya keberadaannya.
base64_works() {
    [ "$(printf 'aGk=' | base64 -d 2>/dev/null)" = "hi" ]
}

# --- bahan yang dibutuhkan ---
# Periksa bahan installer + isolir; yang belum ada
# diunduh dan dipasang otomatis (opkg update lalu
# opkg install bahan yang kurang saja). Gagal pasang
# bahan: berhenti jujur, versi lama tetap jalan.
ensure_deps() {
    _missing=""
    for _pair in $DEPS; do
        _cmd=${_pair%%:*}; _pkg=${_pair##*:}
        if [ "$_cmd" = "base64" ]; then
            base64_works || _missing="$_missing $_pkg"
        else
            command -v "$_cmd" >/dev/null 2>&1 || \
                _missing="$_missing $_pkg"
        fi
    done
    # Sertifikat TLS untuk mengunduh dari GitHub.
    [ -e "$CA_FILE" ] || _missing="$_missing ca-bundle"
    # Menu Isolir Pelanggan tampil di LuCI.
    [ -d "$LUCI_DIR" ] || _missing="$_missing luci-base"
    if [ -z "$_missing" ]; then
        say "Bahan yang dibutuhkan sudah lengkap."
        return 0
    fi
    say "Bahan yang belum ada di router ini:$_missing"
    say "Mengunduh dan memasang bahan yang kurang otomatis..."
    if ! opkg update; then
        die "gagal opkg update, bahan$_missing tidak bisa dipasang. Cek koneksi internet dan feed opkg router, lalu coba lagi. Pemasangan dibatalkan, versi lama tetap jalan."
    fi
    for _pkg in $_missing; do
        say "Memasang bahan: $_pkg"
        if ! opkg install "$_pkg"; then
            die "gagal memasang bahan $_pkg. Cek koneksi internet dan feed opkg router, lalu coba lagi. Pemasangan dibatalkan, versi lama tetap jalan."
        fi
    done
    hash -r 2>/dev/null || true
    # Pastikan perintahnya benar-benar ada sesudah dipasang.
    for _pair in $DEPS; do
        _cmd=${_pair%%:*}; _pkg=${_pair##*:}
        if [ "$_cmd" = "base64" ]; then
            base64_works || \
                die "bahan $_pkg sudah dipasang tetapi perintah $_cmd tetap tidak bisa decode. Pemasangan dibatalkan, versi lama tetap jalan."
        else
            command -v "$_cmd" >/dev/null 2>&1 || \
                die "bahan $_pkg sudah dipasang tetapi perintah $_cmd tetap tidak ada. Pemasangan dibatalkan, versi lama tetap jalan."
        fi
    done
    say "Bahan lengkap, lanjut memasang Isolir Pelanggan."
}

installed_version() {
    opkg status "$PKG" 2>/dev/null | \
        sed -n 's/^Version:[[:space:]]*//p' | head -1
}

is_installed() {
    [ -n "$(installed_version)" ]
}

# --- arsitektur ---
detect_arch() {
    _a=$(sed -n "s/^DISTRIB_ARCH='\(.*\)'.*/\1/p" \
        "$RELEASE_FILE" 2>/dev/null | head -1)
    case "$_a" in
        x86_64|aarch64_generic) ARCH="$_a"; return 0 ;;
    esac
    _a=$(opkg print-architecture 2>/dev/null | \
        awk '$2 == "x86_64" || $2 == "aarch64_generic" { print $2; exit }')
    case "$_a" in
        x86_64|aarch64_generic) ARCH="$_a"; return 0 ;;
    esac
    case "$(uname -m 2>/dev/null)" in
        x86_64) ARCH="x86_64"; return 0 ;;
        aarch64) ARCH="aarch64_generic"; return 0 ;;
    esac
    ARCH="${_a:-tidak dikenal}"
    return 1
}

# --- unduhan ---
fetch() { # <url> <file tujuan> <timeout detik>
    if wget -q -T "$3" -U "$UA" -O "$2" "$1" 2>/dev/null; then
        return 0
    fi
    # OpenWrt tanpa ca-bundle gagal verifikasi TLS. Coba
    # lagi tanpa cek sertifikat; .ipk tetap diverifikasi
    # SHA-256 terhadap digest GitHub sesudahnya.
    if wget -q -T "$3" -U "$UA" --no-check-certificate \
            -O "$2" "$1" 2>/dev/null; then
        err "Catatan: unduhan memakai --no-check-certificate (sertifikat TLS tidak bisa diverifikasi di router ini)."
        return 0
    fi
    return 1
}

# --- Release terbaru GitHub ---
parse_release() { # <file json> -> isi TAG/ASSET/DL_URL/DIGEST
    TAG=""; ASSET=""; DL_URL=""; DIGEST=""
    case "$ARCH" in
        x86_64) _suf="x86" ;;
        aarch64_generic) _suf="hg680p" ;;
        *) return 1 ;;
    esac
    if command -v jsonfilter >/dev/null 2>&1; then
        TAG=$(jsonfilter -i "$1" -e '$.tag_name' 2>/dev/null)
    fi
    [ -n "$TAG" ] || TAG=$(sed -n \
        's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
        "$1" 2>/dev/null | head -1)
    case "$TAG" in
        v[0-9]*) ;;
        *) return 1 ;;
    esac
    case "${TAG#v}" in
        ''|*[!0-9.]*|.*|*.|*..*) return 1 ;;
    esac
    ASSET="isolir-$_suf-$TAG.ipk"
    if command -v jsonfilter >/dev/null 2>&1; then
        _i=0
        while [ "$_i" -lt 30 ]; do
            _n=$(jsonfilter -i "$1" -e "$.assets[$_i].name" 2>/dev/null)
            [ -n "$_n" ] || break
            if [ "$_n" = "$ASSET" ]; then
                DL_URL=$(jsonfilter -i "$1" \
                    -e "$.assets[$_i].browser_download_url" 2>/dev/null)
                DIGEST=$(jsonfilter -i "$1" \
                    -e "$.assets[$_i].digest" 2>/dev/null)
                break
            fi
            _i=$((_i + 1))
        done
    fi
    [ -n "$DL_URL" ] || DL_URL=$(grep -o \
        "https://github.com/$REPO/releases/download/$TAG/$ASSET" \
        "$1" 2>/dev/null | head -1)
    [ -n "$DIGEST" ] || DIGEST=$(awk -v RS='"name":' \
        -v asset="\"$ASSET\"" '
        index($0, asset) == 1 || index($0, " " asset) == 1 {
            if (match($0, /"digest"[[:space:]]*:[[:space:]]*"sha256:[0-9a-f]+"/)) {
                d = substr($0, RSTART, RLENGTH)
                sub(/.*sha256:/, "", d); sub(/".*/, "", d)
                print "sha256:" d; exit
            }
        }' "$1" 2>/dev/null)
    # Hanya terima URL download resmi repository ini.
    [ "$DL_URL" = \
        "https://github.com/$REPO/releases/download/$TAG/$ASSET" ] \
        || return 1
    case "$DIGEST" in
        sha256:[0-9a-f][0-9a-f]*) DIGEST=${DIGEST#sha256:} ;;
        *) DIGEST="" ;;
    esac
    case "$DIGEST" in *[!0-9a-f]*) DIGEST="" ;; esac
    [ "${#DIGEST}" = "64" ] || DIGEST=""
    return 0
}

fetch_release() {
    detect_arch || die "arsitektur router ini ($ARCH) belum ada paketnya. Yang tersedia x86_64 dan aarch64_generic (STB HG680P)."
    say "Arsitektur terdeteksi otomatis: $ARCH"
    TMP_JSON=$(mktemp /tmp/isolir-installer.XXXXXX) || \
        die "tidak bisa membuat file sementara di /tmp."
    say "Memeriksa Release terbaru di GitHub..."
    if ! fetch "$API_URL" "$TMP_JSON" 25 || [ ! -s "$TMP_JSON" ]; then
        die "router tidak bisa menjangkau GitHub. Cek koneksi internet router, lalu coba lagi."
    fi
    parse_release "$TMP_JSON" || \
        die "jawaban GitHub tidak dikenali atau paket untuk arsitektur $ARCH tidak ada di Release terbaru."
    rm -f "$TMP_JSON"; TMP_JSON=""
}

# --- logo shortcut atas tanpa unduhan paket ---
# Hanya untuk jalur install saat sudah terpasang TANPA
# mengunduh .ipk: postinst tidak jalan lagi, jadi
# shortcut yang sebelumnya gagal ditulis tidak akan
# terpasang sendiri. Jalankan ulang skrip shortcut
# milik isolir (idempoten, tidak menyentuh data
# pelanggan). Isi paket tidak diubah di jalur ini;
# untuk memasang isi Release terbaru pengguna
# diarahkan ke perintah update.
# Kembali 0 bila shortcut terpasang, 1 bila tetap gagal
# (dilaporkan jujur, paketnya sendiri tetap terpasang).
ensure_top_shortcut() {
    say "Versi paket sama, postinst tidak jalan lagi. Memasang ulang logo shortcut atas..."
    if [ -x "$NAVBAR_SHORTCUT" ]; then
        _slog=$("$NAVBAR_SHORTCUT" 2>&1); _src=$?
        [ -n "$_slog" ] && printf '%s\n' "$_slog"
        case "$_slog" in
            *"OK: "*)
                say "Logo shortcut atas terpasang."
                return 0
                ;;
        esac
        if [ "$_src" = "0" ]; then
            # Skrip jalan tetapi shortcut dilewati (mis.
            # tema LuCI tidak dikenal).
            err "PERINGATAN: logo shortcut atas tetap belum terpasang. Menu Isolir Pelanggan tetap ada di Network > Isolir Pelanggan."
            return 1
        fi
        err "Skrip logo shortcut atas gagal dijalankan."
    else
        err "Skrip logo shortcut atas tidak ditemukan."
    fi
    err "PERINGATAN: logo shortcut atas tetap belum terpasang. Jalankan perintah update supaya paket dipasang ulang. Menu Isolir Pelanggan tetap ada di Network > Isolir Pelanggan."
    return 1
}

# --- pasang ulang isi paket versi sama (jalur unduhan) ---
# opkg menjawab "up to date" karena nomor versi sama,
# padahal isi .ipk Release bisa sudah diperbarui tanpa
# ganti nomor versi; tanpa langkah ini update terlihat
# selesai tetapi isi lama tetap yang jalan dan postinst
# tidak jalan. Pasang ulang paksa paket yang baru
# diunduh dan terverifikasi SHA itu supaya isi terbaru
# benar-benar diterapkan dan postinst jalan lagi,
# termasuk logo shortcut atas. Data pelanggan tetap
# utuh karena conffiles dipertahankan opkg.
# Kembali 0 bila isi baru terpasang tanpa peringatan
# shortcut, 1 bila isi baru terpasang tetapi postinst
# memberi peringatan shortcut (akhir SELESAI DENGAN
# PERINGATAN). Bila --force-reinstall gagal: berhenti
# jujur, isi baru belum terpasang, versi lama tetap
# jalan, tanpa klaim SELESAI.
reinstall_same_version() {
    say "Versi paket sama dengan yang terpasang, tetapi isi paket Release bisa sudah diperbarui. Memasang ulang isi paket $TAG dengan --force-reinstall supaya isi terbaru benar-benar diterapkan (data pelanggan tetap utuh)..."
    _flog=$(opkg install --force-reinstall "$TMP_IPK" 2>&1); _frc=$?
    [ -n "$_flog" ] && printf '%s\n' "$_flog"
    if [ "$_frc" != "0" ]; then
        die "pemasangan ulang isi paket $TAG (--force-reinstall) gagal, isi baru belum terpasang. Versi lama tetap jalan dan data pelanggan tetap utuh. Cek pesan opkg di atas, lalu coba lagi perintah update."
    fi
    say "Isi paket $TAG versi sama selesai dipasang ulang."
    case "$_flog" in
        *PERINGATAN:*shortcut*|*"Shortcut atas dilewati"*)
            err "PERINGATAN: logo shortcut atas tetap belum terpasang. Menu Isolir Pelanggan tetap ada di Network > Isolir Pelanggan."
            return 1
            ;;
    esac
    say "Logo shortcut atas terpasang."
    return 0
}

# --- pasang .ipk Release terbaru ---
install_latest() {
    ensure_deps
    fetch_release
    say "Release terbaru: $TAG (arsitektur $ARCH, file $ASSET)"
    TMP_IPK="/tmp/$ASSET"
    rm -f "$TMP_IPK"
    say "Mengunduh $ASSET..."
    if ! fetch "$DL_URL" "$TMP_IPK" 180 || [ ! -s "$TMP_IPK" ]; then
        die "gagal mengunduh $ASSET dari GitHub. Pemasangan dibatalkan, versi lama tetap jalan."
    fi
    if [ -n "$DIGEST" ]; then
        command -v sha256sum >/dev/null 2>&1 || \
            die "sha256sum tidak ada, file unduhan tidak bisa diverifikasi. Pemasangan dibatalkan."
        _sha=$(sha256sum "$TMP_IPK" 2>/dev/null | awk '{print $1}')
        if [ "$_sha" != "$DIGEST" ]; then
            die "SHA-256 file unduhan tidak cocok dengan GitHub. Pemasangan dibatalkan demi keamanan, versi lama tetap jalan."
        fi
        say "SHA-256 cocok dengan digest GitHub."
    else
        err "Catatan: GitHub tidak menyediakan digest SHA-256 untuk file ini, verifikasi dilewati."
    fi
    say "Memasang dengan opkg..."
    _log=$(opkg install "$TMP_IPK" 2>&1); _rc=$?
    if [ "$_rc" != "0" ]; then
        case "$_log" in
            *"already provided"*|*conflict*|*Conflict*|*"file clash"*)
                say "Ada file bentrok, mencoba lagi dengan --force-overwrite..."
                _log=$(opkg install --force-overwrite "$TMP_IPK" 2>&1)
                _rc=$?
                ;;
        esac
    fi
    printf '%s\n' "$_log"
    [ "$_rc" = "0" ] || \
        die "opkg gagal memasang $TAG. Pemasangan dibatalkan, versi lama tetap jalan."
    _shortcut_warn=0
    case "$_log" in
        *"is up to date"*)
            # Nomor versi sama belum tentu isi sama:
            # pasang ulang isi paket unduhan ini, jangan
            # hanya memastikan shortcut. Gagal di sini
            # berhenti jujur di dalam fungsi itu.
            reinstall_same_version || _shortcut_warn=1
            ;;
    esac
    rm -f "$TMP_IPK"; TMP_IPK=""
    # Menu LuCI baru harus terbaca tanpa sisa cache lama.
    rm -f /tmp/luci-indexcache /tmp/luci-indexcache.* 2>/dev/null
    rm -rf /tmp/luci-modulecache 2>/dev/null
    _ver=$(installed_version)
    say ""
    if [ "$_shortcut_warn" = "1" ]; then
        say "SELESAI DENGAN PERINGATAN. Isolir Pelanggan $TAG terpasang${_ver:+ (paket versi $_ver)}, tetapi logo shortcut atas tetap belum terpasang."
    else
        say "SELESAI. Isolir Pelanggan $TAG terpasang${_ver:+ (paket versi $_ver)}."
    fi
    say "Tutup tab LuCI lalu buka lagi, masuk ke Network > Isolir Pelanggan."
    say "Data pelanggan tetap utuh."
}

do_install() {
    if is_installed; then
        say "Isolir Pelanggan sudah terpasang (paket versi $(installed_version))."
        # Versi sama: postinst tidak jalan lagi, jadi
        # pastikan logo shortcut atas tetap terpasang
        # tanpa mengunduh paket.
        ensure_deps
        ensure_top_shortcut || true
        say "Untuk memasang Release terbaru, jalankan perintah update:"
        say "  wget -O - https://raw.githubusercontent.com/$REPO/main/install.sh | sh -s update"
        return 0
    fi
    install_latest
}

do_update() {
    if is_installed; then
        say "Versi terpasang sekarang: paket $(installed_version). Data pelanggan tetap utuh."
    else
        say "Isolir Pelanggan belum terpasang, memasang Release terbaru."
    fi
    install_latest
}

do_uninstall() { # <tanpa konfirmasi: 1>
    if ! is_installed; then
        say "Isolir Pelanggan tidak terpasang, tidak ada yang dihapus."
        return 0
    fi
    if [ "$1" != "1" ]; then
        confirm "Hapus paket Isolir Pelanggan? Data konfigurasi tidak dihapus paksa." || {
            say "Dibatalkan."
            return 0
        }
    fi
    say "Menghapus paket $PKG..."
    _log=$(opkg remove "$PKG" 2>&1); _rc=$?
    printf '%s\n' "$_log"
    [ "$_rc" = "0" ] || die "opkg gagal menghapus paket $PKG."
    rm -f /tmp/luci-indexcache /tmp/luci-indexcache.* 2>/dev/null
    rm -rf /tmp/luci-modulecache 2>/dev/null
    say "SELESAI. Paket Isolir Pelanggan terhapus."
    say "Data konfigurasi tidak dihapus paksa; memasang lagi akan memakai data lama."
    say "Tutup tab LuCI lalu buka lagi."
}

do_reinstall() {
    do_uninstall 1
    install_latest
}

show_menu() {
    ensure_tty || return 1
    {
        say ""
        say "Isolir Pelanggan - installer terminal OpenWrt"
        if is_installed; then
            say "Terpasang: paket versi $(installed_version)"
        else
            say "Belum terpasang."
        fi
        say ""
        say "  1) Install"
        say "  2) Update"
        say "  3) Reinstall"
        say "  4) Uninstall"
        say "  0) Keluar"
        say ""
    } >&3
    ask "Pilih [0-4]: " || return 1
    case "$ASK_REPLY" in
        1) do_install ;;
        2) do_update ;;
        3) do_reinstall ;;
        4) do_uninstall 0 ;;
        0) say "Keluar." ;;
        *) err "Pilihan tidak dikenal: $ASK_REPLY"; return 1 ;;
    esac
}

main() {
    case "${1:-}" in
        install) check_env; do_install ;;
        update) check_env; do_update ;;
        reinstall) check_env; do_reinstall ;;
        uninstall) check_env; do_uninstall 0 ;;
        -h|--help|help) usage ;;
        "")
            check_env
            if ensure_tty; then
                show_menu
            else
                do_install
            fi
            ;;
        *)
            err "Perintah tidak dikenal: $1"
            usage >&2
            return 1
            ;;
    esac
}

main "$@"
