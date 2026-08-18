# ============================================================
# DYYZDocs 站点生成脚本
# 将单页站点拆分为多页面站点,并生成主文件跳转导航
# 运行: pwsh -NoProfile -ExecutionPolicy Bypass -File build.ps1
# 修改内容后重新运行本脚本即可重新生成全部页面
# ============================================================
$ErrorActionPreference = 'Stop'
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path

# ---------- 公共头部 ----------
$head = @'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<meta name="description" content="__DESC__">
<title>__TITLE__</title>
<link rel="icon" href="favicon.ico" type="image/x-icon">
<link rel="stylesheet" href="style.css">
</head>
<body>
'@

# ---------- 公共左侧导航栏(所有页面共用) ----------
$nav = @'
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
          <li><a href="faq.html#faq-dorm">住宿如何分配?</a></li>
          <li><a href="faq.html#faq-canteen">食堂如何收费?</a></li>
          <li><a href="faq.html#faq-card">一卡通/水卡挂失补办</a></li>
          <li><a href="faq.html#faq-help">遇到问题找谁?</a></li>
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
      <button class="sidebar-collapse" onclick="toggleSidebar()" aria-label="收起侧边栏">« 收起侧边栏</button>
    </div>
  </div>
</nav>

<!-- 移动端:打开按钮 + 遮罩;桌面端:侧边栏收起后浮现的展开按钮 -->
<button class="hamburger" onclick="openNav()" aria-label="打开菜单">☰</button>
<button class="sidebar-open" onclick="toggleSidebar()" aria-label="展开侧边栏">»</button>
<div class="overlay" id="overlay" onclick="closeNav()"></div>
'@

# ---------- 公共页脚 ----------
$foot = @'
<footer>
  © 2026 DYYZDocs
</footer>

<script src="script.js"></script>
</body>
</html>
'@

# ---------- 工具函数 ----------
function New-Hero {
  param([string]$h1, [string]$sub)
  return '<header class="page-hero" id="top">' + "`n" +
    '  <div class="container">' + "`n" +
    '    <h1>' + $h1 + '</h1>' + "`n" +
    '    <p class="subtitle">' + $sub + '</p>' + "`n" +
    '  </div>' + "`n" +
    '</header>'
}

function New-Page {
  param([string]$name, [string]$title, [string]$desc, [string]$hero, [string]$body)
  $html = $head.Replace('__TITLE__', $title).Replace('__DESC__', $desc)
  $html = $html + $nav + $hero + '<main>' + "`n" + $body + '</main>' + $foot
  Set-Content -LiteralPath (Join-Path $dir $name) -Value $html -Encoding utf8
  Write-Host ('生成: ' + $name)
}

# ============================================================
# 1. 看前须知
# ============================================================
$prereadBody = @'
<section id="preread">
  <div class="container">
    <div class="plain-text">
      <h4 id="preread-audience">这份指南是给谁的</h4>
      <p>本指南面向都匀一中新生，同时欢迎在校生进行参考对比。</p>
      <h4 id="preread-accuracy">信息准确性</h4>
      <p>指南内容基于往届经验与公开信息整理，可能存在出入或更新滞后。涉及报到安排、选科政策、作息时间等具体事项，请以学校官方通知为准。</p>
      <h4 id="preread-howto">使用建议</h4>
      <p>建议先浏览左侧目录，快速了解指南结构;需要时再根据导航定位到具体板块。遇到与实际情况不符的地方，欢迎通过文末联系方式反馈。</p>
    </div>
  </div>
</section>
'@
New-Page -name 'preread.html' -title '看前须知 - DYYZDocs' -desc '都匀一中新生指南 · 看前须知' `
  -hero (New-Hero -h1 '看前须知' -sub '开始阅读之前，先了解这份指南的定位与注意事项。') `
  -body $prereadBody

