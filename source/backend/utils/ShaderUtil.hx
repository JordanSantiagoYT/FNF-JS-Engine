package backend.utils;

import flixel.FlxCamera;
import flixel.system.FlxAssets.FlxShader;
import openfl.filters.BitmapFilter;
import openfl.filters.ShaderFilter;

class ShaderUtil
{
	// ---------- naming / logging ----------

	public static function cameraName(cam:FlxCamera):String
	{
		if (cam == null) return 'null';
		final game = PlayState.instance;
		if (game != null)
		{
			if (cam == game.camHUD)   return 'camHUD';
			if (cam == game.camOther) return 'camOther';
			if (cam == game.camGame)  return 'camGame';
		}
		return 'cam@' + Std.string(cam.ID);
	}

	public static function describe(obj:Dynamic):String
	{
		if (obj == null) return 'null';
		final cls = Type.getClass(obj);
		return (cls != null) ? Type.getClassName(cls) : Std.string(obj);
	}

	static inline function fail(fn:String, msg:String):Bool
	{
		trace('[$fn] $msg');
		return false;
	}

	// ---------- camera lookup ----------

	public static function isCameraAlias(name:String):Bool
	{
		return switch (name.toLowerCase())
		{
			case 'camhud' | 'hud' | 'camother' | 'other' | 'camgame' | 'game': true;
			default: false;
		}
	}

	/** Returns null for unknown names OR for a known camera that doesn't exist (yet/anymore). */
	public static function getCamera(name:String):FlxCamera
	{
		final game = PlayState.instance;
		if (game == null || name == null) return null;
		return switch (name.toLowerCase())
		{
			case 'camhud' | 'hud':     game.camHUD;
			case 'camother' | 'other': game.camOther;
			case 'camgame' | 'game':   game.camGame;
			default: null;
		}
	}

	// ---------- add / remove ----------

	public static function addToCamera(camera:FlxCamera, shader:FlxShader):Bool
	{
		final camName = cameraName(camera);
		if (camera == null) return fail('addShader', 'camera is null, ignoring');
		if (shader == null) return fail('addShader', 'shader is null for cam "$camName", ignoring');

		final shaderName = describe(shader);
		final filters:Array<BitmapFilter> = (camera.filters != null) ? camera.filters.copy() : [];

		try
		{
			filters.push(new ShaderFilter(shader));
			camera.setFilters(filters);
		}
		catch (e)
		{
			return fail('addShader', 'cam "$camName": failed to attach $shaderName: $e');
		}

		trace('[addShader] cam "$camName": added $shaderName');
		return true;
	}

	public static function removeFromCamera(camera:FlxCamera, shader:Dynamic, requestedName:String, effectName:String):Bool
	{
		if (camera == null) return fail('removeShader', 'cam "$requestedName": camera is null (removed too early?)');
		if (shader == null) return fail('removeShader', 'cam "$requestedName": effect $effectName has no shader field');

		final shaderName = describe(shader);
		if (!camera.removeShader(shader))
			return fail('removeShader', 'cam "$requestedName": $shaderName (from $effectName) was not on the camera');

		trace('[removeShader] cam "$requestedName": removed $shaderName (from $effectName)');
		return true;
	}
	
	/** Removes every filter from the camera. */
	public static function clearCamera(camera:FlxCamera):Bool
	{
		if (camera == null) return fail('clearShaders', 'camera is null (removed too early?)');

		final camName = cameraName(camera);
		final count = (camera.filters != null) ? camera.filters.length : 0;

		camera.setFilters([]);
		trace('[clearShaders] cam "$camName": cleared $count filter(s)');
		return true;
	}

	/** For sprites/texts/etc. that carry a `shader` field instead of a camera filter. */
	public static function clearObjectShader(target:Dynamic, name:String, effectName:String):Bool
	{
		if (target == null)
			return fail('removeShader', 'cam "$name": no such target in modchartSprites/modchartTexts/PlayState');
		if (!Reflect.hasField(target, 'shader'))
			return fail('removeShader', 'cam "$name": target has no "shader" field');

		final previous:Dynamic = Reflect.getProperty(target, 'shader');
		if (previous == null)
			return fail('removeShader', 'cam "$name": target already had no shader');

		Reflect.setProperty(target, 'shader', null);
		trace('[removeShader] cam "$name": cleared shader (was ${describe(previous)} from $effectName)');
		return true;
	}
}