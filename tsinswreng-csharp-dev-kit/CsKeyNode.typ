#import "@preview/tsinswreng-auto-heading:0.1.0": auto-heading
#let H = auto-heading

\-\-\-

name: tsinswreng-cskeynode

description: Tsinswreng.CsKeyNode庫使用說明

\-\-\-

#H[先看示例][
	#H[鍵枚舉聲明][
```cs
namespace Tsinswreng.CsKeyNode.Test;
using System.Collections;

/// 客戶端配置鍵族。
/// 繼承 KeyNodeFamily 之後, 裸的 Mk 由基類提供, 本類不必再寫轉發方法。
public class KeysClientCfg : KeysDeclBase<KeysClientCfg>, IStaticKeysDecl{
	/// 本族共用的 Mkr。分隔符之類的配置都寫在它身上, 且必須在鍵聲明之前。
	public static MkrKeyNode _MkrKeyNode{get;} = new(){ PathSep = "/" };

	// Mk(父節點, 自己的路徑列表, 默認值)
	public static KeyNode<str> Lang = Mk(null, [nameof(Lang)], "en");

	public static KeyNode<str> SqlitePath = Mk(null, [nameof(SqlitePath)], "./Ngan.Dict.sqlite");

	public static KeyNode<str> RwCfgPath = Mk(null, [nameof(RwCfgPath)], "Ngan.Dict.Rw.jsonc");

	public class Background{
		//內部類開頭都定義一個_R 用于作爲後續成員的父節點
		public static KeyNode _R = Mk(null, [nameof(Background)]);
		public static KeyNode<str> Mode = Mk(_R, [nameof(Mode)], "");
		public static KeyNode<IList<object?>> GalleryDirs = Mk(_R, [nameof(GalleryDirs)], (IList<object?>)[]);
	}
	
	public static class Ui{
		public static KeyNode _R = Mk(null, [nameof(Ui)]);
		public static KeyNode<f64> BaseFontSize = Mk(_R, [nameof(BaseFontSize)], 16.0);
	}
}
```
	]

	#H[調用][
```cs
//不需硬編碼字符串鍵名
var baseFontSizeKey = KeysClientCfg.Ui.BaseFontSize;

//支持 ->str 的隱式轉換。你也可以用.ToString()
str baseFontSizeKeyStr = baseFontSizeKey;
Assert.IsTrue(baseFontSizeKeyStr, "Ui/BaseFontSize");

//默認值
var dflt = baseFontSizeKey.Data;
```
	]
]

#H[介紹][
	此庫只做這幾件事:
	- 集中地 允許嵌套地 非硬編碼式地 定義鍵枚舉
	- KeyNode支持設置默認值
	- KeyNode支持轉換成string
	拿到鍵之後 怎麼讀取 給誰讀取 是讀取方的事,
	非本庫之職
]
