// ===== DYYZDocs 多页面共用脚本 =====

const NAV_KEY = 'dyyzdocs-nav-groups';
const SIDEBAR_KEY = 'dyyzdocs-sidebar-collapsed';
const THEME_KEY = 'dyyzdocs-theme';

// ---------- 深浅色模式（默认跟随系统，支持手动切换并持久化） ----------
function getSystemTheme() {
  return window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
}

function getEffectiveTheme() {
  try {
    const saved = localStorage.getItem(THEME_KEY);
    if (saved === 'light' || saved === 'dark') return saved;
  } catch (e) { /* 忽略 */ }
  return getSystemTheme();
}

function updateThemeButton(theme) {
  const btn = document.getElementById('themeToggle');
  if (!btn) return;
  if (theme === 'dark') {
    btn.textContent = '☀ 浅色模式';
    btn.setAttribute('aria-label', '切换到浅色模式');
  } else {
    btn.textContent = '☾ 深色模式';
    btn.setAttribute('aria-label', '切换到深色模式');
  }
}

function applyTheme(theme, persist) {
  document.documentElement.setAttribute('data-theme', theme);
  updateThemeButton(theme);
  if (persist) {
    try { localStorage.setItem(THEME_KEY, theme); } catch (e) { /* 忽略 */ }
  }
}

function toggleTheme() {
  const next = getEffectiveTheme() === 'dark' ? 'light' : 'dark';
  applyTheme(next, true);
}

function initTheme() {
  try {
    const saved = localStorage.getItem(THEME_KEY);
    if (saved === 'light' || saved === 'dark') {
      applyTheme(saved, false);
    } else {
      updateThemeButton(getSystemTheme());
    }
  } catch (e) {
    updateThemeButton(getSystemTheme());
  }
  if (window.matchMedia) {
    const mq = window.matchMedia('(prefers-color-scheme: dark)');
    const onChange = () => {
      try {
        if (!localStorage.getItem(THEME_KEY)) updateThemeButton(getSystemTheme());
      } catch (e) { /* 忽略 */ }
    };
    if (mq.addEventListener) mq.addEventListener('change', onChange);
  }
}

// 当前页面文件名（空路径视为 index.html）
function getCurrentPage() {
  const seg = location.pathname.split('/').pop();
  return seg && seg.length > 0 ? seg.toLowerCase() : 'index.html';
}

// 侧边栏整体收起/展开(桌面端，状态持久化)
function toggleSidebar() {
  const collapsed = document.body.classList.toggle('nav-collapsed');
  try {
    localStorage.setItem(SIDEBAR_KEY, collapsed ? '1' : '0');
  } catch (e) { /* 忽略隐私模式等异常 */ }
}

function restoreSidebarState() {
  try {
    if (localStorage.getItem(SIDEBAR_KEY) === '1' && window.innerWidth > 768) {
      document.body.classList.add('nav-collapsed');
    }
  } catch (e) { /* 忽略 */ }
}

// 侧边栏分组展开/收起
function toggleGroup(btn) {
  const group = btn.closest('.nav-group');
  if (!group) return;
  group.classList.toggle('open');
  btn.setAttribute('aria-label', group.classList.contains('open') ? '折叠' : '展开');
  saveNavState();
}

// 移动端抽屉菜单
function openNav() {
  const nav = document.getElementById('sideNav');
  const overlay = document.getElementById('overlay');
  if (nav) nav.classList.add('open');
  if (overlay) overlay.classList.add('show');
  document.body.classList.add('nav-open');
}

function closeNav() {
  const nav = document.getElementById('sideNav');
  const overlay = document.getElementById('overlay');
  if (nav) nav.classList.remove('open');
  if (overlay) overlay.classList.remove('show');
  document.body.classList.remove('nav-open');
}

// Esc 键关闭移动端抽屉
document.addEventListener('keydown', e => {
  if (e.key === 'Escape') closeNav();
});

// 点击导航链接后收起移动端菜单
document.querySelectorAll('.nav-links a').forEach(a => {
  a.addEventListener('click', closeNav);
});

// ---------- 分组展开状态跨页面保持(默认全部展开) ----------
function saveNavState() {
  try {
    const state = Array.from(document.querySelectorAll('.nav-group'))
      .map(g => (g.classList.contains('open') ? 1 : 0));
    localStorage.setItem(NAV_KEY, JSON.stringify(state));
  } catch (e) { /* 忽略 */ }
}

