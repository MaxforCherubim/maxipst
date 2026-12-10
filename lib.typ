// maxipst —— 中文报告排版的 Typst 模板（单文件库）
//
// 项目地址：https://github.com/MaxforCherubim/maxipst
//
// 来源与形态：haxipst（https://github.com/haxibami/haxipst）的中文化改写，2026-11-29 起收成**单文件**。
// 本项目只用到它的 report 报告版式，因此只把实际依赖的部分按依赖顺序并入这里：
//   set-metadata（PDF 元数据）→ better-heading / better-indent（标题与缩进）→
//   resume（页面基础引擎）→ report（报告版式与脚注）→ three-line-table / note（组件）。
// haxipst 原包里的独立简历版式、progress-chart 阶梯图、signature-block 签署栏、pct-bar、
// latex 字标等本项目用不到，没有搬过来。
//
// 用法：
//   #import "@preview/maxipst:0.1.0": *        // 作为包使用
//   #import "../lib.typ": *                    // 或直接引用本文件
//   #show footnote.entry: report-footnote-entry   // 必须在 #show: report.with(...) 之前挂载
//   #show: report.with(
//     title: [报告标题],
//     author: [编制人],
//     date: [2026年12月11日],
//     header: [报告类别 #h(1fr) 单位],
//   )
//   正文……
//
// 关键约定（改版式前先读）：
//   - 西文 Times New Roman（covers: "latin-in-cjk"，只认领真正的拉丁字母和数字），中文
//     Noto Serif CJK SC（静态字体；可变版默认实例是 ExtraLight，不要用）；
//     引号/破折号/连接号等中西共用标点全部交给中文字体。
//   - region：决定**两端对齐时的标点挤压幅度**——"cn" 压得狠（大陆习惯），"hk" 保留更多全角留白；
//     标点的字面宽度由字体决定，region 改不了。默认 "cn"。
//   - 页底不留白：costs: (widow: 0%, orphan: 0%)——默认 100% 会为躲孤行提前换页，
//     页末出现整段空白（本模板选择接受页底孤字）。
//   - 目录自然排在标题下方、正文紧跟目录，不强制分页（需要三页分离时才传 toc-break: true）。

// ============ PDF 元数据 ============

#let set-metadata(
  pdf-title: none,
  pdf-author: (),
  pdf-keywords: (),
  pdf-date: auto,
  body,
) = {

  set document(
    title: pdf-title,
    author: pdf-author,
    keywords: pdf-keywords,
    date: pdf-date,
  )

  body
}

// ============ 标题版式（haxipst lib/better-heading）============

#let better-heading(
  font: (
    "sans-serif",
  ),
  tight: false,
  inset-y: none,
  prefix: none,
  body,
) = {

  if tight {
    inset-y = 0.5em
  } else if inset-y == none {
    inset-y = 0.75em
  }

  show heading: it => {
    block(inset: (
      y: inset-y,
    ))[
      #text(
        font: font,
        weight: "bold",
        size: 1em,
      )[
        #prefix
        #if it.numbering != none {
          counter(heading).display()
        }
        #it.body
      ]
    ]
  }

  body
}

// ============ 缩进引擎（haxipst lib/better-indent）============

