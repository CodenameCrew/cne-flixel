package flixel.util;

#if macro
import haxe.macro.Expr;
#else
import flixel.util.FlxDestroyUtil.IFlxDestroyable;

typedef FlxSignal = FlxTypedSignal<Void->Void>;

@:multiType
abstract FlxTypedSignal<T>(IFlxSignal<T>)
{
	public var dispatch(get, never):T;

	public function new();

	public inline function add(listener:T):Void
	{
		this.add(listener);
	}

	public inline function addOnce(listener:T):Void
	{
		this.addOnce(listener);
	}

	public inline function remove(listener:T):Void
	{
		this.remove(listener);
	}

	public inline function has(listener:T):Bool
	{
		return this.has(listener);
	}

	public inline function removeAll():Void
	{
		this.removeAll();
	}

	public inline function destroy():Void
	{
		this.destroy();
	}

	inline function get_dispatch():T
	{
		return this.dispatch;
	}

	@:to
	static inline function toSignal0(signal:IFlxSignal<Void->Void>):FlxSignal0
	{
		return new FlxSignal0();
	}

	@:to
	static inline function toSignal1<T1>(signal:IFlxSignal<T1->Void>):FlxSignal1<T1>
	{
		return new FlxSignal1();
	}

	@:to
	static inline function toSignal2<T1, T2>(signal:IFlxSignal<T1->T2->Void>):FlxSignal2<T1, T2>
	{
		return new FlxSignal2();
	}

	@:to
	static inline function toSignal3<T1, T2, T3>(signal:IFlxSignal<T1->T2->T3->Void>):FlxSignal3<T1, T2, T3>
	{
		return new FlxSignal3();
	}

	@:to
	static inline function toSignal4<T1, T2, T3, T4>(signal:IFlxSignal<T1->T2->T3->T4->Void>):FlxSignal4<T1, T2, T3, T4>
	{
		return new FlxSignal4();
	}
}

class FlxSignalHandler<T> implements IFlxDestroyable
{
	public var listener:T;
	public var dispatchOnce(default, null):Bool = false;

	public function new(listener:T, dispatchOnce:Bool)
	{
		this.listener = listener;
		this.dispatchOnce = dispatchOnce;
	}

	public function destroy()
	{
		listener = null;
	}
}

class FlxBaseSignal<T> implements IFlxSignal<T>
{
	/**
	 * Typed function reference used to dispatch this signal.
	 */
	public var dispatch(get, never):T;

	var handlers:Array<FlxSignalHandler<T>>;
	var pendingRemove:Array<FlxSignalHandler<T>>;
	var processingListeners:Bool = false;

	function get_dispatch():T
	{
		return _dispatch;
	}

	var _dispatch:T;

	public function new() {}

	public function add(listener:T)
	{
		if (listener != null)
			registerListener(listener, false);
	}

	public function addOnce(listener:T):Void
	{
		if (listener != null)
			registerListener(listener, true);
	}

	public function remove(listener:T):Void
	{
		if (listener != null)
		{
			var handler = getHandler(listener);
			if (handler != null)
			{
				removeHandler(handler);
			}
		}
	}
	
	inline function removeHandler(handler:FlxSignalHandler<T>):Void
	{
		if (processingListeners)
		{
			if (pendingRemove == null)
				pendingRemove = [];
			pendingRemove.push(handler);
		}
		else
		{
			if (handlers != null)
				handlers.remove(handler);
			handler.destroy();
		}
	}

	public function has(listener:T):Bool
	{
		if (listener == null)
			return false;
		return getHandler(listener) != null;
	}

	public inline function removeAll():Void
	{
		FlxDestroyUtil.destroyArray(handlers);
	}

	public function destroy():Void
	{
		removeAll();
		handlers = null;
		pendingRemove = null;
		_dispatch = null;
	}

