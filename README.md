# キレトコ 公開手順書

ログインなしで誰でも使える「キレトコ」を、無料で公開するための手順です。
必要なのは **GitHub・Supabase・Vercel** の3つの無料アカウントだけ。所要時間はだいたい1時間です。
パソコンで作業するのがおすすめです。

---

## ① GitHub にファイルを置く（コードの置き場所）

1. https://github.com にアクセスしてアカウントを作る
2. 右上の「＋」→「New repository」
3. Repository name に `kiretoko` と入れ、**Public** を選んで「Create repository」
4. 次の画面の「uploading an existing file」をクリック
5. このフォルダの中身（index.html, config.js, setup.sql, manifest.webmanifest, 画像4つ, README.md）を全部ドラッグ＆ドロップ
6. 下の「Commit changes」を押す

## ② Supabase でデータベースを作る（みんなの報告をためる場所）

1. https://supabase.com で「Start your project」→ GitHubのアカウントでログインするのが簡単
2. 「New project」→ 名前は `kiretoko`、Region は **Tokyo (Northeast Asia)**、パスワードは自動生成でOK（メモしておく）
3. 作成が終わったら、左のメニューの「SQL Editor」を開く
4. `setup.sql` の中身を **全部コピーして貼り付け**、右下の「Run」を押す
5. 「Success. No rows returned」と出ればOK

## ③ 2つの値を config.js に貼る

1. Supabase の左メニュー下の「Project Settings」→「API Keys」（または「API」）を開く
2. 次の2つをコピーする
   - **Project URL**（`https://xxxx.supabase.co` の形）
   - **Publishable key**（`sb_publishable_` で始まる）または **anon public key**（`eyJ` で始まる）
   - ⚠️ **secret / service_role と書かれたキーは絶対に使わないでください**
3. GitHub の `kiretoko` を開き、`config.js` → 鉛筆アイコン（Edit）
4. `url: ""` と `anonKey: ""` の `""` の中にそれぞれ貼り付けて「Commit changes」

## ④ Vercel で公開する

1. https://vercel.com で「Sign Up」→「Continue with GitHub」
2. 「Add New…」→「Project」→ `kiretoko` の「Import」
3. 設定は何も変えずに「Deploy」
4. 1分ほどで `https://kiretoko.vercel.app` のようなURLができます 🎉
   （名前が埋まっていると `kiretoko-xxxx.vercel.app` になります）

## ⑤ シェア用プレビューのURLを合わせる

LINEやXにURLを貼ったときに画像付きで表示されるようにする設定です。

1. GitHub で `index.html` を開いて鉛筆アイコン
2. `https://kiretoko.vercel.app` と書かれている2か所を、④でできたURLに書き換える（同じならそのままでOK）
3. 「Commit changes」→ Vercel が自動で更新してくれます

---

## 動作チェック

- 公開URLを開いて、上に黄色い「お試しモード」の表示が **出ていなければ** データベースにつながっています
- 1件報告してみて、別のスマホで開いても表示されれば成功です

## 知っておくといいこと

- **無料枠の注意**：Supabase の無料プランは、1週間だれもアクセスしないとデータベースが一時停止します。Supabaseの画面から「Restore」を押せば戻ります。人が増えて止まると困るようになったら Pro プランを検討。
- **困った投稿を消したいとき**：Supabase の「Table Editor」→ `visits` を開き、該当の行を選んで削除できます。
- **報告の制限**：同じ端末から同じトイレへの報告は1日1回まで。写真は投稿できない仕様です。
- **あとから足せるもの**：AIによる「ひとこと」チェック、不適切な言葉の自動ブロック、地図表示 など。
