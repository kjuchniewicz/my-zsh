# Minimalistyczne Zsh + CLI Toolkit dla Debiana 13 (SSH / Termius)

Kompletne, lekkie środowisko administracyjne pod serwery Debian 13 (Trixie) bez GUI. Skonfigurowane pod pracę przez SSH i klientów mobilnych/desktopowych (np. **Termius** z czcionką **FiraCode** / **JetBrains Mono** / **Meslo**).

## Co instaluje i konfiguruje?
* **Zsh + Antidote** – szybka powłoka z kompilowanymi wtyczkami (`fzf-tab`, `zsh-autosuggestions`, `fast-syntax-highlighting`, `zsh-history-substring-search`).
* **Edytor Helix (`hx`)** – nowoczesny edytor modalny z własnym `config.toml` (motyw `catppuccin_mocha`, relatywne numery linii, zawijanie wierszy, prowadnice wcięć, obsługa myszy/dotyku).
* **Nowoczesne narzędzia CLI z repozytorium Debiana:**
  * `eza` – kolorowy `ls` z ikonami i statusem Gita,
  * `zoxide` – inteligentna nawigacja (`z katalog`),
  * `bat` (`batcat`) – kolorowy podgląd plików z numerowaniem linii,
  * `duf` – czytelny podgląd zajętości dysków,
  * `btop` – monitor zasobów CPU/RAM/sieci,
  * `tmux` – podtrzymywanie sesji przy zerwaniu połączenia SSH.
* **Funkcje FZF do logów** – interaktywny podgląd `journalctl` (`jlog`, `jloga`) oraz kontenerów Dockera (`dlog`).

---

## Instalacja krok po kroku (Debian 13)

### 1. Zainstaluj Git (jeśli nie ma w systemie)
```bash
sudo apt update && sudo apt install -y git
```

### 2. Sklonuj repozytorium
```bash
git clone https://github.com/TWOJ_USER/my-zsh-debian.git ~/.my-zsh
```

### 3. Uruchom skrypt instalacyjny
```bash
chmod +x ~/.my-zsh/install.sh
~/.my-zsh/install.sh
```

---

## Ściągawka ze skrótów i narzędzi

### Nawigacja, pliki i system

| Komenda / Skrót | Działanie |
| :--- | :--- |
| `ls` / `ll` / `lt` | Lista plików (`eza`) z ikonami, szczegółowa lista ze statusem Git, drzewo 2 poziomy |
| `z <fragment>` | Skok do najczęściej odwiedzanego katalogu (`zoxide`, np. `z docker`) |
| `cat <plik>` / `catp <plik>` | Kolorowy podgląd pliku (`batcat`) bez pagera / z pagerem |
| `df` | Czytelna tabela partycji i dysków (`duf`) |
| `btop` | Interaktywny monitor obciążenia serwera |
| `ta` | Podłączenie do sesji `tmux` (lub utworzenie nowej `main`) |

### Edytor Helix (`hx`)

| Klawisz / Komenda | Działanie |
| :--- | :--- |
| `hx <plik>` | Otwarcie pliku w edytorze Helix (ustawiony jako domyślny `$EDITOR`) |
| `i` / `Esc` | Wejście w tryb edycji (Insert) / powrót do trybu poleceń (Normal) |
| `:w` / `:q` / `:wq` / `:q!` | Zapisz / wyjdź / zapisz i wyjdź / wyjdź bez zapisu |
| `Spacja` + `f` / `b` / `/` | Szybkie otwieranie plików / przełączanie buforów / wyszukiwanie w projekcie |
| `u` / `U` | Cofnij (Undo) / Ponów (Redo) |

### Systemd, Docker i logi

| Komenda | Działanie |
| :--- | :--- |
| `jlog` / `jloga` | Interaktywny wybór usługi / jednostki `systemd` przez `fzf` i logi na żywo |
| `dlog` | Interaktywny wybór kontenera Dockera przez `fzf` i logi na żywo (`docker logs -f`) |
| `dps` / `dpsa` | Czytelna tabela aktywnych / wszystkich kontenerów Dockera |
| `dcup` / `dcdown` / `dcrestart` | `docker compose up -d` / `down` / `restart` |
| `sc` / `scs` / `scr` | `sudo systemctl` / `status` / `restart` |
| `agu` / `agug` / `agi` | `sudo apt update` / `upgrade -y` / `install` |
| `Esc` + `Esc` | Dopisuje `sudo` do aktualnej lub poprzedniej komendy |
| `ipa` / `ports` | Adresy IP (`ip -c -br a`) / otwarte porty (`sudo ss -tulpn`) |

---

## Aktualizacja

```bash
git -C ~/.my-zsh pull && source ~/.zshrc
antidote update
```
