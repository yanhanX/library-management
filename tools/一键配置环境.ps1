<#
    图书管理系统 —— 一键配置环境脚本
    作用：自动探测 JDK / Maven / Tomcat / MySQL 的安装位置（不写死路径），
          写入当前用户的环境变量，可选导入数据库、部署 war、启动 Tomcat。
    用法：双击同目录的「一键配置环境.bat」，或
          powershell -ExecutionPolicy Bypass -File 一键配置环境.ps1
    参数：-CheckOnly  只检测不修改
#>
param([switch]$CheckOnly)

$ErrorActionPreference = "Continue"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$report = New-Object System.Collections.Generic.List[string]

function Write-Step([string]$text) {
    Write-Host ""
    Write-Host "=== $text ===" -ForegroundColor Cyan
}

# 读取 java 主版本号，失败返回 0
function Get-JavaMajor([string]$javaExe) {
    try {
        $out = (& $javaExe -version 2>&1 | Out-String)
        if ($out -match 'version "(\d+)\.(\d+)') {
            if ($matches[1] -eq "1") { return [int]$matches[2] }
            return [int]$matches[1]
        }
    } catch { }
    return 0
}

# 判断目录是否为完整 JDK（同时有 java 和 javac）
function Test-Jdk([string]$dir) {
    if ([string]::IsNullOrWhiteSpace($dir)) { return $false }
    return (Test-Path (Join-Path $dir "bin\javac.exe"))
}

# 判断目录是否为 Maven
function Test-Maven([string]$dir) {
    if ([string]::IsNullOrWhiteSpace($dir)) { return $false }
    return (Test-Path (Join-Path $dir "bin\mvn.cmd"))
}

# 判断目录是否为 Tomcat
function Test-Tomcat([string]$dir) {
    if ([string]::IsNullOrWhiteSpace($dir)) { return $false }
    return (Test-Path (Join-Path $dir "bin\catalina.bat"))
}

# 判断目录是否为 MySQL 客户端
function Test-Mysql([string]$dir) {
    if ([string]::IsNullOrWhiteSpace($dir)) { return $false }
    return (Test-Path (Join-Path $dir "bin\mysql.exe"))
}