function restoreNavState() {
  try {
    const raw = localStorage.getItem(NAV_KEY);
    if (!raw) return;
    const state = JSON.parse(raw);
    Array.from(document.querySelectorAll('.nav-group')).forEach((g, i) => {
      if (state[i] === 1) { g.classList.add('open'); } else { g.classList.remove('open'); }
      const toggle = g.querySelector(':scope > .nav-group-head > .nav-group-toggle');
      if (toggle) toggle.setAttribute('aria-label', g.classList.contains('open') ? '折叠' : '展开');
    });
  } catch (e) { /* 忽略解析错误 */ }
}

// ---------- 当前页面与章节自动高亮 ----------
const SUBPAGE_ALIAS = {
  'day.html': 'life.html#life-day',
  'math.html': 'courses.html#sub-shuxue',
  'english-guide.html': 'courses.html#sub-yingyu',
  'physics-guide.html': 'courses.html#sub-wuli',
  'chemistry-guide.html': 'courses.html#sub-huaxue',
  'biology-guide.html': 'courses.html#sub-shengwu',
};

function expandAncestors(el) {
  let node = el.closest('.nav-group');
  while (node) {
    node.classList.add('open');
    const toggle = node.querySelector(':scope > .nav-group-head > .nav-group-toggle');
    if (toggle) toggle.setAttribute('aria-label', '折叠');
    node = node.parentElement ? node.parentElement.closest('.nav-group') : null;
  }
}

function highlightActiveNav() {
  const page = getCurrentPage();
  const links = Array.from(document.querySelectorAll('.nav-links a'));
  if (!links.length) return;

  links.forEach(a => {
    a.classList.remove('active');
    a.removeAttribute('aria-current');
  });

  // 专题子页映射到对应侧边栏条目
  const alias = SUBPAGE_ALIAS[page];
  if (alias) {
    const target = links.find(a => a.getAttribute('href') === alias);
    if (target) {
      target.classList.add('active');
      target.setAttribute('aria-current', 'page');
      expandAncestors(target);
    }
    return;
  }

  // 主页面：优先匹配带当前 hash 的链接，否则匹配无 hash 的页面主链接
  const hash = location.hash;
  let active = null;
  if (hash) {
    active = links.find(a => a.getAttribute('href') === page + hash);
  }
  if (!active) {
    active = links.find(a => a.getAttribute('href') === page);
  }
  if (active) {
    active.classList.add('active');
    active.setAttribute('aria-current', 'page');
    expandAncestors(active);
  }
}

// 滚动时同步高亮当前可见章节
function setupScrollSpy() {
  const page = getCurrentPage();
  if (page === 'index.html' || SUBPAGE_ALIAS[page]) return;

  const anchorLinks = Array.from(document.querySelectorAll('.nav-links a'))
    .filter(a => {
      const href = a.getAttribute('href') || '';
      return href.startsWith(page + '#');
    });
  if (!anchorLinks.length) return;

  const sections = anchorLinks
    .map(a => {
      const id = a.getAttribute('href').split('#')[1];
      const el = id ? document.getElementById(id) : null;
      return el ? { link: a, el } : null;
    })
    .filter(Boolean);
  if (!sections.length) return;

  let ticking = false;
  function update() {
    ticking = false;
    const scrollPos = window.scrollY + 120;
    let current = sections[0];
    for (const item of sections) {
      const top = item.el.getBoundingClientRect().top + window.scrollY;
      if (top <= scrollPos) current = item;
    }
    if (!current) return;
    anchorLinks.forEach(a => a.classList.remove('active'));
    current.link.classList.add('active');
  }

  window.addEventListener('scroll', () => {
    if (!ticking) {
      ticking = true;
      requestAnimationFrame(update);
    }
  }, { passive: true });
}