# ============================================================
# 2. 新生须知
# ============================================================
$essentialsBody = @'
<section id="essentials">
  <div class="container">
    <div class="plain-text">
      <h4 id="es-report">报到</h4>
      <p>入学报到一般在开学前进行，请留意学校通知的具体时间、地点与流程。报道场地在第二体育馆（参考首页的学校俯瞰图），当天携带录取通知书、身份证或户口本复印件、团员档案、体检报告、家长身份证等材料，按指引完成报到、入住与领取生活用品。学费可通过现金或微信支付，报到当天会有志愿者引导入校，建议提前规划好路线和时间，避免拥堵。</p>
      <h4 id="es-military">军训</h4>
      <p>军训是入学第一课，通常持续一周左右，具体以学校安排为准。按时参加、听从指挥，建议备好防晒霜、水壶、舒适的运动鞋、创可贴、常用药等，训练中身体不适要及时向教官或老师报告。</p>
      <h4 id="es-uniform">三色衣</h4>
      <p>都匀一中的三种校服分别代表不同年级，分别为红、黄、蓝三色，每个年级都有各自的年级部，关于假期、校内活动等事件由三个年级部一起协商并作出协调。</p>
      <h4 id="es-course">课程</h4>
      <p>高一课程包括语文、数学、外语等必修科目，以及新高考下的其他科目。课程进度比初中明显加快，建议尽早适应节奏，重视课堂效率与课后预习复习。</p>
      <h4 id="es-class">分班</h4>
      <p>入学初会进行分班，通常综合参考入学成绩等因素;选科确定后可能再次重新分班。请以学校通知为准，不必过度焦虑，分班只是开始，后续的努力更重要。</p>
      <h4 id="es-exam">考试</h4>
      <p>高中阶段主要有月考、期中、期末等考试。成绩可用于检验学习效果、了解自身排名，也为选科提供参考。认真对待每一次考试，及时复盘总结。</p>
    </div>
  </div>
</section>
'@
New-Page -name 'essentials.html' -title '新生须知 - DYYZDocs' -desc '都匀一中新生指南 · 新生须知' `
  -hero (New-Hero -h1 '新生须知' -sub '入学前需要了解的证件、纪律与注意事项。') `
  -body $essentialsBody

