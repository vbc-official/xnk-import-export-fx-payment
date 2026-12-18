#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="275"
SKILL_SLUG="xnk-import-export-fx-payment"
REPO_URL="https://github.com/vbc-official/xnk-import-export-fx-payment.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Phương thức thanh toán đã ký" "T/T in advance (trả trước), T/T after shipment (trả sau), D/P, hay D/A."
  printf '  - %s: %s\n' "Hồ sơ giao dịch tại ngân hàng" "Sales Contract, Commercial Invoice, Lệnh chuyển tiền quốc tế, Tờ khai hải quan thông quan (nếu trả sau) hoặc Công văn cam kết bổ sung tờ khai (nếu trả trước)."
  printf '  - %s: %s\n' "Thông tin đối tác & Ngân hàng nhận" "Tên tài khoản, số tài khoản/IBAN, SWIFT Code, ngân hàng trung gian (nếu có) và chi phí chuyển tiền (OUR, SHA, BEN)."
  printf '  - %s: %s\n' "Lịch trình giao hàng & Nguồn ngoại tệ" "Ngày giao hàng dự kiến (để ước tính thời điểm bổ sung tờ khai) và phương án mua ngoại tệ hay dùng tài khoản ngoại tệ sẵn có."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bảng so sánh rủi ro và chi phí giữa T/T, D/P, D/A và L/C."
  printf '%s\n' "2. [ ] Checklist hồ sơ chuyển tiền T/T trả trước và T/T trả sau tại ngân hàng Việt Nam."
  printf '%s\n' "3. [ ] Hướng dẫn lựa chọn cơ cấu phí OUR/SHA/BEN và đọc hiểu điện MT103."
  printf '%s\n' "4. [ ] Bảng theo dõi thời hạn bổ sung tờ khai hải quan giải tỏa cam kết ngoại hối."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
