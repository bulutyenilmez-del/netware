# netware

Termux için menülü, küçük bir yerel ağ inceleme aracı (bash).

> **Yalnızca kendi ağında ya da açık izin aldığın ağlarda kullan.**

## Özellikler

| Seçim | İşlem | Araç | Root |
|---|---|---|---|
| 1 | Arayüz ve IP bilgisi | `ip` / `ifconfig` | Gerekmez |
| 2 | Yerel ağda cihaz tarama (/24 - /32) | `nmap` | Gerekmez |
| 3 | Bir cihazda ilk 1000 TCP port | `nmap` | Gerekmez |
| 4 | 500 paket yakalama (`.pcap`) | `tcpdump` | **Gerçek root** |
| 5 | IP-MAC (komşu) tablosu | `rish` (Shizuku) | Gerekmez |
| q | Çıkış | | |

Her işlemden önce izin sorulur, sonrasında "Başka işlem?" diye devam eder. Hedef olarak yalnızca özel (yerel) IP aralıkları kabul edilir.

## Kurulum

```bash
git clone https://github.com/bulutyenilmez-del/netware.git
cp netware/netware.sh "$PREFIX/bin/netware" && chmod +x "$PREFIX/bin/netware"
```

`nmap` veya `tcpdump` yoksa araç kurmayı teklif eder.

## Shizuku (isteğe bağlı)

5 numara ve otomatik ağ seçimi için çalışan Shizuku ve `$PREFIX/bin` içinde `rish` gerekir. Shizuku root vermez, yalnızca ADB shell yetkisi verir.

## Kullanım

```bash
netware
```

1. Menüden seçim yap (`1`-`5`).
2. İzin sorusuna `evet` de.
3. İstenen bilgiyi gir:
   - Cihaz tarama: `192.168.1.0/24`
   - Port tarama: `192.168.1.1`
   - Paket yakalama: arayüz adı (`wlan0`, boş bırakılırsa `any`)

Ağını bilmiyorsan önce `1` ile IP'ne bak. `wlan0` adresi `192.168.1.13` ise ağın `192.168.1.0/24` olur.

## Sınırlar

- proot içindeki "root" gerçek root değildir; paket yakalama çalışmaz.
- Android kısıtları yüzünden `ip` veya `nmap` bazı cihazlarda arayüz/route hatası verebilir.
- Yakalanan `.pcap` dosyaları ev dizinine kaydedilir, Wireshark ile açılır.

## Linux

~~~bash
sudo pacman -S nmap tcpdump    # Arch / Haza
sudo apt install nmap tcpdump  # Debian / Ubuntu
sudo install -m 755 netware.sh /usr/local/bin/netware
~~~

- Komutları repo klasöründe çalıştır.
- Paket yakalama için `sudo netware` kullan; `.pcap` dosyası `/root` altına gidebilir.
- Paketleri önceden kur; otomatik kurulum `sudo` kullanmaz.
