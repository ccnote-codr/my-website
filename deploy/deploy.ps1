#Requires -Version 5.1
<#
.SYNOPSIS
    把 D:\my-site 的站点文件一键上传到腾讯云轻量服务器。

.DESCRIPTION
    只上传需要公开的文件（10 个 html + style.css + images），
    不会上传 docs/、作业包/、my-website/、README.md。

.EXAMPLE
    .\deploy\deploy.ps1 -Server 123.45.67.89

.EXAMPLE
    .\deploy\deploy.ps1 -Server 123.45.67.89 -WithNginx
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Server,

    [string]$User = 'ubuntu',

    [string]$RemoteDir = '/var/www/mysite',

    # 首次部署时加上此开关：顺便上传 Nginx 配置到服务器 /tmp/
    [switch]$WithNginx
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$siteFiles = @(
    'index.html', 'about.html', 'projects.html', 'skills.html', 'courses.html',
    'timeline.html', 'reading.html', 'certificates.html', 'site.html', 'contact.html',
    'style.css'
)

Write-Host "== 1/4 检查本地文件 ==" -ForegroundColor Cyan
$missing = @()
foreach ($f in $siteFiles) {
    if (-not (Test-Path -LiteralPath (Join-Path $root $f))) { $missing += $f }
}
if (-not (Test-Path -LiteralPath (Join-Path $root 'images'))) { $missing += 'images/' }
if ($missing.Count -gt 0) {
    throw "缺少文件：$($missing -join ', ')（请确认在项目根目录的子目录下运行，路径：$root）"
}
Write-Host "  站点文件齐全，共 $($siteFiles.Count) 个页面/样式 + images/" -ForegroundColor Green

Write-Host "== 2/4 检查 ssh / scp 与服务器连通性 ==" -ForegroundColor Cyan
foreach ($cmd in 'ssh', 'scp') {
    if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
        throw "找不到 $cmd 命令，请确认 Windows 已安装 OpenSSH 客户端。"
    }
}
$tcp = Test-NetConnection -ComputerName $Server -Port 22 -InformationLevel Quiet -WarningAction SilentlyContinue
if (-not $tcp) {
    throw "连不上 $Server 的 22 端口：确认实例已开机、防火墙放通 SSH(22)、IP 没写错。"
}
Write-Host "  22 端口可达" -ForegroundColor Green

Write-Host "== 3/4 上传站点文件 ==" -ForegroundColor Cyan
Push-Location $root
try {
    $paths = $siteFiles | ForEach-Object { Join-Path $root $_ }
    scp @paths "${User}@${Server}:$RemoteDir/"
    if ($LASTEXITCODE -ne 0) { throw "scp 上传页面文件失败（退出码 $LASTEXITCODE）" }

    scp -r (Join-Path $root 'images') "${User}@${Server}:$RemoteDir/"
    if ($LASTEXITCODE -ne 0) { throw "scp 上传 images 失败（退出码 $LASTEXITCODE）" }
}
finally {
    Pop-Location
}
Write-Host "  已上传到 $RemoteDir" -ForegroundColor Green

if ($WithNginx) {
    Write-Host "== 额外：上传 Nginx 站点配置 ==" -ForegroundColor Cyan
    scp (Join-Path $PSScriptRoot 'nginx-mysite.conf') "${User}@${Server}:/tmp/"
    Write-Host @"

  配置已上传到服务器 /tmp/。登录服务器后依次执行：

    sudo mkdir -p $RemoteDir
    sudo chown -R ${User}:${User} $RemoteDir
    sudo mv /tmp/nginx-mysite.conf /etc/nginx/sites-available/mysite
    sudo ln -sf /etc/nginx/sites-available/mysite /etc/nginx/sites-enabled/mysite
    sudo rm -f /etc/nginx/sites-enabled/default
    sudo nginx -t && sudo systemctl reload nginx

"@ -ForegroundColor Yellow
}

Write-Host "== 4/4 线上验证 ==" -ForegroundColor Cyan
try {
    $resp = Invoke-WebRequest -Uri "http://$Server/" -UseBasicParsing -TimeoutSec 15
    $title = [regex]::Match($resp.Content, '<title>(.*?)</title>').Groups[1].Value
    Write-Host "  HTTP $($resp.StatusCode)  <title>$title</title>" -ForegroundColor Green
    Write-Host "  打开 http://$Server/ 查看效果（Ctrl+F5 强制刷新）" -ForegroundColor Green
}
catch {
    Write-Warning "上传完成，但访问 http://$Server/ 未成功：$($_.Exception.Message)"
    Write-Warning "若还没配置 Nginx，请加上 -WithNginx 重新运行，或按 docs/部署手册.md 第 5 章操作。"
}