---
name: project-init
description: このテンプレートから Rails new してプロジェクトを初期化する
allowed-tools: Bash, Read, Write, Edit, Glob, Grep
---

# Rails プロジェクト初期化

このテンプレートリポジトリで `rails new .` を実行し、Nix Flakes 環境と共存する Rails プロジェクトを構築する。

## 手順

### 1. `.gitignore` の退避

`.gitignore` の内容を記憶しておく（後でマージするため）。

### 2. Rails gem のインストール

```bash
nix develop -i --command bash -c 'gem install rails --no-document'
```

### 3. `rails new .` の実行

```bash
nix develop -i --command bash -c 'rails new . --force --skip-test --css=tailwind'
```

- `--force` で既存ファイルの競合プロンプトをスキップする
- `--skip-test` で minitest の生成をスキップする（RSpec を使うため）
- `--css=tailwind` で Tailwind CSS を導入する（`tailwindcss-rails` gem、Node.js 不要）

### 4. `.gitignore` のマージ

Rails が生成した `.gitignore` に、退避しておいた内容（`.gem/` 等）を追記する。
重複行は追加しない。

### 5. テストフレームワークの変更

minitest を RSpec に置き換え、faker と FactoryBot を導入する。

1. `Gemfile` の `:development, :test` グループに以下を追加:
   - `rspec-rails`
   - `factory_bot_rails`
   - `faker`
2. `bundle install` を実行:
   ```bash
   nix develop -i --command bash -c 'bundle install'
   ```
3. RSpec を初期化:
   ```bash
   nix develop -i --command bash -c 'bin/rails generate rspec:install'
   ```
4. `spec/rails_helper.rb` に以下の設定を追加:
   - FactoryBot のメソッドを直接使えるようにする:
     ```ruby
     RSpec.configure do |config|
       config.include FactoryBot::Syntax::Methods
     end
     ```
   - `spec/support/` のオートロードを有効化（コメントアウトされている行を有効にする）:
     ```ruby
     Rails.root.glob("spec/support/**/*.rb").each { |f| require f }
     ```
5. `spec/factories/` と `spec/support/` ディレクトリを作成:
   ```bash
   mkdir -p spec/factories spec/support
   ```
6. `config/application.rb` に generator の設定を追加（`rails generate` で RSpec と FactoryBot のファイルが自動生成されるようにする）:
   ```ruby
   config.generators do |g|
     g.test_framework :rspec
     g.fixture_replacement :factory_bot, dir: "spec/factories"
   end
   ```

### 6. `CLAUDE.md` の更新

`CLAUDE.md` から「テンプレートリポジトリ」としての記述を削除し、実際の Rails プロジェクトとしての記述に書き換える。
例: 「Ruby on Rails テンプレートリポジトリ」→「Ruby on Rails プロジェクト」

### 7. Skill の自己削除

このSkillは初期化専用で再利用しないため、自分自身を削除する。

```bash
rm -rf .claude/skills/project-init
```

### 8. 完了報告

変更内容のサマリーを表示する。コミットはしない（ユーザーに委ねる）。
