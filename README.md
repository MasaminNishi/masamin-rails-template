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