# ============================================================
# 3. 课程建议(科目概览 · 选科建议 · 赋分制度 整合页)
# ============================================================
$coursesBody = @'
<section id="courses">
  <div class="container">

    <!-- 1. 科目概览 -->
    <h3 class="sub-title" id="course-subjects"><span class="num">01</span>科目概览 · 9 大学科</h3>
    <p class="sub-sub">九大科目的学习特点与建议，帮助你快速建立学科认知。</p>
    <div class="plain-text">
      <h4 id="sub-yuwen">语文</h4>
      <p>语言与文字的艺术，积累与表达并重。这门学科靠日积月累，很难临时突击，建议坚持阅读与写作，循序渐进地提升语感与表达能力。</p>
      <h4 id="sub-shuxue">数学</h4>
      <p>区分度最高的科目，强调逻辑思维与运算能力。学习上要重视概念理解，做好错题整理与题型归纳，循序渐进地建立知识体系。</p>
      <h4 id="sub-yingyu">英语</h4>
      <p>以词汇为基石，听说读写缺一不可。建议坚持每日阅读输入，利用碎片时间积累词汇，听力与口语也要常练不辍。</p>
      <h4 id="sub-wuli">物理</h4>
      <p>对抽象思维要求较高，重在理解物理过程与规律。公式不只是记忆，更要会推导、会应用，学习时多从模型和实际场景入手。</p>
      <h4 id="sub-huaxue">化学</h4>
      <p>知识点零碎，理解与记忆并重。方程式与实验是常考的重点，建议在理解原理的基础上反复练习，逐步建立清晰的知识网络。</p>
      <h4 id="sub-shengwu">生物</h4>
      <p>一门回归教材的学科，细节非常多。概念、图像与过程要反复翻看、及时巩固，扎实的基础是取得高分的前提。</p>
      <h4 id="sub-zhengzhi">政治</h4>
      <p>紧密联系时事热点，对术语规范与逻辑条理要求高。学习时要多关注新闻时事，学会用学科语言有条理地分析和表达观点。</p>
      <h4 id="sub-lishi">历史</h4>
      <p>重在时间线的梳理与史实的理解，强调材料分析与历史思维。建议按时间轴整理脉络，多读史料，培养"论从史出"的意识。</p>
      <h4 id="sub-dili">地理</h4>
      <p>自然与人文相结合，图表题是重点。建议强化图表判读与区域分析的训练，把零散的知识放到具体区域中去理解记忆。</p>
    </div>

    <!-- 2. 选科建议 -->
    <h3 class="sub-title" id="course-select"><span class="num">02</span>选科建议</h3>
    <p class="sub-sub">"3+1+2"中，"1"要在物理与历史之间二选一，这是最关键的一步。</p>
    <div class="plain-text">
      <h4>3+1+2 模式</h4>
      <p>贵州实行新高考"3+1+2"模式:语数外为必考，再从物理、历史中选择 1 门作为首选科目，从政治、地理、化学、生物中选择 2 门作为再选科目。建议结合兴趣、优势学科与目标专业方向综合决定。同时本校通常只设立物理+化学+任意一门赋分科目组合和史政地组合，几乎不建议选择一些奇葩组合（不排除走班上课可能）。</p>
      <h4>物理方向</h4>
      <p>面向理工、医学、农学等大多有选科要求的专业，适合逻辑思维强、理科基础好的同学。常搭配"物理+化学"这类专业覆盖率高的组合，将来填报志愿时选择面更宽。</p>
      <h4>历史方向</h4>
      <p>以人文、社科、语言类专业为主，适合记忆与文字表达有优势的同学。组合选择较为灵活，竞争分布相对均衡，同样能通往不错的专业与高校。</p>
    </div>

    <!-- 3. 赋分制度 -->
    <h3 class="sub-title" id="course-score"><span class="num">03</span>赋分制度</h3>
    <p class="sub-sub">只有再选科目(政治、地理、化学、生物)按等级赋分计入高考总分。</p>
    <div class="plain-text">
      <h4>计分方式</h4>
      <p>语文、数学、外语与首选科目(物理/历史)按卷面原始分直接计入总分；政治、地理、化学、生物 4 门再选科目实行等级赋分，每科满分 100 分、起点 30 分，依据的是全省同科考生排名而非卷面分。</p>
      <h4>五个等级</h4>
      <p>每科考生按卷面分从高到低划分为 A、B、C、D、E 五档，人数比例分别约为 15%、35%、35%、13%、2%，对应赋分区间为：A 档 100~86 分、B 档 85~71 分、C 档 70~56 分、D 档 55~41 分、E 档 40~30 分。</p>
      <p><img src="fufen-table.png" alt="各等级人数比例与赋分区间对照表" style="max-width:100%; border-radius:6px; margin:10px 0;"></p>
      <p style="text-align:center; font-size:.88rem; color:#5b6472; margin-top:-4px;">各等级人数比例与赋分区间对照表（来源：贵州省招生考试院）</p>
      <h4>换算规则</h4>
      <p>考生在其所在等级内按等比例法则换算为等级分（1 分 1 档），卷面分越高等级分越高，全省位次保持不变。赋分看的是相对排名而非卷面分，选科时建议参考同科考生整体水平，具体以贵州省招生考试院最新公布为准。</p>
      <p><img src="fufen-formula.png" alt="等级分换算公式" style="max-width:100%; border-radius:6px; margin:10px 0;"></p>
      <p style="text-align:center; font-size:.88rem; color:#5b6472; margin-top:-4px;">等级分换算公式（等比例转换法则）</p>
    </div>

  </div>
</section>
'@
New-Page -name 'courses.html' -title '课程建议 - DYYZDocs' -desc '都匀一中新生指南 · 课程建议' `
  -hero (New-Hero -h1 '课程建议' -sub '新高考下，了解科目、学会选科、看懂赋分，才能少走弯路。') `
  -body $coursesBody

