# 把最新的成品页面复制过来并发布到 GitHub Pages
# 用法：双击同目录下的「发布站点.bat」

$ErrorActionPreference = "Stop"
$git = "C:\Program Files\Git\cmd\git.exe"
$src = "D:\我的文件\doubao\钨矿投资"
$dst = "D:\我的文件\doubao-网页站点"

$files = @(
    "钨矿投资分析报告.html",
    "钨矿价格回测系统.html",
    "钨矿投资一体化控制台.html",
    "钨矿投资汇报材料.html",
    "钨矿投资分析报告思维导图.png"
)

foreach ($f in $files) {
    $from = Join-Path $src $f
    if (Test-Path -LiteralPath $from) {
        Copy-Item -LiteralPath $from -Destination (Join-Path $dst $f) -Force
        Write-Host "已更新: $f"
    } else {
        Write-Host "跳过（源文件不存在）: $f" -ForegroundColor Yellow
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
