import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
