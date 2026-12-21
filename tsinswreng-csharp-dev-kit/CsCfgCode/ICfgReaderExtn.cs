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
