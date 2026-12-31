# zama-pc

Apne hi computer par **root wala poora Ubuntu** — sudo password, VM, Docker ya kisi paid service ke bina.
Andar tum `uid=0` ho, `apt install` chalta hai, network chalta hai, aur host ka kuch bhi kharab nahi hota.

Mere liye iska matlab: mera apna "PC agent" — jo bhi software install karna ho, jo bhi script chalani ho, sab yahin.

---

## Kaam kaise karta hai (chhota jawab)

Linux me *user namespace* naam ki cheez hoti hai. Uske andar tum apne aap ko root maan sakte ho, bina asli root hue.
Isi liye `unshare -Urm` se ek naya namespace banta hai, usme root milta hai, aur usme `chroot` karke poora Ubuntu chalta hai.

- Host par root **nahi** chahiye
- Host ka filesystem chhua nahi jaata (sirf `$HOME` aur `/downloads` read/write ke liye bind hote hain)
- Band karte hi sab kuch khatam — koi daemon, koi leftover nahi (files disk par rehti hain)

## Zaroorat

- Linux x86_64 (Ubuntu, Debian, Fedora, Arch — sab par same)
- Unprivileged user namespace ON (Ubuntu 22.04+ par by default ON hai)
- ~2 GB khaali disk, internet (pehli baar)

Check:
```bash
unshare -Urm true && echo ok
```

## Install

```bash
git clone https://github.com/mohammadzama111/zama-pc.git
cd zama-pc
bash setup.sh
```

**Note:** Web commit se files 644 mode me aati hain, is liye `bash <script>` se chalao - ya ek dafa `chmod +x *.sh pc pc-agent pc-kali` kar lo.

`setup.sh` ye karta hai: base Ubuntu download, extract, apt theek, `pc` ko `~/.local/bin` me daalta hai, phir ek dafa packages install karta hai
(`python3`, `ffmpeg`, `jq`, `git`, `curl`, `wget`, `zip`, `nano`).
Saath me do command install hote hain: `pc` aur `pc-agent`.

## Use

```bash
pc                       # andar shell (root)
pc 'apt-get install -y cowsay && cowsay hi'
pc 'python3 -V; ffmpeg -version | head -1'
pc 'yt-dlp -f "bv*+ba/b" -o /mnt/downloads/video.mp4 "URL"'
```

Andar ke raaste:

| andar | bahar |
|---|---|
| `/mnt/host` | tumhara `$HOME` |
| `/mnt/downloads` | `/downloads` (agar maujood ho) |
| `/tmp`, `/usr`, `/etc` | sirf andar, host se alag |

Rootfs ki jagah badalni ho:
```bash
PC_ROOTFS=/data/ubuntu bash setup.sh
PC_ROOTFS=/data/ubuntu pc 'id -u'
```

## Kya kar sakte ho

- koi bhi `apt` package install (compiler, SDK, database, CLI tool)
- Python + pip, ffmpeg se video/audio, image tools
- yt-dlp se download
- build scripts, cron jaisa kaam (script ke andar), test runs
- jo cheez host par "permission denied" deti hai, wo yahan chalti hai

## Kya nahi hota

- **Asli root nahi** — host ka kernel tumhara nahi. Kernel module, `mount` naye filesystems, ya asli system packages host par install nahi honge.
- GUI app ko display nahi milega (headless). X/Wayland forwarding alag kaam hai.
- systemd nahi chalta (container jaisa hi socho).
- Har run naya namespace hai, is liye `pc` ke andar `&` se chhoda process wrapper band hone par mar jata hai. Lambi cheez ke liye `pc-agent run` use karo — wo namespace zinda rakhta hai jab tak job khatam na ho.

## Security

- Rootfs sirf tumhari hi hai, `700` jaisa rakho.
- Isme koi password/token mat rakho. Secrets host ke vault me rehte hain, yahan nahi.
- `pc` script chhoti hai — padh lo, 40 line hai.

## License

MIT

---

## Ek hi jagah se poora workstation

Base setup ke baad jo chahiye, uske apne script hain:

| script | kya milta hai |
|---|---|
| `bash setup-dev.sh` | C, C++, Python, Node, PHP, Ruby, Go, Rust, Java, Lua, Perl, SQLite, git, cmake, imagemagick, ffmpeg, pandoc |
| `bash setup-office.sh` | LibreOffice (Word/Excel/PowerPoint files kholna, banana, PDF/CSV me badalna) |
| `bash setup-kali.sh` | alag Kali Linux rootfs + `pc-kali` (nmap, sqlmap, hydra, john, hashcat, tshark, gobuster...) |
| `bash setup-remote.sh` | phone se control: SSH key + `pc-bot` (Telegram bot) |

## Phone se control

**Telegram bot** (sabse aasan):
```bash
export PC_BOT_TOKEN='<@BotFather se token>'
export PC_BOT_OWNER='<tumhara telegram id>'   # bot ko /id bhejo, wo bata dega
pc-bot
```
Phone se koi bhi command bhejo - `pc` ke andar chalegi, jawab wapas aayega.

**SSH** (bina bot ke): `setup-remote.sh` ek key banata hai (`~/.local/share/zama-pc/ssh/id_ed25519`).
PC par `sudo systemctl enable --now ssh`, phir phone se `ssh -i id_ed25519 user@pc-ip`.
Ghar ke bahar se: dono par Tailscale (free) lagao - IP ki zaroorat nahi.

**Cloud VM (free, bina card)**: GitHub Codespaces ya GitHub Actions + tmate. Isi repo ko wahan clone karke `bash setup.sh` chala do.

## Jo nahi hota (saaf saaf)

- **Android apps**: Waydroid/Anbox ko binder kernel module chahiye, emulator ko KVM - ye rootless container me nahi milte. QEMU + Android-x86 software emulation se boot ho sakta hai par itna dheema ki roz ka kaam nahi. APK **banana** ho sakta hai (JDK + Android SDK), chalana nahi.
- **Asli MS Office**: paid Windows software hai. LibreOffice wahi .docx/.xlsx khol leta hai.
- **GUI apps**: display nahi hai, is liye sab headless (file -> file).
