# Schule Auto-Sort

Downloads와 Desktop에 새 파일이 생기면, 파일 이름의 키워드를 기반으로 iCloud Drive의 과목별 폴더로 자동 정리해주는 macOS 스크립트.

## 폴더 구조

```
iCloud Drive/Schule/
├── Biologie/       ├── Ethik/          ├── Kunst/          ├── Politik/
├── Chemie/         ├── Französisch/    ├── Mathematik/     ├── Sport/
├── Deutsch/        ├── Geschichte/     ├── Musik/          ├── Sonstiges/
├── Englisch/       ├── Erdkunde/       ├── Physik/
```

## 작동 방식

파일 이름에 과목 키워드가 포함되어 있으면 해당 폴더로 자동 이동됩니다.

| 키워드 예시 | 이동 폴더 |
|---|---|
| `bio`, `biologie` | Biologie/ |
| `mathe`, `mat`, `math` | Mathematik/ |
| `eng`, `english`, `englisch` | Englisch/ |
| `ges`, `geschichte` | Geschichte/ |
| `phy`, `physik` | Physik/ |
| `deu`, `deutsch` | Deutsch/ |
| `fra`, `franz`, `french` | Französisch/ |
| `chem`, `chemie` | Chemie/ |
| `pol`, `politik` | Politik/ |
| `eku`, `erdkunde`, `geo` | Erdkunde/ |
| `eth`, `ethik` | Ethik/ |
| `mus`, `musik` | Musik/ |
| `kun`, `kunst` | Kunst/ |
| `spo`, `sport` | Sport/ |

**예시:** `bio_hausaufgabe.pdf` → `Biologie/bio_hausaufgabe.pdf`

키워드가 없는 파일은 건드리지 않습니다.

## 설치

```bash
# 1. 스크립트 복사
mkdir -p ~/.schule-autosort
cp auto-sort.sh ~/.schule-autosort/auto-sort.sh
chmod +x ~/.schule-autosort/auto-sort.sh

# 2. iCloud Drive에 폴더 생성
bash -c 'ICLOUD=~/Library/Mobile\ Documents/com~apple~CloudDocs && \
mkdir -p "$ICLOUD/Schule"/{Biologie,Chemie,Deutsch,Englisch,Erdkunde,Ethik,Französisch,Geschichte,Kunst,Mathematik,Musik,Physik,Politik,Sport,Sonstiges}'

# 3. LaunchAgent 설정 (5분마다 자동 실행)
cat > ~/Library/LaunchAgents/com.schule.autosort.plist << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.schule.autosort</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>~/.schule-autosort/auto-sort.sh</string>
    </array>
    <key>StartInterval</key>
    <integer>300</integer>
    <key>RunAtLoad</key>
    <true/>
</dict>
</plist>
EOF

# 4. LaunchAgent 활성화
launchctl load ~/Library/LaunchAgents/com.schule.autosort.plist
```

## 수동 실행

```bash
bash ~/.schule-autosort/auto-sort.sh
```

## 로그

정리 기록은 iCloud Drive에 저장됩니다:

```
iCloud Drive/Schule/.scripts/sort-log.txt
```
