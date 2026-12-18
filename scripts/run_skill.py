#!/usr/bin/env python3
"""Python runner and input validator for xnk-import-export-fx-payment."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "275",
  "slug": "xnk-import-export-fx-payment",
  "title": "Thực hiện thanh toán quốc tế (T/T, D/P, D/A) và chứng từ ngoại hối ngân hàng",
  "description": "Hướng dẫn quy trình chuyển tiền quốc tế (T/T trả trước/trả sau), nhờ thu chứng từ (D/P, D/A) theo URC 522 và hoàn thiện hồ sơ chứng từ ngoại hối tại ngân hàng thương mại Việt Nam đúng Pháp lệnh Ngoại hối.",
  "category": "Xuất Nhập Khẩu, Hải quan & Logistics",
  "language": "vi",
  "nd30Compliant": true,
  "inputsRequired": [
    {
      "field": "Phương thức thanh toán đã ký",
      "detail": "T/T in advance (trả trước), T/T after shipment (trả sau), D/P, hay D/A."
    },
    {
      "field": "Hồ sơ giao dịch tại ngân hàng",
      "detail": "Sales Contract, Commercial Invoice, Lệnh chuyển tiền quốc tế, Tờ khai hải quan thông quan (nếu trả sau) hoặc Công văn cam kết bổ sung tờ khai (nếu trả trước)."
    },
    {
      "field": "Thông tin đối tác & Ngân hàng nhận",
      "detail": "Tên tài khoản, số tài khoản/IBAN, SWIFT Code, ngân hàng trung gian (nếu có) và chi phí chuyển tiền (OUR, SHA, BEN)."
    },
    {
      "field": "Lịch trình giao hàng & Nguồn ngoại tệ",
      "detail": "Ngày giao hàng dự kiến (để ước tính thời điểm bổ sung tờ khai) và phương án mua ngoại tệ hay dùng tài khoản ngoại tệ sẵn có."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Lựa chọn phương thức thanh toán và phân chia phí ngân hàng",
      "actions": [
        "So sánh mức độ rủi ro: T/T trả trước (rủi ro cao cho người mua), D/P (ngân hàng giữ chứng từ đến khi người mua trả tiền), D/A (người mua ký chấp nhận hối phiếu là lấy được hàng - rủi ro cao cho người bán).",
        "Thỏa thuận rõ phí chuyển tiền quốc tế: OUR (người chuyển trả toàn bộ phí), SHA (chia sẻ phí - phổ biến), BEN (người nhận trả toàn bộ phí)."
      ]
    },
    {
      "stepTitle": "Chuẩn bị hồ sơ chuyển tiền T/T tại ngân hàng Việt Nam",
      "actions": [
        "Nếu T/T trả trước (đặt cọc): Nộp Hợp đồng, Invoice/PI, Lệnh chuyển tiền và Giấy cam kết bổ sung Tờ khai hải quan (thường cam kết trong vòng 30-90 ngày tùy ngân hàng).",
        "Nếu T/T trả sau: Nộp thêm Tờ khai hải quan nhập khẩu đã thông quan và Vận đơn (B/L)."
      ]
    },
    {
      "stepTitle": "Vận hành quy trình Nhờ thu D/P hoặc D/A theo URC 522 (nếu áp dụng)",
      "actions": [
        "Bên bán lập Hối phiếu (Bill of Exchange) và Chỉ thị nhờ thu (Collection Instruction) gửi ngân hàng thu hộ (Collecting Bank) qua ngân hàng chuyển (Remitting Bank).",
        "Chỉ thị rõ điều kiện giao chứng từ: D/P at sight (trả tiền ngay mới giao B/L) hay D/A X days (ký chấp nhận hối phiếu là giao B/L)."
      ]
    },
    {
      "stepTitle": "Theo dõi điện SWIFT MT103 và hoàn tất bổ sung tờ khai",
      "actions": [
        "Lấy bản sao điện SWIFT MT103 từ ngân hàng gửi cho nhà cung cấp để xác nhận đã chuyển tiền (và lưu làm chứng từ chứng minh trị giá hải quan).",
        "Nộp bổ sung Tờ khai hải quan thông quan cho ngân hàng đúng hạn cam kết đối với các khoản chuyển tiền đặt cọc để tránh bị khóa tính năng thanh toán quốc tế."
      ]
    },
    {
      "stepTitle": "Đối chiếu công nợ ngoại tệ và lưu trữ chứng từ kế toán",
      "actions": [
        "Ghi nhận chênh lệch tỷ giá hạch toán giữa ngày chuyển tiền đặt cọc, ngày thông quan tờ khai và ngày thanh toán phần còn lại.",
        "Lưu trữ đồng bộ Hợp đồng, Invoice, Tờ khai, Lệnh chuyển tiền và điện MT103 phục vụ kiểm toán và quyết toán thuế."
      ]
    }
  ],
  "rules": [
    "Nếu hợp đồng có thanh toán trả chậm (trên 365 ngày kể từ ngày giao hàng/thông quan), giao dịch có thể bị coi là khoản vay nước ngoài và phải đăng ký với Ngân hàng Nhà nước.",
    "Trong phương thức D/P hoặc D/A, ngân hàng CHỈ đóng vai trò trung gian thu hộ, KHÔNG cam kết bảo lãnh thanh toán như L/C: nếu người mua từ chối nhận hàng/trả tiền, người bán phải tự chịu rủi ro lưu bãi và kéo hàng về.",
    "Mục đích chuyển tiền trên Lệnh chuyển tiền phải ghi rõ số Hợp đồng/Invoice và thanh toán tiền hàng hóa (Goods)."
  ],
  "pitfalls": [
    "Chuyển tiền đặt cọc T/T đi nước ngoài nhưng sau đó hủy đơn hàng hoặc đi đường tiểu ngạch không có tờ khai hải quan bổ sung cho ngân hàng, dẫn đến vi phạm quy định ngoại hối.",
    "Chọn phí BEN khi thanh toán khiến số tiền thực nhận của nhà cung cấp bị trừ phí ngân hàng trung gian (thiếu 20-50 USD), dẫn đến nhà cung cấp giữ không giao hàng/chứng từ.",
    "Xuất khẩu theo điều kiện D/P nhưng lại phát hành Seaway Bill hoặc giao B/L gốc trực tiếp cho người mua thay vì gửi qua ngân hàng."
  ],
  "checklist": [
    "Bảng so sánh rủi ro và chi phí giữa T/T, D/P, D/A và L/C.",
    "Checklist hồ sơ chuyển tiền T/T trả trước và T/T trả sau tại ngân hàng Việt Nam.",
    "Hướng dẫn lựa chọn cơ cấu phí OUR/SHA/BEN và đọc hiểu điện MT103.",
    "Bảng theo dõi thời hạn bổ sung tờ khai hải quan giải tỏa cam kết ngoại hối."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