// ---------- 站内即时搜索 ----------
const SEARCH_INDEX = [
  { title: '首页 · 学校俯瞰图', cat: '导航', url: 'index.html', kw: '主页 校徽 俯瞰图 导航 地图' },
  { title: '看前须知', cat: '看前须知', url: 'preread.html', kw: '定位 说明 反馈' },
  { title: '这份指南是给谁的', cat: '看前须知', url: 'preread.html#preread-audience', kw: '新生 在校生 信息差' },
  { title: '信息准确性', cat: '看前须知', url: 'preread.html#preread-accuracy', kw: '官方 往届 滞后' },
  { title: '使用建议', cat: '看前须知', url: 'preread.html#preread-howto', kw: '目录 反馈' },

  { title: '报到流程与材料', cat: '新生须知', url: 'essentials.html#es-report', kw: '第二体育馆 身份证 体检报告 学费 现金 微信 志愿者' },
  { title: '军训须知', cat: '新生须知', url: 'essentials.html#es-military', kw: '防晒霜 水壶 风扇 USB 晚自习 大礼堂 空调 教官' },
  { title: '三色衣（校服与年级部）', cat: '新生须知', url: 'essentials.html#es-uniform', kw: '红 黄 蓝 校服 年级部' },
  { title: '高一课程', cat: '新生须知', url: 'essentials.html#es-course', kw: '初升高 跨度 数学 英语 节奏' },
  { title: '分班规则', cat: '新生须知', url: 'essentials.html#es-class', kw: '加权 分班考 排名 综合素质评价' },
  { title: '考试与联考梯度', cat: '新生须知', url: 'essentials.html#es-exam', kw: '月考 期中 期末 周考 省外联考 六校联考 贵阳联考' },

  { title: '课程建议 · 科目概览', cat: '课程建议', url: 'courses.html#course-subjects', kw: '九大 学科' },
  { title: '语文', cat: '科目概览', url: 'courses.html#sub-yuwen', kw: '阅读 写作 语感' },
  { title: '数学', cat: '科目概览', url: 'courses.html#sub-shuxue', kw: '逻辑 运算 错题' },
  { title: '数学学习思维导图（专题）', cat: '专题页', url: 'math.html', kw: '导图 难度 星级 高一 高二 高三 书单 教辅 真题全刷 圆锥曲线 导数' },
  { title: '英语', cat: '科目概览', url: 'courses.html#sub-yingyu', kw: '词汇 听力 口语 阅读' },
  { title: '高中英语学习指南（专题）', cat: '专题页', url: 'english-guide.html', kw: '单词 音节 派生词 阅读 完形 听力 生词本' },
  { title: '物理', cat: '科目概览', url: 'courses.html#sub-wuli', kw: '力学 电磁 抽象' },
  { title: '高中物理生存指南（专题）', cat: '专题页', url: 'physics-guide.html', kw: '受力分析 矢量 动量 能量 电磁感应 难度梯队' },
  { title: '化学', cat: '科目概览', url: 'courses.html#sub-huaxue', kw: '方程式 实验 薛定谔' },
  { title: '认识化学（专题）', cat: '专题页', url: 'chemistry-guide.html', kw: '无机 有机 反应原理 物质结构 特例' },
  { title: '生物', cat: '科目概览', url: 'courses.html#sub-shengwu', kw: '教材 细节 概念' },
  { title: '认识生物（专题）', cat: '专题页', url: 'biology-guide.html', kw: '细胞 实验 系统性思维 答题模板 赋分' },
  { title: '政治', cat: '科目概览', url: 'courses.html#sub-zhengzhi', kw: '大题 框架 排除法 选择题 关键词' },
  { title: '历史', cat: '科目概览', url: 'courses.html#sub-lishi', kw: '材料 史实 小论文 唯物史观' },
  { title: '地理', cat: '科目概览', url: 'courses.html#sub-dili', kw: '自然地理 人文地理 答题模板 图表' },
  { title: '选科建议（3+1+2）', cat: '课程建议', url: 'courses.html#course-select', kw: '物化生 史政地 物理方向 历史方向 选科 组合 清北' },
  { title: '赋分制度与换算公式', cat: '课程建议', url: 'courses.html#course-score', kw: '等级赋分 五档 A B C D E 等比例 贵州招生考试院' },

  { title: '食堂与餐饮', cat: '校园生活', url: 'life.html#life-canteen', kw: '一食堂 二食堂 三食堂 教师食堂 奶茶店 超市' },
  { title: '宿舍生活与设施', cat: '校园生活', url: 'life.html#life-dorm', kw: '6人寝 上床下桌 USB 插座 吹风机 厕所 淋浴 阳台 水池 衣架 床位图' },
  { title: '违禁品清单', cat: '校园生活', url: 'life.html#life-forbidden', kw: '手机 平板 MP4 吹风机 1000W 刀具 烟酒 耳机 词典笔 没收' },
  { title: '走读概述', cat: '校园生活', url: 'life.html#life-day', kw: '申请 政教处 门禁' },
  { title: '走读专题页', cat: '专题页', url: 'day.html', kw: '杏江园 校外 离校时间 走读证 租房 租金 900 便利店 快递' },
  { title: '作息时间', cat: '校园生活', url: 'life.html#life-schedule', kw: '6:30 6:50 10:40 11:10 11:30 闭寝 亮灯 熄灯 午休 晚自习' },
  { title: '运动场地', cat: '校园生活', url: 'life.html#life-sports', kw: '第一运动场 第二运动场 一号馆 二号馆 羽毛球 乒乓球 篮球 足球 排球 体育馆' },
  { title: '社团与学生会', cat: '校园生活', url: 'life.html#life-club', kw: '志愿时长 舞蹈 书法 戏剧 新闻 辩论 哲学社' },
  { title: '广播站', cat: '校园生活', url: 'life.html#life-radio', kw: '校园广播电视台 播音员 点歌 德馨楼 主持' },
  { title: '艺术课抢课', cat: '校园生活', url: 'life.html#life-art', kw: '美育 微信 家长 陶艺 绘画 乐理 吉他 钢琴' },
  { title: '图书馆', cat: '校园生活', url: 'life.html#life-library', kw: '德馨楼 书库 借书 续借 电子阅览室 耳机 华为书屋 老书库 奶茶店' },

  { title: '文化艺术活动周', cat: '校内活动', url: 'activities.html#act-culture', kw: '艺术周 摊位 辩论赛 模拟法庭 十佳歌手 声临其境 文艺汇演 立志广场 彩排' },
  { title: '美食节', cat: '校内活动', url: 'activities.html#act-food', kw: '摆摊 小吃 甜点 套圈 猜谜 投壶' },
  { title: '远足', cat: '校内活动', url: 'activities.html#act-hike', kw: '徒步 秦汉影视城 茶博园 雨具 6月' },
  { title: '运动会', cat: '校内活动', url: 'activities.html#act-sports', kw: '校运会 田径 接力 拔河 入场式' },

  { title: '住宿如何分配？可以走读吗？', cat: '常见问题', url: 'faq.html#faq-dorm', kw: '宿舍 床位 班级 性别' },
  { title: '食堂如何收费？可以点外卖吗？', cat: '常见问题', url: 'faq.html#faq-canteen', kw: '一卡通 洗衣卡 饭卡 公众号 充值 外卖' },
  { title: '一卡通/洗衣卡丢失如何挂失补办？', cat: '常见问题', url: 'faq.html#faq-card', kw: '挂失 补办 8元 银行卡 贵州银行 女寝B3 洗澡 水钱 50 身份证 A2' },
  { title: '遇到学习或生活问题可以找谁？', cat: '常见问题', url: 'faq.html#faq-help', kw: '班主任 心理辅导室 宿管 后勤' },

  { title: '关于我们 · QQ群', cat: '关于我们', url: 'about.html#au-qqgroup', kw: '1067366234 交流群 反馈 新生群' },
  { title: '编辑人与特别感谢', cat: '关于我们', url: 'about.html#au-editor', kw: 'Mutsum1-WY sakiko-in-Rhode IssacEdlin RrroNove 周俊 樊树池' },
];

