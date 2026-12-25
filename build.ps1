# ============================================================
# DYYZDocs 公共布局同步与全站静态校验脚本
# 用法: powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
#       (或使用 PowerShell 7: pwsh -NoProfile -File .\build.ps1)
# 功能:
#   1. 将统一的左侧导航栏与页脚同步到全部主/子页面（不覆盖 <main> 正文）
#   2. 校验所有内部链接与 #anchor 是否有效
#   3. 校验所有本地图片是否存在且含 alt 属性
#   4. 校验 HTML 中的 <b>/</b> 与 <strong>/</strong> 是否成对
#   5. 校验 12 个页面的 <nav id="sideNav"> 是否完全一致
# ============================================================
$ErrorActionPreference = 'Stop'
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

# 参与同步公共导航与页脚的页面（不含 404.html）
$pages = @(
  'index.html',
  'preread.html',
  'essentials.html',
  'courses.html',
  'life.html',
  'day.html',
  'activities.html',
  'faq.html',
  'about.html',
  'math.html',
  'english-guide.html',
  'physics-guide.html',
  'chemistry-guide.html',
  'biology-guide.html'
)

# ---------- 唯一权威左侧导航栏 ----------
$canonicalNav = @'
<!-- ===== 左侧导航栏 ===== -->
<nav id="sideNav">
  <div class="inner">
    <div class="nav-head">
      <a href="index.html" class="logo">DYYZ<span>Docs</span></a>
      <button class="nav-close" onclick="closeNav()" aria-label="关闭菜单">✕</button>
    </div>
    <div class="nav-tag">都匀一中 · 新生指南</div>
    <ul class="nav-links" id="navLinks">
      <li class="nav-group open">
        <div class="nav-group-head">
          <a href="preread.html">看前须知</a>
          <button class="nav-group-toggle" onclick="toggleGroup(this)" aria-label="折叠">▸</button>
        </div>
        <ul class="nav-sublinks">
          <li><a href="preread.html#preread-audience">这份指南是给谁的</a></li>
          <li><a href="preread.html#preread-accuracy">信息准确性</a></li>
          <li><a href="preread.html#preread-howto">使用建议</a></li>
        </ul>
      </li>
      <li class="nav-group open">
        <div class="nav-group-head">
          <a href="essentials.html">新生须知</a>
          <button class="nav-group-toggle" onclick="toggleGroup(this)" aria-label="折叠">▸</button>
        </div>
        <ul class="nav-sublinks">
          <li><a href="essentials.html#es-report">报到</a></li>
          <li><a href="essentials.html#es-military">军训</a></li>
          <li><a href="essentials.html#es-uniform">三色衣</a></li>
          <li><a href="essentials.html#es-course">课程</a></li>
          <li><a href="courses.html#course-select">选科</a></li>
          <li><a href="essentials.html#es-class">分班</a></li>
          <li><a href="essentials.html#es-exam">考试</a></li>
        </ul>
      </li>
      <li class="nav-group open">
        <div class="nav-group-head">
          <a href="courses.html">课程建议</a>
          <button class="nav-group-toggle" onclick="toggleGroup(this)" aria-label="折叠">▸</button>
        </div>
        <ul class="nav-sublinks">
          <li class="nav-group open">
            <div class="nav-group-head">
              <a href="courses.html#course-subjects">科目概览</a>
              <button class="nav-group-toggle" onclick="toggleGroup(this)" aria-label="折叠">▸</button>
            </div>
            <ul class="nav-sublinks">
              <li><a href="courses.html#sub-yuwen">语文</a></li>
              <li><a href="courses.html#sub-shuxue">数学</a></li>
              <li><a href="courses.html#sub-yingyu">英语</a></li>
              <li><a href="courses.html#sub-wuli">物理</a></li>
              <li><a href="courses.html#sub-huaxue">化学</a></li>
              <li><a href="courses.html#sub-shengwu">生物</a></li>
              <li><a href="courses.html#sub-zhengzhi">政治</a></li>
              <li><a href="courses.html#sub-lishi">历史</a></li>
              <li><a href="courses.html#sub-dili">地理</a></li>
            </ul>
          </li>
          <li><a href="courses.html#course-select">选科建议</a></li>
          <li><a href="courses.html#course-score">赋分制度</a></li>
        </ul>
      </li>
      <li class="nav-group open">
        <div class="nav-group-head">
          <a href="life.html">校园生活</a>
          <button class="nav-group-toggle" onclick="toggleGroup(this)" aria-label="折叠">▸</button>
        </div>
        <ul class="nav-sublinks">
          <li><a href="life.html#life-canteen">食堂与餐饮</a></li>
          <li><a href="life.html#life-dorm">宿舍生活</a></li>
          <li><a href="life.html#life-forbidden">违禁品</a></li>
          <li><a href="life.html#life-day">走读</a></li>
          <li><a href="life.html#life-schedule">作息时间</a></li>
          <li><a href="life.html#life-sports">运动场地</a></li>
          <li><a href="life.html#life-club">社团与活动</a></li>
          <li><a href="life.html#life-radio">广播站</a></li>
          <li><a href="life.html#life-art">艺术课抢课</a></li>
          <li><a href="life.html#life-library">图书馆</a></li>
        </ul>
      </li>
      <li class="nav-group open">
        <div class="nav-group-head">
          <a href="activities.html">校内活动</a>
          <button class="nav-group-toggle" onclick="toggleGroup(this)" aria-label="折叠">▸</button>
        </div>
        <ul class="nav-sublinks">
          <li><a href="activities.html#act-culture">文化艺术活动周</a></li>
          <li><a href="activities.html#act-food">美食节</a></li>
          <li><a href="activities.html#act-hike">远足</a></li>
          <li><a href="activities.html#act-sports">运动会</a></li>
        </ul>
      </li>
      <li class="nav-group open">
        <div class="nav-group-head">
          <a href="faq.html">常见问题</a>
          <button class="nav-group-toggle" onclick="toggleGroup(this)" aria-label="折叠">▸</button>
        </div>
        <ul class="nav-sublinks">
          <li><a href="faq.html#faq-dorm">住宿如何分配？</a></li>
          <li><a href="faq.html#faq-canteen">食堂如何收费？</a></li>
          <li><a href="faq.html#faq-card">一卡通/洗衣卡挂失补办</a></li>
          <li><a href="faq.html#faq-help">遇到问题找谁？</a></li>
        </ul>
      </li>
      <li class="nav-group open">
        <div class="nav-group-head">
          <a href="about.html">关于我们</a>
          <button class="nav-group-toggle" onclick="toggleGroup(this)" aria-label="折叠">▸</button>
        </div>
        <ul class="nav-sublinks">
          <li><a href="about.html#au-qqgroup">QQ群</a></li>
          <li><a href="about.html#au-editor">编辑人</a></li>
        </ul>
      </li>
    </ul>
    <div class="nav-foot">
      <button class="theme-toggle" id="themeToggle" onclick="toggleTheme()" aria-label="切换深浅色模式">☾ 深色模式</button>
      <button class="sidebar-collapse" onclick="toggleSidebar()" aria-label="收起侧边栏">« 收起侧边栏</button>
    </div>
  </div>