# 收集候选目录：环境变量 + 常见安装位置 + PATH 反推 + 盘符扫描
function Get-Candidates([string]$envName, [string[]]$patterns, [string]$exeName) {
    $list = New-Object System.Collections.Generic.List[string]
    $val = [Environment]::GetEnvironmentVariable($envName, "User")
    if ($val) { $list.Add($val) }
    $val = [Environment]::GetEnvironmentVariable($envName, "Machine")
    if ($val) { $list.Add($val) }
    $roots = @("C:\", "C:\Program Files", "C:\Program Files (x86)", "C:\Java", "C:\tools",
               "C:\dev", "C:\software", "D:\", "D:\Program Files", "D:\Java", "E:\")
    foreach ($root in $roots) {
        if (-not (Test-Path $root)) { continue }
        foreach ($pat in $patterns) {
            try {
                Get-ChildItem -Path $root -Directory -Filter $pat -ErrorAction SilentlyContinue |
                    ForEach-Object { $list.Add($_.FullName) }
            } catch { }
        }
    }
    $cmd = Get-Command $exeName -ErrorAction SilentlyContinue
    if ($cmd) {
        $binDir = Split-Path -Parent $cmd.Source
        $list.Add((Split-Path -Parent $binDir))
        $list.Add($binDir)
    }
    return $list
}

# 挑第一个满足条件的候选，按 je 排序（大版本优先）
function Pick-Dir($candidates, [scriptblock]$test, [scriptblock]$score) {
    $seen = @{}
    $best = $null
    $bestScore = -1
    foreach ($c in $candidates) {
        if ([string]::IsNullOrWhiteSpace($c)) { continue }
        $c = $c.TrimEnd('\')
        if ($seen.ContainsKey($c.ToLower())) { continue }
        $seen[$c.ToLower()] = 1
        if (-not (& $test $c)) { continue }
        $s = 0
        if ($score) { $s = & $score $c }
        if ($s -gt $bestScore) { $bestScore = $s; $best = $c }
    }
    return $best
}

Write-Host "==================================================" -ForegroundColor Green
Write-Host "  图书管理系统 —— 环境配置" -ForegroundColor Green
Write-Host "==================================================" -ForegroundColor Green
Write-Host ("  当前用户: {0}    管理员: {1}" -f $env:USERNAME, ([bool](New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)))
if ($CheckOnly) { Write-Host "  模式: 仅检测，不修改环境变量" -ForegroundColor Yellow }

# ---------- 1. JDK ----------
Write-Step "1/4 检测 JDK"
$jdkCandidates = Get-Candidates "JAVA_HOME" @("jdk*", "jdk-*", "Java\jdk*") "java.exe"
$jdk = Pick-Dir $jdkCandidates { param($d) Test-Jdk $d } {
    param($d) $v = Get-JavaMajor (Join-Path $d "bin\java.exe")
    if ($v -eq 11) { return 100 }
    if ($v -eq 8) { return 90 }
    if ($v -eq 17) { return 60 }
    return $v
}
$jdkVer = 0
if ($jdk) { $jdkVer = Get-JavaMajor (Join-Path $jdk "bin\java.exe") }
if ($jdk) {
    Write-Host ("  [OK] JDK {0}  {1}" -f $jdkVer, $jdk) -ForegroundColor Green
    if ($jdkVer -notin @(8, 11)) {
        Write-Host ("  [!] 建议使用 JDK 8 或 11，当前 {0} 可能编译失败" -f $jdkVer) -ForegroundColor Yellow
    }
} else {
    Write-Host "  [X] 没有找到 JDK（需要含 javac 的目录）" -ForegroundColor Red
}

# ---------- 2. Maven ----------
Write-Step "2/4 检测 Maven"
$mvnCandidates = Get-Candidates "MAVEN_HOME" @("apache-maven*", "maven*") "mvn.cmd"
$mvn = Pick-Dir $mvnCandidates { param($d) Test-Maven $d } { param($d) 1 }
if (-not $mvn) {
    $m2 = [Environment]::GetEnvironmentVariable("M2_HOME", "Machine")
    if ($m2 -and (Test-Maven $m2)) { $mvn = $m2 }
}
if ($mvn) {
    Write-Host ("  [OK] Maven  {0}" -f $mvn) -ForegroundColor Green
} else {
    Write-Host "  [X] 没有找到 Maven，只有用源码构建时才需要" -ForegroundColor Yellow
}

# ---------- 3. Tomcat ----------
Write-Step "3/4 检测 Tomcat"
$tcCandidates = Get-Candidates "CATALINA_HOME" @("apache-tomcat*", "tomcat*") "catalina.bat"
$tc = Pick-Dir $tcCandidates { param($d) Test-Tomcat $d } {
    param($d) $n = Split-Path -Leaf $d
    if ($n -match "tomcat[-_]?9") { return 100 }
    if ($n -match "tomcat[-_]?8") { return 50 }
    return 40
}
$tcName = ""
if ($tc) {
    $tcName = Split-Path -Leaf $tc
    Write-Host ("  [OK] Tomcat  {0}  ({1})" -f $tcName, $tc) -ForegroundColor Green
    if ($tcName -match "tomcat[-_]?(10|11|12)") {
        Write-Host "  [X] 版本过高！本应用必须用 Tomcat 9.x，10 以上会 404 或 500" -ForegroundColor Red
    }
} else {
    Write-Host "  [X] 没有找到 Tomcat 9" -ForegroundColor Red
}

# ---------- 4. MySQL ----------
Write-Step "4/4 检测 MySQL"
$myCandidates = Get-Candidates "MYSQL_HOME" @("MySQL*", "mysql*", "mysql-8*") "mysql.exe"
$mysql = Pick-Dir $myCandidates { param($d) Test-Mysql $d } {
    param($d) $n = Split-Path -Leaf $d
    if ($n -match "8\.0") { return 100 }
    return 50
}
$mysqlExe = ""
if ($mysql) {
    $mysqlExe = Join-Path $mysql "bin\mysql.exe"
    Write-Host ("  [OK] MySQL   {0}" -f $mysql) -ForegroundColor Green
} else {
    $cmd = Get-Command mysql.exe -ErrorAction SilentlyContinue
    if ($cmd) { $mysqlExe = $cmd.Source; Write-Host ("  [OK] MySQL 客户端  {0}" -f $mysqlExe) -ForegroundColor Green }
    else { Write-Host "  [X] 没有找到 mysql.exe" -ForegroundColor Yellow }
}

# ---------- 汇总 ----------
Write-Step "检测结果"
if (-not $jdk) { Write-Host "  缺少 JDK，请先安装 JDK 8 或 11 再运行本脚本" -ForegroundColor Red }
if (-not $tc) { Write-Host "  缺少 Tomcat 9，本应用无法运行" -ForegroundColor Red }
if ($CheckOnly) {
    Write-Host "  仅检测模式结束。去掉 -CheckOnly 才会写入环境变量。" -ForegroundColor Yellow
    return
}
if (-not $jdk -or -not $tc) {
    Write-Host "  关键组件缺失，未修改任何环境变量。" -ForegroundColor Red
    Read-Host "按回车退出"
    return
}

# ---------- 备份现有变量 ----------
$backupFile = Join-Path $scriptDir ("环境变量备份_{0}.txt" -f (Get-Date -Format "yyyyMMdd_HHmmss"))
$backup = @()
foreach ($n in @("JAVA_HOME", "MAVEN_HOME", "CATALINA_HOME", "MYSQL_HOME")) {
    $backup += ("{0}={1}" -f $n, [Environment]::GetEnvironmentVariable($n, "User"))
}
$backup += ("Path={0}" -f [Environment]::GetEnvironmentVariable("Path", "User"))
$backup | Set-Content -Path $backupFile -Encoding UTF8
Write-Host ("  已备份原环境变量到: {0}" -f $backupFile) -ForegroundColor DarkGray

# ---------- 写入用户环境变量 ----------
Write-Step "写入用户环境变量"
function Set-UserEnv([string]$name, [string]$value) {
    if ([string]::IsNullOrWhiteSpace($value)) { return }
    $old = [Environment]::GetEnvironmentVariable($name, "User")
    if ($old -ne $value) {
        [Environment]::SetEnvironmentVariable($name, $value, "User")
        Write-Host ("  {0} <- {1}" -f $name, $value)
    } else {
        Write-Host ("  {0} 已正确，无需修改" -f $name) -ForegroundColor DarkGray
    }
    Set-Item -Path ("Env:" + $name) -Value $value
}
Set-UserEnv "JAVA_HOME" $jdk
Set-UserEnv "MAVEN_HOME" $mvn
Set-UserEnv "CATALINA_HOME" $tc
if ($mysql) { Set-UserEnv "MYSQL_HOME" $mysql }

# PATH 追加缺失项
$pathParts = @()
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($userPath) { $pathParts = $userPath -split ";" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } }
$addBins = @()
if ($jdk) { $addBins += (Join-Path $jdk "bin") }
if ($mvn) { $addBins += (Join-Path $mvn "bin") }
if ($tc) { $addBins += (Join-Path $tc "bin") }
if ($mysql) { $addBins += (Join-Path $mysql "bin") }
$changed = $false
foreach ($bin in $addBins) {
    $exists = $false
    foreach ($p in $pathParts) { if ($p.TrimEnd('\') -ieq $bin.TrimEnd('\')) { $exists = $true; break } }
    if (-not $exists) { $pathParts += $bin; $changed = $true; Write-Host ("  PATH += {0}" -f $bin) }
}
if ($changed) {
    [Environment]::SetEnvironmentVariable("Path", ($pathParts -join ";"), "User")
} else {
    Write-Host "  PATH 已包含全部 bin 目录，无需修改" -ForegroundColor DarkGray
}
$env:Path = (($pathParts + ([Environment]::GetEnvironmentVariable("Path", "Machine") -split ";")) -join ";")

# ---------- 数据库 ----------
Write-Step "导入数据库（可跳过）"
$sqlFile = Join-Path $scriptDir "02-数据库\library.sql"
if (-not $mysqlExe) {
    Write-Host "  没有 mysql 客户端，跳过。请手动导入 02-数据库\library.sql" -ForegroundColor Yellow
} elseif (-not (Test-Path $sqlFile)) {
    Write-Host "  找不到 02-数据库\library.sql，跳过" -ForegroundColor Yellow
} else {
    $ans = Read-Host "  是否现在导入 library_db？会先删除同名库 (y/n，默认 n)"
    if ($ans -eq "y") {
        $pwd = Read-Host "  请输入 MySQL root 密码（直接回车表示 root）"
        if ([string]::IsNullOrEmpty($pwd)) { $pwd = "root" }
        $sqlDir = Split-Path -Parent $sqlFile
        Push-Location $sqlDir
        try {
            & $mysqlExe -uroot -p$pwd --default-character-set=utf8mb4 -e "source library.sql"
            if ($LASTEXITCODE -eq 0) { Write-Host "  [OK] 数据库导入完成" -ForegroundColor Green }
            else { Write-Host "  [X] 导入失败，请检查密码或 MySQL 是否启动" -ForegroundColor Red }
        } finally { Pop-Location }
    } else {
        Write-Host "  已跳过导入" -ForegroundColor DarkGray
    }
}

# ---------- 部署与启动 ----------
Write-Step "部署并启动（可跳过）"
$war = Join-Path $scriptDir "03-部署包\library-management.war"
if (-not $war -or -not (Test-Path $war)) {
    Write-Host "  找不到 03-部署包\library-management.war，跳过" -ForegroundColor Yellow
} else {
    $ans = Read-Host "  是否复制 war 到 Tomcat 并启动？(y/n，默认 n)"
    if ($ans -eq "y") {
        $webapps = Join-Path $tc "webapps"
        Copy-Item $war (Join-Path $webapps "library-management.war") -Force
        Write-Host ("  [OK] 已复制到 {0}" -f (Join-Path $webapps "library-management.war")) -ForegroundColor Green
        $stale = Join-Path $webapps "library-management"
        if (Test-Path $stale) {
            Remove-Item $stale -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "  已清理旧的解压目录，避免部署冲突" -ForegroundColor DarkGray
        }
        $work = Join-Path $tc "work\Catalina\localhost\library-management"
        if (Test-Path $work) { Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue }
        Write-Host "  正在启动 Tomcat ..." -ForegroundColor DarkGray
        Start-Process -FilePath (Join-Path $tc "bin\startup.bat") -WorkingDirectory (Join-Path $tc "bin") -WindowStyle Hidden
        Start-Sleep -Seconds 20
        $url = "http://localhost:8080/library-management/login"
        try {
            $resp = Invoke-WebRequest -UseBasicParsing -Uri $url -TimeoutSec 10
            Write-Host ("  [OK] 登录页 HTTP {0}" -f $resp.StatusCode) -ForegroundColor Green
        } catch {
            Write-Host "  [!] 暂时访问不到，可能还在解压 war，等 20 秒再刷新" -ForegroundColor Yellow
        }
        Start-Process $url
    } else {
        Write-Host "  已跳过部署" -ForegroundColor DarkGray
    }
}

Write-Step "完成"
Write-Host "  环境变量已写入当前用户，已打开的 cmd 窗口需要重开才生效。" -ForegroundColor Green
Write-Host "  自检请运行: 检查环境.bat" -ForegroundColor Green
Write-Host "  地址: http://localhost:8080/library-management/login" -ForegroundColor Green
Write-Host "  账号: admin / 123456" -ForegroundColor Green
Read-Host "按回车退出"