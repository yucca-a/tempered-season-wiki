@echo off
chcp 65001 >nul
setlocal
title Klei 饥荒双活动免油猴一键自动领皮肤工具 (by Yucca)
set "YUCCA_SELF=%~f0"
set "YUCCA_VER=3.3.0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$app=Join-Path $env:LOCALAPPDATA 'yucca-klei-auto'; [void](New-Item -ItemType Directory -Force -Path $app); $raw=[IO.File]::ReadAllText($env:YUCCA_SELF,[Text.Encoding]::UTF8); $m1='::YUCCA_PS1_BEGIN::'; $m2='::YUCCA_JS_BEGIN::'; $i1=$raw.LastIndexOf($m1); $i2=$raw.LastIndexOf($m2); $ps1=$raw.Substring($i1+$m1.Length,$i2-$i1-$m1.Length).Trim(); $js=$raw.Substring($i2+$m2.Length).Trim(); [IO.File]::WriteAllText((Join-Path $app 'runner.ps1'),$ps1,(New-Object Text.UTF8Encoding($true))); $jsPath=Join-Path $app 'findersfeast-auto.user.js'; $w=$true; if(Test-Path $jsPath){$h=[IO.File]::ReadAllText($jsPath,[Text.Encoding]::UTF8); if($h.Substring(0,[Math]::Min(600,$h.Length)) -match '@version\s+([\d.]+)'){if([version]$Matches[1] -gt [version]$env:YUCCA_VER){$w=$false}}}; if($w){[IO.File]::WriteAllText($jsPath,$js,(New-Object Text.UTF8Encoding($false)))}"
if errorlevel 1 (
  echo 释放脚本失败，请将本文件放到普通文件夹后再双击运行。
  pause
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%LOCALAPPDATA%\yucca-klei-auto\runner.ps1" %*
echo.
pause
exit /b 0

::YUCCA_PS1_BEGIN::
# Klei 饥荒双活动免油猴一键自动领皮肤工具（纯 Windows 原生 PowerShell 5.1，零依赖、免 Node.js）
# 作者：Yucca (https://space.bilibili.com/5140315)
param([string]$Mode = '')

$ErrorActionPreference = 'Stop'
[Console]::InputEncoding  = New-Object System.Text.UTF8Encoding($false)
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

Add-Type -AssemblyName System.Web.Extensions

$RootDir     = Split-Path -Parent $MyInvocation.MyCommand.Path
$UserJsPath  = Join-Path $RootDir 'findersfeast-auto.user.js'
$ProfileDir  = if ($env:KLEI_PROFILE) { $env:KLEI_PROFILE } else { Join-Path $RootDir 'browser-profile' }
$LaunchPort  = 9333
$GithubApi   = 'https://api.github.com/repos/yucca-a/tempered-season-wiki/releases/latest'
$GithubDl    = 'https://github.com/yucca-a/tempered-season-wiki/releases/latest/download/findersfeast-auto.user.js'

$script:JsonSer = New-Object System.Web.Script.Serialization.JavaScriptSerializer
$script:JsonSer.MaxJsonLength = 67108864

function To-JsonStr($obj) {
  return $script:JsonSer.Serialize($obj)
}

function From-JsonStr([string]$s) {
  return $script:JsonSer.DeserializeObject($s)
}

function Get-LocalVersion {
  if (-not (Test-Path $UserJsPath)) { return '0.0.0' }
  $head = (Get-Content -Path $UserJsPath -Encoding UTF8 -TotalCount 20) -join "`n"
  if ($head -match '@version\s+([\d.]+)') { return $Matches[1] }
  return '0.0.0'
}

function Compare-Ver([string]$a, [string]$b) {
  $pa = $a.Split('.') | ForEach-Object { [int]$_ }
  $pb = $b.Split('.') | ForEach-Object { [int]$_ }
  $len = [Math]::Max($pa.Count, $pb.Count)
  for ($i = 0; $i -lt $len; $i++) {
    $va = if ($i -lt $pa.Count) { $pa[$i] } else { 0 }
    $vb = if ($i -lt $pb.Count) { $pb[$i] } else { 0 }
    if ($va -ne $vb) { return $va - $vb }
  }
  return 0
}

function Http-GetText([string]$url, [int]$timeoutMs = 10000) {
  $req = [System.Net.HttpWebRequest]::Create($url)
  $req.Method = 'GET'
  $req.Timeout = $timeoutMs
  $req.ReadWriteTimeout = $timeoutMs
  $req.UserAgent = 'yucca-klei-auto'
  $req.Accept = 'application/vnd.github+json,*/*'
  $resp = $req.GetResponse()
  try {
    $sr = New-Object System.IO.StreamReader($resp.GetResponseStream(), [System.Text.Encoding]::UTF8)
    return $sr.ReadToEnd()
  } finally {
    $resp.Close()
  }
}

function Sync-FromGithub([bool]$Verbose = $false) {
  $localVer = Get-LocalVersion
  if ($Verbose) { Write-Host "正在检查 GitHub 最新版（当前本地 v$localVer）..." }
  try {
    $raw = Http-GetText $GithubApi 8000
    $rel = From-JsonStr $raw
    $remoteVer = ''
    if ($rel['name'] -and ($rel['name'] -match 'v(\d+(?:\.\d+)+)')) { $remoteVer = $Matches[1] }
    elseif ($rel['tag_name'] -and ($rel['tag_name'] -match 'v(\d+(?:\.\d+)+)')) { $remoteVer = $Matches[1] }

    $dlUrl = $GithubDl
    if ($rel['assets']) {
      foreach ($a in $rel['assets']) {
        if ($a['name'] -eq 'findersfeast-auto.user.js' -and $a['browser_download_url']) {
          $dlUrl = [string]$a['browser_download_url']
          break
        }
      }
    }

    if ($remoteVer -and (Compare-Ver $remoteVer $localVer) -gt 0) {
      Write-Host "发现 GitHub 新版本 v$remoteVer，正在自动拉取最新脚本..." -ForegroundColor Green
      $code = Http-GetText $dlUrl 20000
      if ($code -notlike '*==UserScript==*') { throw '下载内容校验失败' }
      [System.IO.File]::WriteAllText($UserJsPath, $code, (New-Object System.Text.UTF8Encoding($false)))
      Write-Host "已自动更新至 v$remoteVer！" -ForegroundColor Green
      return $true
    }
    if ($Verbose) { Write-Host "当前已是最新版本 v$localVer。" -ForegroundColor Cyan }
  } catch {
    if ($Verbose) { Write-Host ("检查更新失败（将使用本地脚本 v$localVer）：" + $_.Exception.Message) -ForegroundColor Yellow }
  }
  return $false
}

function Find-QQBrowser {
  try {
    $p = (Get-Process QQBrowser -ErrorAction SilentlyContinue | Select-Object -First 1).Path
    if ($p -and (Test-Path $p)) { return $p }
    $keys = @(
      'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
      'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
      'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    $items = Get-ItemProperty $keys -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -match 'QQ浏览器|QQBrowser' }
    foreach ($it in $items) {
      $dirs = @($it.InstallLocation)
      if ($it.DisplayIcon) {
        $ic = ($it.DisplayIcon -replace '"', '') -replace ',\d+$', ''
        if ($ic) { $dirs += (Split-Path -Parent $ic) }
      }
      foreach ($d in $dirs) {
        if ($d) {
          $cand = Join-Path $d 'QQBrowser.exe'
          if (Test-Path $cand) { return $cand }
        }
      }
    }
  } catch {}
  return ''
}

function Find-BrowserExe {
  $pf   = $env:ProgramFiles
  $pf86 = ${env:ProgramFiles(x86)}
  $la   = $env:LOCALAPPDATA
  $cands = @(
    $env:FF_BROWSER,
    $(if ($pf)   { Join-Path $pf   'Google\Chrome\Application\chrome.exe' }),
    $(if ($pf86) { Join-Path $pf86 'Google\Chrome\Application\chrome.exe' }),
    $(if ($la)   { Join-Path $la   'Google\Chrome\Application\chrome.exe' }),
    $(if ($pf86) { Join-Path $pf86 'Microsoft\Edge\Application\msedge.exe' }),
    $(if ($pf)   { Join-Path $pf   'Microsoft\Edge\Application\msedge.exe' }),
    $(if ($la)   { Join-Path $la   'Microsoft\Edge\Application\msedge.exe' }),
    $(if ($pf)   { Join-Path $pf   'BraveSoftware\Brave-Browser\Application\brave.exe' }),
    $(if ($pf86) { Join-Path $pf86 'BraveSoftware\Brave-Browser\Application\brave.exe' }),
    $(if ($la)   { Join-Path $la   'Chromium\Application\chrome.exe' }),
    $(if ($la)   { Join-Path $la   '360Chrome\Chrome\Application\360chrome.exe' })
  )
  foreach ($c in $cands) {
    if ($c -and (Test-Path $c)) { return $c }
  }
  return (Find-QQBrowser)
}

function Test-CdpAlive([string]$base) {
  try {
    $j = From-JsonStr (Http-GetText "$base/json/version" 1500)
    $b = [string]$j['Browser']
    return ($b -and ($b -notmatch 'node\.js'))
  } catch {
    return $false
  }
}

function Find-CdpBase {
  $bases = @()
  if ($env:FF_CDP) { $bases += $env:FF_CDP.TrimEnd('/') }
  foreach ($p in @(9333, 9222, 9223)) { $bases += "http://127.0.0.1:$p" }
  foreach ($b in $bases) {
    if (Test-CdpAlive $b) { return $b }
  }
  return ''
}

function Get-CdpPages([string]$base) {
  try { return (From-JsonStr (Http-GetText "$base/json/list" 3000)) } catch { return @() }
}

# ---- 纯 .NET ClientWebSocket CDP 客户端（单连接持久化接收，永不取消 ReceiveAsync）----
function New-CdpSession([string]$wsUrl) {
  $ws = New-Object System.Net.WebSockets.ClientWebSocket
  [void]$ws.ConnectAsync([Uri]$wsUrl, [System.Threading.CancellationToken]::None).Wait()
  $buf = New-Object byte[] 65536
  $seg = New-Object 'System.ArraySegment[byte]' -ArgumentList @(,$buf)
  $ms  = New-Object System.IO.MemoryStream
  $rx  = $ws.ReceiveAsync($seg, [System.Threading.CancellationToken]::None)
  return [PSCustomObject]@{
    Ws     = $ws
    Buf    = $buf
    Seg    = $seg
    Ms     = $ms
    RxTask = $rx
    Mid    = 0
    Closed = $false
  }
}

function Close-CdpSession($sess) {
  try { if ($sess -and $sess.Ws) { $sess.Ws.Dispose() } } catch {}
}

function Send-CdpRaw($sess, [string]$json) {
  $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
  $seg = New-Object 'System.ArraySegment[byte]' -ArgumentList @(,$bytes)
  [void]$sess.Ws.SendAsync($seg, [System.Net.WebSockets.WebSocketMessageType]::Text, $true, [System.Threading.CancellationToken]::None).Wait()
}

function Try-ReadCdpMessage($sess) {
  if ($sess.Closed -or -not $sess.RxTask) { return $null }
  if (-not $sess.RxTask.IsCompleted) { return $null }
  try {
    $res = $sess.RxTask.GetAwaiter().GetResult()
  } catch {
    $sess.Closed = $true
    return $null
  }
  if ($res.MessageType -eq [System.Net.WebSockets.WebSocketMessageType]::Close) {
    $sess.Closed = $true
    return $null
  }
  if ($res.Count -gt 0) {
    $sess.Ms.Write($sess.Buf, 0, $res.Count)
  }
  $fullText = $null
  if ($res.EndOfMessage) {
    $fullText = [System.Text.Encoding]::UTF8.GetString($sess.Ms.ToArray())
    $sess.Ms.SetLength(0)
  }
  $sess.RxTask = $sess.Ws.ReceiveAsync($sess.Seg, [System.Threading.CancellationToken]::None)
  if ($null -ne $fullText) {
    try { return (From-JsonStr $fullText) } catch { return $null }
  }
  return $null
}

function Handle-CdpEvent($sess, $msg) {
  if (-not $msg -or -not $msg['method']) { return }
  $method = [string]$msg['method']
  if ($method -eq 'Runtime.consoleAPICalled') {
    $argsList = $msg['params']['args']
    if ($argsList) {
      $parts = @()
      foreach ($a in $argsList) {
        if ($a.ContainsKey('value') -and $null -ne $a['value']) { $parts += [string]$a['value'] }
        elseif ($a.ContainsKey('description') -and $a['description']) { $parts += [string]$a['description'] }
      }
      $line = ($parts -join ' ').Trim()
      if ($line -and ($line -notmatch '^[━=]{6,}')) { Write-Host ("  " + $line) }
    }
  } elseif ($method -eq 'Page.javascriptDialogOpening') {
    Write-Host "  （页面弹出对话框，已自动点确定）" -ForegroundColor Yellow
    $sess.Mid++
    $req = To-JsonStr @{ id = $sess.Mid; method = 'Page.handleJavaScriptDialog'; params = @{ accept = $true } }
    try { Send-CdpRaw $sess $req } catch {}
  }
}

function Pump-CdpEvents($sess) {
  while (-not $sess.Closed -and $sess.RxTask.IsCompleted) {
    $m = Try-ReadCdpMessage $sess
    if ($m) { Handle-CdpEvent $sess $m }
  }
}

function Invoke-Cdp($sess, [string]$method, $params = @{}, [int]$timeoutMs = 60000) {
  if ($sess.Closed) { throw '浏览器调试连接已断开' }
  $sess.Mid++
  $reqId = $sess.Mid
  Send-CdpRaw $sess (To-JsonStr @{ id = $reqId; method = $method; params = $params })
  $deadline = [DateTime]::UtcNow.AddMilliseconds($timeoutMs)
  while (-not $sess.Closed -and [DateTime]::UtcNow -lt $deadline) {
    if ($sess.RxTask.IsCompleted) {
      $m = Try-ReadCdpMessage $sess
      if ($m) {
        if ($m.ContainsKey('id') -and [int]$m['id'] -eq $reqId) {
          if ($m.ContainsKey('error') -and $m['error']) {
            throw ("CDP 错误: " + (To-JsonStr $m['error']))
          }
          return $m['result']
        }
        Handle-CdpEvent $sess $m
      }
    } else {
      Start-Sleep -Milliseconds 25
    }
  }
  throw "CDP 请求超时: $method"
}

function Eval-Js($sess, [string]$expr, [bool]$awaitPromise = $false) {
  $r = Invoke-Cdp $sess 'Runtime.evaluate' @{ expression = $expr; awaitPromise = $awaitPromise; returnByValue = $true }
  if ($r -and $r.ContainsKey('exceptionDetails') -and $r['exceptionDetails']) {
    $ex = $r['exceptionDetails']
    $txt = if ($ex['exception'] -and $ex['exception']['description']) { [string]$ex['exception']['description'] } else { [string]$ex['text'] }
    throw ("页面脚本出错: " + $txt.Substring(0, [Math]::Min(300, $txt.Length)))
  }
  if ($r -and $r['result'] -and $r['result'].ContainsKey('value')) { return $r['result']['value'] }
  return $null
}

function Ensure-TargetPage([string]$targetUrl, [string]$hostPattern) {
  $base = Find-CdpBase
  if (-not $base) {
    $exe = Find-BrowserExe
    if (-not $exe) {
      throw '未找到 Chrome / Edge / Brave / QQ 浏览器。可设置环境变量 FF_BROWSER 指定浏览器 exe 路径。'
    }
    if (-not (Test-Path $ProfileDir)) { New-Item -ItemType Directory -Force -Path $ProfileDir | Out-Null }
    Write-Host ("正在启动浏览器：" + (Split-Path -Leaf $exe) + "（独立登录档案：$ProfileDir）") -ForegroundColor Cyan
    $argStr = "--remote-debugging-port=$LaunchPort --user-data-dir=`"$ProfileDir`" --no-first-run --no-default-browser-check --hide-crash-restore-bubble `"$targetUrl`""
    Start-Process -FilePath $exe -ArgumentList $argStr
    for ($i = 0; $i -lt 40; $i++) {
      if (Test-CdpAlive "http://127.0.0.1:$LaunchPort") {
        $base = "http://127.0.0.1:$LaunchPort"
        break
      }
      Start-Sleep -Milliseconds 500
    }
    if (-not $base) {
      throw "调试端口 $LaunchPort 启动超时。若 QQ 浏览器/Chrome 已在托盘常驻，请先完全退出后重试。"
    }
  } else {
    Write-Host "已复用当前调试浏览器 ($base)" -ForegroundColor Cyan
  }

  $pages = Get-CdpPages $base
  $page = $pages | Where-Object { $_['type'] -eq 'page' -and ([string]$_['url'] -match $hostPattern) } | Select-Object -First 1
  if (-not $page) {
    $blank = $pages | Where-Object { $_['type'] -eq 'page' -and ([string]$_['url'] -match '^(about:blank|edge://newtab|chrome://newtab)') } | Select-Object -First 1
    if ($blank -and $blank['webSocketDebuggerUrl']) {
      $s = New-CdpSession ([string]$blank['webSocketDebuggerUrl'])
      try { Invoke-Cdp $s 'Page.navigate' @{ url = $targetUrl } | Out-Null } finally { Close-CdpSession $s }
      $page = $blank
    } else {
      $ver = From-JsonStr (Http-GetText "$base/json/version" 3000)
      $s = New-CdpSession ([string]$ver['webSocketDebuggerUrl'])
      $created = $null
      try { $created = Invoke-Cdp $s 'Target.createTarget' @{ url = $targetUrl } } finally { Close-CdpSession $s }
      Start-Sleep -Milliseconds 1000
      $pages = Get-CdpPages $base
      if ($created -and $created['targetId']) {
        $page = $pages | Where-Object { $_['id'] -eq $created['targetId'] } | Select-Object -First 1
      }
      if (-not $page) { $page = $pages | Where-Object { $_['type'] -eq 'page' } | Select-Object -First 1 }
    }
  }
  if (-not $page -or -not $page['webSocketDebuggerUrl']) {
    throw '未能获取活动页标签，请重试。'
  }
  return $page
}

function Run-Activity([string]$act) {
  $isFF = ($act -eq 'ff')
  $targetUrl = if ($isFF) { 'https://findersfeast.klei.com/' } else { 'https://exspectamus.dontstarvetogether.com/' }
  $hostRe    = if ($isFF) { 'findersfeast\.klei\.com' } else { 'exspectamus\.dontstarvetogether\.com' }

  $page = Ensure-TargetPage $targetUrl $hostRe
  $sess = New-CdpSession ([string]$page['webSocketDebuggerUrl'])
  try {
    Invoke-Cdp $sess 'Runtime.enable' @{} | Out-Null
    Invoke-Cdp $sess 'Page.enable' @{} | Out-Null

    $toldLogin = $false
    $ready = $false
    for ($i = 0; $i -lt 600; $i++) {
      if ($sess.Closed) { throw '浏览器窗口已关闭。' }
      try {
        $href = [string](Eval-Js $sess 'String(location.href)')
        if (($href -match 'accounts\.klei\.com|steamcommunity\.com') -and ($href -notmatch $hostRe)) {
          if (-not $toldLogin) {
            Write-Host ''
            Write-Host '请在弹出的浏览器窗口中登录 Klei / Steam 账号（登录一次后会记住状态）。' -ForegroundColor Yellow
            Write-Host '登录完成后会自动继续，无需关闭黑窗口……' -ForegroundColor Yellow
            Write-Host ''
            $toldLogin = $true
          }
        } elseif ($href -match $hostRe) {
          $chk = if ($isFF) { '!!document.querySelector("#openmap .dynamic-element")' } else { 'String(document.readyState)==="complete" && document.body && document.body.getAttribute("page") !== null' }
          if (Eval-Js $sess $chk) { $ready = $true; break }
        }
      } catch {}
      Pump-CdpEvents $sess
      Start-Sleep -Milliseconds 1000
    }
    if (-not $ready) { throw '等待活动页就绪超时，请确认网络正常（必要时开启加速器）后重试。' }

    $ver = Get-LocalVersion
    Write-Host ""
    Write-Host "活动页已就绪，正在注入脚本 v$ver……" -ForegroundColor Green
    $scriptSrc = [System.IO.File]::ReadAllText($UserJsPath, [System.Text.Encoding]::UTF8)

    if ($isFF) {
      $loaded = [bool](Eval-Js $sess '!!(window.__ffAuto && typeof window.__ffAuto.runAll === "function")')
      if (-not $loaded) {
        Eval-Js $sess $scriptSrc | Out-Null
        Start-Sleep -Milliseconds 600
      }
      Write-Host '开始全自动完成圣诞寻宝盛宴（接口直连模式，无视分辨率/网页缩放）……' -ForegroundColor Cyan
      Write-Host ''
      $kick = 'window.__cliDone=false; window.__cliRes=null; (async()=>{ try { window.__cliRes = await window.__ffAuto.runAll(); } catch(e) { window.__cliRes = { ok:false, error:String(e && e.message || e) }; } finally { window.__cliDone=true; } })(); "ok"'
      Eval-Js $sess $kick | Out-Null
    } else {
      $loaded = [bool](Eval-Js $sess 'typeof window.auto === "function" && typeof window.stop === "function"')
      if (-not $loaded) {
        Eval-Js $sess $scriptSrc | Out-Null
        Start-Sleep -Milliseconds 600
      }
      Write-Host '开始全自动完成「吾等静候」44 阶段解谜（运行期间请勿最小化浏览器窗口）……' -ForegroundColor Cyan
      Write-Host ''
      $kick = 'window.__cliDone=false; window.__cliRes=null; (async()=>{ try { await window.auto(); window.__cliRes={ ok:true }; } catch(e) { window.__cliRes={ ok:false, error:String(e && e.message || e) }; } finally { window.__cliDone=true; } })(); "ok"'
      Eval-Js $sess $kick | Out-Null
    }

    while (-not $sess.Closed) {
      Pump-CdpEvents $sess
      Start-Sleep -Milliseconds 1200
      try {
        if ([bool](Eval-Js $sess '!!window.__cliDone')) {
          $resStr = [string](Eval-Js $sess 'JSON.stringify(window.__cliRes || {})')
          Write-Host ''
          Write-Host ("执行结束：" + $resStr) -ForegroundColor Green
          break
        }
      } catch {}
    }
  } finally {
    Close-CdpSession $sess
  }
}

# ---- 主入口 ----
Write-Host '========================================================' -ForegroundColor Yellow
Write-Host '  Klei 饥荒双活动免油猴一键自动领皮肤工具 (作者: Yucca)' -ForegroundColor Yellow
Write-Host '  纯 Windows 原生运行 · 无需安装 Node.js 或油猴扩展' -ForegroundColor Green
Write-Host '  B站主页: https://space.bilibili.com/5140315' -ForegroundColor Cyan
Write-Host '========================================================' -ForegroundColor Yellow

if ($Mode -eq 'selftest') {
  # 仅做本地自检（不启动浏览器）
  Write-Host ("SELFTEST OK: ver=" + (Get-LocalVersion) + " browser=" + (Split-Path -Leaf (Find-BrowserExe)))
  exit 0
}

Sync-FromGithub $false | Out-Null

if ($Mode -eq 'ff')  { Run-Activity 'ff'; exit 0 }
if ($Mode -eq 'exs') { Run-Activity 'exs'; exit 0 }

while ($true) {
  $v = Get-LocalVersion
  Write-Host ''
  Write-Host "当前脚本版本：v$v" -ForegroundColor Cyan
  Write-Host "  [1] 圣诞寻宝盛宴 Finder's Feast (12/2 ~ 1/1 全 31 天完结版，接口直连不受缩放影响)"
  Write-Host '  [2] 吾等静候 · 收音机解密 (44 阶段 · 5000 科雷点全自动)'
  Write-Host '  [3] 检查并拉取 GitHub 最新版脚本'
  Write-Host '  [0] 退出'
  Write-Host ''
  $ans = (Read-Host '请输入编号并回车').Trim()
  if ($ans -eq '0' -or $ans -ieq 'q') { break }
  elseif ($ans -eq '1') {
    try { Run-Activity 'ff' } catch { Write-Host ("失败：" + $_.Exception.Message) -ForegroundColor Red }
  } elseif ($ans -eq '2') {
    try { Run-Activity 'exs' } catch { Write-Host ("失败：" + $_.Exception.Message) -ForegroundColor Red }
  } elseif ($ans -eq '3') {
    Sync-FromGithub $true | Out-Null
  } else {
    Write-Host '请输入 1、2、3 或 0。' -ForegroundColor Yellow
  }
}

::YUCCA_JS_BEGIN::
// ==UserScript==
// @name         Klei Finder's Feast 自动解谜领皮肤
// @namespace    https://findersfeast.klei.com/
// @version      3.3.0
// @author       Yucca
// @homepage     https://space.bilibili.com/5140315
// @homepageURL  https://space.bilibili.com/5140315
// @updateURL    https://github.com/yucca-a/tempered-season-wiki/releases/latest/download/findersfeast-auto.user.js
// @downloadURL  https://github.com/yucca-a/tempered-season-wiki/releases/latest/download/findersfeast-auto.user.js
// @description  科雷双活动自动解谜领皮肤/科雷点：1) 圣诞寻宝盛宴 Finder's Feast (12/2~1/1 全31天完结版+隐藏印章册，直连服务端接口，彻底不受屏幕分辨率/缩放/遮挡影响)；2) 吾等静候收音机解密 (44阶段 5000科雷点，含可视化面板)
// @match        https://findersfeast.klei.com/*
// @match        https://exspectamus.dontstarvetogether.com/*
// @grant        none
// @run-at       document-idle
// ==/UserScript==

(function () {
  'use strict';

  const SCRIPT_VERSION = '3.3.0';
  const GITHUB_LATEST_API = 'https://api.github.com/repos/yucca-a/tempered-season-wiki/releases/latest';
  const GITHUB_LATEST_DOWNLOAD = 'https://github.com/yucca-a/tempered-season-wiki/releases/latest/download/findersfeast-auto.user.js';

  const host = String(location.hostname || '').toLowerCase();
  const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
  const byId = (id) => document.getElementById(id);

  function compareVersions(a, b) {
    const pa = String(a).split('.').map((n) => parseInt(n, 10) || 0);
    const pb = String(b).split('.').map((n) => parseInt(n, 10) || 0);
    const len = Math.max(pa.length, pb.length);
    for (let i = 0; i < len; i++) {
      const diff = (pa[i] || 0) - (pb[i] || 0);
      if (diff !== 0) return diff;
    }
    return 0;
  }

  async function checkGithubUpdate(bannerEl, logFn, manual = false) {
    if (manual) logFn('正在检查 GitHub 最新版本...');
    try {
      const res = await fetch(GITHUB_LATEST_API, {
        headers: { Accept: 'application/vnd.github+json' },
      });
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      const rel = await res.json();
      const nameMatch = (rel.name || '').match(/v(\d+(?:\.\d+)+)/i);
      const tagMatch = (rel.tag_name || '').match(/v(\d+(?:\.\d+)+)/i);
      const remoteVer = (nameMatch && nameMatch[1]) || (tagMatch && tagMatch[1]) || '';
      const asset = (rel.assets || []).find((a) => a.name === 'findersfeast-auto.user.js');
      const downloadUrl = (asset && asset.browser_download_url) || GITHUB_LATEST_DOWNLOAD;

      if (remoteVer && compareVersions(remoteVer, SCRIPT_VERSION) > 0) {
        if (bannerEl) {
          bannerEl.href = downloadUrl;
          bannerEl.textContent = `发现新版本 v${remoteVer}，点击一键更新`;
          bannerEl.style.display = 'block';
        }
        if (manual) logFn(`发现新版本 v${remoteVer}，请点击上方绿色横幅一键更新`);
      } else if (manual) {
        logFn(`当前已是最新版本 (v${SCRIPT_VERSION})`);
      }
    } catch (err) {
      if (manual) logFn(`检查更新失败：${err.message}`);
    }
  }

  // ============================================================================
  // 模式 A：圣诞寻宝盛宴 https://findersfeast.klei.com/
  // 直连 POST /State 与 POST /Clickamajob，完全不依赖屏幕分辨率、网页缩放与鼠标命中
  // ============================================================================
  function initFindersFeast() {
    const ITEMS = {
      crates: '3748549606 4281693508 8247646456 4679549460 3685439872 2370458867 2785957957 7590753761 3467358459 6252804290 4385956923',
      bushes: '26526375950 73474374337 64363783773 94579854736 74748557548 63463874800 25265236236 37485956992 62463263633 35784506044 25252523632 63415763623 26792901352 23638794598 55739373778 75737467362',
      nests: '6374980 2561617 1789237 7323485 2345742 6670678 5695769',
      eggs: '4326238 3734784 2749853 3574940 5642375 3727933 1746654',
      rabbits: '14637488 64636363 26332146 92367632 23562635 53684864 24623874 56058533 57357427',
      doors: [
        ['262845689', '47D8181A58CF', 0.44, 0.77],
        ['467357027', '47D8181A58CF', 0.44, 0.77],
        ['363738432', 'E3F1BFFA794F', 0.49, 0.77],
        ['526993748', '1DAADB20E438', 0.49, 0.77],
        ['632878983', '126B0595EA37', 0.25, 0.77],
      ],
      pickaxe: '25735478534',
      rocks: [
        ['3B46838A7FFD', '31672358745 36346357994 82382369212 46843568594'],
        ['E9B5E512F9C3', '35748536850 32763248456 93635742245 53795769579'],
        ['BF417195A8AD', '29569854363 73648459865 31672357484 53745764262'],
      ],
      logs: '245463662 867367782 321782327 238517643 346363664 563132467 754367843 854383756 356774684 163682716 965476287 334784383 921636336 742774579 153633477',
      snowballs: '2351256 6321724 7768422 2442782 5230950 2374574 7275732 4457154 1490549',
      pigHouses: '4637634287 2357345733 1634645847 7634573452 4684864683 2352653732 9657846436',
      bigHives: '57342574 15642734 34673463 36563773 49579421',
      merms: '70533253353 85591256546 64568618913 52535023560 35535526541 15532135868',
      sleepingHounds: '7324740337 6324640800 2522660236 2627910352 2326340598 3724860992',
      fires: '2463257438 2387436843 5796596544 3768589595 6580658062 4578425634 7233745732 9523462345',
      mushrooms: '24872471167 72457172178 27821793572 17125742687 31632742351 93562619432 45725743286 21564858543 84538467842 16345727247 48643684684 37627452726',
      beargerParts: [
        ['2632762489', '131F78F6F210', '椰子'],
        ['673477379569', 'B05D443CE4BC', '绳子'],
        ['613246379', 'B8AE8A65887D', '火药'],
      ],
      scienceMachine: '1436784323',
      coconutBomb: '35478748',
      bearger: '4631637617',
      lighter: '1135442463',
      haystacks: '5581920374 7143086295 3920471658',
      treeguards: [
        ['8390215473', 0.60, 0.57],
        ['4187302956', 0.42, 0.57],
        ['1652879034', 0.50, 0.57],
      ],
      bubbles: '4289469593 5373274658 7123473287 9372637617 3574286491 1677357794 3953790641 3724829867 8248539049',
      crowFlocks: [
        ['1283848716', ['4108063989', '4311229416', '5654597835']],
        ['1977373302', ['6249036107', '6600165837', '7200558845']],
        ['2478254889', ['7969935437', '9241817517']],
      ],
      redBucket: '8830525658',
      sand: '1338533381 5875748855 3735571789 3126930796 2046384842',
      deerclops: '3617482095',
      gymItems: [
        ['1798046062', '4539ECB913DF', '壶铃'],
        ['44142526', 'EECE4566F30D', '实心球'],
        ['14672482483', 'A15F74BA0F19', '哑铃'],
      ],
      torches: [
        ['346325745', 'F0D719FD0F7B'],
        ['172835790', '3E547FD1744A'],
        ['262481231', '3C63ECD859EB'],
        ['217428906', 'F0D719FD0F7B'],
        ['572485369', '3C63ECD859EB'],
      ],
      gooseWoodie: '136373257',
      axe: '3163287456',
      brownTrees: '356790215 732734274 286835834 216275039 734685679 357474233',
      robotParts: [
        ['2637647', '39DEE0C72052', '脚'],
        ['3547342', '9E99227739D3', '身体'],
        ['6432463', 'E34E617E7F4E', '手'],
        ['3635743', '202C3189CBFE', '手'],
        ['5216803', '5C521DEA2C31', '头'],
      ],
      balloons: '796231541 137160387 256234633 346376375 324632463 204753260 252632467 261238690 317483432 368269932 136363692',
      spiderDens: [
        ['367428748834', 3],
        ['3523476468217', 3],
        ['36327426847', 3],
        ['3627383468548', 2],
      ],
      spiderQueen: '346367431114',
      spiderQueenDone: '368354195093',
      spiderFromDec8: '774587567',
      woby: '376435684895',
      monsterMeats: '4698723475 6723457454 3279346011 8743684573 4623745784 2436327632',
      watchTools: '287221105',
      watches: '6957606182 1649856703 1632879539 1762347842 6324567327',
      wandaDone: '964970221',
      survivors: [
        ['14623673', '温蒂'],
        ['3734574681', '沃尔特'],
        ['521763724', '沃尔夫冈'],
        ['368354195093', '韦伯'],
        ['34632574', 'WX-78'],
        ['3747848', '伍迪'],
        ['553723474', '韦斯'],
        ['964970221', '旺达'],
        ['2635261374325', '薇洛'],
      ],
      wilsonDone: '237478041101',
      hiddenBook: '3056278456965',
    };

    const HINT_DAY_INDEX = {
      beachcrates: 0,
      pickableberries: 1,
      tallbirdeggs: 2,
      rabbitholes: 3,
      gingerbread: 4,
      goldveins: 5,
      spiderlogs: 6,
      snowballs: 7,
      pighouses: 8,
      beehives: 9,
      standingmerms: 10,
      sleepinghounds: 11,
      campfires: 12,
      mushrooms: 13,
      bearger: 14,
      beefalo: 15,
      treeguards: 16,
      marshmerms: 17,
      crows: 18,
      sandcastles: 19,
      deerclops: 20,
      wolfgang: 21,
      willow: 22,
      woodie: 23,
      wendy: 24,
      wx: 25,
      wes: 26,
      webber: 27,
      walter: 28,
      wanda: 29,
      wilson: 30,
    };

    const SPEEDS = { slow: ['慢速', 600], normal: ['标准', 220], fast: ['极速', 80] };
    let speedKey = localStorage.getItem('ff-auto-speed') || 'normal';
    if (!SPEEDS[speedKey]) speedKey = 'normal';
    const clickGap = () => SPEEDS[speedKey][1];

    const splitIds = (s) => s.split(' ');
    let stopFlag = false;
    let running = false;
    let latestState = null;
    let serverHintIdx = -1;

    const LOCAL_DONE_KEY = 'ff-auto-local-done';
    const localDone = JSON.parse(localStorage.getItem(LOCAL_DONE_KEY) || '{}');
    const isLocalDone = (id) => !!localDone[id];
    const markLocalDone = (id) => {
      localDone[id] = Date.now();
      localStorage.setItem(LOCAL_DONE_KEY, JSON.stringify(localDone));
    };

    // 从服务器 State（优先）或页面 DOM（回退）读取元素信息
    function stateList() {
      if (latestState && Array.isArray(latestState.DynamicElements)) {
        return latestState.DynamicElements;
      }
      return Array.from(document.querySelectorAll('#openmap .dynamic-element')).map((el) => {
        const bg = el.style.backgroundImage || '';
        const m = bg.match(/\/static\/([A-F0-9]{56})/i);
        return {
          ID: el.id,
          Filename: m ? `/static/${m[1].toUpperCase()}` : '',
          X: parseFloat(el.style.left) || 0,
          Y: parseFloat(el.style.top) || 0,
          W: parseFloat(el.style.width) || 0,
          H: parseFloat(el.style.height) || 0,
          Class: el.className || '',
        };
      });
    }

    function getEl(id) {
      const s = String(id);
      return stateList().find((e) => String(e.ID) === s) || null;
    }

    function hashOf(id) {
      const e = getEl(id);
      if (!e || !e.Filename) return '';
      return String(e.Filename).split('/').pop().toUpperCase();
    }

    function hasMark(id, mark) {
      return hashOf(id).includes(String(mark).toUpperCase());
    }

    function hasAnyHash(prefix) {
      const p = String(prefix).toUpperCase();
      return stateList().some((e) => String(e.Filename || '').toUpperCase().includes(p));
    }

    function parseHintFromState(st) {
      const js = String((st && st.JS) || '');
      const m = js.match(/findersfeast2026Scroll\.render\((\{[\s\S]*?\})\);/);
      if (!m) return;
      try {
        const obj = JSON.parse(m[1]);
        const key = String(obj.HintKey || '').replace(/-hint$/, '');
        if (key in HINT_DAY_INDEX) serverHintIdx = HINT_DAY_INDEX[key];
      } catch {}
    }

    async function syncStateToPage(st) {
      if (!st) return;
      latestState = st;
      parseHintFromState(st);
      try {
        if (typeof window.updatePage === 'function') {
          await window.updatePage(st);
        }
      } catch {}
    }

    async function fetchServerState() {
      let lastErr = null;
      for (let attempt = 0; attempt < 5; attempt++) {
        if (stopFlag) return latestState;
        try {
          const r = await fetch('/State', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            credentials: 'include',
            body: JSON.stringify({ StateCount: typeof window.stateCount === 'number' ? window.stateCount : 0 }),
          });
          if (!r.ok) throw new Error(`HTTP ${r.status}`);
          const d = await r.json();
          if (d && d.State) {
            await syncStateToPage(d.State);
            return d.State;
          }
          throw new Error(d.ErrorCode || '未返回 State');
        } catch (err) {
          lastErr = err;
          await sleep(800);
        }
      }
      throw lastErr || new Error('获取服务端状态失败');
    }

    // 核心：直连 POST /Clickamajob，不依赖屏幕分辨率、网页缩放、滚动位置或任何遮挡层！
    async function clickAtPercent(x, y) {
      if (!latestState) await fetchServerState();
      const pageNum = parseInt(latestState.PageID, 10) || 0;
      const body = JSON.stringify({
        Click: {
          Page: pageNum,
          PanelID: 'openmap',
          X: Number(x),
          Y: Number(y),
        },
      });
      for (let attempt = 0; attempt < 4; attempt++) {
        if (stopFlag) return false;
        try {
          const r = await fetch('/Clickamajob', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            credentials: 'include',
            body,
          });
          if (!r.ok) throw new Error(`HTTP ${r.status}`);
          const d = await r.json();
          if (d && (d.ErrorCode === 'E_RELOAD' || d.ErrorCode === 'E_AUTH_FAILURE')) {
            throw new Error(`服务端要求刷新页面 (${d.ErrorCode})`);
          }
          if (d && d.State) {
            await syncStateToPage(d.State);
          } else {
            await fetchServerState();
          }
          await sleep(clickGap());
          return true;
        } catch (err) {
          if (/E_RELOAD|E_AUTH_FAILURE/.test(String(err.message))) throw err;
          if (attempt === 3) throw err;
          await sleep(1000);
        }
      }
      return false;
    }

    async function clickId(id, rx = 0.5, ry = 0.5) {
      if (!latestState) await fetchServerState();
      const e = getEl(id);
      if (!e) return false;
      const x = Number(e.X) + Number(e.W) * rx;
      const y = Number(e.Y) + Number(e.H) * ry;
      return clickAtPercent(x, y);
    }

    function beesForHive(hiveId) {
      const prefix = String(hiveId);
      return stateList().filter(
        (e) => String(e.ID) !== prefix && String(e.ID).startsWith(prefix) && String(e.Filename || '').toUpperCase().includes('8F19039CA210'),
      ).length;
    }

    function spidersForDen(denId) {
      const prefix = String(denId);
      return stateList().filter((e) => String(e.ID) !== prefix && String(e.ID).startsWith(prefix)).length;
    }

    async function collectHiddenBook() {
      await fetchServerState();
      if (getEl('book')) return log('隐藏印章册已在桌上 ✔');
      if (!hasMark(ITEMS.hiddenBook, 'D9D5F016A43F')) return log('未检测到隐藏印章册');
      log('正在收集隐藏印章册...');
      await clickId(ITEMS.hiddenBook);
      log(getEl('book') ? '📖 已收集隐藏印章册，可点击桌上的小书查看通关印章' : '⚠ 暂未检测到桌上的印章册');
    }

    const TASKS = [
      {
        id: 'dec2',
        label: '12/2 海边木箱 (11)',
        giftId: '2365379802',
        rawCount: () => splitIds(ITEMS.crates).filter((id) => getEl(id) && !hasMark(id, 'D71124E4ABF1')).length,
        run: async function () {
          const targets = splitIds(ITEMS.crates).filter((id) => getEl(id) && !hasMark(id, 'D71124E4ABF1'));
          for (let i = 0; i < targets.length; i++) {
            const id = targets[i];
            log(`12/2 敲第 ${i + 1}/${targets.length} 个木箱...`);
            for (let hit = 0; hit < 20; hit++) {
              if (stopFlag || getEl(this.giftId) || !getEl(id) || hasMark(id, 'D71124E4ABF1')) break;
              await clickId(id);
            }
          }
        },
      },
      {
        id: 'dec3',
        label: '12/3 浆果丛 (16)',
        giftId: '4328468953',
        rawCount: () => splitIds(ITEMS.bushes).filter((id) => getEl(id) && !hasMark(id, 'A3EB41CCD2A6')).length,
        run: async function () {
          const targets = splitIds(ITEMS.bushes).filter((id) => getEl(id) && !hasMark(id, 'A3EB41CCD2A6'));
          for (let i = 0; i < targets.length; i++) {
            if (stopFlag || getEl(this.giftId)) return;
            log(`12/3 摘第 ${i + 1}/${targets.length} 丛浆果...`);
            await clickId(targets[i]);
          }
        },
      },
      {
        id: 'dec4',
        label: '12/4 高脚鸟蛋归巢 (7)',
        giftId: '568519',
        rawCount: () => splitIds(ITEMS.nests).filter((id) => hasMark(id, '8583FA9A45FC')).length,
        run: async function () {
          const empty = splitIds(ITEMS.nests).filter((id) => hasMark(id, '8583FA9A45FC'));
          const eggs = splitIds(ITEMS.eggs).filter((id) => hasMark(id, 'B95A37699890'));
          for (let i = 0; i < empty.length; i++) {
            if (stopFlag || getEl(this.giftId)) return;
            log(`12/4 归巢进度：${i + 1}/${empty.length}`);
            if (eggs.length >= empty.length - i) await clickId(eggs.shift());
            if (stopFlag || getEl(this.giftId)) return;
            await clickId(empty[i]);
          }
        },
      },
      {
        id: 'dec5',
        label: '12/5 探头兔子 (9)',
        giftId: '913247',
        rawCount: () => splitIds(ITEMS.rabbits).filter((id) => hasMark(id, 'EB3DE215773B')).length,
        run: async function () {
          const targets = splitIds(ITEMS.rabbits).filter((id) => hasMark(id, 'EB3DE215773B'));
          for (let i = 0; i < targets.length; i++) {
            if (stopFlag || getEl(this.giftId)) return;
            log(`12/5 送第 ${i + 1}/${targets.length} 只兔子回洞...`);
            await clickId(targets[i]);
          }
        },
      },
      {
        id: 'dec6',
        label: '12/6 姜饼小屋敲门 (5)',
        giftId: '457842102',
        rawCount: () => ITEMS.doors.filter(([id, mark]) => hasMark(id, mark)).length,
        run: async function () {
          for (let i = 0; i < ITEMS.doors.length; i++) {
            const [id, mark, rx, ry] = ITEMS.doors[i];
            if (stopFlag || getEl(this.giftId)) return;
            if (!hasMark(id, mark)) continue;
            log(`12/6 敲第 ${i + 1}/5 座姜饼屋门...`);
            for (let k = 0; k < 8; k++) {
              if (stopFlag || getEl(this.giftId) || !hasMark(id, mark)) break;
              await clickId(id, rx, ry);
            }
          }
        },
      },
      {
        id: 'dec7',
        label: '12/7 鹤嘴锄挖金矿 (12)',
        giftId: '376350',
        rawCount: () => ITEMS.rocks.reduce(
          (sum, [intact, list]) => sum + splitIds(list).filter((id) => hasMark(id, intact)).length,
          0,
        ),
        run: async function () {
          let done = 0;
          for (const [intact, list] of ITEMS.rocks) {
            for (const id of splitIds(list)) {
              if (stopFlag || getEl(this.giftId)) return;
              done++;
              if (!hasMark(id, intact)) continue;
              log(`12/7 挖第 ${done}/12 个金矿...`);
              for (let hit = 0; hit < 30; hit++) {
                if (stopFlag || getEl(this.giftId) || !hasMark(id, intact)) break;
                if (hasMark(ITEMS.pickaxe, '07F3DD65AB20')) {
                  log('12/7 补充右侧鹤嘴锄耐久...');
                  await clickId(ITEMS.pickaxe);
                }
                if (stopFlag || getEl(this.giftId) || !hasMark(id, intact)) break;
                await clickId(id, 0.5, 0.72);
              }
            }
          }
        },
      },
      {
        id: 'dec8',
        label: '12/8 空心树干找蜘蛛',
        giftId: '632743',
        rawCount: () => (hasAnyHash('C555A62298F1') ? 0 : 1),
        run: async function () {
          const targets = splitIds(ITEMS.logs);
          for (let i = 0; i < targets.length; i++) {
            if (stopFlag || getEl(this.giftId) || this.rawCount() === 0) return;
            log(`12/8 检查第 ${i + 1}/${targets.length} 根倒木...`);
            await clickId(targets[i]);
          }
        },
      },
      {
        id: 'dec9',
        label: '12/9 雪球木桶 (9)',
        giftId: '2742587',
        rawCount: () => splitIds(ITEMS.snowballs).filter((id) => hasMark(id, '24C94383ADBF')).length,
        run: async function () {
          const targets = splitIds(ITEMS.snowballs).filter((id) => hasMark(id, '24C94383ADBF'));
          for (let i = 0; i < targets.length; i++) {
            if (stopFlag || getEl(this.giftId)) return;
            log(`12/9 收集第 ${i + 1}/${targets.length} 桶雪球...`);
            await clickId(targets[i]);
          }
        },
      },
      {
        id: 'dec10',
        label: '12/10 点亮猪人房 (7)',
        giftId: '2566237',
        rawCount: () => splitIds(ITEMS.pigHouses).filter((id) => hasMark(id, '1BDBCB37AE74')).length,
        run: async function () {
          const targets = splitIds(ITEMS.pigHouses).filter((id) => hasMark(id, '1BDBCB37AE74'));
          for (let i = 0; i < targets.length; i++) {
            if (stopFlag || getEl(this.giftId)) return;
            log(`12/10 点亮第 ${i + 1}/${targets.length} 座猪人房...`);
            await clickId(targets[i]);
          }
        },
      },
      {
        id: 'dec11',
        label: '12/11 蜂巢凑两只蜜蜂 (5)',
        giftId: '38683583',
        rawCount: () => splitIds(ITEMS.bigHives).filter((id) => getEl(id) && beesForHive(id) !== 2).length,
        run: async function () {
          const hives = splitIds(ITEMS.bigHives);
          for (let i = 0; i < hives.length; i++) {
            const id = hives[i];
            if (stopFlag || getEl(this.giftId)) return;
            if (!getEl(id) || beesForHive(id) === 2) continue;
            log(`12/11 调整第 ${i + 1}/${hives.length} 个大蜂巢...`);
            for (let k = 0; k < 50; k++) {
              if (stopFlag || getEl(this.giftId) || beesForHive(id) === 2) break;
              await clickId(id, 0.5, 0.72);
            }
          }
        },
      },
      {
        id: 'dec12',
        label: '12/12 扶鱼人站起来 (6)',
        giftId: '5236376',
        rawCount: () => splitIds(ITEMS.merms).filter((id) => hasMark(id, 'F4B92939A307') || hasMark(id, '886D26E14665')).length,
        run: async function () {
          const targets = splitIds(ITEMS.merms);
          for (let i = 0; i < targets.length; i++) {
            const id = targets[i];
            for (let k = 0; k < 6; k++) {
              if (stopFlag || getEl(this.giftId)) return;
              if (!hasMark(id, 'F4B92939A307') && !hasMark(id, '886D26E14665')) break;
              log(`12/12 扶起第 ${i + 1}/${targets.length} 只鱼人...`);
              await clickId(id);
            }
          }
        },
      },
      {
        id: 'dec13',
        label: '12/13 睡着的猎犬 (6)',
        giftId: '157859',
        noMarker: true,
        rawCount: () => splitIds(ITEMS.sleepingHounds).filter((id) => hasMark(id, '92F59F5DB4F0')).length,
        run: async function () {
          const targets = splitIds(ITEMS.sleepingHounds).filter((id) => hasMark(id, '92F59F5DB4F0'));
          for (let i = 0; i < targets.length; i++) {
            if (stopFlag || getEl(this.giftId)) return true;
            log(`12/13 点击第 ${i + 1}/${targets.length} 只熟睡猎犬...`);
            await clickId(targets[i]);
          }
          return targets.length > 0;
        },
      },
      {
        id: 'dec14',
        label: '12/14 点燃篝火堆 (8)',
        giftId: '8373489',
        rawCount: () => splitIds(ITEMS.fires).filter((id) => hasMark(id, 'C7BC4703814B')).length,
        run: async function () {
          const targets = splitIds(ITEMS.fires).filter((id) => hasMark(id, 'C7BC4703814B'));
          for (let i = 0; i < targets.length; i++) {
            if (stopFlag || getEl(this.giftId)) return;
            log(`12/14 点燃第 ${i + 1}/${targets.length} 堆篝火...`);
            await clickId(targets[i]);
          }
        },
      },
      {
        id: 'dec15',
        label: '12/15 采蘑菇 (12)',
        giftId: '214368328',
        rawCount: () => splitIds(ITEMS.mushrooms).filter((id) => hasMark(id, 'E28341E0D781') || hasMark(id, '9F8EB8B78A88')).length,
        run: async function () {
          const targets = splitIds(ITEMS.mushrooms).filter((id) => hasMark(id, 'E28341E0D781') || hasMark(id, '9F8EB8B78A88'));
          for (let i = 0; i < targets.length; i++) {
            if (stopFlag || getEl(this.giftId)) return;
            log(`12/15 采第 ${i + 1}/${targets.length} 簇蘑菇...`);
            await clickId(targets[i]);
          }
        },
      },
      {
        id: 'dec16',
        label: '12/16 椰子炸弹炸熊 (600点)',
        giftId: '36373811',
        rawCount: () => (hasMark(ITEMS.bearger, '1D742BE65950') ? 1 : 0),
        run: async function () {
          if (!hasMark(ITEMS.bearger, '1D742BE65950')) return;
          if (!getEl(ITEMS.coconutBomb)) {
            for (const [id, mark, name] of ITEMS.beargerParts) {
              if (stopFlag || getEl(this.giftId)) return;
              if (hasMark(id, mark)) {
                log(`12/16 收集材料：${name}`);
                await clickId(id);
              }
            }
            if (stopFlag || getEl(this.giftId)) return;
            log('12/16 点击科学机器制作椰子炸弹...');
            await clickId(ITEMS.scienceMachine);
          }
          if (stopFlag || getEl(this.giftId)) return;
          if (getEl(ITEMS.coconutBomb)) {
            log('12/16 点击椰子炸弹...');
            await clickId(ITEMS.coconutBomb);
          }
          if (stopFlag || getEl(this.giftId)) return;
          if (hasMark(ITEMS.bearger, '1D742BE65950') && getEl(ITEMS.lighter)) {
            log('12/16 使用最右侧打火机点燃炸弹...');
            await clickId(ITEMS.lighter);
            if (stopFlag || getEl(this.giftId)) return;
            await clickId(getEl(ITEMS.coconutBomb) ? ITEMS.coconutBomb : ITEMS.bearger);
          }
        },
      },
      {
        id: 'dec17',
        label: '12/17 草垛找小牛 (3)',
        giftId: '9402718365',
        rawCount: () => splitIds(ITEMS.haystacks).filter((id) => hasMark(id, 'E17848BF6171')).length,
        run: async function () {
          const targets = splitIds(ITEMS.haystacks).filter((id) => hasMark(id, 'E17848BF6171'));
          for (let i = 0; i < targets.length; i++) {
            const id = targets[i];
            log(`12/17 翻第 ${i + 1}/${targets.length} 个草垛...`);
            for (let hit = 0; hit < 25; hit++) {
              if (stopFlag || getEl(this.giftId) || !hasMark(id, 'E17848BF6171')) break;
              await clickId(id);
            }
          }
        },
      },
      {
        id: 'dec18',
        label: '12/18 找三只树精 (3)',
        giftId: '5836041279',
        noMarker: true,
        rawCount: () => ITEMS.treeguards.filter(([id]) => !!getEl(id)).length,
        run: async function () {
          for (let i = 0; i < ITEMS.treeguards.length; i++) {
            const [id, rx, ry] = ITEMS.treeguards[i];
            if (stopFlag || getEl(this.giftId)) return true;
            log(`12/18 点击第 ${i + 1}/3 只树精...`);
            await clickId(id, rx, ry);
          }
          return true;
        },
      },
      {
        id: 'dec19',
        label: '12/19 沼泽气泡 (9)',
        giftId: '6148293057',
        rawCount: () => splitIds(ITEMS.bubbles).filter((id) => hasMark(id, '9C4351ED09D8') || hasMark(id, '32A547B3163C')).length,
        run: async function () {
          const targets = splitIds(ITEMS.bubbles).filter((id) => hasMark(id, '9C4351ED09D8') || hasMark(id, '32A547B3163C'));
          for (let i = 0; i < targets.length; i++) {
            if (stopFlag || getEl(this.giftId)) return;
            log(`12/19 点开第 ${i + 1}/${targets.length} 处气泡...`);
            await clickId(targets[i]);
          }
        },
      },
      {
        id: 'dec20',
        label: '12/20 地上绿虫子/种子 (3)',
        giftId: '9504434497',
        rawCount: () => ITEMS.crowFlocks.filter(([, birds]) => !birds.some((b) => !!getEl(b))).length,
        run: async function () {
          for (let i = 0; i < ITEMS.crowFlocks.length; i++) {
            const [seed, birds] = ITEMS.crowFlocks[i];
            if (stopFlag || getEl(this.giftId)) return;
            if (birds.some((b) => !!getEl(b))) continue;
            log(`12/20 连点第 ${i + 1}/3 处虫子/种子，直到乌鸦飞来...`);
            for (let hit = 0; hit < 25; hit++) {
              if (stopFlag || getEl(this.giftId) || birds.some((b) => !!getEl(b))) break;
              await clickId(seed);
            }
          }
        },
      },
      {
        id: 'dec21',
        label: '12/21 红桶堆沙堡 (675线轴)',
        giftId: '4431551315',
        rawCount: () => splitIds(ITEMS.sand).filter((id) => hasMark(id, 'D43397093653') || hasMark(id, '91B211EFFC59')).length,
        run: async function () {
          const targets = splitIds(ITEMS.sand).filter((id) => hasMark(id, 'D43397093653') || hasMark(id, '91B211EFFC59'));
          if (!targets.length) return;
          log('12/21 点击左上海滩红桶...');
          await clickId(ITEMS.redBucket);
          for (let i = 0; i < targets.length; i++) {
            const id = targets[i];
            if (stopFlag || getEl(this.giftId)) return;
            log(`12/21 堆第 ${i + 1}/${targets.length} 座沙堡...`);
            for (let attempt = 0; attempt < 2; attempt++) {
              if (stopFlag || getEl(this.giftId)) return;
              if (!hasMark(id, 'D43397093653') && !hasMark(id, '91B211EFFC59')) break;
              if (attempt > 0) await clickId(ITEMS.redBucket);
              await clickId(id);
            }
          }
        },
      },
      {
        id: 'dec22',
        label: '12/22 找巨鹿',
        giftId: '8795267351',
        rawCount: () => (hasMark(ITEMS.deerclops, '445EB89FAC5A') ? 1 : 0),
        run: async function () {
          for (let k = 0; k < 3; k++) {
            if (stopFlag || getEl(this.giftId) || !hasMark(ITEMS.deerclops, '445EB89FAC5A')) break;
            log('12/22 点击桦树林后露出的巨鹿...');
            await clickId(ITEMS.deerclops, 0.46, 0.50);
          }
        },
      },
      {
        id: 'dec23',
        label: '12/23 健身器材 (3)',
        giftId: '31636783',
        rawCount: () => ITEMS.gymItems.filter(([id, mark]) => hasMark(id, mark)).length,
        run: async function () {
          for (const [id, mark, name] of ITEMS.gymItems) {
            if (stopFlag || getEl(this.giftId)) return;
            if (!hasMark(id, mark)) continue;
            log(`12/23 点击${name}...`);
            await clickId(id);
          }
        },
      },
      {
        id: 'dec24',
        label: '12/24 打火机点火炬 (5)',
        giftId: '3637874856',
        rawCount: () => ITEMS.torches.filter(([id, mark]) => hasMark(id, mark)).length,
        run: async function () {
          for (let i = 0; i < ITEMS.torches.length; i++) {
            const [id, mark] = ITEMS.torches[i];
            if (stopFlag || getEl(this.giftId)) return;
            if (!hasMark(id, mark)) continue;
            if (hasMark(ITEMS.lighter, '5D4BE881969E')) {
              log('12/24 拿取右侧池塘旁打火机...');
              await clickId(ITEMS.lighter);
            }
            if (stopFlag || getEl(this.giftId)) return;
            log(`12/24 点燃第 ${i + 1}/5 个火炬...`);
            await clickId(id);
          }
        },
      },
      {
        id: 'dec25',
        label: '12/25 追鹅形态吴迪',
        giftId: '215748483',
        rawCount: () => (getEl(ITEMS.gooseWoodie) ? 1 : 0),
        run: async function () {
          for (let k = 0; k < 15; k++) {
            if (stopFlag || getEl(this.giftId) || !getEl(ITEMS.gooseWoodie)) return;
            log(`12/25 追击鹅形态吴迪（第 ${k + 1} 次）...`);
            await clickId(ITEMS.gooseWoodie);
          }
        },
      },
      {
        id: 'dec26',
        label: '12/26 斧头砍树丛 (6, 1200点)',
        giftId: '410000200',
        rawCount: () => splitIds(ITEMS.brownTrees).filter((id) => hasMark(id, '7556D61F06BD')).length,
        run: async function () {
          for (let round = 0; round < 12; round++) {
            if (stopFlag || getEl(this.giftId)) return;
            const tree = splitIds(ITEMS.brownTrees).find((id) => hasMark(id, '7556D61F06BD'));
            if (!tree) return;
            if (getEl(ITEMS.axe)) {
              log(`12/26 捡起斧头（第 ${round + 1} 轮）...`);
              await clickId(ITEMS.axe);
              if (stopFlag || getEl(this.giftId)) return;
            }
            log(`12/26 砍倒左上角的树（剩 ${this.rawCount()} 棵）...`);
            await clickId(tree);
          }
        },
      },
      {
        id: 'dec27',
        label: '12/27 拼装机器人 (5)',
        giftId: '25164367',
        rawCount: () => ITEMS.robotParts.filter(([id, mark]) => hasMark(id, mark)).length,
        run: async function () {
          for (const [id, mark, name] of ITEMS.robotParts) {
            if (stopFlag || getEl(this.giftId)) return;
            if (!hasMark(id, mark)) continue;
            log(`12/27 拼装机器人：${name}...`);
            await clickId(id);
            if (hasMark(id, mark)) {
              log(`⚠ 12/27 ${name}没有拼上，已停止，请稍后重试`);
              return;
            }
          }
        },
      },
      {
        id: 'dec28',
        label: '12/28 吹气球 (11)',
        giftId: '613663895',
        rawCount: () => splitIds(ITEMS.balloons).filter(
          (id) => getEl(id) && !hasMark(id, 'A8199B7D2D8B') && !getEl(`${id}467380`),
        ).length,
        run: async function () {
          const isInflated = (id) => hasMark(id, 'A8199B7D2D8B') || !!getEl(`${id}467380`);
          const targets = splitIds(ITEMS.balloons).filter((id) => getEl(id) && !isInflated(id));
          for (let i = 0; i < targets.length; i++) {
            const id = targets[i];
            if (stopFlag || getEl(this.giftId)) return;
            log(`12/28 吹第 ${i + 1}/${targets.length} 个气球...`);
            for (let hit = 0; hit < 25; hit++) {
              if (stopFlag || getEl(this.giftId) || isInflated(id)) break;
              await clickId(id, 0.5, 0.825);
            }
          }
        },
      },
      {
        id: 'dec29',
        label: '12/29 凑12只蜘蛛点女王',
        giftId: '630000200',
        rawCount: () => {
          if (getEl(ITEMS.spiderQueenDone)) return 0;
          const spawned = ITEMS.spiderDens.reduce((sum, [id]) => sum + spidersForDen(id), 0);
          const total = spawned + (getEl(ITEMS.spiderFromDec8) ? 1 : 0);
          return total === 12 ? 1 : Math.abs(12 - total) + 1;
        },
        run: async function () {
          if (getEl(ITEMS.spiderQueenDone) || getEl(this.giftId)) return;
          const hasBase = !!getEl(ITEMS.spiderFromDec8);
          for (let i = 0; i < ITEMS.spiderDens.length; i++) {
            const [denId, baseWant] = ITEMS.spiderDens[i];
            const want = (!hasBase && i === ITEMS.spiderDens.length - 1) ? baseWant + 1 : baseWant;
            if (stopFlag || getEl(this.giftId) || getEl(ITEMS.spiderQueenDone)) return;
            for (let k = 0; k < 12; k++) {
              if (stopFlag || getEl(this.giftId) || getEl(ITEMS.spiderQueenDone)) return;
              const cur = spidersForDen(denId);
              if (cur === want) break;
              log(`12/29 调整第 ${i + 1}/4 个蜘蛛巢（${cur} → ${want} 只）...`);
              await clickId(denId);
            }
          }
          if (stopFlag || getEl(this.giftId) || getEl(ITEMS.spiderQueenDone)) return;
          log('12/29 已凑齐 12 只蜘蛛，点击蜘蛛女王...');
          await clickId(ITEMS.spiderQueen);
        },
      },
      {
        id: 'dec30',
        label: '12/30 沃比吃怪物肉 (6)',
        giftId: '3163774381',
        rawCount: () => splitIds(ITEMS.monsterMeats).filter(
          (id) => hasMark(id, 'A9CE6348D241') || hasMark(id, 'AD04C3A68AD2'),
        ).length,
        run: async function () {
          const isUneaten = (id) => hasMark(id, 'A9CE6348D241') || hasMark(id, 'AD04C3A68AD2');
          const targets = splitIds(ITEMS.monsterMeats).filter(isUneaten);
          if (!targets.length) return;
          if (getEl(ITEMS.woby)) {
            log('12/30 先点击小沃比...');
            await clickId(ITEMS.woby);
          }
          for (let i = 0; i < targets.length; i++) {
            const id = targets[i];
            if (stopFlag || getEl(this.giftId)) return;
            log(`12/30 喂第 ${i + 1}/${targets.length} 块怪物肉...`);
            for (let attempt = 0; attempt < 2; attempt++) {
              if (stopFlag || getEl(this.giftId) || !isUneaten(id)) break;
              if (attempt > 0 && getEl(ITEMS.woby)) await clickId(ITEMS.woby);
              await clickId(id);
            }
          }
        },
      },
      {
        id: 'dec31',
        label: '12/31 旺达修钟表 (5)',
        giftId: '32764853410',
        rawCount: () => {
          if (getEl(ITEMS.wandaDone) || hasAnyHash('E6C912154ADB')) return 0;
          return splitIds(ITEMS.watches).filter((id) => hasMark(id, 'EBA6F4CFBB44')).length;
        },
        run: async function () {
          for (let round = 0; round < 8; round++) {
            if (stopFlag || getEl(this.giftId) || getEl(ITEMS.wandaDone) || hasAnyHash('E6C912154ADB')) return;
            const watch = splitIds(ITEMS.watches).find((id) => hasMark(id, 'EBA6F4CFBB44'));
            if (!watch) return;
            if (getEl(ITEMS.watchTools)) {
              log(`12/31 拿取修表工具（第 ${round + 1} 轮）...`);
              await clickId(ITEMS.watchTools);
              if (stopFlag || getEl(this.giftId) || getEl(ITEMS.wandaDone)) return;
            }
            log(`12/31 修理旺达的钟表（剩 ${this.rawCount()} 块）...`);
            await clickId(watch);
          }
        },
      },
      {
        id: 'jan1',
        label: '1/1 终章·拜访9位角色',
        giftId: '63748522021',
        rawCount: () => (getEl(ITEMS.wilsonDone) ? 0 : ITEMS.survivors.length),
        run: async function () {
          if (getEl(ITEMS.wilsonDone) || getEl(this.giftId)) return;
          for (let i = 0; i < ITEMS.survivors.length; i++) {
            const [id, name] = ITEMS.survivors[i];
            if (stopFlag || getEl(this.giftId) || getEl(ITEMS.wilsonDone)) return;
            if (!getEl(id)) continue;
            log(`1/1 终章：拜访第 ${i + 1}/9 位角色（${name}）...`);
            await clickId(id);
          }
        },
      },
    ];

    function isTaskDone(index) {
      const t = TASKS[index];
      if (getEl(t.giftId)) return true;
      if (serverHintIdx > index) return true;
      if (!t.noMarker) return t.rawCount() === 0;
      if (isLocalDone(t.id)) return true;
      for (let j = index + 1; j < TASKS.length; j++) {
        const later = TASKS[j];
        if (getEl(later.giftId)) return true;
        if (!later.noMarker && later.rawCount() === 0) return true;
      }
      return false;
    }

    function taskRemaining(index) {
      return isTaskDone(index) ? 0 : TASKS[index].rawCount();
    }

    let logEl = null;
    let updateBanner = null;
    let bookBtn = null;
    const btnMap = new Map();

    function log(msg) {
      console.log('[FinderFeast Auto]', msg);
      if (logEl) logEl.textContent = msg;
    }

    function refreshCounts() {
      if (bookBtn) {
        const got = !!getEl('book');
        bookBtn.textContent = got ? '✔ 📖 隐藏印章册 · 已收集' : '📖 收集隐藏印章册';
        bookBtn.style.background = got ? '#1b2b20' : '#243142';
        bookBtn.style.color = got ? '#7fbf8a' : '#bfe0ff';
        bookBtn.style.borderColor = got ? '#2f4a36' : '#4a6b8c';
      }
      for (let i = 0; i < TASKS.length; i++) {
        const t = TASKS[i];
        const btn = btnMap.get(t.id);
        if (!btn) continue;
        if (isTaskDone(i)) {
          btn.textContent = `✔ ${t.label} · 已完成`;
          btn.style.background = '#1b2b20';
          btn.style.color = '#7fbf8a';
          btn.style.borderColor = '#2f4a36';
        } else {
          const c = t.rawCount();
          btn.textContent = t.noMarker ? `${t.label} · 待执行` : `${t.label} · 剩 ${c}`;
          btn.style.background = '#3a2c18';
          btn.style.color = '#ffe2b0';
          btn.style.borderColor = '#a6824c';
        }
      }
    }

    async function runTaskVerified(index) {
      const task = TASKS[index];
      await fetchServerState();
      const before = taskRemaining(index);
      log(`开始执行：${task.label}（剩余 ${before}）`);
      const result = await task.run();
      await fetchServerState();
      if (stopFlag) return;
      if (task.noMarker) {
        if (isTaskDone(index) || result) {
          markLocalDone(task.id);
          log(`${task.label}：已全部点击 ✔`);
        } else {
          log(`⚠ ${task.label}：未生效，请确认前面关卡已解锁后重试`);
        }
        return { before, after: (isTaskDone(index) || result) ? 0 : before };
      }
      const after = taskRemaining(index);
      if (after === 0) {
        log(`${task.label}：已完成 ✔`);
      } else if (after < before) {
        log(`${task.label}：进度 ${before} → ${after}，可再点一次继续`);
      } else {
        log(`⚠ ${task.label}：未变化（仍剩 ${after}）。请确认前面关卡已解锁、账号已登录`);
      }
      return { before, after };
    }

    async function runSingle(index) {
      if (running) return;
      const task = TASKS[index];
      if (task.noMarker && isTaskDone(index) &&
        !confirm(`${task.label}：当前已显示完成。确定要再执行一次吗？`)) return;
      running = true;
      stopFlag = false;
      try {
        await runTaskVerified(index);
      } catch (err) {
        log(`出错：${err.message}`);
        console.error(err);
      } finally {
        running = false;
        refreshCounts();
      }
    }

    async function runAll() {
      if (running) return { ok: false, reason: 'already running' };
      running = true;
      stopFlag = false;
      const failed = [];
      try {
        await fetchServerState();
        refreshCounts();
        if (!getEl('book') && hasMark(ITEMS.hiddenBook, 'D9D5F016A43F')) {
          await collectHiddenBook();
        }
        for (let i = 0; i < TASKS.length; i++) {
          if (stopFlag) break;
          if (isTaskDone(i)) continue;
          const r = await runTaskVerified(i);
          if (r && r.after > 0) failed.push(TASKS[i].label);
          refreshCounts();
          await sleep(250);
        }
        if (stopFlag) log('已手动停止');
        else if (failed.length) log(`执行结束，以下任务未完成：${failed.join('、')}`);
        else log('全部 12/2 ~ 1/1 共 31 天任务已圆满通关 ✔ 可在科雷交易记录核对奖励');
        return { ok: !stopFlag && failed.length === 0, failed };
      } catch (err) {
        log(`出错：${err.message}`);
        console.error(err);
        return { ok: false, error: err.message };
      } finally {
        running = false;
        refreshCounts();
      }
    }

    // 供免油猴双击版 (.cmd / CDP) 直接调用的全局入口
    window.__ffAuto = {
      version: SCRIPT_VERSION,
      runAll,
      stop: () => { stopFlag = true; },
      fetchState: fetchServerState,
      status: () => TASKS.map((t, i) => ({ id: t.id, label: t.label, done: isTaskDone(i), remaining: taskRemaining(i) })),
    };

    function mountUI() {
      const existing = byId('ff-auto-panel');
      if (existing && existing.dataset.version && compareVersions(existing.dataset.version, SCRIPT_VERSION) >= 0) return;
      const replacedOld = !!existing;
      if (existing) existing.remove();

      const panel = document.createElement('div');
      panel.id = 'ff-auto-panel';
      panel.dataset.version = SCRIPT_VERSION;
      Object.assign(panel.style, {
        position: 'fixed',
        top: '12px',
        left: '12px',
        zIndex: '999999',
        width: '258px',
        background: 'rgba(20, 22, 28, 0.93)',
        color: '#f0e6d2',
        border: '1px solid #c9a66b',
        borderRadius: '8px',
        padding: '10px',
        fontFamily: 'system-ui, -apple-system, sans-serif',
        fontSize: '12px',
        boxShadow: '0 6px 24px rgba(0,0,0,0.55)',
        userSelect: 'none',
      });

      const header = document.createElement('div');
      header.style.cssText = 'display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;font-weight:700;color:#ffd27d;gap:4px;';
      header.innerHTML = `<span>Finder's Feast v${SCRIPT_VERSION}</span>`;

      const headerActions = document.createElement('div');
      headerActions.style.cssText = 'display:flex;gap:4px;';

      const updateBtn = document.createElement('button');
      updateBtn.textContent = '查更新';
      updateBtn.style.cssText = 'background:#2b3a4a;color:#9bd3ff;border:1px solid #486581;border-radius:4px;cursor:pointer;padding:1px 6px;font-size:11px;';
      updateBtn.onclick = () => checkGithubUpdate(updateBanner, log, true);

      const toggleBtn = document.createElement('button');
      toggleBtn.textContent = '收起';
      toggleBtn.style.cssText = 'background:#333;color:#eee;border:1px solid #666;border-radius:4px;cursor:pointer;padding:1px 6px;font-size:11px;';
      headerActions.append(updateBtn, toggleBtn);
      header.appendChild(headerActions);
      panel.appendChild(header);

      const body = document.createElement('div');
      panel.appendChild(body);

      const modeTag = document.createElement('div');
      modeTag.style.cssText = 'margin-bottom:6px;font-size:11px;color:#8ed1a4;';
      modeTag.textContent = '⚡ 接口直连模式：无视分辨率/网页缩放/遮挡';
      body.appendChild(modeTag);

      updateBanner = document.createElement('a');
      updateBanner.href = GITHUB_LATEST_DOWNLOAD;
      updateBanner.target = '_blank';
      updateBanner.rel = 'noopener noreferrer';
      updateBanner.style.cssText = 'display:none;margin-bottom:8px;padding:5px 7px;background:#1f4d2e;color:#d7ffe3;border:1px solid #4ca66b;border-radius:5px;text-align:center;text-decoration:none;font-weight:700;font-size:12px;';
      body.appendChild(updateBanner);

      if (replacedOld) {
        const dupBanner = document.createElement('div');
        dupBanner.style.cssText = 'margin-bottom:8px;padding:5px 7px;background:#4a1f1f;color:#ffd0d0;border:1px solid #a64c4c;border-radius:5px;font-size:11px;line-height:1.4;';
        dupBanner.textContent = '检测到旧版本脚本也在运行，已由本版接管。请到篡改猴管理面板删除旧版。';
        body.appendChild(dupBanner);
      }

      toggleBtn.onclick = () => {
        const hidden = body.style.display === 'none';
        body.style.display = hidden ? 'block' : 'none';
        toggleBtn.textContent = hidden ? '收起' : '展开';
      };

      const topRow = document.createElement('div');
      topRow.style.cssText = 'display:flex;gap:6px;margin-bottom:8px;';

      const allBtn = document.createElement('button');
      allBtn.textContent = '一键顺序通关';
      allBtn.style.cssText = 'flex:1;background:#b8732a;color:#fff;border:none;border-radius:5px;padding:6px;font-weight:700;cursor:pointer;';
      allBtn.onclick = runAll;

      const stopBtn = document.createElement('button');
      stopBtn.textContent = '停止';
      stopBtn.style.cssText = 'background:#7a2626;color:#fff;border:none;border-radius:5px;padding:6px 10px;cursor:pointer;';
      stopBtn.onclick = () => {
        stopFlag = true;
        log('正在停止...');
      };

      topRow.append(allBtn, stopBtn);
      body.appendChild(topRow);

      const speedRow = document.createElement('div');
      speedRow.style.cssText = 'display:flex;align-items:center;gap:6px;margin-bottom:8px;color:#ccc;';
      speedRow.appendChild(document.createTextNode('请求间隔'));
      const speedSel = document.createElement('select');
      speedSel.style.cssText = 'flex:1;background:#262a34;color:#eee;border:1px solid #444;border-radius:4px;padding:2px 4px;font-size:12px;';
      for (const [key, [name, gap]] of Object.entries(SPEEDS)) {
        const opt = document.createElement('option');
        opt.value = key;
        opt.textContent = `${name}（${gap}ms）`;
        speedSel.appendChild(opt);
      }
      speedSel.value = speedKey;
      speedSel.onchange = () => {
        speedKey = speedSel.value;
        localStorage.setItem('ff-auto-speed', speedKey);
      };
      speedRow.appendChild(speedSel);
      body.appendChild(speedRow);

      logEl = document.createElement('div');
      logEl.style.cssText = 'background:#111318;border:1px solid #333;border-radius:4px;padding:5px 6px;margin-bottom:8px;min-height:18px;color:#9be7a8;word-break:break-all;';
      logEl.textContent = '就绪，正在同步服务端进度...';
      body.appendChild(logEl);

      const list = document.createElement('div');
      list.style.cssText = 'display:grid;grid-template-columns:1fr;gap:4px;max-height:310px;overflow-y:auto;';

      bookBtn = document.createElement('button');
      bookBtn.style.cssText = 'text-align:left;background:#243142;color:#bfe0ff;border:1px solid #4a6b8c;border-radius:4px;padding:4px 7px;cursor:pointer;font-size:12px;';
      bookBtn.onclick = async () => {
        if (running) return;
        running = true;
        stopFlag = false;
        try { await collectHiddenBook(); } finally { running = false; refreshCounts(); }
      };
      list.appendChild(bookBtn);

      for (let i = 0; i < TASKS.length; i++) {
        const task = TASKS[i];
        const btn = document.createElement('button');
        btn.style.cssText = 'text-align:left;background:#262a34;color:#eee;border:1px solid #444;border-radius:4px;padding:4px 7px;cursor:pointer;font-size:12px;';
        btn.onclick = () => runSingle(i);
        btnMap.set(task.id, btn);
        list.appendChild(btn);
      }
      body.appendChild(list);

      const switchLink = document.createElement('a');
      switchLink.href = 'https://exspectamus.dontstarvetogether.com/';
      switchLink.target = '_blank';
      switchLink.rel = 'noopener noreferrer';
      switchLink.textContent = '📻 前往「吾等静候」收音机解密 (5000点) →';
      switchLink.style.cssText = 'display:block;margin-top:8px;padding:5px 7px;background:#262c3d;color:#b8d7ff;border:1px solid #485b82;border-radius:5px;text-align:center;text-decoration:none;font-size:11px;';
      body.appendChild(switchLink);

      const footer = document.createElement('div');
      footer.style.cssText = 'margin-top:8px;padding-top:6px;border-top:1px solid #333;text-align:center;font-size:11px;color:#aaa;';
      footer.innerHTML = '作者：Yucca · <a href="https://space.bilibili.com/5140315" target="_blank" rel="noopener noreferrer" style="color:#66ccff;text-decoration:none;">B站主页 (Yucca_aA)</a>';
      body.appendChild(footer);

      document.body.appendChild(panel);
      refreshCounts();
      fetchServerState().then(() => {
        refreshCounts();
        log('就绪，点击「一键顺序通关」即可自动领取');
      }).catch(() => {
        log('就绪（点击开始时自动拉取服务端状态）');
      });
      setInterval(refreshCounts, 2500);
      checkGithubUpdate(updateBanner, log, false);
    }

    if (document.querySelector('#openmap .dynamic-element')) {
      mountUI();
    } else {
      const bootTimer = setInterval(() => {
        if (document.querySelector('#openmap .dynamic-element')) {
          clearInterval(bootTimer);
          mountUI();
        }
      }, 300);
    }
  }

  // ============================================================================
  // 模式 B：吾等静候 · 收音机解密 https://exspectamus.dontstarvetogether.com/
  // 内置 44 阶段全自动引擎（致谢原作者 Krayers B站专栏）+ 可视化控制面板
  // ============================================================================
  function initExspectamus() {
    let booted = false;
    function bootExsEngine() {
      if (booted) return;
      booted = true;
// 来源：B 站专栏《饥荒“吾等静候”解密 自动脚本（5000点）》（作者 Krayers）
// https://www.bilibili.com/opus/1183236002302394400
// 2026-12-22 从该页面代码块原样提取，未改逻辑（它参考了 Bilibili_1536927 的旧版和 固安旧港 的视频）
// ==================== 饥荒“吾等静候”自动解谜 ====================
(function() {
'use strict';

// ==================== 页面自动寻路系统 ====================

// 定义页面间的跳转关系和点击位置
const PAGE_TRANSITIONS = {
    '0': { 
        '1':  { panel: 0, x: 17, y: 15 }, // 太阳切黑夜
        '78': { panel: 1, x: 14, y: 77 }  // 铅笔切书房
    },
    '1': { 
        '0':  { panel: 0, x: 17, y: 15 }, // 月亮切白天
        '4':  { panel: 0, x: 53, y: 85 }, // 土坑切废墟
        '2':  { panel: 16, x: 54, y: 39 }, // 音乐之门纸条切修理室
        '3':  { panel: 16, x: 52, y: 51 }  // 音乐之门纸条切组装室
    },
    '2': { 
        '78': { panel: 0, x: 54, y: 44 }, // 蜡笔切书房
        '5':  { panel: 0, x: 22, y: 46 }  // 门切透镜房
    },
    '3': { 
        '78': { panel: 0, x: 15, y: 57 }, // 蜡笔切书房
        '6':  { panel: 0, x: 58, y: 41 }  // 小纸条切电路仪表盘房
    },
    '4': { 
        '2':  { panel: 0, x: 21, y: 70 }  // 老瓦零件切修理室
    },
    '5': { 
        '2':  { panel: 0, x: 22, y: 46 }  // 门切修理室
    },
    '6': { 
        '3':  { panel: 0, x: 25, y: 27 }  // 机器人部件切组装室
    },
    '78': { 
        '0':  { panel: 0, x: 40, y: 89 }, // 金币切白天
        '1':  { panel: 0, x: 44, y: 91 }, // 银币切黑夜
        '2':  { panel: 0, x: 43, y: 62 }, // 螺丝刀切修理室
        '3':  { panel: 0, x: 8, y: 53 },  // 机器人部件切组装室
        '4':  { panel: 0, x: 13, y: 32 }  // 零件切废墟
    }
};

function getCurrentPage() {
    return document.body.getAttribute('page') || '0'; // 找不到默认认为在白天(0)
}

// 基于 BFS 查找最短跳转路径并自动点击
async function navigateToPage(targetPage) {
    targetPage = String(targetPage);
    let currentPage = getCurrentPage();

    if (currentPage === targetPage) return;

    console.log(`\n🚗 自动寻路：当前在 Page ${currentPage}，目标 Page ${targetPage}`);

    let queue = [ { page: currentPage, path: [] } ];
    let visited = new Set([currentPage]);
    let foundPath = null;

    while (queue.length > 0) {
        let current = queue.shift();
        if (current.page === targetPage) {
            foundPath = current.path;
            break;
        }

        let neighbors = PAGE_TRANSITIONS[current.page];
        if (neighbors) {
            for (let nextPage in neighbors) {
                if (!visited.has(nextPage)) {
                    visited.add(nextPage);
                    queue.push({
                        page: nextPage,
                        path: [...current.path, { from: current.page, to: nextPage, action: neighbors[nextPage] }]
                    });
                }
            }
        }
    }

    if (!foundPath) {
        console.error(`❌ 无法找到从页面 ${currentPage} 到页面 ${targetPage} 的路径！你可能处于未知状态。`);
        return;
    }

    // 沿路径执行跳转
    for (let i = 0; i < foundPath.length; i++) {
        let step = foundPath[i];
        console.log(`   [跳页 ${i + 1}/${foundPath.length}] 从 ${step.from} 前往 ${step.to}`);
        
        await simulateClick({
            page: step.from,
            panel: step.action.panel,
            x: step.action.x,
            y: step.action.y,
            wait: 3500, // 给予跳页动画加载的时间
            desc: `跳页路线 -> ${step.to}`,
            skipNav: true 
        });
        
        let newPage = getCurrentPage();
        if (newPage !== step.to) {
             console.warn(`   ⚠️ 页面似乎没有更新，当前依然是 ${newPage}。可能在加载中或前置条件未解锁。`);
        }
    }
    console.log(`✅ 寻路到达目标 Page ${getCurrentPage()}\n`);
}

// ==================== 工具与反馈函数 ====================

// 熔断检测：一旦stop()，直接抛出静默中断信号终止调用链
function checkStop() {
    if (typeof Controller !== 'undefined' && Controller && !Controller.isRunning) {
        const err = new Error('INTERRUPTED');
        err.isStop = true;
        throw err;
    }
}

function sleep(ms) {
    return new Promise((resolve) => {
        const start = Date.now();
        const timer = setInterval(() => {
            const isStopped = typeof Controller !== 'undefined' && Controller && !Controller.isRunning;
            if (isStopped || Date.now() - start >= ms) {
                clearInterval(timer);
                resolve();
            }
        }, 30);
    });
}

async function waitForElement(selector, timeout) {
    let isSpecialWait = false;
    if (timeout === undefined) {
        // 特殊判断：#page1panel6 需要长达数分钟的超时来等待蟋蟀出现
        if (selector === '#page1panel6') {
            timeout = 240000;
            isSpecialWait = true;
        } else {
            timeout = 15000; 
        }
    }
    // 先等待页面 loading 动画结束，避免网络较慢时提前消耗倒计时
    await waitForReady(8000);
    const start = Date.now();
    let hasLogged = false;
    
    while (Date.now() - start < timeout) {
        checkStop();
        const panelContainer = document.querySelector(selector);
        if (panelContainer) {
            const clickTarget = panelContainer.querySelector('.panel-background');
            if (clickTarget) return clickTarget;
            // 若容器已渲染但无 .panel-background 子节点，1.5秒后直接返回容器本身防死等
            if (Date.now() - start > 1500) return panelContainer;
        } else if (isSpecialWait && !hasLogged) {
            console.log(`⏳ [提示] 等待蟋蟀/小卷两分钟...请耐心等待页面刷新`);
            hasLogged = true;
        }
        await sleep(500);
    }
    throw new Error(`元素未找到: ${selector} (等待了 ${timeout / 1000} 秒)`);
}

async function waitForReady(timeout = 10000) {
    const start = Date.now();
    while (Date.now() - start < timeout) {
        checkStop();
        if (!document.body.classList.contains('loading')) {
            await sleep(200);
            return true;
        }
        await sleep(100);
    }
    return false;
}

function highlightClick(x, y) {
    const dot = document.createElement('div');
    dot.style.cssText = `position:fixed;left:${x}px;top:${y}px;width:20px;height:20px;margin:-10px 0 0 -10px;border-radius:50%;background:rgba(255,0,0,0.5);border:2px solid red;pointer-events:none;z-index:999999;animation:pulse 0.5s ease-out;`;
    document.body.appendChild(dot);
    setTimeout(() => dot.remove(), 500);
}

function highlightDrag(startX, startY, endX, endY) {
    const line = document.createElement('div');
    const length = Math.sqrt(Math.pow(endX - startX, 2) + Math.pow(endY - startY, 2));
    const angle = Math.atan2(endY - startY, endX - startX) * 180 / Math.PI;
    line.style.cssText = `position:fixed;left:${startX}px;top:${startY}px;width:${length}px;height:3px;background:linear-gradient(to right,rgba(0,100,255,0.8),rgba(0,200,255,0.8));transform-origin:0 50%;transform:rotate(${angle}deg);pointer-events:none;z-index:999999;animation:dragFade 1s ease-out;`;
    document.body.appendChild(line);
    setTimeout(() => line.remove(), 1000);
}

const style = document.createElement('style');
style.textContent = `@keyframes pulse { 0% { transform: scale(0.5); opacity: 1; } 100% { transform: scale(2); opacity: 0; } } @keyframes dragFade { 0% { opacity: 1; } 70% { opacity: 1; } 100% { opacity: 0; } }`;
document.head.appendChild(style);

// ==================== 智能防错守护系统 ====================

async function checkAndClosePanel(page, panel) {
    const pg = String(page);
    const pn = String(panel);

    if (pg === '78' && pn === '0') {
        let img = document.querySelector('#page78panel0 img.inspectable.open');
        if (img) {
            console.log("  => [防错保护] 检测到 page78panel0 存在未关闭的物品，执行复位...");
            await simulateClick({page: 78, panel: 0, x: 0, y: 0, wait: 1000, skipNav: true, skipCheck: true});
        }
    } else if (pg === '0' && pn === '1') {
        let img = document.querySelector('#page0panel1 img.inspectable.open');
        if (img) {
            console.log("  => [防错保护] 检测到 page0panel1 存在未关闭的物品，执行复位...");
            await simulateClick({page: 0, panel: 1, x: 0, y: 0, wait: 1000, skipNav: true, skipCheck: true});
        }
    } else if (pg === '5' && pn === '1') {
        if (document.getElementById('page5panel1openbook')) {
            console.log("  => [防错保护] 检测到 page5panel1 存在未关闭的书，执行复位...");
            await simulateClick({page: 5, panel: 1, x: 0, y: 0, wait: 1000, skipNav: true, skipCheck: true});
        }
    }

    // 所有 page 3 的弹窗通用检测 (防止零件获取后的 inspectable open 弹窗遮挡)
    if (pg === '3') {
        let selector = `#page3panel${pn} .inspectable.open`;
        if (document.querySelector(selector)) {
            console.log(`  => [防错保护] 检测到 page3panel${pn} 存在弹窗，点击关闭...`);
            await simulateClick({page: page, panel: panel, x: 0, y: 0, wait: 1000, skipNav: true, skipCheck: true});
        }
    }
}

// ==================== 动作执行引擎 ====================

// 模拟点击
async function simulateClick({page, panel, x, y, wait = 1000, desc = '', skipNav = false, skipCheck = false}) {
    checkStop();
    if (!skipNav && page !== undefined) {
        await navigateToPage(page);
    }

    // 在面板点击前，进行智能闭合物品检测
    if (!skipCheck && page !== undefined && panel !== undefined) {
        await checkAndClosePanel(page, panel);
    }

    const selector = `#page${page}panel${panel}`;
    const element = await waitForElement(selector);

    // 将目标面板平滑居中到视口，防止边缘坐标偏差
    element.scrollIntoView({ behavior: 'instant', block: 'center', inline: 'center' });
    await sleep(80);

    const rect = element.getBoundingClientRect();
    const rawX = rect.left + rect.width * x / 100;
    const rawY = rect.top + rect.height * y / 100;
    // 向内限幅 1px，避免 x:0, y:0 复位点击落在边框外侧
    const clientX = rect.width > 2 ? Math.min(Math.max(rawX, rect.left + 1), rect.right - 1) : rawX;
    const clientY = rect.height > 2 ? Math.min(Math.max(rawY, rect.top + 1), rect.bottom - 1) : rawY;

    // 命中当前坐标下真正处于最上层的 DOM 节点（解决保险丝、开关、红伞、灌木丛等覆盖层热点点不到的问题）
    const __exsP = document.getElementById('exs-auto-panel');
    if (__exsP) __exsP.style.pointerEvents = 'none';
    const target = document.elementFromPoint(clientX, clientY) || element;
    if (__exsP) __exsP.style.pointerEvents = '';

    highlightClick(clientX, clientY);

    // 派发完整的指针与鼠标事件链（兼容只监听 pointerdown/up 的热点组件）
    const baseOpts = { bubbles: true, cancelable: true, clientX, clientY, view: window, button: 0 };
    for (const type of ['pointerdown', 'mousedown', 'pointerup', 'mouseup', 'click']) {
        const buttons = (type === 'pointerdown' || type === 'mousedown') ? 1 : 0;
        let ev;
        if (type.startsWith('pointer')) {
            ev = new PointerEvent(type, { ...baseOpts, buttons, pointerId: 1, isPrimary: true, pointerType: 'mouse' });
        } else {
            ev = new MouseEvent(type, { ...baseOpts, buttons });
        }
        target.dispatchEvent(ev);
    }

    console.log(`  ✓ Panel ${panel} (${x}%, ${y}%)${desc ? ` (${desc})` : ''}`);

    await waitForReady();
    await sleep(wait);
    checkStop();
}

// 模拟拖拽
async function simulateDrag({page, id, startCoord, endCoord, wait = 1500, skipNav = false}) {
    checkStop();
    if (!skipNav && page !== undefined) {
        await navigateToPage(page);
    }

    const element = document.getElementById(id);
    if (!element) return console.error(`  ✗ 元素未找到: ${id}`);

    // 将目标元素平滑居中到视口，防止视口边缘计算失真
    element.scrollIntoView({ behavior: 'instant', block: 'center', inline: 'center' });
    await sleep(100);

    const tagName = element.tagName.toLowerCase();
    const isDraggablePanel = element.hasAttribute('candrag') && element.getAttribute('candrag') === 'true';
    const isDial = tagName === 'goggles-dial';
    const isMonocle = tagName === 'shadow-monocle';
    const isScanning = tagName === 'scanning-apparatus';
    const isSlider = id.includes('slider');

    let targetNode = element;
    if (isDial) {
        targetNode = element.querySelector('.dial-handle') || element;
    } else if (isScanning) {
        targetNode = element.querySelector('.scanning-handle') || element;
    } else if (isSlider) {
        targetNode = element.querySelector('.rangeslider-back');
        if (!targetNode || !element.querySelector('.rangeslider-knob')) {
            return console.error(`  ✗ 滑块组件缺失结构: ${id}`);
        }
    }

    // 坐标计算工具
    const getCoords = (coord) => {
        let parentRect = (isScanning || isSlider) ? element.getBoundingClientRect() : element.parentElement.getBoundingClientRect();
        
        if (isSlider) {
            const backRect = targetNode.getBoundingClientRect();
            const y = parentRect.top + parentRect.height * coord.y / 100;
            const x = backRect.left + backRect.width / 2;
            return { x, y };
        }

        if (coord === 'auto') {
            const nodeRect = targetNode.getBoundingClientRect();
            // 红伞蘑菇偏移保护
            const xOffset = (id === 'page1panel20-378') ? 0.55 : 0.5;
            return { 
                x: nodeRect.left + nodeRect.width * xOffset, 
                y: nodeRect.top + nodeRect.height / 2 
            };
        }

        return {
            x: parentRect.left + parentRect.width * coord.x / 100,
            y: parentRect.top + parentRect.height * coord.y / 100
        };
    };

    let start = getCoords(startCoord);
    let end = getCoords(endCoord);

    highlightDrag(start.x, start.y, end.x, end.y);

    // 在捕获阶段拦截所有用户的物理鼠标与滚轮事件，防止光标移动或误滚动劫持拖拽
    const blockRealEvents = (e) => {
        if (e.isTrusted) {
            e.stopImmediatePropagation();
            e.stopPropagation();
            e.preventDefault();
        }
    };
    const SHIELD_EVENTS = [
        'pointerdown', 'pointermove', 'pointerup',
        'mousedown', 'mousemove', 'mouseup',
        'click', 'touchstart', 'touchmove', 'touchend', 'wheel'
    ];
    SHIELD_EVENTS.forEach(type => window.addEventListener(type, blockRealEvents, { capture: true, passive: false }));

    // 统一事件派发器
    const fireEvent = (type, x, y, buttons) => {
        targetNode.dispatchEvent(new PointerEvent(`pointer${type}`, {
            bubbles: true, cancelable: true, view: window,
            clientX: x, clientY: y,
            pointerId: 1, pointerType: 'mouse', isPrimary: true,
            button: 0, buttons: buttons
        }));
        targetNode.dispatchEvent(new MouseEvent(`mouse${type}`, {
            bubbles: true, cancelable: true, view: window,
            clientX: x, clientY: y,
            button: 0, buttons: buttons
        }));
    };

    try {
        // 按下
        fireEvent('down', start.x, start.y, 1);
        await sleep(50);

        // 重新获取最新终点坐标，移动
        end = getCoords(endCoord);
        fireEvent('move', end.x, end.y, 1);
        await sleep(100);

        // 松开
        fireEvent('up', end.x, end.y, 0);
    } finally {
        // 解除物理事件拦截
        SHIELD_EVENTS.forEach(type => window.removeEventListener(type, blockRealEvents, { capture: true, passive: false }));
    }

    await waitForReady();
    await sleep(wait);
    checkStop();
}

// ==================== 智能配药助手函数 ====================

async function smartPreparePotion(recipeIds, flaskId) {
    if (getCurrentPage() !== '1') await navigateToPage('1');
    
    // 智能药罐检测
    let panel20 = document.getElementById('page1panel20');
    if (!panel20) {
        console.log("  => 正在进入药罐界面...");
        await simulateClick({page: 1, panel: 16, x: 85, y: 62, wait: 5000, skipNav: true});
    }

    // 如果对应药剂瓶已经存在，直接返回 SKIP 跳过该阶段
    if (flaskId && document.getElementById(flaskId)) {
        console.log(`  => [智能判断] 药剂${flaskId.slice(-1)}已配制完成，跳过此步骤。`);
        return 'SKIP';
    }

    // 判断是否需要舀树液（如果不存在 984 液体，说明器皿是空的）
    if (!document.getElementById('page1panel20-984')) {
        console.log("  => [智能初始化] 检测到器皿缺树液...");
        
        // 找空勺子去舀
        let emptySpoon = document.getElementById('page1panel20-477');
        if (emptySpoon) {
            await simulateDrag({page: 1, id: 'page1panel20-477', startCoord: 'auto', endCoord: {x: 92, y: 67}, wait: 1500, skipNav: true});
        }
        
        // 把装满的勺子倒进器皿
        let fullSpoonId = document.getElementById('page1panel20-765') ? 'page1panel20-765' : 'page1panel20-477';
        await simulateDrag({page: 1, id: fullSpoonId, startCoord: 'auto', endCoord: {x: 47, y: 43}, wait: 3000, skipNav: true});
    }

    // 动态辅助采集方法 (灌木丛里的虫子)
    const waitAndClickBug = async (targetX, targetY) => {
        let panel6 = document.getElementById('page1panel6');
        if (!panel6) {
            console.log("  => [辅助] 正在点击灌木丛，需耐心等待虫子爬出...");
            await simulateClick({page: 1, panel: 7, x: 9, y: 70, wait: 2000, skipNav: true});
            await waitForElement('#page1panel6'); // 等待面板6出现
        }
        await simulateClick({page: 1, panel: 6, x: targetX, y: targetY, wait: 2000, skipNav: true});
    };

    // 字典定义所有材料、采集方法及【中心点初始位置】
    const INGREDIENTS = {
        'page1panel20-948': { name: '蘑菇(橘白)', start: {x: 5.4, y: 66.85}, get: async () => { await simulateClick({page: 1, panel: 8, x: 36, y: 82, wait: 2000, skipNav: true}); } },
        'page1panel20-908': { name: '树莓', start: {x: 29.4, y: 47.95}, get: async () => { await simulateClick({page: 1, panel: 4, x: 51, y: 52, wait: 2000, skipNav: true}); } },
        'page1panel20-712': { name: '蘑菇(黄卷)', start: {x: 20.3, y: 42.8}, get: async () => { 
            await simulateClick({page: 1, panel: 7, x: 20, y: 80, wait: 2000, skipNav: true});
            await simulateClick({page: 1, panel: 7, x: 37, y: 70, wait: 2000, skipNav: true});
        } },
        'page1panel20-432': { name: '蟋蟀', start: {x: 44.5, y: 66.45}, get: async () => { await waitAndClickBug(26, 77); } },
        'page1panel20-378': { name: '蘑菇(红伞)', start: {x: 83.1, y: 72.6}, get: async () => { await simulateClick({page: 1, panel: 7, x: 80, y: 81, wait: 2000, skipNav: true}); } },
        'page1panel20-876': { name: '蘑菇(小卷)', start: {x: 69.9, y: 62.85}, get: async () => { await waitAndClickBug(83, 84); } },
        'page1panel20-547': { name: '蓝莓', start: {x: 24.55, y: 59.6}, get: async () => { await simulateClick({page: 1, panel: 12, x: 92, y: 12, wait: 2000, skipNav: true}); } },
        'page1panel20-602': { name: '蜜蜂', start: {x: 77.05, y: 35.7}, get: async () => { await simulateClick({page: 1, panel: 10, x: 65, y: 63, wait: 2000, skipNav: true}); } },
        'page1panel20-496': { name: '蚯蚓', start: {x: 5.6, y: 84.35}, get: async () => { await simulateClick({page: 1, panel: 8, x: 13, y: 82, wait: 2000, skipNav: true}); } },
    };

    // 2. 检查屏幕上是否存在所需材料，若缺少则跳出执行采集
    for (let id of recipeIds) {
        if (!document.getElementById(id)) {
            console.log(`  => ⚠ 发现缺少配方材料 [${INGREDIENTS[id].name}]，自动前往采集...`);
            await navigateToPage('1'); 
            await INGREDIENTS[id].get(); 
            console.log(`  => [${INGREDIENTS[id].name}] 采集完成，返回药罐...`);
            await navigateToPage('1');
            await simulateClick({page: 1, panel: 16, x: 85, y: 62, wait: 4000, skipNav: true});
        }
    }

    // 3. 将碾子复位 (防挡)
    let pestle = document.getElementById('page1panel20-271');
    if (pestle) {
        let px = (parseFloat(pestle.style.left) || 0) + (parseFloat(pestle.style.width) || 0) / 2;
        let py = (parseFloat(pestle.style.top) || 0) + (parseFloat(pestle.style.height) || 0) / 2;
        if (Math.sqrt(Math.pow(px - 62.5, 2) + Math.pow(py - 46.4, 2)) > 4) {
            console.log("  => [智能初始化] 复位碾子以防遮挡...");
            await simulateDrag({page: 1, id: 'page1panel20-271', startCoord: 'auto', endCoord: {x: 62.5, y: 46.4}, wait: 1200, skipNav: true});
        }
    }

    // 器皿的目标安放中心位置
    const POT_CENTER = {x: 49, y: 38};

    const DOM_ORDER = [
        'page1panel20-547', // 蓝莓
        'page1panel20-908', // 树莓
        'page1panel20-602', // 蜜蜂
        'page1panel20-496', // 蚯蚓
        'page1panel20-432', // 蟋蟀
        'page1panel20-876', // 小卷
        'page1panel20-378', // 红伞
        'page1panel20-712', // 黄卷
        'page1panel20-948'  // 橘白
    ];

    // 4. 扫描所有 9 种材料，判断是否在目标位置，不在就移动
    for (let id of DOM_ORDER) {
        let el = document.getElementById(id);
        if (!el) continue;

        let currentX = (parseFloat(el.style.left) || 0) + (parseFloat(el.style.width) || 0) / 2;
        let currentY = (parseFloat(el.style.top) || 0) + (parseFloat(el.style.height) || 0) / 2;
        
        let isRequired = recipeIds.includes(id);
        let startX = INGREDIENTS[id].start.x;
        let startY = INGREDIENTS[id].start.y;
        
        let distToStart = Math.sqrt(Math.pow(currentX - startX, 2) + Math.pow(currentY - startY, 2));
        let distToPot = Math.sqrt(Math.pow(currentX - POT_CENTER.x, 2) + Math.pow(currentY - POT_CENTER.y, 2));

        let isAtStart = (distToStart <= 5);
        let isAtCenter = (distToPot <= 5);

        if (isRequired) {
            if (!isAtCenter) {
                console.log(`  => [配药] 将所需材料 [${INGREDIENTS[id].name}] 放入器皿中心...`);
                await simulateDrag({page: 1, id: id, startCoord: 'auto', endCoord: POT_CENTER, wait: 1200, skipNav: true});
            }
        } else {
            if (!isAtStart) {
                console.log(`  => [清理] 将多余材料 [${INGREDIENTS[id].name}] 移回初始位置...`);
                await simulateDrag({page: 1, id: id, startCoord: 'auto', endCoord: INGREDIENTS[id].start, wait: 1200, skipNav: true});
            }
        }
    }

    // 5. 碾子终极捣药
    console.log("  => 开始捣药！");
    await simulateDrag({page: 1, id: 'page1panel20-271', startCoord: 'auto', endCoord: {x: 54, y: 28}, wait: 4000, skipNav: true});
}

// ==================== 完整操作表 ====================

window.MANUAL = [
    // ========== Manual 1: 窗户、沙漏 ==========
    {name: "窗户、沙漏", page: 0, actions: [
        [0, 36, 44, 3000],
        [1, 80, 65, 5000]
    ]},

    // ========== Manual 2: 点击 Manifestum 得到新图片 ==========
    {name: "点击 Manifestum 得到新图片", page: 0, wait: 800, actions: [
        [14, 50, 49], [2, 46, 48], [15, 45, 34], [10, 56, 32],
        [7, 56, 33], [6, 45, 44], [20, 54, 48], [21, 57, 46],
        [22, 53, 46], [14, 52, 63, 4000]
    ]},

    // ========== Manual 3: 点击 Wagstaff 得到新图片 ==========
    {name: "点击 Wagstaff 得到新图片", page: 0, wait: 800, actions: [
        [24, 46, 45], [2, 26, 57], [8, 62, 46], [20, 34, 47],
        [21, 36, 47], [2, 55, 50], [7, 33, 40], [7, 33, 40, 4000]
    ]},

    // ========== Manual 4: 点击沙漏 ==========
    {name: "点击沙漏", page: 0, actions: [
        [1, 82, 61, 3000]
    ]},

    // ========== Manual 5: 抽出纸条 ==========
    {name: "抽出纸条", page: 0, actions: [
        [9, 61, 66, 2000]
    ]},

    // ========== Manual 6: 连接电线 ==========
    {name: "连接电线", page: 0, wait: 1000, actions: [
        [4, 19, 48], [4, 75, 64], [4, 46, 60], [4, 46, 60],
        [4, 75, 67], [4, 17, 52], [4, 78, 65], [4, 46, 56],
        [4, 16, 48], [4, 16, 55], [4, 43, 60, 4000]
    ]},

    // ========== Manual 7: 操作台 (操纵杆+滑块+按钮) ==========
    {name: "操作台 (操纵杆+滑块+按钮)", page: 0, actions: [
        // 动态初始化：更换保险丝与开关判定
        async function() {
            if (getCurrentPage() !== '0') await navigateToPage('0');

            let panel9 = document.getElementById('page0panel9');
            if (panel9 && panel9.classList.contains('completed')) {
                console.log("  => [智能判断] 操作台已解开，跳过此步骤。");
                return 'SKIP';
            }

            console.log("  => [初始化] 尝试更换保险丝...");
            await simulateClick({page: 0, panel: 9, x: 37, y: 90, wait: 1000, skipNav: true});
            await simulateClick({page: 0, panel: 9, x: 40, y: 88, wait: 1000, skipNav: true});
            await simulateClick({page: 0, panel: 9, x: 40, y: 88, wait: 1000, skipNav: true});

            console.log("  => [初始化] 检查开关状态...");
            let switch1 = document.getElementById('panel9switch1');
            if (switch1 && switch1.classList.contains('toggled')) {
                console.log("  => [初始化] 开关已开启(toggled)，执行点击...");
                await simulateClick({page: 0, panel: 9, x: 13, y: 60, wait: 1000, skipNav: true});
            }
        },

        // 初始点击启动操纵杆
        [9, 9, 42, 1000],

        // 第一组滑块操作
        {drag: 'panel9slider1', from: [56, 83], to: [54, 68], wait: 1500},
        {drag: 'panel9slider3', from: [31, 84], to: [38, 76], wait: 1500},
        {drag: 'panel9slider1', from: [50, 69], to: [54, 34], wait: 1500},
        {drag: 'panel9slider2', from: [63, 78], to: [52, 54], wait: 1500},
        {drag: 'panel9slider3', from: [41, 74], to: [44, 66], wait: 1500},

        // 第一组按钮点击
        [9, 59, 35, 1000],
        [9, 62, 37, 1000],
        [9, 58, 50, 1000],

        // 第二组滑块操作
        {drag: 'panel9slider1', from: [43, 47], to: [45, 53], wait: 1500},
        {drag: 'panel9slider3', from: [41, 63], to: [46, 55], wait: 1500},
        {drag: 'panel9slider2', from: [52, 58], to: [63, 95], wait: 1500},
        {drag: 'panel9slider1', from: [45, 60], to: [65, 95], wait: 1500},

        // 第二组按钮点击
        [9, 65, 40, 1000],

        // 第三组滑块操作
        {drag: 'panel9slider1', from: [63, 81], to: [61, 82], wait: 1500},
        {drag: 'panel9slider3', from: [49, 55], to: [59, 40], wait: 1500},

        // 第三组按钮点击
        [9, 63, 52, 1000],

        // 第四组滑块操作
        {drag: 'panel9slider1', from: [59, 75], to: [50, 32], wait: 1500},
        {drag: 'panel9slider2', from: [65, 81], to: [54, 60], wait: 1500},
        {drag: 'panel9slider3', from: [49, 45], to: [55, 27], wait: 1500},

        // 第五组滑块操作
        {drag: 'panel9slider1', from: [47, 46], to: [48, 49], wait: 1500},
        {drag: 'panel9slider2', from: [50, 60], to: [52, 49], wait: 1500},
        {drag: 'panel9slider3', from: [51, 36], to: [62, 12], wait: 1500},
        {drag: 'panel9slider1', from: [52, 52], to: [54, 65], wait: 1500},

        // 结束按钮点击组
        [9, 35, 45, 1000],
        [9, 59, 50, 1000],
        [9, 80, 56, 1000],
        [9, 63, 51, 1000],

        // 最后滑块操作
        {drag: 'panel9slider1', from: [48, 68], to: [48, 44], wait: 1500},
        {drag: 'panel9slider2', from: [50, 55], to: [57, 60], wait: 1500},
        {drag: 'panel9slider1', from: [52, 53], to: [45, 37], wait: 1500},
        {drag: 'panel9slider3', from: [56, 26], to: [74, -12], wait: 5000}
    ]},

    // ========== Manual 8: 踢东西 (5次) ==========
    {name: "踢东西 (5次)", page: 0, wait: 1000, actions: [
        [26, 80, 70], [26, 80, 70], [26, 80, 70], [26, 80, 70],
        [26, 80, 70, 4000]
    ]},

    // ========== Manual 9: 新图 (耳朵/纸条/瓦) ==========
    {name: "新图 (耳朵/纸条/瓦)", page: 0, wait: 1000, actions: [
        [33, 22, 49],
        [34, 53, 72],
        [35, 56, 55, 4000]
    ]},

    // ========== Manual 10: 点击螺丝 (4个) ==========
    {name: "点击螺丝 (4个)", page: 0, wait: 800, actions: [
        [38, 61, 94], [38, 82, 70],
        [38, 61, 74], [38, 82, 93, 4000]
    ]},

    // ========== Manual 11: 点小按钮 (11个) ==========
    {name: "点小按钮 (11个)", page: 0, wait: 800, actions: [
        [38, 76, 78], [38, 72, 79], [38, 72, 75], [38, 69, 76],
        [38, 69, 83], [38, 76, 83], [38, 76, 91], [38, 73, 92],
        [38, 72, 88], [38, 68, 88], [38, 69, 92, 4000]
    ]},

    // ========== Manual 12: 点物品 ==========
    {name: "点物品", page: 1, wait: 1000, actions: [
        [0, 94, 83], [1, 66, 36], [1, 62, 54], [1, 78, 53]
    ]},

    // ========== Manual 13: 树液桶 ==========
    {name: "树液桶", page: 1, actions: [
        [3, 40, 77, 5000]
    ]},

    // ========== Manual 14: 拿钥匙 ==========
    {name: "拿钥匙", actions: [
        async function() {
            if (getCurrentPage() !== '0') await navigateToPage('0');
            
            let drawer = document.getElementById('page0panel1drawer');
            if (!drawer) {
                console.log("  => 抽屉未打开，尝试点击打开...");
                await simulateClick({page: 0, panel: 1, x: 80, y: 91, wait: 2000, skipNav: true});
            }
            
            console.log("  => 拿取钥匙...");
            await simulateClick({page: 0, panel: '1drawer', x: 47, y: 40, wait: 1500, skipNav: true});
            
            console.log("  => 关闭抽屉...");
            await simulateClick({page: 0, panel: 1, x: 80, y: 91, wait: 1500, skipNav: true});
        }
    ]},

    // ========== Manual 15: 拿纸条 ==========
    {name: "拿纸条", actions: [
        async function() {
            if (getCurrentPage() !== '1') await navigateToPage('1');

            let toolbox = document.getElementById('page1panel4toolbox');
            if (!toolbox) {
                console.log("  => 工具箱未点开，尝试点击开启...");
                await simulateClick({page: 1, panel: 4, x: 7, y: 35, wait: 2000, skipNav: true});
            }

            // 1. 检查锁是否已经打开过（看内部的三张纸条是否存在）
            const notes = ['page1panel4toolboxhatchnote', 'page1panel4toolboxbushnote', 'page1panel4toolboxdepositslip'];
            let hasNotes = notes.some(id => document.getElementById(id) !== null);

            if (hasNotes) {
                console.log("  => [智能判断] 发现锁内纸条，说明钥匙已开！直接拖出纸条...");
                for (let noteId of notes) {
                    if (document.getElementById(noteId)) {
                        console.log(`  => 📄 将纸条 ${noteId} 拖出...`);
                        await simulateDrag({ page: 1, id: noteId, startCoord: 'auto', endCoord: {x: 94, y: 40}, wait: 1500, skipNav: true });
                    }
                }
                console.log("  => ✅ 操作结束，直接关闭工具箱。");
                await simulateClick({page: 1, panel: 4, x: 7, y: 35, wait: 1000, skipNav: true});
                return; // 提前结束
            }

            // 2. 如果没发现纸条，检查工具箱面板和钥匙状态
            let panel = document.getElementById('page1panel4toolboxpanel');
            if (panel) {
                let key = document.getElementById('page1panel4toolboxkey');
                if (!key) {
                    console.log("  => ⚠ 发现钥匙缺失！自动执行补救措施: 回去拿钥匙...");
                    await navigateToPage('0');
                    
                    let drawer = document.getElementById('page0panel1drawer');
                    if (!drawer) {
                        await simulateClick({page: 0, panel: 1, x: 80, y: 91, wait: 2000, skipNav: true});
                    }
                    await simulateClick({page: 0, panel: '1drawer', x: 47, y: 40, wait: 1500, skipNav: true});
                    await simulateClick({page: 0, panel: 1, x: 80, y: 91, wait: 1500, skipNav: true});
                    
                    await navigateToPage('1');
                    await simulateClick({page: 1, panel: 4, x: 7, y: 35, wait: 2000, skipNav: true});
                }

                key = document.getElementById('page1panel4toolboxkey');
                if (key) {
                    let hammer = document.getElementById('page1panel4toolboxhammer');
                    if (hammer) {
                        console.log("  => 移开锤子...");
                        await simulateDrag({ page: 1, id: 'page1panel4toolboxhammer', startCoord: 'auto', endCoord: {x: 62, y: 54}, wait: 1500, skipNav: true });
                    }
                    console.log("  => 移开木板...");
                    await simulateDrag({ page: 1, id: 'page1panel4toolboxpanel', startCoord: 'auto', endCoord: {x: 13, y: 73}, wait: 1500, skipNav: true });

                    console.log("  => 🔑 识别到钥匙位置，进行拖动开锁...");
                    await simulateDrag({ page: 1, id: 'page1panel4toolboxkey', startCoord: 'auto', endCoord: {x: 33, y: 74}, wait: 2000, skipNav: true });

                    for (let noteId of notes) {
                        if (document.getElementById(noteId)) {
                            console.log(`  => 📄 将纸条 ${noteId} 拖出...`);
                            await simulateDrag({ page: 1, id: noteId, startCoord: 'auto', endCoord: {x: 94, y: 40}, wait: 1500, skipNav: true });
                        }
                    }

                    console.log("  => ✅ 操作结束，直接关闭工具箱。");
                    await simulateClick({page: 1, panel: 4, x: 7, y: 35, wait: 1000, skipNav: true});
                }
            } else {
                console.log("  => ✅ 工具箱内已清空，直接关闭工具箱。");
                await simulateClick({page: 1, panel: 4, x: 7, y: 35, wait: 1000, skipNav: true});
            }
        }
    ]},

    // ========== Manual 16: 浆果丛 ==========
    {name: "浆果丛", page: 1, wait: 1000, actions: [
        [11, 69, 57], [11, 77, 76], [11, 94, 76], [11, 86, 56], [11, 55, 76]
    ]},

    // ========== Manual 17: 点灌木丛找蟋蟀 ==========
    {name: "点灌木丛找蟋蟀", actions: [
        async function() {
            if (getCurrentPage() !== '1') await navigateToPage('1');
            
            let panel6 = document.getElementById('page1panel6');
            if (!panel6) {
                console.log("  => 正在点击灌木丛，请等待虫子出现...");
                await simulateClick({page: 1, panel: 7, x: 9, y: 70, wait: 5000, skipNav: true});
            }
        }
    ]},

    // ========== Manual 18: 蟋蟀和蘑菇 ==========
    {name: "蟋蟀和蘑菇", actions: [
        async function() {
            if (getCurrentPage() !== '1') await navigateToPage('1');
            
            let panel6 = document.getElementById('page1panel6');
            if (!panel6) {
                console.log("  => [辅助采集] 虫子没出来，尝试点击灌木丛...");
                await simulateClick({page: 1, panel: 7, x: 9, y: 70, wait: 2000, skipNav: true});
                await waitForElement('#page1panel6');
            }
            await simulateClick({page: 1, panel: 6, x: 26, y: 77, wait: 800, skipNav: true});
            await simulateClick({page: 1, panel: 6, x: 83, y: 84, wait: 800, skipNav: true});
        }
    ]},

    // ========== Manual 19: 收集各种材料 ==========
    {name: "收集各种材料", page: 1, wait: 1000, actions: [
        [4, 51, 52], [5, 7, 16], [5, 37, 89], [7, 20, 80],
        [7, 37, 70], [7, 80, 81], [8, 13, 82], [8, 36, 82],
        [10, 32, 85], [10, 65, 63], [12, 92, 12, 4000]
    ]},

    // ========== Manual 20: 打开井盖并入井 ==========
    {name: "打开井盖并入井", page: 1, wait: 800, actions: [
        [12, 63, 70], [12, 63, 70], [12, 58, 81], [12, 63, 70],
        [12, 70, 81], [12, 58, 78], [12, 58, 78], [12, 63, 70],
        [12, 71, 79, 4000],
        [13, 42, 70, 2000]
    ]},

    // ========== Manual 21: 药水配方一 ==========
    {name: "药水配方一", actions: [
        async function() {
            return await smartPreparePotion(['page1panel20-948', 'page1panel20-908', 'page1panel20-712', 'page1panel20-432'], 'page1panel20-flask1');
        }
    ]},

    // ========== Manual 22: 药水配方二 ==========
    {name: "药水配方二", actions: [
        async function() {
            return await smartPreparePotion(['page1panel20-378', 'page1panel20-908', 'page1panel20-712', 'page1panel20-432'], 'page1panel20-flask2');
        }
    ]},

    // ========== Manual 23: 药水配方三 ==========
    {name: "药水配方三", actions: [
        async function() {
            return await smartPreparePotion(['page1panel20-876', 'page1panel20-908', 'page1panel20-712', 'page1panel20-432'], 'page1panel20-flask3');
        }
    ]},

    // ========== Manual 24: 药水配方四 ==========
    {name: "药水配方四", actions: [
        async function() {
            return await smartPreparePotion(['page1panel20-876', 'page1panel20-547', 'page1panel20-712', 'page1panel20-602', 'page1panel20-948'], 'page1panel20-flask4');
        }
    ]},

    // ========== Manual 25: 药水配方五 ==========
    {name: "药水配方五", actions: [
        async function() {
            return await smartPreparePotion(['page1panel20-908', 'page1panel20-432', 'page1panel20-547', 'page1panel20-496'], 'page1panel20-flask5');
        }
    ]},

    // ========== Manual 26: 打开音乐之门 ==========
    {name: "打开音乐之门", page: 1, wait: 1500, actions: [
        // 动态初始化：对齐金银环
        async function() {
            if (getCurrentPage() !== '1') await navigateToPage('1');

            let screwdriver = document.getElementById('page1panel16screwdriver');
            if (screwdriver) {
                console.log("  => [智能判断] 音乐之门一阶段已解开，跳过此步骤。");
                return 'SKIP';
            }

            let panel17 = document.getElementById('page1panel17');
            if (!panel17) {
                console.log("  => 打开音乐钟...");
                await simulateClick({page: 1, panel: 16, x: 17, y: 50, wait: 2000, skipNav: true});
            }

            let handle = document.getElementById('page1panel17handle');
            if (handle && handle.classList.contains('down')) {
                console.log("  => 拉起拉杆...");
                await simulateClick({page: 1, panel: 17, x: 92, y: 20, wait: 1000, skipNav: true});
            }

            // === 核心：寻优状态机 (目标 65.44%) ===
            console.log("  => 正在初始化金银环位置...");
            const tMin = 65.2;
            const tMax = 65.6;
            let maxMoves = 50; 
            
            while (maxMoves > 0) {
                checkStop();
                let tick = document.getElementById('page1panel17tick');
                let marker = document.getElementById('page1panel17marker');
                if (!tick || !marker) break;

                let sTop = parseFloat(tick.style.top);
                let gTop = parseFloat(marker.style.top);
                if (isNaN(sTop)) break;

                let isGoldReset = isNaN(gTop) || gTop >= 69.0;
                let isSilverReady = sTop >= tMin && sTop <= tMax;

                if (isGoldReset && isSilverReady) {
                    console.log(`  => ✅ 状态就绪! (银环:${sTop}%, 金环:已复位)`);
                    break;
                }

                if (!isGoldReset) {
                    if (sTop < tMin) {
                        console.log(`  => 银环当前位置 ${sTop}%，向下调...`);
                        await simulateClick({page: 1, panel: 17, x: 90, y: 71, wait: 1000, skipNav: true});
                    } else if (sTop > tMax) {
                        console.log(`  => 金环当前位置 ${gTop}%，向上调...`);
                        await simulateClick({page: 1, panel: 17, x: 67, y: 90, wait: 800, skipNav: true});
                    } else {
                        console.log(`  => 金环当前位置 ${gTop}%，向上调...`);
                        await simulateClick({page: 1, panel: 17, x: 67, y: 90, wait: 800, skipNav: true});
                    }
                } else {
                    if (sTop > tMax) {
                        console.log(`  => 银环当前位置 ${sTop}%，向上调...`);
                        await simulateClick({page: 1, panel: 17, x: 90, y: 57, wait: 1000, skipNav: true});
                    } else if (sTop < tMin) {
                        console.log(`  => 银环当前位置 ${sTop}%，向下调...`);
                        await simulateClick({page: 1, panel: 17, x: 90, y: 71, wait: 1000, skipNav: true});
                    }
                }
                maxMoves--;
            }
        },

        // 展开音乐钟的 24 步点击
        [17, 54, 74], [17, 91, 21], [17, 68, 61], [17, 67, 90],
        [17, 92, 47], [17, 68, 61], [17, 92, 19], [17, 66, 42],
        [17, 67, 90], [17, 92, 47], [17, 59, 35], [17, 92, 19],
        [17, 39, 35], [17, 68, 91], [17, 92, 47], [17, 58, 35],
        [17, 92, 20], [17, 39, 35], [17, 67, 91], [17, 92, 46],
        [17, 44, 74], [17, 68, 61], [17, 58, 35], [17, 68, 90]
    ]},

    // ========== Manual 27: 点击 Vestigo 出现土坑 ==========
    {name: "点击 Vestigo 出现土坑", page: 1, wait: 1000, actions: [
        [0, 56, 77], [0, 35, 57], [0, 45, 76], [0, 43, 56],
        [0, 64, 77], [0, 25, 77], [0, 27, 58, 4000]
    ]},

    // ========== Manual 28: 护目镜调焦 ==========
    {name: "护目镜调焦", page: 4, actions: [
        [0, 26, 28, 5000],
        {drag: 'page4panel1dial1', from: [27, 9], to: [24, 10], wait: 1500},
        {drag: 'page4panel1dial2', from: [36, 76], to: [31, 79], wait: 1500},
        {drag: 'page4panel1dial3', from: [71, 10], to: [78, 11], wait: 1500},
        {drag: 'page4panel1dial4', from: [70, 83], to: [78, 81], wait: 3000}
    ]},

    // ========== Manual 29: 寻找零部件（5个） ==========
    {name: "寻找零部件（5个）", page: 4, wait: 1000, actions: [
        [2, 16, 18], [3, 33, 66], [3, 71, 47], [3, 40, 75], [3, 86, 47],
        [2, 33, 34], [3, 30, 75], [3, 24, 48], [2, 27, 41], [3, 40, 82],
        [3, 63, 48], [2, 42, 63], [3, 50, 96], [3, 20, 51]
    ]},

    // ========== Manual 30: 获得留声机 ==========
    {name: "获得留声机", page: 2, wait: 3000, actions: [
        [0, 5, 49],
        [1, 78, 43]
    ]},

    // ========== Manual 31: 调整激光透镜 ==========
    {name: "调整激光透镜", page: 5, wait: 1000, actions: [
        // 动态初始化：智能打开滤镜窗并消除干扰光线，最后将操作条向下移到底部
        async function() {
            if (getCurrentPage() !== '5') await navigateToPage('5');

            let panel1 = document.getElementById('page5panel1');
            if (!panel1) {
                console.log("  => [初始化] 滤镜窗未打开，尝试点击打开...");
                await simulateClick({page: 5, panel: 0, x: 82, y: 61, wait: 4000, skipNav: true});
            }
            
            // 仅在初始化阶段判断未关闭的盒子
            if (document.getElementById('page5panel1openbox')) {
                console.log("  => [初始化] 发现未关闭的盒子，执行一次复位...");
                await simulateClick({page: 5, panel: 1, x: 0, y: 0, wait: 1000, skipNav: true, skipCheck: true});
            }

            console.log("  => [初始化] 1. 取消所有滤镜...");
            await simulateClick({page: 5, panel: 1, x: 11, y: 73, wait: 1500, skipNav: true});

            console.log("  => [初始化] 2. 检查滑块位置...");
            let indicator = document.getElementById('page5panel1slotindicator');
            let maxMoves = 30;
            while (indicator && !indicator.style.top.includes('77') && maxMoves > 0) {
                checkStop();
                console.log(`  => 当前滑块位置: ${indicator.style.top}, 继续向下移动...`);
                await simulateClick({page: 5, panel: 1, x: 91, y: 90, wait: 1000, skipNav: true});
                maxMoves--;
            }
            if (maxMoves === 0) {
                console.warn("  => [警告] 滑块移动似乎达到上限或未找到目标位置，继续执行。");
            }

            console.log("  => [初始化] 3. 检查光束是否存在...");
            const beams = [
                { id: 'page5panel1lbeam', x: 36, y: 94 },
                { id: 'page5panel1mbeam', x: 46, y: 94 },
                { id: 'page5panel1hbeam', x: 56, y: 94 },
                { id: 'page5panel1abeam', x: 66, y: 94 }
            ];
            for (let beam of beams) {
                if (document.getElementById(beam.id)) {
                    console.log(`  => 发现存在 ${beam.id}，执行清除...`);
                    await simulateClick({page: 5, panel: 1, x: beam.x, y: beam.y, wait: 1500, skipNav: true});
                }
            }
            console.log("  => [初始化完成] 开始执行主透镜调整序列。");
        },

        // 主透镜调整序列
        ...(function() {
            return [
                [1, 35, 93], [1, 92, 54], [1, 49, 42], [1, 16, 88],
                [1, 79, 89], [1, 92, 54], [1, 48, 17], [1, 35, 93],
                [1, 45, 93], [1, 55, 93], [1, 6, 86], [1, 91, 55],
                [1, 49, 42], [1, 15, 89], [1, 79, 90], [1, 92, 54],
                [1, 48, 27], [1, 15, 89], [1, 79, 89], [1, 92, 54],
                [1, 48, 27], [1, 35, 94], [1, 11, 73], [1, 91, 90],
                [1, 91, 90], [1, 91, 90], [1, 92, 55], [1, 48, 78],
                [1, 14, 89], [1, 78, 89], [1, 92, 54], [1, 49, 57],
                [1, 15, 89], [1, 79, 89], [1, 92, 55], [1, 49, 57],
                [1, 14, 90], [1, 79, 89], [1, 92, 54], [1, 48, 57],
                [1, 11, 73], [1, 91, 90], [1, 91, 90], [1, 91, 90],
                [1, 35, 93], [1, 45, 94], [1, 92, 54], [1, 49, 47],
                [1, 11, 73], [1, 35, 94], [1, 46, 93], [1, 91, 54],
                [1, 81, 22], [1, 14, 90], [1, 79, 89], [1, 91, 54],
                [1, 80, 22], [1, 15, 90],
                ...Array.from({ length: 13 }, () => [1, 79, 89]),
                [1, 91, 54], [1, 80, 78], [1, 11, 73],
                ...Array.from({ length: 9 }, () => [1, 90, 89]),
                [1, 91, 54], [1, 49, 18], [1, 14, 90], [1, 91, 89],
                [1, 92, 54], [1, 47, 42], [1, 14, 89], [1, 91, 89],
                [1, 92, 54], [1, 48, 42], [1, 11, 73], [1, 66, 93],
                [1, 91, 89], [1, 91, 89], [1, 91, 54], [1, 80, 17],
                [1, 14, 90], [1, 91, 89], [1, 92, 54], [1, 49, 17],
                [1, 14, 90],
                ...Array.from({ length: 3 }, () => [1, 79, 89]),
                ...Array.from({ length: 3 }).flatMap(() => [
                    [1, 79, 89], [1, 91, 54], [1, 48, 42], [1, 14, 90]
                ]),
                [1, 11, 73], [1, 91, 89], [1, 91, 89], [1, 91, 89],
                [1, 91, 54], [1, 81, 44], [1, 14, 90], [1, 90, 89],
                [1, 90, 89], [1, 91, 54], [1, 80, 22], [1, 14, 89],
                [1, 91, 89], [1, 91, 54], [1, 81, 45], [1, 14, 89],
                [1, 79, 90], [1, 79, 90], [1, 79, 90], [1, 5, 86],
                [1, 79, 89], [1, 92, 54], [1, 81, 22], [1, 14, 90],
                [1, 79, 89], [1, 91, 54], [1, 48, 22], [1, 11, 73],
                [1, 91, 90], [1, 91, 90], [1, 91, 90], [1, 91, 54],
                [1, 48, 57], [1, 14, 89], [1, 91, 90], [1, 92, 54],
                [1, 48, 57], [1, 66, 93], [1, 66, 93], [1, 14, 90],
                [1, 79, 89], [1, 79, 89], [1, 92, 54], [1, 48, 42],
                [1, 5, 86], [1, 35, 94], [1, 66, 94], [1, 91, 54],
                [1, 48, 57], [1, 14, 90], [1, 91, 89], [1, 91, 89],
                [1, 91, 89], [1, 91, 54], [1, 48, 78], [1, 35, 93],
                [1, 11, 73], [1, 66, 93], [1, 79, 89], [1, 92, 54],
                [1, 80, 22], [1, 14, 90], [1, 79, 89], [1, 91, 54],
                [1, 82, 31], [1, 15, 89], [1, 79, 89], [1, 92, 54],
                [1, 81, 45], [1, 15, 89], [1, 79, 89], [1, 79, 89],
                [1, 91, 54], [1, 48, 57], [1, 14, 90], [1, 79, 89],
                [1, 91, 54], [1, 49, 57]
            ];
        })()
    ]},

    // ========== Manual 32: 获取透镜 ==========
    {name: "获取透镜", page: 4, actions: [
        {drag: 'page4panel1dial5', from: [9, 60], to: [12, 70], wait: 3000}
    ]},

    // ========== Manual 33: 寻找花瓣（17片） ==========
    {name: "寻找花瓣（17片）", page: 4, wait: 1500, actions: [
        {drag: 'page5panel3monocle', from: 'auto', to: [87.5, 69.7]},
        [2, 56, 61], [3, 40, 82],
        {drag: 'page5panel3monocle', from: [87, 69], to: [87, 56]},
        [3, 85, 54], [2, 77, 45], [3, 32, 85],
        {drag: 'page5panel3monocle', from: [89, 54], to: [37, 46]},
        [3, 37, 46], [3, 48, 70], [3, 37, 49], [2, 87, 47], [3, 42, 95],
        {drag: 'page5panel3monocle', from: [36, 48], to: [20, 48]},
        [3, 16, 44], [2, 21, 42],
        {drag: 'page5panel3monocle', from: [21, 48], to: [74, 46]},
        [3, 73, 44], [2, 78, 32], [3, 48, 79],
        {drag: 'page5panel3monocle', from: [75, 47], to: [82, 56]},
        [3, 80, 55], [2, 19, 30], [3, 33, 66],
        {drag: 'page5panel3monocle', from: [83, 54], to: [60, 46]},
        [3, 58, 45], [2, 71, 15], [3, 27, 72],
        {drag: 'page5panel3monocle', from: [59, 47], to: [77, 47]},
        [3, 75, 48], [2, 38, 58], [3, 50, 89],
        {drag: 'page5panel3monocle', from: [76, 47], to: [45, 55]},
        [3, 45, 54], [2, 37, 31], [3, 45, 96], [3, 42, 50], [2, 82, 38], [3, 43, 79],
        {drag: 'page5panel3monocle', from: [45, 54], to: [54, 57]},
        [3, 54, 57], [2, 78, 63], [3, 29, 85],
        {drag: 'page5panel3monocle', from: [54, 56], to: [21, 48]},
        [3, 21, 48], [2, 71, 51], [3, 27, 91],
        {drag: 'page5panel3monocle', from: [21, 50], to: [64, 57]},
        [3, 62, 55], [2, 19, 77], [3, 45, 76],
        {drag: 'page5panel3monocle', from: [64, 54], to: [18, 48]},
        [3, 18, 48], [2, 81, 11], [3, 32, 92], [3, 16, 46], [2, 65, 85], [3, 50, 96],
        {drag: 'page5panel3monocle', from: [17, 48], to: [76, 53]},
        [3, 76, 53], [2, 89, 55], [3, 30, 66],
        {drag: 'page5panel3monocle', from: [77, 52], to: [36, 47]},
        [3, 36, 47]
    ]},

    // ========== Manual 34: 寻找其余零件（35个） ==========
    {name: "寻找其余零件（35个）", page: 4, wait: 1000, actions: [
        {drag: 'page5panel3monocle', from: 'auto', to: [87.5, 69.7], wait: 1500},
        [2, 76, 71], [3, 29, 85], [3, 63, 40], [2, 63, 52], [3, 40, 66], [3, 87, 44],
        [2, 27, 77], [3, 45, 79], [3, 90, 43], [2, 42, 64], [3, 40, 82], [3, 69, 53],
        [2, 57, 47], [3, 75, 51], [2, 57, 80], [3, 29, 92], [3, 92, 45], [2, 41, 85],
        [3, 27, 89], [3, 20, 52], [2, 53, 47], [3, 15, 48], [2, 35, 82], [3, 43, 83],
        [3, 64, 55], [2, 74, 78], [3, 46, 70], [3, 8, 47], [2, 88, 71], [3, 51, 76],
        [3, 70, 45], [2, 66, 70], [3, 45, 83], [3, 11, 47], [3, 42, 96], [3, 76, 49],
        [2, 66, 16], [3, 41, 54], [2, 77, 51], [3, 50, 80], [3, 25, 50], [2, 52, 68],
        [3, 47, 96], [3, 49, 51], [2, 52, 17], [3, 86, 50], [2, 28, 68], [3, 40, 89],
        [3, 69, 46], [2, 48, 63], [3, 32, 72], [3, 16, 51], [2, 61, 43], [3, 74, 48],
        [2, 83, 59], [3, 38, 69], [3, 87, 53], [2, 73, 57], [3, 37, 83], [3, 16, 50],
        [2, 38, 61], [3, 37, 95], [3, 67, 48], [2, 30, 58], [3, 43, 76], [3, 70, 57],
        [2, 16, 54], [3, 35, 76], [3, 8, 47], [2, 26, 50], [3, 27, 65], [3, 61, 44],
        [2, 49, 42], [3, 35, 79], [3, 28, 49], [2, 84, 32], [3, 45, 76], [3, 67, 46],
        [2, 70, 33], [3, 48, 83], [3, 28, 49], [2, 47, 33], [3, 51, 73], [3, 42, 49],
        [2, 36, 22], [3, 80, 50], [3, 32, 85], [3, 10, 50], [2, 27, 35], [3, 40, 92],
        [3, 59, 49], [2, 82, 23], [3, 29, 88], [3, 40, 50], [2, 58, 26], [3, 48, 86],
        [3, 27, 46]
    ]},

    // ========== Manual 35: 音叉解密 ==========
    {name: "音叉解密", page: 0, wait: 1000, actions: [
        [27, 22, 33], [27, 29, 34], [27, 29, 34], [27, 22, 33],
        [27, 22, 33], [27, 29, 34], [27, 22, 33], [27, 22, 33],
        [27, 22, 33], [27, 29, 34], [27, 29, 34], [27, 22, 33],
        [27, 22, 33], [27, 29, 34], [27, 29, 34], [27, 29, 34],
        [27, 22, 33]
    ]},

    // ========== Manual 36: 音乐之门二阶段 ==========
    {name: "音乐之门二阶段", page: 1, wait: 1000, actions: [
        // 动态初始化：对齐金银环
        async function() {
            if (getCurrentPage() !== '1') await navigateToPage('1');

            let screwdriver = document.getElementById('page1panel16screwdriver');
            if (!screwdriver) {
                console.error("❌ [拦截] 音乐之门一阶段尚未解开！");
                console.error("💡 请先使用 jumpTo(26) 完成一阶段。");
                return 'SKIP';
            }

            let robot = document.getElementById('page1panel16robot');
            if (robot) {
                console.log("  => [智能判断] 音乐之门二阶段已解开，跳过此步骤。");
                return 'SKIP';
            }

            let panel17 = document.getElementById('page1panel17');
            if (!panel17) {
                console.log("  => 打开音乐钟...");
                await simulateClick({page: 1, panel: 16, x: 17, y: 50, wait: 2000, skipNav: true});
            }

            let handle = document.getElementById('page1panel17handle');
            if (handle && handle.classList.contains('down')) {
                console.log("  => 拉起拉杆...");
                await simulateClick({page: 1, panel: 17, x: 92, y: 20, wait: 1000, skipNav: true});
            }

            // 寻优状态机 (目标 57.28%) 
            console.log("  => 正在初始化金银环位置...");
            const tMin = 57.1;
            const tMax = 57.5;
            let maxMoves = 50; 
            
            while (maxMoves > 0) {
                checkStop();
                let tick = document.getElementById('page1panel17tick');
                let marker = document.getElementById('page1panel17marker');
                if (!tick || !marker) break;

                let sTop = parseFloat(tick.style.top);
                let gTop = parseFloat(marker.style.top);
                if (isNaN(sTop)) break;

                let isGoldReset = isNaN(gTop) || gTop >= 69.0;
                let isSilverReady = sTop >= tMin && sTop <= tMax;

                if (isGoldReset && isSilverReady) {
                    console.log(`  => ✅ 状态就绪! (银环:${sTop}%, 金环:已复位)`);
                    break;
                }

                if (!isGoldReset) {
                    if (sTop < tMin) {
                        console.log(`  => 银环当前位置 ${sTop}%，向下调...`);
                        await simulateClick({page: 1, panel: 17, x: 90, y: 71, wait: 1000, skipNav: true});
                    } else if (sTop > tMax) {
                        console.log(`  => 金环当前位置 ${gTop}%，向上调...`);
                        await simulateClick({page: 1, panel: 17, x: 67, y: 90, wait: 800, skipNav: true});
                    } else {
                        console.log(`  => 金环当前位置 ${gTop}%，向上调...`);
                        await simulateClick({page: 1, panel: 17, x: 67, y: 90, wait: 800, skipNav: true});
                    }
                } else {
                    if (sTop > tMax) {
                        console.log(`  => 银环当前位置 ${sTop}%，向上调...`);
                        await simulateClick({page: 1, panel: 17, x: 90, y: 57, wait: 1000, skipNav: true});
                    } else if (sTop < tMin) {
                        console.log(`  => 银环当前位置 ${sTop}%，向下调...`);
                        await simulateClick({page: 1, panel: 17, x: 90, y: 71, wait: 1000, skipNav: true});
                    }
                }
                maxMoves--;
            }
        },

        // 展开音乐钟二阶段的 51 步点击
        [17, 31, 42], [17, 92, 20], [17, 63, 69], [17, 67, 90],
        [17, 68, 61], [17, 67, 91], [17, 92, 47], [17, 54, 74],
        [17, 92, 20], [17, 62, 69], [17, 67, 91], [17, 59, 36],
        [17, 67, 90], [17, 92, 46], [17, 62, 70], [17, 91, 20],
        [17, 49, 33], [17, 67, 90], [17, 32, 42], [17, 92, 47],
        [17, 67, 90], [17, 29, 61], [17, 67, 91], [17, 92, 20],
        [17, 35, 69], [17, 67, 90], [17, 54, 74], [17, 67, 90],
        [17, 35, 70], [17, 67, 91], [17, 54, 74], [17, 92, 46],
        [17, 31, 42], [17, 67, 90], [17, 92, 20], [17, 62, 69],
        [17, 92, 47], [17, 54, 74], [17, 67, 90], [17, 63, 69],
        [17, 92, 20], [17, 68, 61], [17, 67, 90], [17, 92, 46],
        [17, 68, 61], [17, 92, 20], [17, 62, 69], [17, 67, 90],
        [17, 92, 46], [17, 49, 33], [17, 67, 90]
    ]},

    // ========== Manual 37: 新图 (组装机器人前)  ==========
    {name: "新图 (组装机器人前)", page: 3, wait: 1500, actions: [
        [0, 8, 46], [0, 83, 50], [4, 8, 45], [5, 67, 35],
        [6, 70, 29], [7, 66, 36], [8, 94, 77], [9, 95, 79],
        [14, 96, 68], [14, 89, 38], [17, 50, 83], [18, 40, 50],
        [19, 85, 78], [20, 47, 59], [21, 50, 54], [22, 29, 54],
        [23, 82, 56], [25, 31, 79], [25, 67, 89], [28, 51, 89],
        [28, 83, 79], [33, 62, 49], [36, 50, 53], [39, 79, 41],
        [41, 83, 59], [45, 76, 89], [46, 53, 30], [47, 36, 65]
    ]},

    // ========== Manual 38: 寻找机器人零件（12个） ==========
    {name: "寻找机器人零件（12个）", page: 3, wait: 1000, actions: [
        async function() {
            if (getCurrentPage() !== '3') await navigateToPage('3');
            
            // 机器人形态初始化特判
            let staticPanel = document.getElementById('page3panel27static');
            if (staticPanel && staticPanel.style.display !== 'none' && staticPanel.classList.contains('not-visible')) {
                console.log("  => [智能初始化] 当前不是机器人形态，切换形态...");
                await simulateClick({page: 3, panel: 27, x: 26, y: 70, wait: 1500, skipNav: true});
            }
        },
        [14, 12, 56], [18, 32, 60], [14, 79, 65], [19, 22, 46],
        [20, 75, 53], [27, 50, 32], [32, 16, 96], [39, 53, 38],
        [45, 39, 44], [44, 39, 31], [45, 53, 84], [46, 33, 15]
    ]},

    // ========== Manual 39: 组装机器人 ==========
    {name: "组装机器人", page: 3, actions: [
        async function() {
            if (getCurrentPage() !== '3') await navigateToPage('3');

            // 完成图判定（短哈希12B6F）
            const isRobotCompleted = () => {
                const bg = document.querySelector('#page3panel49 .panel-background');
                return bg && bg.style.backgroundImage && bg.style.backgroundImage.includes('12B6F');
            };

            if (isRobotCompleted()) {
                console.log("  => [智能判断] 机器人已组装完成，跳过此步骤。");
                return 'SKIP';
            }

            // 机器人形态初始化特判
            let staticPanel = document.getElementById('page3panel27static');
            if (staticPanel && staticPanel.style.display !== 'none' && staticPanel.classList.contains('not-visible')) {
                console.log("  => [智能初始化]当前不是机器人形态，切换形态...");
                await simulateClick({page: 3, panel: 27, x: 26, y: 70, wait: 1500, skipNav: true});
            }

            // 12个部件的标准配置表（包含装配目标坐标与缺失拾取坐标）
            const robotParts = [
                { id: 'robotpart638', name: '耳朵', target: { x: 36, y: 32 }, fetch: { panel: 20, x: 75, y: 53 } },
                { id: 'robotpart182', name: '肚子', target: { x: 48, y: 57 }, fetch: { panel: 45, x: 53, y: 84 } },
                { id: 'robotpart728', name: '眼睛', target: { x: 55, y: 31 }, fetch: { panel: 44, x: 39, y: 31 } },
                { id: 'robotpart823', name: '内脏', target: { x: 51, y: 51 }, fetch: { panel: 19, x: 22, y: 46 } },
                { id: 'robotpart423', name: '脸',   target: { x: 49, y: 32 }, fetch: { panel: 32, x: 16, y: 96 } },
                { id: 'robotpart719', name: '胸',   target: { x: 48, y: 46 }, fetch: { panel: 45, x: 39, y: 44 } },
                { id: 'robotpart631', name: '左肩', target: { x: 58, y: 50 }, fetch: { panel: 18, x: 32, y: 60 } },
                { id: 'robotpart265', name: '头顶', target: { x: 49, y: 21 }, fetch: { panel: 14, x: 79, y: 65 } },
                { id: 'robotpart472', name: '脚',   target: { x: 39, y: 74 }, fetch: { panel: 14, x: 12, y: 56 } },
                { id: 'robotpart904', name: '右肩', target: { x: 37, y: 49 }, fetch: { panel: 39, x: 53, y: 38 } },
                { id: 'robotpart542', name: '双手', target: { x: 33, y: 64 }, fetch: { panel: 27, x: 50, y: 32 } },
                { id: 'robotpart346', name: '裆部', target: { x: 48, y: 60 }, fetch: { panel: 46, x: 33, y: 15 } }
            ];

            const isInstalled = (id) => document.getElementById(`${id}installed`) !== null;
            const isAvailable = (id) => document.getElementById(id) !== null;

            // 部件不存在，自动前往拾取
            for (let part of robotParts) {
                checkStop();
                if (!isInstalled(part.id) && !isAvailable(part.id)) {
                    console.log(`  => ⚠检测到部件缺失[${part.name}](${part.id})，自动前往拾取...`);
                    await simulateClick({
                        page: 3,
                        panel: part.fetch.panel,
                        x: part.fetch.x,
                        y: part.fetch.y,
                        wait: 1500,
                        skipNav: true
                    });
                }
            }

            // 拼装执行状态机（最多尝试3轮）
            const maxAttempts = 3;
            for (let attempt = 1; attempt <= maxAttempts; attempt++) {
                checkStop();
                if (isRobotCompleted()) break;
                if (attempt > 1) {
                    console.warn(`  => ⚠检测到部件拼装顺序错误，开始第${attempt}轮按顺序重拼...`);
                }

                for (let part of robotParts) {
                    checkStop();
                    if (isRobotCompleted()) break;

                    // 已经拼装成功的部件跳过拖拽
                    if (isInstalled(part.id)) {
                        console.log(`  => [跳过]部件[${part.name}]已处于安装状态。`);
                        continue;
                    }

                    let el = document.getElementById(part.id);
                    if (el && el.offsetParent !== null) {
                        console.log(`  => 正在自动装配[${part.name}]: ${part.id}`);
                        await simulateDrag({
                            page: 3,
                            id: part.id,
                            startCoord: 'auto',
                            endCoord: part.target,
                            wait: 1500,
                            skipNav: true
                        });
                    } else {
                        console.warn(`  => [警告]部件[${part.name}](${part.id})未在装配台上找到。`);
                    }
                }
                await sleep(1000);
                checkStop();
                if (isRobotCompleted()) break;
            }

            // 检查是否拼装成功
            if (isRobotCompleted()) {console.log("  => ✅机器人12个部件全部组装完成！")};
        }
    ]},

    // ========== Manual 40: 新图 (组装机器人后) ==========
    {name: "新图 (组装机器人后)", page: 3, wait: 1000, actions: [
        [48, 61, 27], [50, 43, 55], [54, 52, 38], [55, 47, 46],
        [56, 32, 32], [59, 64, 35], [60, 29, 40], [61, 68, 34],
        [62, 65, 45], [63, 68, 81], [64, 49, 39], [65, 56, 61],
        [66, 55, 8],  [67, 82, 71], [69, 49, 45], [70, 27, 35],
        [71, 4, 64],  [71, 16, 58], [71, 22, 88], [71, 53, 84],
        [71, 71, 84], [71, 72, 52], [72, 44, 49], [73, 46, 39],
        [74, 38, 33], [75, 50, 58], [76, 40, 69], [77, 38, 69],
        [78, 20, 58], [79, 28, 65], [79, 59, 22], [80, 66, 22],
        [82, 40, 53], [84, 53, 57], [87, 4, 62],  [89, 77, 88],
        [90, 77, 29], [91, 48, 20], [92, 13, 34], [94, 54, 44],
        [95, 49, 17], [97, 73, 47], [98, 53, 31], [99, 38, 30]
    ]},

    // ========== Manual 41: 记忆内存条解谜 ==========
    {name: "记忆内存条解谜", actions: [
        async function() {
            if (getCurrentPage() !== '3') await navigateToPage('3');

            // 5 位哈希优先级字典
            const priorityMap = [
                "249DD", "9F116", "0AD11", "67F2F", "98A6F", "3DD05", "637DC", "12284", 
                "7095D", "D7B5C", "C62A1", "BDC0A", "34816", "74B03", "3CF32", "D54C2", 
                "5F913", "9B2AD", "70177", "E4CF7", "B55AF", "BB12A", "4A631", "99D65", 
                "BAEED", "B5543", "1650D", "57435", "FA3F1", "937BC", "DDB8B", "54B65", 
                "531CC", "2E02C", "59BA4", "8530B", "2570C", "E8DC5", "E1E3F", "29BCA", 
                "B652E", "9B5D2", "CBD93", "F4C83", "1AE9E", "A1FC7", "1F00B", "20CEA", 
                "270AD", "F5CA0", "2863C", "67BCD", "BD734", "06037", "63703"
            ];

            // 状态哈希 (取前 5 位)
            const S_UN = "875CF"; // 未选
            const S_SEL = "79C2F"; // 选中
            const S_BRO = "EC91C"; // 损坏

            const tubePositions = [
                {x: 50, y: 29}, {x: 65, y: 35}, {x: 71, y: 50}, {x: 64, y: 64},
                {x: 50, y: 70}, {x: 35, y: 64}, {x: 29, y: 50}, {x: 35, y: 35}
            ];

            while (true) {
                checkStop();
                let candidates = [];
                for (let i = 1; i <= 8; i++) {
                    const tubeEl = document.getElementById(`page3panel101-tube-${i}`);
                    const imgEl = document.getElementById(`page3panel101-image-${i}`);
                    if (!tubeEl || !imgEl) continue;

                    const bgStr = tubeEl.style.backgroundImage;
                    const imgStr = imgEl.style.backgroundImage;
                        
                    let status = "unknown";
                    if (bgStr.includes(S_UN)) status = "unselected";
                    else if (bgStr.includes(S_SEL)) status = "selected";
                    else if (bgStr.includes(S_BRO)) status = "broken";

                    const shortHash = imgStr.split('/').pop().replace('")', '').substring(0, 5);

                    if (status === "unselected") {
                        candidates.push({ index: i, priority: priorityMap.indexOf(shortHash), pos: tubePositions[i - 1] });
                    }
                }

                if (candidates.length > 0) {
                    candidates.sort((a, b) => a.priority - b.priority);
                    const best = candidates[0];
                    console.log(`  => 正在点击优先级最高的内存条: ${best.index} (优先级: ${best.priority})`);
                        
                    await simulateClick({ page: 3, panel: 101, x: best.pos.x, y: best.pos.y, wait: 800, skipNav: true });
                    await sleep(500);
                } else {
                    console.log("  => 所有内存条处理完毕。");
                    break;
                }
            }
        }
    ]},

    // ========== Manual 42: 新图 (记忆内存条后) ==========
    {name: "新图 (记忆内存条后)", page: 3, wait: 1000, actions: [
        [100, 54, 89], [102, 46, 44], [102, 20, 82], [105, 89, 5],
        [106, 45, 19], [107, 57, 24], [108, 59, 46], [109, 60, 45],
        [110, 68, 41], [111, 67, 41], [112, 65, 42], [113, 67, 42]
    ]},

    // ========== Manual 43: 留声机邮票 (22种) ==========
    {name: "留声机邮票 (22种)", actions: [
        async function() {
            if (getCurrentPage() !== '2') await navigateToPage('2');

            // 映射字典
            const STAMP_MAPPING = {
                "134670": "scrapbookstamp4",  "176240": "scrapbookstamp14",
                "245860": "scrapbookstamp11", "246310": "scrapbookstamp8",
                "328510": "scrapbookstamp16", "357180": "scrapbookstamp2",
                "387150": "scrapbookstamp20", "415761": "scrapbookstamp6",
                "461870": "scrapbookstamp17", "487620": "scrapbookstamp12",
                "528461": "scrapbookstamp22", "534780": "scrapbookstamp9",
                "674281": "scrapbookstamp18", "578420": "scrapbookstamp3",
                "612350": "scrapbookstamp15", "623840": "scrapbookstamp1",
                "753610": "scrapbookstamp21", "768130": "scrapbookstamp10",
                "781251": "scrapbookstamp7",  "845720": "scrapbookstamp19",
                "853470": "scrapbookstamp13", "862531": "scrapbookstamp5"
            };

            const URL_MAPS = {
                antenna: {
                    '1144868EA7': 1, '0888C96DB1': 2, '947639847A': 3, '0857734121': 4,
                    '62A2815275': 5, 'DE8497A515': 6, '6BDF34A06A': 7, 'FBC87B2984': 8
                },
                face: {
                    'AC97A42A3D': 1, 'FAC5CF6C27': 2, 'AB79E39B76': 3, 'DE09FAC98A': 4,
                    'C69BA41CB1': 5, '297459E1A7': 6, '1B288F3A6C': 7, 'F76C3146EC': 8
                },
                left: {
                    'C7DE067F42': 1, '707594BDE3': 2, 'B5C7507A59': 3, 'F6343D5AA8': 4,
                    'DB980CC74F': 5, 'DAD5437556': 6, 'F9B70A6437': 7, '3B43ACAAE7': 8
                },
                right: {
                    '648B4A2DDD': 1, 'E93312BFB9': 2, '3D70F5F804': 3, '884970AAD7': 4,
                    '0F524A6847': 5, '4FE27BB981': 6, '25190AC076': 7, 'ACB0B31D90': 8
                },
                plate: {
                    '30415AF599': 1, 'A2BC179D3A': 2, '2D209D557B': 3, '03CE8FE64F': 4,
                    'B757B1C1DE': 5, 'CB0EBBEFDA': 6, '7F1F6185C2': 7, '2CD166FFC4': 8
                }
            };

            const COORDS = {
                antenna: {x: 48, y: 20}, face: {x: 48, y: 48}, 
                left: {x: 24, y: 48}, right: {x: 72, y: 48}, 
                plate: {x: 48, y: 80}, switch: {x: 21, y: 77}
            };

            const getCurrentState = () => {
                let state = {};
                for (let part of ['antenna', 'face', 'left', 'right', 'plate']) {
                    let el = document.getElementById(`page2panel1${part}`);
                    if (!el) continue;
                    let url = el.style.backgroundImage || "";
                    let hashMatch = url.match(/\/static\/([A-Z0-9]{10})/);
                    if (hashMatch) state[part] = URL_MAPS[part][hashMatch[1]];
                }
                let switchEl = document.getElementById('page2panel1switch');
                state['switch'] = (switchEl && switchEl.style.backgroundImage.includes('38414A7252')) ? 0 : 1;
                return state;
            };

            // 初始化：打开剪贴簿查账
            console.log("  => 正在检查剪贴簿，对比已解锁进度...");
            let scrapbook = document.getElementById('radioscrapbook');
            if (!scrapbook || !scrapbook.classList.contains('open')) {
                await simulateClick({page: 2, panel: 1, x: 10, y: 64, wait: 1500, skipNav: true});
            }
            
            // 获取当前已拥有的邮票
            let ownedStamps = Array.from(document.querySelectorAll('.scrapbook-stamp')).map(el => el.id);
            console.log(`  => 当前已拥有 ${ownedStamps.length}/22 张留声机相关邮票。`);
            
            // 查完账，关闭剪贴簿
            await simulateClick({page: 2, panel: 1, x: 0, y: 0, wait: 1000, skipNav: true, skipCheck: true});
            
            // 智能筛选出还需要组装的形态
            let pendingTargets = Object.keys(STAMP_MAPPING).filter(target => {
                return !ownedStamps.includes(STAMP_MAPPING[target]);
            });
            
            if (pendingTargets.length === 0) {
                console.log("  => 🎉 所有 22 种留声机形态均已解锁！本阶段智能跳过。");
                return;
            }
            
            console.log(`  => 还需要组装 ${pendingTargets.length} 种形态，开始自动执行...`);
            
            // 循环组装剩余的形态
            for (let i = 0; i < pendingTargets.length; i++) {
                checkStop();
                let target = pendingTargets[i];
                console.log(`\n  => [${i+1}/${pendingTargets.length}] 正在组装形态: ${target} (对应 ${STAMP_MAPPING[target]})`);
                
                let currState = getCurrentState();
                let tArr = target.split('').map(Number);
                let targetsObj = {
                    antenna: tArr[0], face: tArr[1], left: tArr[2], 
                    right: tArr[3], plate: tArr[4]
                };

                // 执行各个部件的最短路径点击
                for (let part of ['antenna', 'face', 'left', 'right', 'plate']) {
                    let cVal = currState[part];
                    let tVal = targetsObj[part];
                    if (cVal && tVal) {
                        let clicks = (tVal - cVal + 8) % 8;
                        if (clicks > 0) {
                            for (let c = 0; c < clicks; c++) {
                                await simulateClick({page: 2, panel: 1, x: COORDS[part].x, y: COORDS[part].y, wait: 600, skipNav: true});
                            }
                        }
                    } else {
                        console.error(`  ✗ 无法识别当前部件 ${part} 的状态，跳过此部件。`);
                    }
                }
                
                // 处理开关
                if (currState.switch !== tArr[5]) {
                    await simulateClick({page: 2, panel: 1, x: COORDS.switch.x, y: COORDS.switch.y, wait: 1000, skipNav: true});
                }
                await sleep(2000); 
            }
            console.log("  => ✅ 留声机全形态收集完毕！");
        }
    ]},

    // ========== Manual 44: 纸条 (输入数字+拉拉杆) ==========
    {name: "纸条 (输入数字+拉拉杆)", actions: [
        async function() {
            if (getCurrentPage() !== '6') await navigateToPage('6');
            
            const scanner = document.getElementById('page6panel0scanner');
            
            // 打开纸条、输入数字
            if (scanner && scanner.classList.contains('closed')) {
                await simulateClick({page: 6, panel: 0, x: 64, y: 20, wait: 800, skipNav: true});
            }
            
            const ta = document.getElementById('notepad-sheet-textarea');
            const targetNumbers = "147 145 169 138 129 186 147 126 153 160 219 130 144 121 122 100 131 172 175 160 160 171 148 169 147 158 142 141 130 121 151 140 166 177 153 157 129 160 147 155 142 170 149 148 150 158 151 147 144 152 150 150 154 142 147 151 152 143 151 148 152 151";
            if (ta && ta.value.trim() !== targetNumbers) {
                ta.value = targetNumbers;
                ta.dispatchEvent(new Event('input', { bubbles: true }));
                await sleep(500);
            }
            if (scanner && scanner.classList.contains('open')) {
                await simulateClick({page: 6, panel: 0, x: 80, y: 13, wait: 800, skipNav: true});
            }

            // 动态循环：先判断灯光状态，再决定是继续刷灯还是执行最后一次熄灭
            let round = 1;
            while (true) {
                checkStop();
                const l0 = scanner.querySelector('.light0');
                const l1 = scanner.querySelector('.light1');
                const l2 = scanner.querySelector('.light2');
                const allLit = l0 && l0.classList.contains('on') && 
                               l1 && l1.classList.contains('on') && 
                               l2 && l2.classList.contains('on');

                if (allLit) {
                    console.log("  => ✨ 检测到三盏灯已全部点亮！执行最后一次熄灭拉杆...");
                    await sleep(500);
                    await simulateDrag({ page: 6, id: 'page6panel0scanner', startCoord: 'auto', endCoord: { x: 96, y: 80 }, wait: 500, skipNav: true });
                    await simulateDrag({ page: 6, id: 'page6panel0scanner', startCoord: 'auto', endCoord: { x: 100, y: 46 }, wait: 800, skipNav: true });
                    console.log("  => ✅ 纸条与拉杆步骤执行完毕。");
                    return; // 成功完成任务，正常退出函数
                }

                console.log(`  => 第 ${round} 轮拉杆动作`);
                
                // 下拉
                await simulateDrag({ page: 6, id: 'page6panel0scanner', startCoord: 'auto', endCoord: { x: 96, y: 80 }, wait: 500, skipNav: true });

                // 上推
                await simulateDrag({ page: 6, id: 'page6panel0scanner', startCoord: 'auto', endCoord: { x: 100, y: 46 }, wait: 600, skipNav: true });

                round++;
                if (round > 10) {
                    console.warn("⚠️ 超过最大拉杆次数保护，强制退出。");
                    return;
                }
            }
        }
    ]}
];

// ==================== 调度控制器 ====================

const Controller = {
    config: window.MANUAL,
    currentStage: 0,
    isRunning: false,
    autoMode: false,

    list() {
        if (!this.config) return console.log('❌ 未找到配置');
        console.log(`\n${'━'.repeat(50)}\n📋 操作步骤列表：\n${'━'.repeat(50)}`);
        this.config.forEach((stage, idx) => {
            console.log(`${idx + 1}. ${stage.name}`);
        });
        console.log(`${'━'.repeat(50)}\n💡 输入 jumpTo(n) 空降到第 n 阶段\n`);
    },

async executeStage(index) {
        if (!this.config || index < 0 || index >= this.config.length) return false;
        
        this.isRunning = true; // 保底激活状态位
        const stage = this.config[index];
        console.log(`\n${'='.repeat(50)}\n正在执行阶段 ${index + 1}/${this.config.length}: ${stage.name}\n${'='.repeat(50)}`);

        try {
            // 如果阶段统一声明了page，且当前不在该页，先执行一次自动寻路
            if (stage.page !== undefined && getCurrentPage() !== String(stage.page)) {
                await navigateToPage(stage.page);
            }

            for (let i = 0; i < stage.actions.length; i++) {
                checkStop();
                console.log(`[步骤 ${i + 1}/${stage.actions.length}]`);
                
                const action = stage.actions[i];
                
                if (typeof action === 'function') {
                    const res = await action(this);
                    if (res === 'SKIP') {
                        // console.log(`  => [智能跳过] 阶段任务已处于完成状态，跳过剩余步骤。`);
                        break;
                    }
                } else if (Array.isArray(action)) {
                    // 点击简写：[panel, x, y, wait?]
                    await simulateClick({
                        page: stage.page,
                        panel: action[0],
                        x: action[1],
                        y: action[2],
                        wait: action[3] ?? stage.wait ?? 1000,
                        skipNav: true
                    });
                } else if (action.drag || (action.id && (action.from || action.startCoord))) {
                    // 拖拽简写：{drag: 'id', from: [x, y]|'auto', to: [x, y], wait?}
                    const targetId = action.drag || action.id;
                    const fromCoord = action.from
                        ? (action.from === 'auto' ? 'auto' : {x: action.from[0], y: action.from[1]})
                        : action.startCoord;
                    const toCoord = action.to
                        ? {x: action.to[0], y: action.to[1]}
                        : action.endCoord;
                    await simulateDrag({
                        page: action.page ?? stage.page,
                        id: targetId,
                        startCoord: fromCoord,
                        endCoord: toCoord,
                        wait: action.wait ?? stage.wait ?? 1500,
                        skipNav: true
                    });
                } else if (action.type === 'click') {
                    // 兼容老对象语法
                    await simulateClick({
                        page: action.page ?? stage.page,
                        ...action,
                        wait: action.wait ?? stage.wait ?? 1000
                    });
                } else if (action.type === 'drag') {
                    // 兼容老拖拽对象语法
                    await simulateDrag({
                        page: action.page ?? stage.page,
                        ...action,
                        wait: action.wait ?? stage.wait ?? 1500
                    });
                }
                
                checkStop();
            }
            console.log(`✓ 阶段 ${index + 1} 完成`);
            return true;
        } catch (error) {
            if (error && error.isStop) return false;
            if (error.message && error.message.includes("元素未找到")) {
                console.error(`❌ 执行中止: 未找到页面元素。\n\n💡 提示: ${error.message}。\n请确保前置解谜步骤已经做完，或者网络加载完成后再试，您可以尝试跳过(jumpTo)当前步骤。`);
            } else {
                console.error(`❌ 执行出错:`, error);
            }
            return false;
        }
    },

    async next() {
        if (this.isRunning) return console.warn('⚠️ 正在执行中，请耐心等待完成');
        if (this.currentStage >= this.config.length) return console.log('\n🎉 所有阶段已完成！');

        this.isRunning = true;
        try {
            const success = await this.executeStage(this.currentStage);
            if (success) {
                this.currentStage++;
                if (this.currentStage < this.config.length) {
                    console.log(`💡 输入 next() 继续下一阶段`);
                } else {
                    console.log('\n🎊 所有剧情解锁完毕，解谜圆满结束！');
                }
            }
        } finally {
            this.isRunning = false;
        }
    },

    async auto() {
        if (this.isRunning) return console.warn('⚠️ 正在执行中，请耐心等待完成');
        console.log(`\n🚀 启动全自动模式！共 ${this.config.length} 个阶段。\n`);
        
        this.autoMode = true;
        this.isRunning = true;

        while (this.isRunning && this.autoMode && this.currentStage < this.config.length) {
            const success = await this.executeStage(this.currentStage);
            
            // 若被stop()叫停或执行失败，立刻中断循环
            if (!this.isRunning || !this.autoMode || !success) break;

            this.currentStage++;
            if (this.currentStage < this.config.length) {
                await sleep(1000);
            }
        }

        this.isRunning = false;
        this.autoMode = false;

        if (this.currentStage >= this.config.length) {
            console.log('\n🎊 所有剧情解锁完毕，解谜圆满结束！');
        }
    },
    jumpTo(stageNumber) {
        const index = stageNumber - 1;
        if (index < 0 || index >= this.config.length) return console.error(`❌ 编号无效，请输入 1-${this.config.length}`);
        
        this.currentStage = index;
        console.log(`\n${'━'.repeat(50)}\n📍 已跳转到阶段 ${stageNumber}/${this.config.length} => [${this.config[index].name}]\n💡 输入 next() 开始执行。\n(⚠️ 脚本会在执行时自动导航到对应的页面)\n${'━'.repeat(50)}`);
    },

    stop() {
        this.isRunning = false;
        this.autoMode = false;
        console.log('🛑 已紧急停止执行');
    }
};

window.list = () => Controller.list();
window.next = () => Controller.next();
window.auto = () => Controller.auto();
window.jumpTo = (n) => Controller.jumpTo(n);
window.stop = () => Controller.stop();

console.log(`
${'━'.repeat(60)}
🎮 饥荒“吾等静候”自动化脚本 🎮
${'━'.repeat(60)}
✅ 已加载自动寻路系统
✅ 包含特判未关闭物品等智能保护逻辑
✅ 已合并共 ${window.MANUAL.length} 个解谜阶段

[命令清单]
  auto()      - 全自动通关
  next()      - 往下执行一步
  list()      - 查看所有操作步骤列表
  jumpTo(n)   - 跳转到第 n 阶段
  stop()      - 紧急暂停
${'━'.repeat(60)}
`);

})();
    }

    let logEl = null;
    let stageSel = null;
    let updateBanner = null;
    const origLog = console.log.bind(console);
    const origWarn = console.warn.bind(console);
    const origErr = console.error.bind(console);

    function setLog(msg, color = '#9be7a8') {
      if (!logEl) return;
      logEl.style.color = color;
      logEl.textContent = String(msg).replace(/\s+/g, ' ').trim().slice(0, 140);
    }

    console.log = (...args) => {
      origLog(...args);
      const txt = args.map((a) => (typeof a === 'string' ? a : '')).join(' ').trim();
      if (txt && !/^[━=]{6,}/.test(txt)) setLog(txt, '#9be7a8');
    };
    console.warn = (...args) => {
      origWarn(...args);
      const txt = args.map((a) => (typeof a === 'string' ? a : '')).join(' ').trim();
      if (txt) setLog(txt, '#ffd27d');
    };
    console.error = (...args) => {
      origErr(...args);
      const txt = args.map((a) => (typeof a === 'string' ? a : '')).join(' ').trim();
      if (txt) setLog(txt, '#ff9a9a');
    };

    function mountExsUI() {
      if (byId('exs-auto-panel')) return;
      const panel = document.createElement('div');
      panel.id = 'exs-auto-panel';
      panel.dataset.version = SCRIPT_VERSION;
      Object.assign(panel.style, {
        position: 'fixed',
        top: '12px',
        right: '12px',
        zIndex: '999999',
        width: '266px',
        background: 'rgba(20, 22, 28, 0.93)',
        color: '#f0e6d2',
        border: '1px solid #c9a66b',
        borderRadius: '8px',
        padding: '10px',
        fontFamily: 'system-ui, -apple-system, sans-serif',
        fontSize: '12px',
        boxShadow: '0 6px 24px rgba(0,0,0,0.55)',
        userSelect: 'none',
      });

      const header = document.createElement('div');
      header.style.cssText = 'display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;font-weight:700;color:#ffd27d;gap:4px;';
      header.innerHTML = `<span>📻 吾等静候 v${SCRIPT_VERSION}</span>`;

      const actions = document.createElement('div');
      actions.style.cssText = 'display:flex;gap:4px;';

      const updateBtn = document.createElement('button');
      updateBtn.textContent = '查更新';
      updateBtn.style.cssText = 'background:#2b3a4a;color:#9bd3ff;border:1px solid #486581;border-radius:4px;cursor:pointer;padding:1px 6px;font-size:11px;';
      updateBtn.onclick = () => checkGithubUpdate(updateBanner, (m) => setLog(m), true);

      const toggleBtn = document.createElement('button');
      toggleBtn.textContent = '收起';
      toggleBtn.style.cssText = 'background:#333;color:#eee;border:1px solid #666;border-radius:4px;cursor:pointer;padding:1px 6px;font-size:11px;';
      actions.append(updateBtn, toggleBtn);
      header.appendChild(actions);
      panel.appendChild(header);

      const body = document.createElement('div');
      panel.appendChild(body);

      toggleBtn.onclick = () => {
        const hidden = body.style.display === 'none';
        body.style.display = hidden ? 'block' : 'none';
        toggleBtn.textContent = hidden ? '收起' : '展开';
      };

      updateBanner = document.createElement('a');
      updateBanner.href = GITHUB_LATEST_DOWNLOAD;
      updateBanner.target = '_blank';
      updateBanner.rel = 'noopener noreferrer';
      updateBanner.style.cssText = 'display:none;margin-bottom:8px;padding:5px 7px;background:#1f4d2e;color:#d7ffe3;border:1px solid #4ca66b;border-radius:5px;text-align:center;text-decoration:none;font-weight:700;font-size:12px;';
      body.appendChild(updateBanner);

      const tip = document.createElement('div');
      tip.style.cssText = 'margin-bottom:8px;font-size:11px;color:#ffd8a8;line-height:1.4;';
      tip.textContent = '全自动 44 阶段（5000 科雷点）。运行期间请勿最小化浏览器窗口。';
      body.appendChild(tip);

      const topRow = document.createElement('div');
      topRow.style.cssText = 'display:flex;gap:6px;margin-bottom:8px;';

      const autoBtn = document.createElement('button');
      autoBtn.textContent = '一键全自动';
      autoBtn.style.cssText = 'flex:1;background:#b8732a;color:#fff;border:none;border-radius:5px;padding:6px;font-weight:700;cursor:pointer;';
      autoBtn.onclick = () => window.auto && window.auto();

      const nextBtn = document.createElement('button');
      nextBtn.textContent = '单步';
      nextBtn.style.cssText = 'background:#2f5d3a;color:#fff;border:none;border-radius:5px;padding:6px 8px;cursor:pointer;';
      nextBtn.onclick = () => window.next && window.next();

      const stopBtn = document.createElement('button');
      stopBtn.textContent = '停止';
      stopBtn.style.cssText = 'background:#7a2626;color:#fff;border:none;border-radius:5px;padding:6px 8px;cursor:pointer;';
      stopBtn.onclick = () => window.stop && window.stop();

      topRow.append(autoBtn, nextBtn, stopBtn);
      body.appendChild(topRow);

      const jumpRow = document.createElement('div');
      jumpRow.style.cssText = 'display:flex;gap:6px;margin-bottom:8px;align-items:center;';
      stageSel = document.createElement('select');
      stageSel.style.cssText = 'flex:1;min-width:0;background:#262a34;color:#eee;border:1px solid #444;border-radius:4px;padding:3px 4px;font-size:11px;';
      const stages = Array.isArray(window.MANUAL) ? window.MANUAL : [];
      stages.forEach((s, idx) => {
        const opt = document.createElement('option');
        opt.value = String(idx + 1);
        opt.textContent = `${idx + 1}. ${s.name}`;
        stageSel.appendChild(opt);
      });
      const jumpBtn = document.createElement('button');
      jumpBtn.textContent = '跳转';
      jumpBtn.style.cssText = 'background:#34495e;color:#fff;border:none;border-radius:4px;padding:4px 8px;cursor:pointer;font-size:11px;';
      jumpBtn.onclick = () => {
        const n = parseInt(stageSel.value, 10);
        if (n && window.jumpTo) {
          window.jumpTo(n);
          setLog(`已定位到第 ${n} 阶段，点「一键全自动」或「单步」开始`);
        }
      };
      jumpRow.append(stageSel, jumpBtn);
      body.appendChild(jumpRow);

      logEl = document.createElement('div');
      logEl.style.cssText = 'background:#111318;border:1px solid #333;border-radius:4px;padding:6px;margin-bottom:8px;min-height:32px;color:#9be7a8;word-break:break-all;line-height:1.4;';
      logEl.textContent = `已加载 ${stages.length} 个解谜阶段，点击「一键全自动」开始`;
      body.appendChild(logEl);

      const switchLink = document.createElement('a');
      switchLink.href = 'https://findersfeast.klei.com/';
      switchLink.target = '_blank';
      switchLink.rel = 'noopener noreferrer';
      switchLink.textContent = '🎄 返回「寻宝盛宴」圣诞解密 →';
      switchLink.style.cssText = 'display:block;margin-bottom:6px;padding:5px 7px;background:#262c3d;color:#b8d7ff;border:1px solid #485b82;border-radius:5px;text-align:center;text-decoration:none;font-size:11px;';
      body.appendChild(switchLink);

      const footer = document.createElement('div');
      footer.style.cssText = 'padding-top:6px;border-top:1px solid #333;text-align:center;font-size:10px;color:#aaa;';
      footer.innerHTML = '整合：Yucca (<a href="https://space.bilibili.com/5140315" target="_blank" rel="noopener noreferrer" style="color:#66ccff;text-decoration:none;">B站</a>) · 引擎致谢 Krayers';
      body.appendChild(footer);

      document.body.appendChild(panel);
      checkGithubUpdate(updateBanner, (m) => setLog(m), false);
    }

    const tryBoot = () => {
      if (document.head && document.body && document.body.getAttribute('page') !== null) {
        bootExsEngine();
        mountExsUI();
        return true;
      }
      return false;
    };
    if (!tryBoot()) {
      const boot = setInterval(() => {
        if (tryBoot()) clearInterval(boot);
      }, 300);
    }
  }

  if (host === 'findersfeast.klei.com') {
    initFindersFeast();
  } else if (host === 'exspectamus.dontstarvetogether.com') {
    initExspectamus();
  }
})();