# ============================================================
# 4. 校园生活
# ============================================================
$lifeBody = @'
<section id="life">
  <div class="container">
    <div class="plain-text">
      <h4 id="life-canteen">食堂与餐饮</h4>
      <p>介绍校内食堂分布、菜品种类与价格区间，以及充值、打饭的注意事项。</p>
      <h4 id="life-dorm">宿舍生活</h4>
      <p>说明宿舍几人间、床铺尺寸、基本设施与用电用水规定、熄灯时间等。</p>
      <h4 id="life-forbidden">违禁品</h4>
      <p>学校对带入校园的物品有明确规定，违反将按校规处理，报到前最好先自查。常见违禁品包括:<br>· 电子设备:手机、平板、电脑、智能手表等，通常需按规定统一保管或限定时段使用;<br>· 危险物品:管制刀具、棍棒及易燃易爆品(打火机、烟花爆竹等);<br>· 烟酒:香烟、酒精饮料及电子烟一律禁止;<br>· 违规电器:电热水壶、电热毯、电吹风等大功率或发热设备;<br>· 其他:宠物、扑克牌等赌博工具。<br>具体品类与处罚以学校最新规定和《学生手册》为准，不确定的物品可提前问班主任。</p>
      <h4 id="life-day">走读</h4>
      <p>家庭住址较近的同学可申请走读，通常需家长同意并办理相关手续，向班主任或政教处提交申请。走读生应注意上下学安全，严格遵守作息时间，不迟到不早退。住宿地址、离校时间、申请手续与租房成本等详细信息请查看<a href="day.html">走读专题页</a>。</p>
      <h4 id="life-schedule">作息时间</h4>
      <p>列出一天的作息安排:早读、上课、午休、晚自习与就寝时间节点。</p>
      <h4 id="life-sports">运动场地</h4>
      <p>介绍操场、篮球场、羽毛球场、体育馆等场地的开放时间与使用规则。</p>
      <h4 id="life-club">社团与活动</h4>
      <p>学生会、各类社团与校园活动的纳新时间和参与方式，丰富课余生活。</p>
      <h4 id="life-art">艺术课抢课</h4>
      <p>艺术课是高中美育课程的一部分，通常需要修满一定课时或学分。学校每学期会开设音乐、美术、书法、摄影、舞蹈、戏剧等多门艺术选修课，一般在开学初通过校内选课系统统一开放选课，热门课程名额有限、先到先得。抢课经验:提前确认开放时间并定好闹钟、准备多个备选课程、尽量用电脑保持网络通畅、选课前看好上课时间地点避免冲突、没抢到还有补选或下学期机会。具体以学校通知为准。</p>
      <h4 id="life-library">图书馆</h4>
      <p>图书馆开放时间、借阅规则与自习座位管理，学会用好这一资源。</p>
    </div>
  </div>
</section>
'@
New-Page -name 'life.html' -title '校园生活 - DYYZDocs' -desc '都匀一中新生指南 · 校园生活' `
  -hero (New-Hero -h1 '校园生活' -sub '吃、住、行、玩，提前了解，从容入学。') `
  -body $lifeBody

