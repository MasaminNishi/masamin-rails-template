# Masamin Rails Template
このリポジトリは、Ruby on Rails の環境構築を手早くおこなうためのテンプレートリポジトリです。

## 技術スタック
### Nix
プロジェクトの依存関係を管理するために Nix を使用します。
Flakesを使用するため、[Determinate Nix](https://docs.determinate.systems/determinate-nix/)によるセットアップを推奨します。

```sh
curl -fsSL https://install.determinate.systems/nix | sh -s -- install
```

#### Nixの管理範囲について
Ruby本体や、Rubyや各種Gemを動かす上で必要なOSのライブラリについては、Nixでバージョン管理します。
ただし、GemについてはRailsで標準的なBundlerで管理します。(BundlerがGemをインストールする先はNix管理)

Github CLIなど、プロジェクトで推奨するツールについてもメンバーで齟齬がないように、Nixで管理します。
(nix developコマンドで開発環境に入れば、プロジェクト推奨のCUIツール一式が使える状況を目指す)

### Claude Code
Claude Codeによるコード生成を支援を前提としたテンプレートです。
- 最新のRuby, Railsのバージョンでrails newを行なうなど、テンプレート側でバージョンを固定化せず、Claude Codeにより動的にrails newを行う skill
- Gemを追加した際に依存関係が不足している場合に、自動でnixを更新する skill
- TDDに従って機能を追加するSkill

## Quick Start

### 1. 前提条件のインストール

- [Determinate Nix](https://docs.determinate.systems/determinate-nix/) をインストール:
  ```sh
  curl -fsSL https://install.determinate.systems/nix | sh -s -- install
  ```
- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) をインストール

### 2. テンプレートからリポジトリを作成

GitHub上で「Use this template」からリポジトリを作成し、クローンする。

### 3. Railsプロジェクトの初期化

クローンしたディレクトリでClaude Codeを起動し、以下のコマンドを実行する:

```
/project-init
```

このSkillが以下を自動で行う:
- `rails new .` による Railsプロジェクトの生成（Tailwind CSS付き）
- テストフレームワークを RSpec + FactoryBot + Faker に変更
- `.gitignore` のマージ
- `CLAUDE.md` の更新
- Skill自身の削除（初期化専用のため）

### 4. 開発を始める

```sh
nix develop      # ローカルの環境変数やCUIツールを引き継いだ開発シェル（普段使いに便利）
nix develop -i   # ホスト環境を引き継がないクリーンな開発シェル（flake.nix の依存のみで動作するため、環境差異が起きにくい）
```

普段の開発では `nix develop` を使い、Claude Code のSkillやCI等では `nix develop -i` を使う想定です。

## Claude Code Skills

このテンプレートには、Claude Code上で使える以下のSkillが用意されています。

| コマンド | 説明 |
|----------|------|
| `/project-init` | テンプレートからRailsプロジェクトを初期化する（初回のみ） |
| `/commit` | 規約に沿った日本語コミットメッセージでコミットする |
| `/fix-deps` | コマンド実行時の依存不足エラーを検出し、`flake.nix` を自動修正する |


