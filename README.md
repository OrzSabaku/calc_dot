# calc_dot

簡易的な計算機

## ビルド方法

実行権限を付与

```sh
chmod +x build.sh
```

必要に応じて権限を確認
```sh
ls --long
```

スクリプトを起動．ビルドが始まります．
`bison`と`flex`が必要です．ない場合は止まります．

```sh
./build.sh
```

## 使い方

正常にビルドできたらディレクトリ内にELFができます．叩けば動きます．

```sh
./task
```

対話的に数式を打ち込むことで計算できます．

```sh
2 + 3
// => 5
```

現状大した計算はできません．


## 原典とライセンス

中井央『コンパイラ』（コロナ社、2007年）の [配布例](https://www.slis.tsukuba.ac.jp/~nakai.hisashi.gt/Compiler/)
`Compiler/3/ex1.l` と `ex1.y` を基にした改変版です。
原著作権者は Hisashi Nakai (2007) です。改変部分は Sanada Euki (2026) ほかによります。
[GPL-2.0-or-later](LICENSE) で配布します。[原典の告知](NOTICE.md)も参照してください。