# ============================================================
# 4.5 走读专题
# ============================================================
$dayBody = @'
<section id="day">
  <div class="container">
    <div class="plain-text">
      <h4 id="day-address">住宿地址</h4>
      <p>都匀一中位于都匀市匀东新区（具体校址以学校官网与录取通知书为准）。走读生一般居住在学校周边的住宅小区或自建房出租屋，校门附近步行 10~20 分钟范围内有多个小区可选，房源信息在开学季前集中出现在租房平台与家长群中。选住址时优先考虑步行或骑行可达的距离，中午能回家休息、晚上不用赶路，走读的幸福感一半来自住得近。家庭住址本身就在附近的同学直接填写家庭住址即可。</p>
      <h4 id="day-env">校外环境</h4>
      <p>学校周边是典型的开发区环境:道路宽阔但人流相对稀疏，校门附近集中了文具店、超市与小吃店，日常需求基本能满足;大型商圈与医院则需要乘车前往市区。上下学时段校门口车辆与接送家长较多，注意避让;入夜后周边行人变少，走读生尽量结伴而行或由家长接送，不要在校外逗留。</p>
      <img src="out_school.jpg" alt="校外环境实拍" class="school-aerial">
      <h4 id="day-leave">离校时间</h4>
      <p>走读生的离校时间以学校统一规定为准，一般情况如下:中午放学后可凭走读证离校回家休息，下午上课前返校;参加晚自习的走读生在晚自习结束后（约 22:00 前后，各年级略有差异）离校;未申请参加晚自习的走读生通常在下午最后一节课结束后离校。无论哪个时段，进出校门都需要刷卡或登记，提前溜走或代刷卡都按校规处理，情节严重的可能被取消走读资格。</p>
      <h4 id="day-apply">申请手续</h4>
      <p>走读申请一般在开学初或每学期初集中办理，基本流程:<br>1. 与家长沟通并征得同意;<br>2. 到班主任处领取并填写《走读申请表》，写明住址、监护人信息与紧急联系方式;<br>3. 家长到校签字（部分年级需签订安全责任书）;<br>4. 班主任签字后交政教处（或年级部）审批;<br>5. 审批通过后办理走读证并登记门禁信息。<br>各年级材料与流程可能略有不同，建议开学前通过班级群或电话先向班主任确认，避免开学当天来回跑。</p>
      <h4 id="day-cost">租房成本</h4>
      <p>学校地处新区，周边租金相对市区友好，近年行情大致如下:合租单间约 300~500 元/月;一室一厅约 600~900 元/月;两室一厅约 1000~1500 元/月，具体受小区新旧、楼层与家具家电配置影响。多数房源押一付一或押一付三，水电网费另算。建议在 7~8 月提前看房签约，开学前一周房源紧张、价格会上浮;签合同前确认水电网是否可用、能否办理门禁与停放电动车。以上为参考区间，请以实际挂牌价为准。</p>
      <h4 id="day-tips">学长提醒</h4>
      <p>1. 安全第一:上下学路上的安全是走读的底线，骑车戴好头盔，过马路不玩手机，不走无路灯的小路;<br>2. 时间管理:走读省下的时间要用在学习与睡眠上，而不是回家刷手机，晚自习后到家不早了，洗漱完早点休息;<br>3. 天气准备:贵州多雨，书包常备折叠伞;冬季清晨出门早，注意保暖;<br>4. 别迟到:走读生同样按校规考核出勤，闹钟多设几个，路上预留富余时间;<br>5. 及时报备:让家长清楚你的作息与路线，晚归先报平安。</p>
    </div>
  </div>
</section>
'@
New-Page -name 'day.html' -title '走读 - DYYZDocs' -desc '都匀一中新生指南 · 走读专题' `
  -hero (New-Hero -h1 '走读' -sub '住宿地址、校外环境、离校时间、申请手续与租房成本，一文讲清走读那些事。') `
  -body $dayBody

