# 把最新的成品页面复制过来并发布到 GitHub Pages
# 用法：双击同目录下的「发布站点.bat」

$ErrorActionPreference = "Stop"

# 自动定位 git（不同电脑安装位置不一样）
$git = (Get-Command git -ErrorAction SilentlyContinue).Source
if (-not $git) {
    foreach ($p in @("C:\Program Files\Git\cmd\git.exe", "D:\Program Files\Git\cmd\git.exe", "C:\Program Files (x86)\Git\cmd\git.exe")) {
        if (Test-Path -LiteralPath $p) { $git = $p; break }
    }
}
if (-not $git) { throw "未找到 git，请先安装 Git for Windows。" }

$proj = "D:\我的文件\doubao\项目"
$dst = "D:\我的文件\doubao-网页站点"

# 源文件 -> 站点文件名
$items = @(
    @{ src = "$proj\钨矿投资\钨矿投资分析报告.html";       name = "钨矿投资分析报告.html" },
    @{ src = "$proj\钨矿投资\钨矿投资汇报材料.html";       name = "钨矿投资汇报材料.html" },
    @{ src = "$proj\钨矿投资\钨矿价格回测系统.html";       name = "钨矿价格回测系统.html" },
    @{ src = "$proj\钨矿投资\钨矿投资一体化控制台.html";   name = "钨矿投资一体化控制台.html" },
    @{ src = "$proj\钨矿投资\钨矿投资分析报告思维导图.png"; name = "钨矿投资分析报告思维导图.png" },
    @{ src = "$proj\班主任工作台\班主任工作台网页应用.html"; name = "班主任工作台.html" },
    @{ src = "$proj\金融工作台\赣州市县域金融数据工作台.html"; name = "jr-workbench.html" }
)

foreach ($it in $items) {
    if (-not (Test-Path -LiteralPath $it.src)) {
        Write-Host "跳过（源文件不存在）: $($it.src)" -ForegroundColor Yellow
        continue
    }
    $to = Join-Path $dst $it.name
    Copy-Item -LiteralPath $it.src -Destination $to -Force
    Write-Host "已更新: $($it.name)"

    # 给网页加 noindex，避免站点被搜索引擎收录
    if ($it.name -like "*.html") {
        $c = Get-Content -LiteralPath $to -Raw -Encoding UTF8
        if ($c -notmatch 'name="robots"') {
            $c = [regex]::Replace($c, '(?i)<head[^>]*>', {
                param($m)
                $m.Value + "`r`n<meta name=`"robots`" content=`"noindex,nofollow`">"
            }, 1)
            Set-Content -LiteralPath $to -Value $c -Encoding utf8 -NoNewline
        }
    }
}

Set-Location -LiteralPath $dst

$changed = & $git status --porcelain
if (-not $changed) {
    Write-Host "页面没有变化，无需发布。" -ForegroundColor Green
    return
}

& $git add -A
& $git commit -q -m "更新页面 $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
& $git push origin main

Write-Host "已发布：https://cyamber.github.io/doubao-site/" -ForegroundColor Green
Write-Host "GitHub 需要 1-2 分钟重新构建，稍后再刷新页面。"

