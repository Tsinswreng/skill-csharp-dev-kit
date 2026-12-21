#import "@local/tsinswreng-scriptorium:0.1.0": *
//#show: _Show

\-\-\-

name: tsinswreng-cscfg

description: Tsinswreng.CsCfg庫使用說明

\-\-\-

#H[先看示例][
	#H[裝配][
```cs
using Tsinswreng.CsCfg;
using Tsinswreng.CsCfg.Jsonr;

// 出廠配置（只讀）與日常配置（可寫）；路徑、檔名由應用決定，庫不管。
var Ro = new JsonrFileCfgReader(RoPath, "file");
var Rw = new JsonrFileCfgAccessor(RwPath, "gui");

// 多源門面：前面的源優先，寫入只落最後的可寫源。
var Cfg = new LayeredCfgAccessor{ Name = "app" };
Cfg.SetRoRw([Ro], Rw);
```
	]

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

#H[介紹][
	#I[`Tsinswreng.CsCfg` 核心只做配置訪問，不認識檔案與格式。
		`ICfgReader` 是只讀源：按路徑取值、可重讀；
		`ICfgAccessor` 在它的基礎上增加寫、刪、保存；
		`ILayeredCfgAccessor` 是多源門面，實現是 `LayeredCfgAccessor`。]
	#I[檔案源與格式在另外的包：
		`Tsinswreng.CsCfg.Json` 提供 JSON／JSONC 的 `JsonFileCfgReader`／`JsonFileCfgAccessor`；
		`Tsinswreng.CsCfg.Jsonr` 提供 jsonr 的 `JsonrFileCfgReader`／`JsonrFileCfgAccessor`。]
]

#H[注意事項][
	#I[同一個鍵在多個源都有時，排前面的贏；值為 `null` 也算命中，會遮蔽下層。]
	#I[源的 `Name` 是穩定的技術標識（如 `file`、`gui`），同組內必須唯一；
		`TryGet` 吐出的 `Src.Name` 就是它。]
	#I[`SetRoRw([只讀源...], 可寫源)`：只讀源依序在前，可寫源在最後；
		可寫源不能再出現在只讀清單裏。
		門面沒有可寫源時 `Save` 什麼都不做，`TrySetNoSave`／`RmPathNoSave` 回 `false`。]
	#I[檔案源在建構時先讀一次；
		檔案不存在視為空源（不是錯誤），存在但讀不了或解析不了才拋異常。]
	#I[值模型只認標量（`str`、整數族、浮點、`bool`）、`null`、`IList<obj?>`、`IDictionary<str, obj?>`；不含 `enum`。
		`Get<T>`／`TryGet<T>` 會直接接受型別相符的值，其餘按標量做 invariant 字符串轉換；
		`TryGet<T>` 回 `false` 不區分「沒有這個鍵」與「轉不成 T」；
		列表或物件型鍵（如 `KeyNode<IList<str>>`）要用無泛型鍵的
		`TryGet(IKeyNode, out obj?, out ICfgReader?)` 取裸值再自行轉換。]
	#I[外部改了檔案後用 `Reload()`／`await Reload(Ct)` 重讀；失敗時保留舊值。]
	#I[變更通知在 `ICfgEvents`；
		值是 `AfterSetByPath`／`AfterRmPath`／`AfterReload`，
		`AfterSave` 只表示寫檔完成，不代表值變了。]
]