</nav>

<!-- 移动端:打开按钮 + 遮罩;桌面端:侧边栏收起后浮现的展开按钮 -->
<button class="hamburger" onclick="openNav()" aria-label="打开菜单">☰</button>
<button class="sidebar-open" onclick="toggleSidebar()" aria-label="展开侧边栏">»</button>
<div class="overlay" id="overlay" onclick="closeNav()"></div>
'@

# ---------- 唯一权威页脚 ----------
$canonicalFooter = @'
<footer>
  © 2026 DYYZDocs
</footer>
'@

# 统一换行符为 LF
$canonicalNav = ($canonicalNav -replace "`r`n", "`n").TrimEnd()
$canonicalFooter = ($canonicalFooter -replace "`r`n", "`n").TrimEnd()

# ---------- 1. 同步公共导航与页脚 ----------
Write-Host '=== 1. 同步公共导航栏与页脚 ==='
$navPattern = '(?s)(?:<!-- ===== 左侧导航栏 ===== -->\s*)?<nav id="sideNav">.*?</nav>\s*(?:<!--[^>]*-->\s*)?<button class="hamburger"[^>]*>.*?</button>\s*<button class="sidebar-open"[^>]*>.*?</button>\s*<div class="overlay" id="overlay"[^>]*></div>'
$footerPattern = '(?s)<footer>.*?</footer>'

$syncedCount = 0
foreach ($name in $pages) {
  $path = Join-Path $dir $name
  if (-not (Test-Path -LiteralPath $path)) {
    Write-Host "  [WARN] 缺少页面: $name"
    continue
  }
  $raw = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
  $content = $raw -replace "`r`n", "`n"
  $orig = $raw

  if ([regex]::IsMatch($content, $navPattern)) {
    $content = [regex]::Replace($content, $navPattern, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $canonicalNav }, 1)
  } else {
    Write-Host "  [WARN] $name 中未匹配到导航栏区块"
  }

  if ([regex]::IsMatch($content, $footerPattern)) {
    $content = [regex]::Replace($content, $footerPattern, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $canonicalFooter }, 1)
  } else {
    Write-Host "  [WARN] $name 中未匹配到页脚区块"
  }

  if ($content -ne $orig) {
    [System.IO.File]::WriteAllText($path, $content, $utf8NoBom)
    $syncedCount++
    Write-Host "  已同步: $name"
  } else {
    Write-Host "  无需更改: $name"
  }
}
Write-Host "共更新 $syncedCount 个页面。`n"

