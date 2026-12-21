#import "@local/tsinswreng-scriptorium:0.1.0": *
//#show: _Show

\-\-\-

name: tsinswreng-cscfg

description: Tsinswreng.CsCfg庫使用說明

\-\-\-

CsCfg基于#link("CsKeyNode.typ")[CsKeyNode],
本面的鍵示例 後面都用#link("CsKeyNode.typ")的鍵示例。

#let CsRaw(path) = {
	I[#path][
		#raw(
			read(path),
			lang: "cs",
			block: true,
		)
	]
}

#CsRaw("CsCfgCode/ICfgReader.cs")
#CsRaw("CsCfgCode/ICfgReaderExtn.cs")
#CsRaw("CsCfgCode/ICfgAccessor.cs")
#CsRaw("CsCfgCode/ICfgAccessorExtn.cs")


#H[示例][
	#H[讀寫][
		```cs
		// 鍵用 CsKeyNode 聲明（見 CsKeyNode 篇）；缺鍵時 Get 回鍵上宣告的默認值。
		str Lang = Cfg.Get(KeysAppCfg.Lang);

		// 需要知道命中哪個源、或要區分「沒有這個鍵」與「值為 null」時用 TryGet。
		if(Cfg.TryGet(KeysAppCfg.Lang, out str Value, out ICfgReader? Src)){
			// Src.Name 是 "file" 或 "gui"
		}

		// 寫入只改內存，再保存；寫入只落可寫源。
		Cfg.SetNoSave(KeysAppCfg.Lang, "en");
		await Cfg.Save(Ct);
		```
	]
]

上面只列出了最常用的功能。
更多功能自己翻源碼