#let better-indent(
  indent: true,
  length: 1em,
  spacing: 1.2em,
  font-size: 11pt,
  body,
) = {

  let block-extra-height = calc.max(
    1.2em - spacing,
    0em,
  )

  set par(first-line-indent: length) if indent

  show heading: it => {
    it
    text(size: font-size)[#v(
        0em,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show raw.where(block: true): it => {
    it
    text(size: font-size)[#v(
        0em,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show terms: it => {
    it
    text(size: font-size)[#v(
        0em,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show math.equation.where(block: true): it => {
    it
    text(size: font-size)[#v(
        0em,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show list: it => {
    it
    text(size: font-size)[#v(
        block-extra-height,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show enum: it => {
    it
    text(size: font-size)[#v(
        block-extra-height,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show figure: it => {
    it
    text(size: font-size)[#v(
        block-extra-height,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show table: it => {
    it
    text(size: font-size)[#v(
        block-extra-height,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show quote.where(block: true): it => {
    text(size: font-size)[#v(
        spacing,
        weak: true,
      )]
    it
    text(size: font-size)[#v(
        0em,
        weak: true,
      )]
    text(size: font-size)[#h(0em)]
  }

  show outline: it => {
    set par(first-line-indent: 0em)
    it
  }

  body
}

// ============ 页面基础引擎（haxipst resume）============

#let resume(
  pdf-title: none,
  pdf-author: (),
  pdf-keywords: (),
  pdf-date: auto,
  title: none,
  author: [],
  date: [],
  size: "a4",
  pagenum: true,
  header: [],
  indent: true,
  lang: "zh",
  // region 只影响两端对齐时的标点挤压幅度（cn 更狠、hk 更松），字面宽度由字体定。
  // 默认 "cn" 贴近大陆中文习惯；需要更松的全角留白时传 "hk"。
  region: "cn",
  font-serif: (
    "Linux Libertine",
    "Latin Modern Math",
    "Latin Modern Roman",
    "Noto Serif CJK JP",
    "serif",
  ),
  font-sans: (
    "Liberation Sans",
    "Noto Sans CJK JP",
  ),
  font-emoji: (
    "Twitter Color Emoji",
  ),
  font-mono: (
    "Liberation Mono",
    "Noto Sans Mono CJK JP",
    "monospace",
  ),
  font-size: 10pt,
  spacing: 1.5em,
  tight: false,
  heading-inset: none,
  body,
) = {

  // set PDF metadata
  show: set-metadata.with(
    pdf-title: if (
      pdf-title == none
    ) {
      title
    } else {
      pdf-title
    },
    pdf-author: pdf-author,
    pdf-keywords: pdf-keywords,
    pdf-date: pdf-date,
  )

  // language, font family & size
  set text(
    lang: lang,
    region: region,
    size: font-size,
    font: (
      ..font-serif,
      ..font-sans,
      ..font-emoji,
    ),
    // 页底不留白：允许页末拆行、放下孤行/寡行。默认 100% 会为躲孤行提前换页，
    // 页末出现整段空白；这里选择页底不留白（接受页末孤字）。
    costs: (widow: 0%, orphan: 0%),
  )

  set enum(indent: 1em)
  set table(inset: 0.8em)
  set list(marker: (
    [•],
    [▹],
    [»],
    [--],
  ))

  // page size
  set page(paper: size)

  // header
  set page(header: [
    #set text(8pt)
    #header
  ]) if header != []

  set page(numbering: "1") if pagenum

  // heading
  show: better-heading.with(
    font: font-sans,
    tight: tight,
    inset-y: heading-inset,
  )

  // title, date, author
  align(
    center,
    text[
      #set text(font: font-sans)
      #title
      #v(0.5em)
    ],
  )
  align(
    right,
    text[
      #date
    ],
  )
  align(
    right,
    text[
      #author
    ],
  )

  // inline code style
  show raw.where(block: false): it => {
    set text(font: font-mono)
    box(
      fill: luma(240),
      inset: (
        x: 3pt,
        y: 0pt,
      ),
      outset: (
        y: 3pt,
      ),
      radius: 2pt,
    )[#it]
  }

  // code block style
  show raw.where(block: true): it => {
    set text(font: font-mono)
    block(
      fill: luma(240),
      inset: 10pt,
      radius: 4pt,
    )[#it]
  }

  // link style
  show link: it => {
    underline(
      offset: 3pt,
      text(
        blue,
        it,
      ),
    )
  }

  // paragraph style
  set par(spacing: spacing)
  set par(leading: 1em)
  show: better-indent.with(
    indent: indent,
    length: 1em,
    spacing: spacing,
    font-size: font-size,
  )

  body
}

// ============ 报告版式（本项目的实际入口）============

// 拉丁文用 Times New Roman，中文用静态字体 Noto Serif CJK SC（可变版默认实例是 ExtraLight，不要用）。
// 西文字体加 covers: "latin-in-cjk"，只认领真正的拉丁字母和数字，
// 引号/破折号/连接号等中西共用标点全部交给中文字体。
#let report-font-serif = (
  (name: "Times New Roman", covers: "latin-in-cjk"),
  "Noto Serif CJK SC",
)

#let report-font-mono = (
  "Consolas",
  "DejaVu Sans Mono",
)

#let report-font-emoji = (
  "Segoe UI Emoji",
)

// 中文脚注：页面底部注文的序号用**正常字号**（与注文同大），只有正文里的引用标记是上标。
// 序号列取 auto：宽度正好等于圈号字形，序号与注文之间没有多余空隙；
// 正文列 1fr 提供悬挂缩进（换行与注文左缘对齐），注文段落不吃首行缩进。
// 本函数是**唯一实现**；report() 内部不要再放另一份内联版，
// 否则两套脚注版式并存（旧实现会印出字面 [XX]，不要恢复）。
// 调用方必须在 #show: report.with(...) **之前**挂载：
//   #show footnote.entry: report-footnote-entry
#let report-footnote-entry(it) = context {
  let n = counter(footnote).get().first()
  set text(size: 0.9em)
  set par(first-line-indent: 0em)
  grid(
    columns: (auto, 1fr),
    align: (left, left),
    numbering(it.note.numbering, n),
    it.note.body,
  )
}

// 报告版式：建立在 resume 的页面与标题排版之上，补齐中文报告的常用约定。
// 默认值即本模板推荐的报告版式：A4、TNR + Noto Serif CJK SC、一级标题 "1."、
// 二级标题 "1.1."、正文首行缩进 2em（含列表后的段落）、表格题注置顶、自动生成两级目录。
#let report(
  // --- 文档信息 ---
  title: none,
  author: [],
  date: [],
  pdf-title: auto,
  pdf-author: (),
  pdf-keywords: (),
  pdf-date: auto,
  header: [],
  // 页脚左侧的署名（角标）：说明谁做的、怎么找到我。URL 要能看清（打印/转发时链接点不了也能读）。
  // 默认「Typst 排版 · MaxforCherubim · github.com/MaxforCherubim」；传 none 可关。
  footer-credit: [
    由 #link("https://typst.app")[Typst] 排版生成 · 制作者 #link("https://github.com/MaxforCherubim")[MaxforCherubim]
  ],
  // 文末的落款/致谢：默认注明模板来源（haxipst 与本项目），项目自用时可覆盖或传 none。
  colophon: [
    本模板基于 #link("https://github.com/haxibami/haxipst")[haxipst] 改写，源码见 #link("https://github.com/MaxforCherubim/maxipst")[github.com/MaxforCherubim/maxipst]。
  ],
  // --- 页面 ---
  size: "a4",
  pagenum: true,
  lang: "zh",
  // region 决定两端对齐时的标点挤压幅度（cn 更狠、hk 更松），字面宽度由字体定；
  // 与 resume 的默认值一致：cn（大陆习惯，标点挤压更狠）。
  region: "cn",
  font-size: 10pt,
  font-serif: report-font-serif,
  font-sans: auto,
  font-mono: report-font-mono,
  font-emoji: report-font-emoji,
  // --- 正文版式 ---
  spacing: 1.15em,
  indent: 2em,
  // 列表项目符号的起排位置：默认与正文首行缩进对齐（中文习惯）；传 0em 则符号顶格。
  list-indent: 2em,
  // 无序列表的项目符号。默认「▪」（U+25AA 小方块）：10pt 中文下比「•」更清楚，又不抢正文。
  // 备选：▸（U+25B8 小三角，更有指向感）、•（U+2022 圆点，最保守）、◆（U+25C6 菱形，偏重）。
  list-marker: [▪],
  heading-inset: 0.35em,
  heading-numbering: "1.1.",
  title-size: 1.5em,
  table-caption-position: top,
  // 两端对齐（与论文模板一致）：行尾拉满，英文长词才会在行尾断词并加短横线
  justify: true,
  // --- 目录 ---
  toc: true,
  toc-title: "目录",
  toc-depth: 2,
  toc-indent: 1.5em,
  // 目录是否独占一页。默认 false：目录紧跟标题、正文紧跟目录连续排（本工作区约定）。
  // 需要"标题页 → 目录页 → 正文"三页分离时传 toc-break: true。
  toc-break: false,
  body,
) = {
  let sans = if font-sans == auto { font-serif } else { font-sans }
  let meta-title = if pdf-title == auto { title } else { pdf-title }
  let doc-title = if title == none {
    none
  } else {
    text(size: title-size, weight: "bold", title)
  }

  // 页脚：左侧署名（角标）+ 右侧页码。必须在 resume 之前 set，否则第一页会漏。
  // 注意：set 规则有作用域，不能塞进 if 块里（那样只影响空块），要用「set ... if」形式。
  set page(footer: context {
    set text(size: 7.5pt)
    grid(
      columns: (1fr, auto),
      align: (left, right),
      text(size: 8pt, fill: luma(115), footer-credit),
      if pagenum { text(size: 8pt, fill: black, counter(page).display()) },
    )
  }) if footer-credit != none

  resume.with(
    pdf-title: meta-title,
    pdf-author: pdf-author,
    pdf-keywords: pdf-keywords,
    pdf-date: pdf-date,
    title: doc-title,
    author: author,
    date: date,
    size: size,
    pagenum: pagenum,
    header: header,
    lang: lang,
    region: region,
    font-serif: font-serif,
    font-sans: sans,
    font-emoji: font-emoji,
    font-mono: font-mono,
    font-size: font-size,
    spacing: spacing,
    indent: false,
    heading-inset: heading-inset,
  )([
    // 拉丁词断词：中文正文里的英文长词要能跨行，断开处带短横线。
    // 两端对齐（justify: true）是前提：参差排版下 Typst 会优先把整词推到下一行，
    // 几乎不触发断词；对齐后行尾要拉满，英文长词才会按 en 断词规则拆开并补短横线。
    // 中文本身没有断词规则，CJK 仍按字断行；带短横线的英文词（state-of-the-art）
    // 恰好断在已有短横线处，不会多补一个。
    #set text(lang: "en", hyphenate: true)
    #set heading(numbering: heading-numbering)
    // 脚注用圈号（①…⑳），中文语境下比上标数字更清楚；超过 20 条会没有字形，多脚注文档改成 "1"。
    #set footnote(numbering: "①")
    // 脚注版式（序号正常字号、悬挂缩进）由调用方挂载的
    // #show footnote.entry: report-footnote-entry 提供，这里不再放内联实现。
    // 图表题注用中文：Typst 默认按 kind 生成英文 "Table" / "Figure"。
    // 中文习惯是「表 1　标题」——supplement 给「表」，分隔符换成全角空格（不用冒号）。
    #show figure.where(kind: table): set figure.caption(position: table-caption-position)
    #show figure.where(kind: table): set figure(supplement: [表])
    #show figure.where(kind: table): set figure.caption(separator: [　])
    #show figure.where(kind: image): set figure(supplement: [图])
    #show figure.where(kind: image): set figure.caption(separator: [　])
    // 列表版式：条目只做首行缩进，且"缩进算到文字"——符号悬在缩进里，正文正好落在 2em 上，
    // 折行回到左边界。
    // 做法：符号放进固定宽度的右对齐盒子里（prefix），首行缩进 = list-indent - prefix，
    // 于是文字左边缘刚好在 list-indent，和正文首行缩进对齐；符号只占左边那点空隙。
    #set par(justify: justify, first-line-indent: (amount: indent, all: false))
    #set list(indent: 0em, body-indent: 0em, spacing: 0.45em)
    #set enum(indent: 0em, body-indent: 0em, spacing: 0.45em)
    #let list-prefix(mark, mw) = box(width: mw, align(right, mark))
    #show list: it => {
      let mw = 0.80em
      let gap = 0.40em
      let lead = if list-indent > (mw + gap) { list-indent - mw - gap } else { 0em }
      set par(first-line-indent: (amount: lead, all: true), spacing: spacing)
      let mark = list-marker
      for child in it.children {
        par[#list-prefix(mark, mw)#h(gap)#child.body]
      }
    }
    #show enum: it => {
      let mw = 1.30em
      let gap = 0.40em
      let lead = if list-indent > (mw + gap) { list-indent - mw - gap } else { 0em }
      set par(first-line-indent: (amount: lead, all: true), spacing: spacing)
      for (i, child) in it.children.enumerate() {
        par[#list-prefix(numbering(it.numbering, i + 1), mw)#h(gap)#child.body]
      }
    }
    #if toc {
      if toc-break {
        pagebreak()
        outline(title: toc-title, indent: toc-indent, depth: toc-depth)
        pagebreak()
      } else {
        // 默认：目录自然排在标题下方，正文紧跟目录，不强制分页
        outline(title: toc-title, indent: toc-indent, depth: toc-depth)
      }
    }
    #body
    // 文末落款：模板来源（haxipst），由 colophon 参数控制。
    #if colophon != none {
      v(1.6em)
      block(width: 100%)[
        #set text(size: 8pt, fill: luma(110))
        #set par(first-line-indent: (amount: 0em, all: true), justify: false)
        #align(center)[#line(length: 30%, stroke: 0.3pt + luma(190))]
        #v(0.4em)
        #align(center)[#colophon]
      ]
    }
  ])
}

// ============ 组件 ============

// 三线表：仅保留顶线、表头线、底线，表头浅灰底，整表居中，列宽随内容自适应。
//
// 用法：
//   #figure(
//     three-line-table(
//       col-align: (left, right, left),
//       header: ("指标", "数值", "说明"),
//       rows: (("借款本金", "200000 元", "据当事人陈述"),),
//     ),
//     caption: [关键数字],
//   )
//
// 参数：
//   columns    列宽数组；auto 时按表头列数等分（要按内容自适应请传 (auto, auto, ...)）
//   header     表头单元格（字符串或内容）
//   rows       数据行，二维数组，按行展开（可混入 table.cell(rowspan:) 合并单元格、
//              table.hline() 分组分隔线）
//   col-align  正文各列对齐方式；auto 时由 table 决定
//   header-align 表头各列对齐方式；auto = 与 col-align 相同（可只让表头居中、正文左对齐）
//   size       表内字号，默认 9pt（宽表可传 8.5pt）
//   inset      单元格内边距
//   header-fill 表头底色
//   rule / header-rule  顶线、底线 / 表头线粗细
#let three-line-table(
  columns: auto,
  header: (),
  rows: (),
  col-align: auto,
  header-align: auto,
  size: 9pt,
  inset: (x: 4pt, y: 3.4pt),
  header-fill: luma(243),
  rule: 0.8pt,
  header-rule: 0.45pt,
) = {
  set text(size: size)
  set par(justify: false, first-line-indent: (amount: 0pt, all: true))
  let cols = if columns == auto { header.len() } else { columns }
  align(center, table(
    columns: cols,
    align: col-align,
    stroke: none,
    inset: inset,
    fill: (x, y) => if y == 0 { header-fill } else { none },
    table.hline(stroke: rule),
    table.header(..header.enumerate().map(((i, h)) => {
      let cell = text(weight: "bold")[#h]
      if header-align == auto { cell } else { table.cell(align: header-align.at(i, default: auto))[#cell] }
    })),
    table.hline(stroke: header-rule),
    ..rows.flatten(),
    table.hline(stroke: rule),
  ))
}

// 表注 / 图注：小一号字，自动加粗「注：」前缀，首行缩进沿用正文设置。
//
// 用法：#note[① 号流水……（详见附录 B）。]
#let note(
  label: "注",
  body,
) = {
  set text(size: 8.5pt)
  strong[#label：]
  [ ]
  body
}
