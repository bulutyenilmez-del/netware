#!/usr/bin/env bash
O='((10\.[0-9]{1,3})|(192\.168)|(172\.(1[6-9]|2[0-9]|3[01])))\.[0-9]{1,3}\.[0-9]{1,3}'

kur(){
  command -v "$1" >/dev/null && return 0
  read -rp "$1 yok. Kurulsun mu? (evet/hayır): " c
  [ "$c" = evet ] || return 1
  if command -v apt-get >/dev/null; then apt-get update && apt-get install -y "$2"
  elif command -v pacman >/dev/null; then pacman -Sy --noconfirm "$2"
  elif command -v apk >/dev/null; then apk add "$2"
  fi
  command -v "$1" >/dev/null
}

# Shizuku üzerinden shell yetkisiyle komut çalıştırır
sz(){
  command -v rish >/dev/null || return 1
  rish -c "$1" </dev/null
}

agim(){
  sz "ip -4 addr show wlan0" 2>/dev/null | tr -d '\r' | awk '/inet /{print $2; exit}'
}

afis(){
  local d=(
    '      __'
    '     / /  /|'
    '    ( (__/ |__'
    '     \    (o) \___'
    '     /          oo\'
    '    |   ___  vvvvv/'
    '    |  /   \^^^^^/'
    '    | |     `~~~`'
    '   /  |'
    '  /___|'
  )
  local y=(
    ''
    'N E T W A R E'
    'Sadece izinli ağlar'
    ''
    '1) Arayüz bilgisi'
    '2) Cihaz tarama'
    '3) Port tarama'
    '4) Paket yakalama (root)'
    '5) IP-MAC tablosu (Shizuku)'
    'q) Çıkış'
    ''
  )
  local i
  echo
  for i in "${!d[@]}"; do
    printf '\033[32m%-21s\033[0m %s\n' "${d[$i]}" "${y[$i]}"
  done
  echo
}

while true; do
afis
read -rp "Seçim: " s
case "$s" in 1|2|3|4|5) ;; *) exit 0 ;; esac

while true; do
  read -rp "Bu ağda işlem yapma iznin var mı? (evet/hayır): " izin || exit 1
  case "$izin" in
    evet|e|E|Evet) break ;;
    hayır|hayir|h|H|Hayır) echo "İzin yoksa işlem yok."; exit 0 ;;
  esac
done

(case "$s" in
1) sz "ip -4 -br addr show up" 2>/dev/null || ip -4 addr 2>/dev/null || ifconfig 2>/dev/null || echo "Arayüzler okunamadı. Wi-Fi ayarlarından IP'ne bak." ;;
2) kur nmap nmap || exit 1
   v=$(agim)
   read -rp "Ağ (boş = ${v:-yok, örn. 192.168.1.0/24}): " ag; ag=${ag:-$v}
   [[ $ag =~ ^$O/(2[4-9]|3[0-2])$ ]] || { echo "Yerel ağ gir (/24 - /32)."; exit 1; }
   nmap --unprivileged -sn -PS22,53,80,139,443,445,8080 "$ag" ;;
3) kur nmap nmap || exit 1
   read -rp "Hedef IP: " ip
   [[ $ip =~ ^$O$ ]] || { echo "Yerel bir IP gir."; exit 1; }
   nmap --unprivileged -sT -Pn --top-ports 1000 "$ip" ;;
4) kur tcpdump tcpdump || exit 1
   read -rp "Arayüz (boş = any): " a; a=${a:-any}
   [[ $a =~ ^[A-Za-z0-9_.:-]+$ ]] || { echo "Geçersiz arayüz."; exit 1; }
   p="$HOME/netware-$(date +%s).pcap"
   if tcpdump -Z root -i "$a" -c 500 -w "$p"; then echo "Kaydedildi: $p"
   else echo "Yakalama başarısız. Gerçek root gerekiyor."; fi ;;
5) sz "ip neigh" || echo "Okunamadı. Shizuku çalışıyor mu, rish kurulu mu?" ;;
esac)
read -rp "Başka işlem? (evet/hayır): " d || break
case "$d" in evet|e|E|Evet) ;; *) break ;; esac
done