function setupSearch() {
  const navInner = document.querySelector('#sideNav .inner');
  const navTag = navInner ? navInner.querySelector('.nav-tag') : null;
  if (!navInner || !navTag || navInner.querySelector('.nav-search')) return;

  const box = document.createElement('div');
  box.className = 'nav-search';
  box.innerHTML =
    '<div class="nav-search-box">' +
      '<input type="search" id="siteSearch" placeholder="搜索指南内容…" aria-label="搜索指南内容" autocomplete="off">' +
      '<button type="button" class="nav-search-clear" id="siteSearchClear" aria-label="清空搜索">✕</button>' +
    '</div>' +
    '<div class="nav-search-results" id="siteSearchResults" role="listbox"></div>';
  navTag.insertAdjacentElement('afterend', box);

  const input = box.querySelector('#siteSearch');
  const clearBtn = box.querySelector('#siteSearchClear');
  const results = box.querySelector('#siteSearchResults');

  function renderResults(q) {
    const query = q.trim().toLowerCase();
    clearBtn.classList.toggle('show', query.length > 0);
    if (!query) {
      results.classList.remove('show');
      results.innerHTML = '';
      return;
    }
    const terms = query.split(/\s+/).filter(Boolean);
    const matches = SEARCH_INDEX.filter(item => {
      const hay = (item.title + ' ' + item.cat + ' ' + item.kw).toLowerCase();
      return terms.every(t => hay.includes(t));
    }).slice(0, 8);

    if (!matches.length) {
      results.innerHTML = '<div class="nav-search-empty">没有找到相关内容</div>';
    } else {
      results.innerHTML = matches.map(item =>
        '<a class="nav-search-item" href="' + item.url + '" role="option">' +
          item.title +
          '<span class="ns-cat">' + item.cat + '</span>' +
        '</a>'
      ).join('');
      results.querySelectorAll('a').forEach(a => {
        a.addEventListener('click', () => {
          closeNav();
          results.classList.remove('show');
        });
      });
    }
    results.classList.add('show');
  }

  input.addEventListener('input', () => renderResults(input.value));
  input.addEventListener('focus', () => { if (input.value.trim()) renderResults(input.value); });
  clearBtn.addEventListener('click', () => {
    input.value = '';
    renderResults('');
    input.focus();
  });
  document.addEventListener('click', e => {
    if (!box.contains(e.target)) results.classList.remove('show');
  });
}

