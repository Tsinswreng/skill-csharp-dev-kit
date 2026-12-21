---

name: tsinswreng-cscfg

description: Tsinswreng.CsCfg庫使用說明

---

CsCfg基于[CsKeyNode](CsKeyNode.typ), 本面的鍵示例 後面都用[CsKeyNode.typ](CsKeyNode.typ)的鍵示例。

- CsCfgCode/ICfgReader.cs
  ```cs
  using Tsinswreng.CsCore;
  
  namespace Tsinswreng.CsCfg;
  
  
  [Doc(@$"Config Reader")]
  public partial interface ICfgReader{
  
  	[Doc(@$"
  	本讀者的名字。放穩定的技術標識(例如 `env`、`cmdline`、`file`、`gui`), 供來源回報與 i18n 查表;
  	不要放顯示文案, 那是界面的事。不當來源的門面可以留空。
  	")]
  	public str Name{get;set;}
  
  	[Doc(@$"
  	按路徑取值, 並同時說出這個值是哪個讀者提供的。
  
  	路徑為空、中途某段不是字典、或最後一段的鍵不存在, 都回 false; 此時 Got 與 Src 皆為 null。
  	回 true 時 Got 可以是 null, 那表示明確設成了 null, 而 Src 一定非 null。
  
  	把來源與值放在同一次調用, 是為了避免兩次遍歷之間被 Reload 打斷,
  	出現「值來自新源、來源回舊源」這種矛盾。
  	")]
  	public bool TryGet(
  		IReadOnlyList<str> Path, out obj? Got, out ICfgReader? Src
  	);
  
  	[Doc(@$"整體重讀。失敗時拋異常, 舊值保留。")]
  	public void Reload();
  
  	[Doc(@$"整體重讀(異步)。失敗時拋異常, 舊值保留。")]
  	public Task<nil> Reload(CT Ct);
  	
  }
  ```
- CsCfgCode/ICfgReaderExtn.cs
  ```cs
  namespace Tsinswreng.CsCfg;
  using Tsinswreng.CsKeyNode;
  
  [Doc($$"""
  {{nameof(ICfgReader)}} 的取值、轉型與鍵默認值兜底擴展。
  """)]
  public static partial class ICfgReaderExtn{
  
  	[Doc($$"""
  	把 {{nameof(Get)}} 包成委託，供需要回調的場合使用。
  	#Rtn[從鍵取值的委託。]
  	""")]
  	public static partial Func<IKeyNode<T>, T> MkFnGet<T>(this ICfgReader z);
  
  	[Doc($$"""
  	無泛型鍵：取裸值，同時吐出命中的讀者。不要來源就自己棄元。
  	#Prm[{{nameof(Got)}}][命中時為裸值（可為 null）；未命中為 null。]
  	#Prm[{{nameof(Src)}}][命中時為提供該值的源；未命中為 null。]
  	#Rtn[是否命中。]
  	""")]
  	public static partial bool TryGet(
  		this ICfgReader z, IKeyNode KeyNode, out obj? Got, out ICfgReader? Src
  	);
  
  	[Doc($$"""
  	型別化取值：{{nameof(T)}} 由鍵的靜態型別推斷，取到後按值模型轉型，同時吐出命中的讀者。
  	回 false 一律 {{nameof(Src)}} 為 null；「沒有這個鍵」與「值轉不成 {{nameof(T)}}」不在此區分，
  	要區分就先走無泛型鍵那版看存在性。
  	#Prm[{{nameof(Value)}}][命中時為值；顯式 null 時為 default；未命中或轉型失敗為 default。]
  	#Prm[{{nameof(Src)}}][命中時為提供該值的源；未命中或轉型失敗為 null。]
  	#Rtn[是否命中；轉型失敗回 false。]
  	""")]
  	public static partial bool TryGet<T>(
  		this ICfgReader z, IKeyNode<T> KeyNode, out T Value, out ICfgReader? Src
  	);
  
  	[Doc($$"""
  	按鍵取值：沒有這個鍵就回鍵上宣告的默認值；顯式設成 null 則回 {{nameof(T)}} 的默認值。
  	存在性與轉型全交給 {{nameof(TryGet)}}，本函數只負責兜底。要來源就自己用 {{nameof(TryGet)}}。
  	#Prm[{{nameof(CfgNode)}}][鍵；含默認值。]
  	#Rtn[取到的值；缺鍵或轉型失敗時為鍵上宣告的默認值。]
  	""")]
  	public static partial T Get<T>(
  		this ICfgReader z
  		,IKeyNode<T> CfgNode
  	);
  }
  ```
- CsCfgCode/ICfgAccessor.cs
  ```cs
  using Tsinswreng.CsCore;
  
  namespace Tsinswreng.CsCfg;
  
  
  [Doc(@$"Config Accessor")]
  public partial interface ICfgAccessor:ICfgReader{
  
  	public bool TrySetNoSave(IReadOnlyList<str> Path, obj? V);
  	
  	[Doc(@$"
  	按路徑刪鍵, 只改內存。
  	回 true 表示這棵樹真的被改動了; 回 false 表示什麼都沒刪, 可能是:
  	鍵不存在、中途某段缺失、中途某段不是字典、路徑為空。
  	刪除是冪等的, 所以「本來就沒有」不算失敗, 也不拋異常。
  	")]
  	public bool RmPathNoSave(IReadOnlyList<str> Path);
  
  	public void Save();
  	
  	public Task<nil> Save(CT Ct);
  }
  ```
- CsCfgCode/ICfgAccessorExtn.cs
  ```cs
  namespace Tsinswreng.CsCfg;
  using Tsinswreng.CsKeyNode;
  public static class ICfgAccessorExtn{
  	public static nil SetNoSave<T>(
  		this ICfgAccessor z
  		,IKeyNode CfgNode
  		,T Value
  	){
  		z.TrySetNoSave(CfgNode.FullPathSegs, Value);
  		return NIL;
  	}
  }
  ```

## 示例

### 讀寫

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

上面只列出了最常用的功能。 更多功能自己翻源碼
