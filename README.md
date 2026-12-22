# PhotoPortfolioApp

## 概要
Openverse APIを利用した、写真検索・閲覧アプリケーションです。<br>キーワードによる写真検索を行い、検索結果から写真を選択すると、全画面で写真を閲覧できます。

## 主な機能
* 写真一覧表示
  * キーワードによる写真検索
  * 写真と作者名（Creator）の表示
  * 検索結果が0件とエラー時の場合の表示対応
* 写真の全画面表示
  * ページング

## 使用技術
* Swift
* UIKit、Storyboard
* RxSwift
* MVVM
* Swift Package Manager（SPM）
* API：Openverse API

## 開発環境
* Xcode：27.3
* iOS: 27.0以上

## API認証情報の設定
Openverse APIを利用するため、API認証情報の設定が必要です。

`PhotoViewController.swift` の `viewDidLoad()` 内にある以下のコードに、ご自身で取得した `clientID` と `clientSecret` を設定してください。<br>
YOUR_CLIENT_ID と YOUR_CLIENT_SECRET は、取得した認証情報に置き換えてください。


```swift
let api = PhotoRequest(
    clientID: "YOUR_CLIENT_ID",
    clientSecret: "YOUR_CLIENT_SECRET"
)

