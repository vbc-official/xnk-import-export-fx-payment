<#
.SYNOPSIS
PowerShell runner for standalone skill repository xnk-import-export-fx-payment.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/xnk-import-export-fx-payment'
)

$ErrorActionPreference = 'Stop'
$SkillId = '275'
$SkillSlug = 'xnk-import-export-fx-payment'
$RepoUrl = 'https://github.com/vbc-official/xnk-import-export-fx-payment.git'

$RequiredInputs = @(
    @{ Field = 'Phương thức thanh toán đã ký'; Detail = 'T/T in advance (trả trước), T/T after shipment (trả sau), D/P, hay D/A.' },
    @{ Field = 'Hồ sơ giao dịch tại ngân hàng'; Detail = 'Sales Contract, Commercial Invoice, Lệnh chuyển tiền quốc tế, Tờ khai hải quan thông quan (nếu trả sau) hoặc Công văn cam kết bổ sung tờ khai (nếu trả trước).' },
    @{ Field = 'Thông tin đối tác & Ngân hàng nhận'; Detail = 'Tên tài khoản, số tài khoản/IBAN, SWIFT Code, ngân hàng trung gian (nếu có) và chi phí chuyển tiền (OUR, SHA, BEN).' },
    @{ Field = 'Lịch trình giao hàng & Nguồn ngoại tệ'; Detail = 'Ngày giao hàng dự kiến (để ước tính thời điểm bổ sung tờ khai) và phương án mua ngoại tệ hay dùng tài khoản ngoại tệ sẵn có.' }
)
$Checklist = @(
    'Bảng so sánh rủi ro và chi phí giữa T/T, D/P, D/A và L/C.',
    'Checklist hồ sơ chuyển tiền T/T trả trước và T/T trả sau tại ngân hàng Việt Nam.',
    'Hướng dẫn lựa chọn cơ cấu phí OUR/SHA/BEN và đọc hiểu điện MT103.',
    'Bảng theo dõi thời hạn bổ sung tờ khai hải quan giải tỏa cam kết ngoại hối.'
)

$WorkflowSteps = @(
    @{ Step = 'Lựa chọn phương thức thanh toán và phân chia phí ngân hàng'; Actions = @('So sánh mức độ rủi ro: T/T trả trước (rủi ro cao cho người mua), D/P (ngân hàng giữ chứng từ đến khi người mua trả tiền), D/A (người mua ký chấp nhận hối phiếu là lấy được hàng - rủi ro cao cho người bán).', 'Thỏa thuận rõ phí chuyển tiền quốc tế: OUR (người chuyển trả toàn bộ phí), SHA (chia sẻ phí - phổ biến), BEN (người nhận trả toàn bộ phí).') },
    @{ Step = 'Chuẩn bị hồ sơ chuyển tiền T/T tại ngân hàng Việt Nam'; Actions = @('Nếu T/T trả trước (đặt cọc): Nộp Hợp đồng, Invoice/PI, Lệnh chuyển tiền và Giấy cam kết bổ sung Tờ khai hải quan (thường cam kết trong vòng 30-90 ngày tùy ngân hàng).', 'Nếu T/T trả sau: Nộp thêm Tờ khai hải quan nhập khẩu đã thông quan và Vận đơn (B/L).') },
    @{ Step = 'Vận hành quy trình Nhờ thu D/P hoặc D/A theo URC 522 (nếu áp dụng)'; Actions = @('Bên bán lập Hối phiếu (Bill of Exchange) và Chỉ thị nhờ thu (Collection Instruction) gửi ngân hàng thu hộ (Collecting Bank) qua ngân hàng chuyển (Remitting Bank).', 'Chỉ thị rõ điều kiện giao chứng từ: D/P at sight (trả tiền ngay mới giao B/L) hay D/A X days (ký chấp nhận hối phiếu là giao B/L).') },
    @{ Step = 'Theo dõi điện SWIFT MT103 và hoàn tất bổ sung tờ khai'; Actions = @('Lấy bản sao điện SWIFT MT103 từ ngân hàng gửi cho nhà cung cấp để xác nhận đã chuyển tiền (và lưu làm chứng từ chứng minh trị giá hải quan).', 'Nộp bổ sung Tờ khai hải quan thông quan cho ngân hàng đúng hạn cam kết đối với các khoản chuyển tiền đặt cọc để tránh bị khóa tính năng thanh toán quốc tế.') },
    @{ Step = 'Đối chiếu công nợ ngoại tệ và lưu trữ chứng từ kế toán'; Actions = @('Ghi nhận chênh lệch tỷ giá hạch toán giữa ngày chuyển tiền đặt cọc, ngày thông quan tờ khai và ngày thanh toán phần còn lại.', 'Lưu trữ đồng bộ Hợp đồng, Invoice, Tờ khai, Lệnh chuyển tiền và điện MT103 phục vụ kiểm toán và quyết toán thuế.') }
)
$Rules = @(
    'Nếu hợp đồng có thanh toán trả chậm (trên 365 ngày kể từ ngày giao hàng/thông quan), giao dịch có thể bị coi là khoản vay nước ngoài và phải đăng ký với Ngân hàng Nhà nước.',
    'Trong phương thức D/P hoặc D/A, ngân hàng CHỈ đóng vai trò trung gian thu hộ, KHÔNG cam kết bảo lãnh thanh toán như L/C: nếu người mua từ chối nhận hàng/trả tiền, người bán phải tự chịu rủi ro lưu bãi và kéo hàng về.',
    'Mục đích chuyển tiền trên Lệnh chuyển tiền phải ghi rõ số Hợp đồng/Invoice và thanh toán tiền hàng hóa (Goods).'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Thực hiện thanh toán quốc tế (T/T, D/P, D/A) và chứng từ ngoại hối ngân hàng'
            Category = 'Xuất Nhập Khẩu, Hải quan & Logistics'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