# ---------- 2. 全站静态校验 ----------
Write-Host '=== 2. 全站静态校验 ==='
$errors = New-Object System.Collections.Generic.List[string]
$allHtml = Get-ChildItem -LiteralPath $dir -File -Filter '*.html'
$idMap = @{}
$contentMap = @{}

foreach ($f in $allHtml) {
  $c = ([System.IO.File]::ReadAllText($f.FullName, [System.Text.Encoding]::UTF8)) -replace "`r`n", "`n"
  $contentMap[$f.Name] = $c
  $idMap[$f.Name] = @([regex]::Matches($c, 'id="([^"]+)"') | ForEach-Object { $_.Groups[1].Value })
}

# 2.1 校验内部链接与锚点
$brokenLinks = 0
foreach ($f in $allHtml) {
  $c = $contentMap[$f.Name]
  $hrefs = [regex]::Matches($c, 'href="([^"]+)"') | ForEach-Object { $_.Groups[1].Value }
  foreach ($h in $hrefs) {
    if ($h -match '^(https?:|mailto:|tel:|javascript:)' -or $h -match '\.(css|ico)$') { continue }
    $parts = $h.Split('#', 2)
    $targetFile = if ($parts[0] -eq '') { $f.Name } else { $parts[0] }
    $anchor = if ($parts.Length -gt 1 -and $parts[1] -ne '') { $parts[1] } else { $null }
    $targetPath = Join-Path $dir $targetFile
    if (-not (Test-Path -LiteralPath $targetPath)) {
      $errors.Add("[$($f.Name)] 失效链接: $h")
      $brokenLinks++
    } elseif ($anchor -and $idMap.ContainsKey($targetFile) -and ($idMap[$targetFile] -notcontains $anchor)) {
      $errors.Add("[$($f.Name)] 失效锚点: $h")
      $brokenLinks++
    }
  }
}

# 2.2 校验本地图片存在性与 alt 属性
$missingImgs = 0
$missingAlt = 0
foreach ($f in $allHtml) {
  $c = $contentMap[$f.Name]
  $imgTags = [regex]::Matches($c, '<img\b[^>]*>')
  foreach ($m in $imgTags) {
    $tag = $m.Value
    if ($tag -notmatch '\balt=') {
      $errors.Add("[$($f.Name)] <img> 缺少 alt: $tag")
      $missingAlt++
    }
    if ($tag -match '\bsrc="([^"]+)"') {
      $src = $Matches[1]
      if ($src -notmatch '^(https?:|data:)') {
        $imgPath = Join-Path $dir ($src -replace '/', '\')
        if (-not (Test-Path -LiteralPath $imgPath)) {
          $errors.Add("[$($f.Name)] 缺失本地图片: $src")
          $missingImgs++
        }
      }
    }
  }
}

# 2.3 校验 <b>/</b> 与 <strong>/</strong> 是否成对
$unmatchedTags = 0
foreach ($f in $allHtml) {
  $c = $contentMap[$f.Name]
  foreach ($t in @('b', 'strong')) {
    $openCount = ([regex]::Matches($c, "<$t(?:\s[^>]*)?>")).Count
    $closeCount = ([regex]::Matches($c, "</$t>")).Count
    if ($openCount -ne $closeCount) {
      $errors.Add("[$($f.Name)] <$t> 标签不匹配 (开: $openCount, 闭: $closeCount)")
      $unmatchedTags++
    }
  }
}

# 2.4 校验 12 个页面导航栏完全一致
$navDiffs = 0
$refNav = [regex]::Match($contentMap['index.html'], '(?s)<nav id="sideNav">.*?</nav>').Value
foreach ($name in $pages) {
  if (-not $contentMap.ContainsKey($name)) {
    $errors.Add("[$name] 页面文件不存在")
    $navDiffs++
    continue
  }
  $thisNav = [regex]::Match($contentMap[$name], '(?s)<nav id="sideNav">.*?</nav>').Value
  if ($thisNav -ne $refNav) {
    $errors.Add("[$name] <nav id=`"sideNav`"> 与 index.html 不一致")
    $navDiffs++
  }
}

Write-Host "  断链/失效锚点: $brokenLinks"
Write-Host "  缺失本地图片:   $missingImgs"
Write-Host "  缺少 alt 属性:  $missingAlt"
Write-Host "  未闭合 b/strong: $unmatchedTags"
Write-Host "  导航栏不一致:   $navDiffs"

if ($errors.Count -gt 0) {
  Write-Host "`n发现 $($errors.Count) 个问题:" -ForegroundColor Red
  foreach ($e in $errors) { Write-Host "  - $e" -ForegroundColor Red }
  exit 1
}

Write-Host "`n全部校验通过！" -ForegroundColor Green
exit 0
