#import "@local/tsinswreng-scriptorium:0.1.0": *
//#show: _Show

\-\-\-

name: tsinswreng-cserr

description: Tsinswreng.CsErr庫使用說明

\-\-\-

#H[定義錯誤鍵][
	一個應用一份 `KeysErr`，按領域分組；每組開頭一個 `_R` 作父節點，葉子用 `Mk(_R, [nameof(X)])`。

創建錯誤條目的`Mk`函數的簽名:
```cs
public static IErrNode Mk(IErrNode? Parent, IList<str> Path, IList<str>? Tags = null);
```

```cs
namespace MyApp.Infra.Err;

using K = Tsinswreng.CsErr.IErrNode;
using static Tsinswreng.CsErr.ErrNode;   // 裸 Mk 由此而來

public static class KeysErr{
	public static class Common{
		public static K _R = Mk(null, [nameof(Common)]);
		public static K ArgErr = Mk(_R, [nameof(ArgErr)]);
	}
	
	//按不同業務領域劃分層級
	public static class User{
		public static K _R = Mk(null, [nameof(User)]);
		public static K PasswordNotMatch = Mk(_R, [nameof(PasswordNotMatch)]);
		// 名尾的 __ 是參數佔位符：幾個 __ 就幾個參數
		public static K NotFound__ = Mk(_R, [nameof(NotFound__)]);
	}
	
	public class Word{
		public static K _R = Mk(null, [nameof(Word)]);
		public static K __NotBelongToLang__ = Mk(_R, [nameof(__NotBelongToLang__)]);
	}
}
```

	#I[鍵的全路徑 即 各層 `nameof` 用 `/` 連接,
	例如 `User/PasswordNotMatch`]
	#I[勿手寫字符串鍵名;
	一律用`nameof`,
	這樣改名時才不會漏]
	#I[`Mk(父節點, 路徑段列表, 標籤?)`
	第三個參數是標籤,
	用于統一錯誤處理時篩選,
	通常不傳,
	不傳即默認公開 前端可見
	]
]

#H[用法][
	#H[拋業務異常的寫法][
```cs
// 不帶參數
throw KeysErr.User.PasswordNotMatch.ToErr();

// 帶參數：依序填進鍵名裏的 __ 位置
throw KeysErr.Word.__NotBelongToLang__
	.ToErr("ことば", "zh-CN")//按順序傳參
	.AddDetails("AddDetails()是可選的", "可傳入任意多個的string", "是專門給客戶端展示的錯誤詳情")
	.AddDebugInfo(".AddDebugInfo()是可選的", "可傳入任意多個的object", "用于查錯 不會展示給前端")
;
```
		`錯誤鍵.ToErr()`返回`TypedErr`,
		它是 `Exception` 的子類,
		故可直接 `throw`。
		
		建議多寫 `AddDebugInfo` 和 `AddDetails`。
	]

	#H[序列化][
		繼承鏈:
		TypedErr : ITypedErr : ITypedErrView
		
		`ITypedErrView`即`ITypedErr`的視圖,
		專用于序列化與反序列化,
		適用于異常對象跨進程傳輸。
		所有`ITypedErr`都是`ITypedErrView`,
		`ITypedErrView`可以轉成`ITypedErr`
	]
]

#H[注意事項][
	#I[一個項目應當只用一份 `KeysErr`,
	按領域分組]
	#I[標籤：`Mk`的第三個參數可傳多個標籤。
	本庫不提供標籤。
建議在業務項目自行定義如下:
````cs
public static class AppErrTags {
	[Doc("非業務異常的系統異常, 如IO/外部服務等")]
	public static str SysErr = nameof(SysErr);

	[Doc("不可示予用戶。詳情只進服務端日誌。無此標籤之異常即默認可示人。")]
	public static str Private = nameof(Private);
}
````
// 默認（不帶標籤）即表示公開可見的業務異常,
// 	可直接示予用戶。
// 	要標成「不可示人」或「系統異常」時,
// 	建議自己傳應用側的自定義標籤
// 	(如 `Private`表示私有, 不傳給客戶端;
// 	`SysErr`表示非業務異常的系統異常 如IO/外部服務等)；
	]
]

