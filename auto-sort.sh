#!/bin/bash
# ============================================
# Schule Auto-Sort Script
# 파일 이름의 키워드를 기반으로 과목 폴더로 자동 이동
# ============================================

SCHULE_DIR="$HOME/Library/Mobile Documents/com~apple~CloudDocs/Schule"
LOG_FILE="$SCHULE_DIR/.scripts/sort-log.txt"

# 감시할 폴더들
WATCH_DIRS=(
    "$HOME/Downloads"
    "$HOME/Desktop"
)

# 과목별 키워드 매핑 (소문자로 매칭)
# 형식: "키워드=폴더이름"
MAPPINGS=(
    # Chemie
    "chemie=Chemie"
    "chem=Chemie"
    "cha=Chemie"
    # Deutsch
    "deutsch=Deutsch"
    "deu=Deutsch"
    "aufsatz=Deutsch"
    "grammatik=Deutsch"
    # Englisch
    "englisch=Englisch"
    "english=Englisch"
    "eng=Englisch"
    # Mathematik
    "mathe=Mathematik"
    "mathematik=Mathematik"
    "math=Mathematik"
    "mat=Mathematik"
    "algebra=Mathematik"
    "geometrie=Mathematik"
    # Biologie
    "biologie=Biologie"
    "bio=Biologie"
    # Physik
    "physik=Physik"
    "phy=Physik"
    # Geschichte
    "geschichte=Geschichte"
    "ges=Geschichte"
    # Politik
    "politik=Politik"
    "pol=Politik"
    "sozialkunde=Politik"
    # Französisch
    "franz=Französisch"
    "franzoesisch=Französisch"
    "französisch=Französisch"
    "fra=Französisch"
    "french=Französisch"
    # Musik
    "musik=Musik"
    "mus=Musik"
    # Kunst
    "kunst=Kunst"
    "kun=Kunst"
    # Ethik
    "ethik=Ethik"
    "eth=Ethik"
    # Erdkunde
    "erdkunde=Erdkunde"
    "eku=Erdkunde"
    "geographie=Erdkunde"
    "geo=Erdkunde"
    # Sport
    "sport=Sport"
    "spo=Sport"
    # 일반 학교 키워드
    "hausaufgabe=Sonstiges"
    "ha=Sonstiges"
    "klausur=Sonstiges"
    "test=Sonstiges"
    "klassenarbeit=Sonstiges"
    "ka=Sonstiges"
)

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

match_subject() {
    local filename_lower
    filename_lower=$(echo "$1" | tr '[:upper:]' '[:lower:]')

    # 긴 키워드부터 매칭 (정확도 높이기 위해)
    # 단어 경계 기반 매칭: 파일명에서 _, -, 공백, . 으로 구분된 토큰 확인
    for mapping in "${MAPPINGS[@]}"; do
        local keyword="${mapping%%=*}"
        local folder="${mapping#*=}"

        # 키워드가 단어 경계에서 매칭되는지 확인
        # 예: "bio" 는 "bio_homework.pdf" 매칭, "biography.pdf" 는 안 매칭
        if echo "$filename_lower" | grep -qiE "(^|[-_ .])${keyword}([-_ .]|$)"; then
            echo "$folder"
            return 0
        fi
    done

    return 1
}

sort_file() {
    local filepath="$1"
    local filename
    filename=$(basename "$filepath")

    # 숨김 파일, 임시 파일 무시
    [[ "$filename" == .* ]] && return
    [[ "$filename" == *.crdownload ]] && return
    [[ "$filename" == *.part ]] && return
    [[ "$filename" == *.tmp ]] && return

    # 학교 관련 확장자만 처리
    local ext="${filename##*.}"
    ext=$(echo "$ext" | tr '[:upper:]' '[:lower:]')
    case "$ext" in
        pdf|doc|docx|ppt|pptx|xls|xlsx|txt|pages|numbers|keynote|jpg|jpeg|png|heic) ;;
        *) return ;;
    esac

    local subject
    subject=$(match_subject "$filename")

    if [ $? -eq 0 ] && [ -n "$subject" ]; then
        local dest_dir="$SCHULE_DIR/$subject"
        local dest_file="$dest_dir/$filename"

        # 같은 이름 파일 있으면 번호 붙이기
        if [ -f "$dest_file" ]; then
            local base="${filename%.*}"
            local counter=1
            while [ -f "$dest_dir/${base}_${counter}.${ext}" ]; do
                ((counter++))
            done
            dest_file="$dest_dir/${base}_${counter}.${ext}"
        fi

        mv "$filepath" "$dest_file"
        log "MOVED: $filename -> $subject/$(basename "$dest_file")"
        
        # macOS 알림
        osascript -e "display notification \"$filename → $subject\" with title \"Schule Auto-Sort\"" 2>/dev/null
    fi
}

# 메인 실행
log "=== Auto-Sort started ==="

for dir in "${WATCH_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        for file in "$dir"/*; do
            [ -f "$file" ] && sort_file "$file"
        done
    fi
done

log "=== Auto-Sort finished ==="