# ============================================================
# 4.6 校内活动
# ============================================================
$activitiesBody = @'
<section id="activities">
  <div class="container">
    <div class="plain-text">
      <h4 id="act-culture">文化艺术活动周</h4>
      <p>文化艺术活动周是学校定期举办的校园文化盛会，通常持续一周左右，期间会集中开展文艺汇演、合唱比赛、书法绘画展、摄影展、课本剧与戏剧表演、社团成果展示等活动。三个年级部一般会提前协商时间与场地，尽量不影响正常教学秩序。</p>
      <p>想上台展示的同学可以在活动前留意班级群与社团通知，向班主任或对应社团报名参加节目初审；擅长幕后工作的同学也可以报名担任主持、场务、宣传、道具等工作，同样是很好的锻炼机会。具体时间、报名方式与节目要求以学校及年级部通知为准。</p>
      <h4 id="act-food">美食节</h4>
      <p>美食节期间，各班级或社团会在学校指定区域设摊，售卖自制小吃、饮品、甜点等，摊位收入一般用于班级或社团的活动经费。现场通常还会有套圈、猜谜、投壶等小游戏，气氛比较热闹，是放松心情的好时机。</p>
      <p>需要注意:参与摆摊要遵守学校对用电、用火与食品卫生的规定，食材与制作过程务必保证安全；购买时理性消费，留意价格；活动结束后各班负责清理本摊位卫生，把场地还原干净。美食节的具体时间、摊位申请流程与经营规则以学校通知为准。</p>
      <h4 id="act-hike">远足</h4>
      <p>学校会不定期组织年级远足活动，一般选在春秋两季天气凉爽的时段，以班级为单位徒步出行，走近自然，磨炼毅力，也顺便放松一下被课业绷紧的神经。路线与距离由学校统一规划，全程有老师带队。</p>
      <p>参加远足建议做好以下准备:<br>1. 穿舒适、合脚的运动鞋，尽量不穿新鞋;<br>2. 备足饮用水和少量干粮，不要带太多负重;<br>3. 贵州天气多变，随身带好雨具，做好防晒;<br>4. 紧跟队伍，不擅自离队、不单独行动，身体不适及时向带队老师报告。<br>具体时间、路线与注意事项以学校通知为准。</p>
      <h4 id="act-sports">运动会</h4>
      <p>运动会（校运会）是学校一年一度的体育盛会，一般安排在秋季学期，通常持续两到三天，比赛期间停课进行。项目以田径为主，包括100米、200米、400米、800米、1500米、跳高、跳远、铅球以及4×100米接力等，此外还有班级入场式、广播操比赛和各类趣味项目，是全班一起为运动员加油的热闹时刻。</p>
      <p>参赛与观赛建议:<br>1. 想参赛的同学在体育委员处报名，注意各项目的报名人数与截止时间;<br>2. 赛前充分热身，比赛量力而行，身体不适及时向老师或裁判说明;<br>3. 按时到检录处检录，听从裁判安排，迟到可能被取消资格;<br>4. 观众在指定区域观赛，不横穿跑道、不进入比赛场地，注意安全;<br>5. 班级可自备水、纸巾与常用药品，做好后勤保障。<br>具体项目设置、报名规则与赛程以学校通知为准。</p>
    </div>
  </div>
</section>
'@
New-Page -name 'activities.html' -title '校内活动 - DYYZDocs' -desc '都匀一中新生指南 · 校内活动' `
  -hero (New-Hero -h1 '校内活动' -sub '文化艺术、美食与远足，高中生活的调味剂。') `
  -body $activitiesBody

# ============================================================
# 5. 常见问题
# ============================================================
$faqBody = @'
<section id="faq">
  <div class="container">
    <div class="plain-text">
      <h4 id="faq-dorm">住宿如何分配?可以走读吗?</h4>
      <p>宿舍一般按班级/性别集中分配，入住后按床位安排即可。走读政策视学校与年级管理规定而定，有需要可向班主任或政教处咨询申请。</p>
      <h4 id="faq-canteen">食堂如何收费?可以点外卖吗?</h4>
      <p>通常使用校园卡/饭卡充值消费，价格公开透明。关于外卖与手机使用，各校规定不一，请遵守学校纪律要求，以班主任通知为准。</p>
      <h4 id="faq-card">一卡通/水卡丢失如何挂失补办?</h4>
      <p>一卡通丢失后建议尽快在「都匀一中后勤服务中心」微信公众号上挂失冻结，防止卡内余额被盗刷;随后前往学校后勤部门（或宿管）办理补办，一般需缴纳少量工本费，新卡领取时间以现场通知为准。水卡（淋浴用水）丢失补办方式类似，具体流程与费用以学校后勤部门规定为准。</p>
      <h4 id="faq-help">遇到学习或生活问题可以找谁?</h4>
      <p>学习问题先找任课老师或班主任;心理与情绪问题可联系学校心理辅导室;生活问题(宿舍、饭卡等)可找宿管或相关后勤部门。</p>
    </div>
  </div>
</section>
'@
New-Page -name 'faq.html' -title '常见问题 - DYYZDocs' -desc '都匀一中新生指南 · 常见问题' `
  -hero (New-Hero -h1 '常见问题' -sub '新生最常问的问题与解答。') `
  -body $faqBody

