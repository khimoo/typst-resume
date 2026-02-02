#let system-font-size = 9.93pt
#let title-font-size = 14pt

// フォント設定（環境に合わせて変更してください）
#let font-serif = ("Noto Serif", "Noto Serif CJK JP", "MS Mincho")
#let font-sans = ("Noto Sans", "Noto Sans CJK JP", "MS Gothic")

#set text(font: font-serif, size: system-font-size)
#set page(paper: "a4", margin: (x: 1.5cm, y: 1.5cm))

// YAMLデータの読み込み
#let data = yaml("skill_data.yaml")

// === ユーティリティ関数 ===

// セクションヘッダー（菱形記号付き）
#let section-header(title) = {
  pad(y: 5pt, block(
    text(weight: "bold", [◆ #title ◆])
  ))
}

// テーブルの共通スタイル
#let table-stroke = 1pt
#let dotted-stroke = (thickness: 1pt, dash: "dotted")

// === コンポーネント ===

// 1. タイトルと氏名欄
#let header-section(profile) = {
  align(center, text(size: 16pt, weight: "bold", [ITスキルシート]))
  align(center, block(width: 60%, {
    table(
      columns: (1fr, 3fr),
      stroke: 1pt,
      align: horizon,
      rows: (2em, 3.5em),
      table.cell(align: center)[フリガナ],
      table.cell(inset: 1em, align: left)[#profile.furigana],
      table.cell(align: center, text(size: 14pt, weight: "bold")[氏名]),
      table.cell(inset: 1em, align: left, text(size: 14pt)[#profile.name])
    )
  }))
}

#let language-grid(languages) = {
  let cols = 4 // 4ペア（8列）構成
  // データの正規化（足りない分を空データで埋める）
  let total-cells = 16 // 16枠分確保
  let padded-langs = languages + range(total-cells - languages.len()).map(_ => (name: "", level: ""))

  section-header("プログラミング言語のレベル")

  table(
    // (1fr, 1fr) を4回繰り返して8列にする（記述を短縮できます）
    columns: (1fr, 1fr) * cols,

    // 行の高さなどを整えたい場合はここで指定
    align: horizon,
    inset: 6pt,

    // strokeって実は関数なんです(いつもは定数関数)
    stroke: (x, y) => {
      // 基本となる枠線の太さ（上下）
      let s = (top: 1pt, bottom: 1pt)

      if x == 0 {
        s.insert("left", 1pt)
      }

      if calc.even(x) {
        s.insert("right", 0.4pt)
      } else {
        s.insert("right", 1pt)
      }

      s
    },

    ..padded-langs.map(item => (
      table.cell(align: center)[#item.name],
      table.cell(align: left)[#text(size: 0.9em, item.level)]
    )).flatten()
  )
}

#let usage-table(usages) = {
  section-header("どのような用途にプログラミング言語を使っているか")

  let dotted = (thickness: 1pt, dash: "dotted")

  table(
    columns: (2.5cm, 1fr),
    rows: (auto, ..range(usages.len()).map(_ => 2.2em)),
    align: horizon,
    stroke: (x, y) => {
      let strokes = (:)

      // --- 垂直方向の線（縦線） ---
      if x == 0 {
        strokes.insert("left", 1pt)   // 左端（外枠）

        // ★変更点：ヘッダー行(y=0)とそれ以外で太さを変える
        if y == 0 {
          strokes.insert("right", 1pt)   // ヘッダーの区切り線（太く）
        } else {
          strokes.insert("right", 0.4pt) // データ行の区切り線（細く）
        }

      } else {
        strokes.insert("right", 1pt)  // 右端（外枠）
      }

      // --- 水平方向の線（横線） ---
      if y == 0 {
        strokes.insert("top", 1pt)
        strokes.insert("bottom", 1pt)
      } else if y == usages.len() {
        strokes.insert("bottom", 1pt)
      } else {
        strokes.insert("bottom", dotted)
      }

      strokes
    },
    // ヘッダー
    table.cell(align: center)[言語],
    table.cell(align: center)[具体的内容],
    // データ行
    ..usages.map(item => (
      table.cell(align: center)[#item.name],
      table.cell(inset: (x: 10pt))[#item.description]
    )).flatten()
  )
}
#let other-skills-table(usages) = {
  section-header("その他アピールできるITスキル（サーバ構築・管理経験、OS、データベース、統計解析など）")

  let dotted = (thickness: 1pt, dash: "dotted")

  table(
    columns: (2.5cm, 2.1cm, 1fr),
    rows: (auto, ..range(usages.len()).map(_ => 2.2em)),
    align: horizon,
    stroke: (x, y) => {
      let strokes = (:)

      if x == 0 {
        strokes.insert("left", 1pt)
      } else {
        strokes.insert("left", 0.4pt)
        strokes.insert("right", 1pt)
      }

      // --- 水平方向の線（横線） ---
      if y == 0 {
        strokes.insert("top", 1pt)    // 一番上（実線）
        strokes.insert("bottom", 1pt) // ヘッダーの下（実線）
      } else if y == usages.len() {
        strokes.insert("bottom", 1pt) // 一番下（実線）
      } else {
        strokes.insert("bottom", dotted) // データ行の間（点線）
      }

      strokes
    },
    // ヘッダー
    table.cell(stroke: 1pt, align: center)[ITスキル],
    table.cell(stroke: 1pt, align: center)[レベル],
    table.cell(stroke: 1pt, align: center)[具体的内容],
    // データ行
    ..usages.map(item => (
      table.cell(align: center)[#item.name],
      table.cell(inset: (x: 10pt))[#item.level],
      table.cell(inset: (x: 10pt))[#item.description]
    )).flatten()
  )
}

// 脚注（レベル定義）の共通コンポーネント
#let level-definition-box(title, definitions) = {
  v(2pt)
  block(width: 100%, stroke: 1pt, {
    table(
      columns: (1.5cm, 1fr),
      stroke: (x, y) => if x == 0 { (right: dotted-stroke, bottom: 0.5pt) } else { (bottom: 0.5pt) },
      inset: 4pt,
      // タイトル行
      table.cell(colspan: 2, stroke: (bottom: 0.5pt), fill: luma(240), align: left)[
        #text(size: 8pt)[※ #title]
      ],
      // 定義行
      ..definitions.map(d => (
        table.cell(align: center, text(size: 8pt)[#d.at(0)]),
        table.cell(align: left, text(size: 8pt)[#d.at(1)])
      )).flatten()
    )
  })
}

// === メイン処理 ===

#header-section(data.profile)


// プログラミング言語セクション
#language-grid(data.languages)


// 用途セクション
#usage-table(data.language_usage)

// プログラミング言語のレベル指標
#level-definition-box("プログラミング言語のレベル指標", (
  ("レベル5", "マスターレベル。拡張ライブラリを記述できるだけでなく、言語の内部仕様、処理系の実装等についても明るい。"),
  ("レベル4", "問題なく言語を使えるだけでなく、その言語のライブラリを作ったり、フレームワークを作ることもできるレベル。"),
  ("レベル3", "言語文法・開発環境について理解しており、必要に応じてリファレンスを見ながらプログラムを開発できるレベル。"),
  ("レベル2", "言語文法・開発環境のリファレンスを常に見ながらであればプログラムを開発できるレベル。"),
  ("レベル1", "授業などで触れたことがある程度。実用的なプログラムの開発経験はない。"),
))


// その他スキルセクション
#other-skills-table(data.other_skills)

// その他スキルのレベル指標
#level-definition-box("その他アピールできるITスキルのレベル指標", (
  ("レベル5", "他者に指導ができるほど、詳細な仕様についても熟知している。"),
  ("レベル4", "自分の得意武器として日常的に問題なく活用している。"),
  ("レベル3", "必要に応じてリファレンスを確認しながら、一通り自力で使える。"),
  ("レベル2", "基本的な使い方は理解しており、常にリファレンスを見ながらであれば指定された操作が可能。"),
  ("レベル1", "大学の講義や実習あるいは趣味で触れたことがある程度。"),
))