	function registerListener(listener:T, dispatchOnce:Bool):FlxSignalHandler<T>
	{
		if (handlers == null)
			handlers = [];

		var handler = getHandler(listener);

		if (handler == null)
		{
			handler = new FlxSignalHandler<T>(listener, dispatchOnce);
			handlers.push(handler);
			return handler;
		}
		else
		{
			// If the listener was previously added, definitely don't add it again.
			// But throw an exception if their once values differ.
			if (handler.dispatchOnce != dispatchOnce)
				throw "You cannot addOnce() then add() the same listener without removing the relationship first.";
			else
				return handler;
		}
	}

	function getHandler(listener:T):FlxSignalHandler<T>
	{
		if (handlers == null)
			return null; // Listener not yet registered.

		for (handler in handlers)
		{
			if (#if neko // simply comparing the functions doesn't do the trick on neko
				Reflect.compareMethods(handler.listener, listener) #else handler.listener == listener #end)
			{
				return handler; // Listener was already registered.
			}
		}
		return null; // Listener not yet registered.
	}
}

class FlxSignal0 extends FlxBaseSignal<Void->Void>
{
	public function new()
	{
		super();
	}

	override function get_dispatch():Void->Void
	{
		if (_dispatch == null)
			_dispatch = dispatch0;
		return _dispatch;
	}

	public function dispatch0():Void
	{
		Macro.buildDispatch();
	}
}

class FlxSignal1<T1> extends FlxBaseSignal<T1->Void>
{
	public function new()
	{
		super();
	}

	override function get_dispatch():T1->Void
	{
		if (_dispatch == null)
			_dispatch = dispatch1;
		return _dispatch;
	}

	public function dispatch1(value1:T1):Void
	{
		Macro.buildDispatch(value1);
	}
}

class FlxSignal2<T1, T2> extends FlxBaseSignal<T1->T2->Void>
{
	public function new()
	{
		super();
	}

	override function get_dispatch():T1->T2->Void
	{
		if (_dispatch == null)
			_dispatch = dispatch2;
		return _dispatch;
	}

	public function dispatch2(value1:T1, value2:T2):Void
	{
		Macro.buildDispatch(value1, value2);
	}
}

class FlxSignal3<T1, T2, T3> extends FlxBaseSignal<T1->T2->T3->Void>
{
	public function new()
	{
		super();
	}

	override function get_dispatch():T1->T2->T3->Void
	{
		if (_dispatch == null)
			_dispatch = dispatch3;
		return _dispatch;
	}

	public function dispatch3(value1:T1, value2:T2, value3:T3):Void
	{
		Macro.buildDispatch(value1, value2, value3);
	}
}

class FlxSignal4<T1, T2, T3, T4> extends FlxBaseSignal<T1->T2->T3->T4->Void>
{
	public function new()
	{
		super();
	}

	override function get_dispatch():T1->T2->T3->T4->Void
	{
		if (_dispatch == null)
			_dispatch = dispatch4;
		return _dispatch;
	}

	public function dispatch4(value1:T1, value2:T2, value3:T3, value4:T4):Void
	{
		Macro.buildDispatch(value1, value2, value3, value4);
	}
}

interface IFlxSignal<T> extends IFlxDestroyable
{
	var dispatch(get, never):T;
	function add(listener:T):Void;
	function addOnce(listener:T):Void;
	function remove(listener:T):Void;
	function removeAll():Void;
	function destroy():Void;
	function has(listener:T):Bool;
}
#end

class Macro
{
	public static macro function buildDispatch(exprs:Array<Expr>):Expr
	{
		return macro
		{
			processingListeners = true;
			if (handlers != null)
			{
				for (handler in handlers)
				{
					handler.listener($a{exprs});

					if (handler.dispatchOnce)
						removeHandler(handler);
				}
			}

			processingListeners = false;

			if (pendingRemove != null)
			{
				for (handler in pendingRemove)
				{
					removeHandler(handler);
				}
				if (pendingRemove.length > 0)
					pendingRemove = [];
			}
		}
	}
}