# ============================================================
# 6. 关于我们
# ============================================================
$aboutBody = @'
<section id="about-us">
  <div class="container">
    <div class="plain-text">
      <h4 id="au-qqgroup">QQ群</h4>
      <p>都匀一中新生交流群，群内学长学姐在线答疑，也会同步发布指南更新通知。<br>群号:<b>请填写 QQ 群号</b></p>
      <h4 id="au-editor">编辑人</h4>
      <p>本指南由热心同学整理，如有疑问或建议可私聊编辑人。</p>
      <div class="editors">
        <a class="editor" href="https://github.com/Mutsum1-WY" target="_blank" rel="noopener"><img src="https://github.com/Mutsum1-WY.png?size=96" alt="Mutsum1-WY" loading="lazy"><span>Mutsum1-WY</span></a>
        <a class="editor" href="https://github.com/sakiko-in-Rhode" target="_blank" rel="noopener"><img src="https://github.com/sakiko-in-Rhode.png?size=96" alt="sakiko-in-Rhode" loading="lazy"><span>sakiko-in-Rhode</span></a>
        <a class="editor" href="https://github.com/IssacEdlin" target="_blank" rel="noopener"><img src="https://github.com/IssacEdlin.png?size=96" alt="IssacEdlin" loading="lazy"><span>IssacEdlin</span></a>
      </div>
      <h4>特别感谢</h4>
      <p>周俊老师</p>
    </div>
  </div>
</section>
'@
New-Page -name 'about.html' -title '关于我们 - DYYZDocs' -desc '都匀一中新生指南 · 关于我们' `
  -hero (New-Hero -h1 '关于我们' -sub '加入我们的交流群，随时提问与交流。') `
  -body $aboutBody

# ============================================================
# 主文件:首页(Hero + 板块导航)
# ============================================================
$mainHero = @'
<!-- ===== Hero ===== -->
<header class="hero" id="top">
  <div class="container">
    <div class="avatar"><img src="preview.png" alt="都匀一中" style="width:100%; height:100%; border-radius:50%; object-fit:cover;"></div>
    <h1>欢迎来到都匀一中</h1>
    <p class="subtitle">DYYZDocs · 新生生活指导与课程建议</p>
    <p class="intro">为初入都匀一中的你整理的一份学习与生活指南:从报到注册到新高考选科，从食堂宿舍到社团活动，一站式解答你的大多数疑问。</p>
    <div class="hero-actions">
      <a href="preread.html" class="btn btn-primary">开始阅读指南</a>
      <a href="faq.html" class="btn btn-ghost">查看常见问题</a>
    </div>
    <img src="dyyz.png" alt="都匀一中学校俯瞰图" class="school-aerial">
    <p class="school-aerial-cap">学校俯瞰图</p>
  </div>
</header>
'@

$mainBody = @'
<!-- ===== 板块导航 ===== -->
<section id="sections">
  <div class="container">
    <h2 class="section-title">板块导航</h2>
    <p class="section-sub">指南已拆分为独立页面，点击任意卡片即可跳转阅读。</p>
    <div class="cards">
      <a class="card" href="preread.html"><h3>看前须知</h3><p>这份指南是给谁的、信息准确性、使用建议。</p></a>
      <a class="card" href="essentials.html"><h3>新生须知</h3><p>报到、军训、三色衣、课程、选科、分班、考试。</p></a>
      <a class="card" href="courses.html"><h3>课程建议</h3><p>科目概览、选科建议、赋分制度。</p></a>
      <a class="card" href="life.html"><h3>校园生活</h3><p>食堂、宿舍、违禁品、走读、作息、运动、社团、艺术课抢课、图书馆。</p></a>
      <a class="card" href="activities.html"><h3>校内活动</h3><p>文化艺术活动周、美食节、远足、运动会。</p></a>
      <a class="card" href="faq.html"><h3>常见问题</h3><p>新生最常问的问题与解答。</p></a>
      <a class="card" href="about.html"><h3>关于我们</h3><p>加入交流群，随时提问与交流。</p></a>
    </div>
  </div>
</section>
'@

$mainHtml = $head.Replace('__TITLE__', 'DYYZDocs').Replace('__DESC__', '都匀一中新生生活指南') + $nav + $mainHero + $mainBody + $foot
Set-Content -LiteralPath (Join-Path $dir 'index.html') -Value $mainHtml -Encoding utf8
Write-Host '生成: index.html'
Write-Host '全部页面生成完毕。'