// ---------- 上一页 / 下一页 & 专题页返回上级 ----------
const PAGE_ORDER = [
  { file: 'preread.html', title: '看前须知' },
  { file: 'essentials.html', title: '新生须知' },
  { file: 'courses.html', title: '课程建议' },
  { file: 'life.html', title: '校园生活' },
  { file: 'activities.html', title: '校内活动' },
  { file: 'faq.html', title: '常见问题' },
  { file: 'about.html', title: '关于我们' },
];

const SUBPAGE_PARENT = {
  'day.html': { url: 'life.html#life-day', title: '校园生活 · 走读' },
  'math.html': { url: 'courses.html#sub-shuxue', title: '课程建议 · 数学' },
  'english-guide.html': { url: 'courses.html#sub-yingyu', title: '课程建议 · 英语' },
  'physics-guide.html': { url: 'courses.html#sub-wuli', title: '课程建议 · 物理' },
  'chemistry-guide.html': { url: 'courses.html#sub-huaxue', title: '课程建议 · 化学' },
  'biology-guide.html': { url: 'courses.html#sub-shengwu', title: '课程建议 · 生物' },
};

function setupPager() {
  const main = document.querySelector('main');
  if (!main || document.querySelector('.page-pager')) return;

  const page = getCurrentPage();
  const idx = PAGE_ORDER.findIndex(p => p.file === page);
  const parent = SUBPAGE_PARENT[page];
  if (idx === -1 && !parent) return;

  const pager = document.createElement('div');
  pager.className = 'page-pager';
  pager.setAttribute('role', 'navigation');
  pager.setAttribute('aria-label', '页面导航');

  if (parent) {
    pager.innerHTML =
      '<a class="pager-link" href="' + parent.url + '">' +
        '<span class="pager-dir">← 返回上级</span>' +
        '<span class="pager-title">' + parent.title + '</span>' +
      '</a>';
  } else {
    const prev = idx > 0 ? PAGE_ORDER[idx - 1] : null;
    const next = idx < PAGE_ORDER.length - 1 ? PAGE_ORDER[idx + 1] : null;
    pager.innerHTML =
      (prev
        ? '<a class="pager-link prev" href="' + prev.file + '"><span class="pager-dir">← 上一页</span><span class="pager-title">' + prev.title + '</span></a>'
        : '<div class="pager-spacer"></div>') +
      (next
        ? '<a class="pager-link next" href="' + next.file + '"><span class="pager-dir">下一页 →</span><span class="pager-title">' + next.title + '</span></a>'
        : '<div class="pager-spacer"></div>');
  }

  main.appendChild(pager);
}

// ---------- 返回顶部按钮 ----------
function setupBackToTop() {
  if (document.getElementById('backToTop')) return;
  const btn = document.createElement('button');
  btn.id = 'backToTop';
  btn.type = 'button';
  btn.className = 'back-to-top';
  btn.setAttribute('aria-label', '返回顶部');
  btn.title = '返回顶部';
  btn.textContent = '↑';
  btn.addEventListener('click', () => {
    window.scrollTo({ top: 0, behavior: 'smooth' });
  });
  document.body.appendChild(btn);

  function toggle() {
    btn.classList.toggle('show', window.scrollY > 320);
  }
  window.addEventListener('scroll', toggle, { passive: true });
  toggle();
}

// 初始化
initTheme();
restoreSidebarState();
restoreNavState();
highlightActiveNav();
setupSearch();
setupScrollSpy();
setupPager();
setupBackToTop();
