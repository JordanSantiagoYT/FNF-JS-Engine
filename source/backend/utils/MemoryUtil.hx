package backend.utils;

// credits to ShadzXD and teles
// used from Doido Engine
/**
 * Utilities for working with RAM formatting and the garbage collector.
 *
 * HXCPP is built on Immix.
 * HTML5 builds use the browser's built-in mark-and-sweep and JS has no APIs to interact with it.
 * @see https://www.cs.cornell.edu/courses/cs6120/2019fa/blog/immix/
 * @see https://developer.mozilla.org/en-US/docs/Web/JavaScript/Memory_management
 * @see https://betterprogramming.pub/deep-dive-into-garbage-collection-in-javascript-6881610239a
 * @see https://github.com/HaxeFoundation/hxcpp/blob/master/docs/build_xml/Defines.md
 * @see cpp.vm.Gc
 */
class MemoryUtil
{
	private static final UNITS:Array<String> = ["B", "KB", "MB", "GB", "TB", "PB"];

	/**
	 * Version of flixel's formatBytes function so a new array isnt created each call.
	 * @param bytes
	 * @return String
	 */
	inline public static function formatMemory(bytes:Float):String
	{
		var curUnit = 0;
		while (bytes >= 1024)
		{
			bytes /= 1024;
			curUnit++;
		}
		
		return (Math.fround(bytes * 100) / 100) + UNITS[curUnit];
	}

	public static var isGcEnabled:Bool = true;
	
	/**
	 * Enable garbage collection if it was previously disabled.
	 */
	public static function enable():Void
	{
		#if cpp
		isGcEnabled = true;
		cpp.vm.Gc.enable(isGcEnabled);
		cpp.NativeGc.enable(isGcEnabled);
		#else
		throw 'Not implemented!';
		#end
	}

	/**
	 * Disable garbage collection entirely.
	 */
	public static function disable():Void
	{
		#if cpp
		isGcEnabled = false;
		cpp.vm.Gc.enable(isGcEnabled);
		cpp.NativeGc.enable(isGcEnabled);
		#else
		throw 'Not implemented!';
		#end
	}

	/**
	 * Manually perform garbage collection once.
	 * Should only be called from the main thread.
	 * @param major `true` to perform major collection, whatever that means.
	 */
	public static function collect(major:Bool = false):Void
	{
		#if cpp
		cpp.vm.Gc.run(major);
		#else
		throw 'Not implemented!';
		#end
	}

	/**
	 * Perform major garbage collection repeatedly until less than 16kb of memory is freed in one operation.
	 * Should only be called from the main thread.
	 *
	 * NOTE: This is DIFFERENT from actual compaction,
	 */
	public static function compact():Void
	{
		#if cpp
		cpp.vm.Gc.compact();
		#else
		throw 'Not implemented!';
		#end
	}
}