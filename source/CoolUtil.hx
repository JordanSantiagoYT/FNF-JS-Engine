package;

import Song.SwagSong;
import haxe.io.Bytes;
import haxe.io.Path;
import lime.app.Application;
import shaders.RGBPalette;
import Shaders.Effect;

// TODO: start moving a lot of these out from here because it's pretty messy currently
class CoolUtil
{
	public static var defaultDifficulties:Array<String> = ['Easy', 'Normal', 'Hard'];

	public static var defaultDifficultiesFull:Array<String> = ['Easy', 'Normal', 'Hard', 'Erect', 'Nightmare'];
	public static var defaultDifficulty:String = 'Normal'; // The chart that has no suffix and starting difficulty on Freeplay/Story Mode

	public static var difficulties:Array<String> = [];

	public static var currentDifficulty:String = 'Normal';

	public static var defaultSongs:Array<String> = [
		'tutorial',
		'bopeebo',
		'fresh',
		'dad battle',
		'spookeez',
		'south',
		'monster',
		'pico',
		'philly nice',
		'blammed',
		'satin panties',
		'high',
		'milf',
		'cocoa',
		'eggnog',
		'winter horrorland',
		'senpai',
		'roses',
		'thorns',
		'ugh',
		'guns',
		'stress',
		'darnell',
		'lit up',
		'2hot'
	];
	public static var defaultSongsFormatted:Array<String> = ['dad-battle', 'philly-nice', 'satin-panties', 'winter-horrorland', 'lit-up'];

	public static var defaultCharacters:Array<String> = [
		'dad',
		'gf',
		'gf-car',
		'gf-christmas',
		'gf-pixel',
		'gf-tankmen',
		'mom',
		'mom-car',
		'monster',
		'monster-christmas',
		'parents-christmas',
		'pico',
		'pico-player',
		'senpai',
		'senpai-angry',
		'spirit',
		'spooky',
		'tankman',
		'tankman-player'
	];

	public static function isVersionNewer(versionA:String, versionB:String):Bool {
		final partsA = versionA.split(".").map(Std.parseInt), partsB = versionB.split(".").map(Std.parseInt);

		// Pad shorter version with zeros (e.g. "1.2" becomes "1.2.0")
		while (partsA.length < partsB.length) partsA.push(0);
		while (partsB.length < partsA.length) partsB.push(0);

		for (i in 0...partsA.length) {
			if (partsA[i] > partsB[i]){
				#if debug
				FlxG.log.add("versionA is greater!");
				#end
				return true;
			}
			if (partsA[i] < partsB[i]){
				#if debug
				FlxG.log.add("versionA is less!");
				#end
				return false;
			}
		}

		return false; // Equal versions
	}

	#if desktop
	public static var resW:Float = 1;
	public static var resH:Float = 1;
	public static var baseW:Float = 1;
	public static var baseH:Float = 1;

	inline public static function resetResScale(wid:Int = 1280, height:Int = 720)
	{
		resW = wid / baseW;
		resH = height / baseH;
	}
	#end

	public static final getUsername:String = CoolSystemStuff.getUsername();
	public static final getUserPath:String = CoolSystemStuff.getUserPath();
	public static final getTempPath:String = CoolSystemStuff.getTempPath();

	// this is for modders to use
	@:keep
	public static function checkForOBS():Bool
	{
		var tasklist, fs:Bool = FlxG.fullscreen;
		if (fs)
		{
			FlxG.fullscreen = false;
		}
		final frrrt:Bytes = new Process("tasklist", []).stdout.readAll();
		tasklist = frrrt.getString(0, frrrt.length);
		if (fs)
		{
			FlxG.fullscreen = true;
		}
		return tasklist.contains("obs64.exe") || tasklist.contains("obs32.exe");
	}

	/**
	 * Can be used to check if your using a specific version of an OS (or if your using a certain OS).
	 */
	public static function hasVersion(vers:String)
		return lime.system.System.platformLabel.toLowerCase().indexOf(vers.toLowerCase()) != -1;

	public static function getSongDuration(musicTime:Float, musicLength:Float, precision:Int = 0):String
	{
		final secondsMax:Int = Math.floor((musicLength - musicTime) / 1000); // 1 second = 1000 miliseconds
		var secs:String = '' + Math.floor(secondsMax) % 60;
		var mins:String = "" + Math.floor(secondsMax / 60) % 60;
		final hour:String = '' + Math.floor(secondsMax / 3600) % 24;

		if (secs.length < 2)
			secs = '0' + secs;

		var shit:String = mins + ":" + secs;
		if (hour != "0")
		{
			if (mins.length < 2)
				mins = "0" + mins;
			shit = hour + ":" + mins + ":" + secs;
		}
		if (precision > 0)
		{
			var secondsForMS:Float = ((musicLength - musicTime) / 1000) % 60;
			var seconds:Int = Std.int((secondsForMS - Std.int(secondsForMS)) * Math.pow(10, precision));
			shit += ".";
			shit += seconds;
		}
		return shit;
	}

	public static function formatTime(musicTime:Float, precision:Int = 0):String
	{
		var secs:String = '' + Math.floor(musicTime / 1000) % 60;
		var mins:String = "" + Math.floor(musicTime / 1000 / 60) % 60;
		var hour:String = '' + Math.floor((musicTime / 1000 / 3600)) % 24;
		var days:String = '' + Math.floor((musicTime / 1000 / 86400)) % 7;
		var weeks:String = '' + Math.floor((musicTime / 1000 / (86400 * 7)));

		if (secs.length < 2 && Math.floor((musicTime / 1000 / 86400)) == 0)
			secs = '0' + secs;

		var shit:String = mins + ":" + secs;
		if (Math.floor((musicTime / 1000 / 3600)) != 0 && Math.floor((musicTime / 1000 / 86400)) == 0)
		{
			if (mins.length < 2)
				mins = "0" + mins;
			shit = hour + ":" + mins + ":" + secs;
		}
		if (Math.floor((musicTime / 1000 / 86400)) != 0 && Math.floor((musicTime / 1000 / (86400 * 7))) == 0)
		{
			shit = days + 'd ' + hour + 'h ' + mins + "m " + secs + 's';
		}
		if (Math.floor((musicTime / 1000 / (86400 * 7))) != 0)
		{
			shit = weeks + 'w ' + days + 'd ' + hour + 'h ' + mins + "m " + secs + 's';
		}
		if (precision > 0)
		{
			var secondsForMS:Float = (musicTime / 1000) % 60;
			var seconds:Int = Std.int((secondsForMS - Std.int(secondsForMS)) * Math.pow(10, precision));
			shit += ".";
			if (precision > 1 && Std.string(seconds).length < precision)
			{
				var zerosToAdd:Int = precision - Std.string(seconds).length;
				for (i in 0...zerosToAdd)
					shit += '0';
			}
			shit += seconds;
		}
		return shit;
	}
	
	private static final SUFFIXES1:Array<String> = ['', 'mi', 'bi', 'tri', 'quadri', 'quinti', 'sexti', 'septi', 'octi', 'noni'];
	private static final TEN_SUFFIXES:Array<Array<String>> = [['', '', ''], ['deci', 'n', ''], ['viginti', 'm', 's'], ['trigenti', 'n', 's'], ['quadraginti', 'n', 's'], ['quinquaginti', 'n', 's'], ['sexaginti', 'n', ''], ['septuaginti', 'n', ''],['octoginti', 'm', 'x'], ['nonaginti', '', '']];
	private static final DEC_SUFFIXES:Array<Array<Dynamic>> = [['', false], ['un', false], ['duo', false], ['tre', true], ['quattuor', false], ['quin', false], ['se', true], ['septe', true], ['octo', false], ['nove', true]];
	private static final CENTI_SUFFIXES:Array<Array<String>> = [['', '', ''], ['centi', 'n', 'x'], ['ducenti', 'n', ''], ['trecenti', 'n', 's'], ['quadringenti', 'n', 's'], ['quingenti', 'n', 's'], ['sescenti', 'n', ''], ['septingenti', 'n', ''], ['octingenti', 'm', 'x'], ['nongenti', '', '']];
	
	public static function formatCompactNumber(number:Float):String
	{
		var magnitude:Int = -1;
		var num:Float = number;

		while (num >= 1000.0)
		{
			num /= 1000.0;
			magnitude++;
		}

		// Determine which suffixes to use
		var unitIndex:Int = Math.floor(magnitude % 10);
		var tenIndex:Int = Math.floor((magnitude / 10) % 10);
		var centiIndex:Int = Math.floor(magnitude / 100);

		var unitSubSuffix1:String = tenIndex == 0 && centiIndex > 0 ? CENTI_SUFFIXES[centiIndex][1] : TEN_SUFFIXES[tenIndex][1];
		var unitSubSuffix2:String = tenIndex == 0 && centiIndex > 0 ? CENTI_SUFFIXES[centiIndex][2] : TEN_SUFFIXES[tenIndex][2];
		var unitSubSuffix3:String = unitIndex != 3 && unitIndex != 6 ? unitSubSuffix1 : unitIndex == 3 && unitSubSuffix2 == 'x' ? 's' : unitSubSuffix2;

		var unitSuffix:String = magnitude <= 10 ? SUFFIXES1[unitIndex] : DEC_SUFFIXES[unitIndex][0];
		if (magnitude > 10 && DEC_SUFFIXES[unitIndex][1]) unitSuffix += unitSubSuffix3;
		var tenSuffix:String = TEN_SUFFIXES[tenIndex][0];
		var centiSuffix:String = CENTI_SUFFIXES[centiIndex][0];

		var finalSuffix:String = unitSuffix + tenSuffix + centiSuffix;
		var compactValue:Float = Math.floor(num * 100) / 100; // Use the floor value for the compact representation

		if (compactValue <= 0.001) {
			return "0"; // Return 0 if compactValue = null
		} else {
			var illionRepresentation:String = "";

			if (magnitude > -1) {
				illionRepresentation += finalSuffix;
			}

				if (magnitude > 0) illionRepresentation += "llion";

			return compactValue + (magnitude == -1 ? "" : " ") + (magnitude == 0 ? 'thousand' : illionRepresentation);
		}
	}

	public static function zeroFill(value:Int, digits:Int)
	{
		var length:Int = Std.string(value).length;
		var format:String = "";
		if (length < digits)
		{
			for (i in 0...(digits - length))
				format += "0";
			format += Std.string(value);
		}
		else
			format = Std.string(value);

		return format;
	}

	public static function getHealthColors(char:Character):Array<Int>
	{
		return char?.healthColorArray ?? [255, 0, 0];
	}

	inline public static function capitalize(text:String)
		return text.charAt(0).toUpperCase() + text.substr(1).toLowerCase();

	public static final beats:Array<Int> = [
		4, 8, 12, 16, 24, 32, 48, 64, 96, 128, 192, 256, 384, 512, 768, 1024, 1536, 2048, 3072, 6144
	];

	static final quantSteps:Array<Int> = [for (b in beats) Std.int(6144 / b)];

	public static function checkNoteQuant(note:Note, timeToCheck:Float, ?rgbShader:RGBShaderReference)
	{
		if (ClientPrefs.noteColorStyle != 'Quant-Based' || !ClientPrefs.showNotes || !ClientPrefs.enableColorShader) return;

		var bpm:Float = Conductor.bpm;
		final map = Conductor.bpmChangeMap;
		var i = map.length - 1;
		while (i >= 0)
		{
			final change = map[i];
			if (timeToCheck >= change.songTime)
			{
				bpm = change.bpm;
				timeToCheck -= change.songTime;
				break;
			}
			i--;
		}

		final beat = Math.round(timeToCheck / ((60 / bpm) * 1000) * 1536);
		var found = quantSteps.length - 1;
		for (q in 0...quantSteps.length)
		{
			if (beat % quantSteps[q] == 0)
			{
				found = q;
				break;
			}
		}

		if (rgbShader != null) rgbShader.assign(RGBPalettePool.getQuant(found));
	}

	public static function getDifficultyFilePath(num:Null<Int> = null)
	{
		if (num == null)
			num = PlayState.storyDifficulty;

		var fileSuffix:String = difficulties[num].toLowerCase();
		if (fileSuffix != defaultDifficulty.toLowerCase())
		{
			fileSuffix = '-' + fileSuffix;
		}
		else
		{
			fileSuffix = '';
		}
		return Paths.formatToSongPath(fileSuffix);
	}

	public static function difficultyString():String
	{
		return difficulties[PlayState.storyDifficulty].toUpperCase();
	}

	public static function getMinAndMax(value1:Float, value2:Float):Array<Float>
	{
		final minAndMaxs = new Array<Float>();

		final min:Float = Math.min(value1, value2), max:Float = Math.max(value1, value2);

		minAndMaxs.push(min);
		minAndMaxs.push(max);

		return minAndMaxs;
	}

	inline public static function boundTo(value:Float, min:Float, max:Float):Float
	{
		return clamp(value, min, max);
	}

	inline public static function clamp(value:Float, min:Float, max:Float):Float
	{
		return Math.max(min, Math.min(max, value));
	}

	inline public static function coolTextFile(path:String):Array<String>
	{
		var daList:String = null;
		#if (sys && MODS_ALLOWED)
		if (FileSystem.exists(path))
			daList = File.getContent(path);
		#else
		if (Assets.exists(path))
			daList = Assets.getText(path);
		#end
		return daList != null ? listFromString(daList) : [];
	}

	inline public static function colorFromString(color:String):FlxColor
	{
		var hideChars:EReg = ~/[\t\n\r]/;
		var color:String = hideChars.split(color).join('').trim();
		if (color.startsWith('0x'))
			color = color.substring(color.length - 6);

		var colorNum:Null<FlxColor> = FlxColor.fromString(color);
		if (colorNum == null)
			colorNum = FlxColor.fromString('#$color');
		return colorNum != null ? colorNum : FlxColor.WHITE;
	}

	inline public static function listFromString(string:String):Array<String>
	{
		final daList:Array<String> = string.trim().split('\n');
		return [for (i in 0...daList.length) daList[i].trim()];
	}

	public static function floorDecimal(value:Float, decimals:Int):Float
	{
		if (decimals < 1)
			return Math.floor(value);

		var tempMult:Float = 1;
		for (i in 0...decimals)
			tempMult *= 10;

		return Math.floor(value * tempMult) / tempMult;
	}

	public static function dominantColor(sprite:flixel.FlxSprite):Int
	{
		var countByColor:Map<Int, Int> = [];
		sprite.useFramePixels = true;
		for (col in 0...sprite.frameWidth)
		{
			for (row in 0...sprite.frameHeight)
			{
				var colorOfThisPixel:Int = sprite.framePixels.getPixel32(col, row);
				if (colorOfThisPixel != 0)
				{
					if (countByColor.exists(colorOfThisPixel))
					{
						countByColor[colorOfThisPixel] = countByColor[colorOfThisPixel] + 1;
					}
					else if (countByColor[colorOfThisPixel] != 13520687 - (2 * 13520687))
					{
						countByColor[colorOfThisPixel] = 1;
					}
				}
			}
		}
		var maxCount = 0;
		var maxKey:Int = 0; // after the loop this will store the max color
		countByColor[flixel.util.FlxColor.BLACK] = 0;
		for (key in countByColor.keys())
		{
			if (countByColor[key] >= maxCount)
			{
				maxCount = countByColor[key];
				maxKey = key;
			}
		}
		sprite.useFramePixels = false;
		return maxKey;
	}

	/**
		Funny handler for `Application.current.window.alert` that *doesn't* crash on Linux and shit.

		@param message Message of the error.
		@param title Title of the error.

		@author Leather128
	**/
	public static function coolError(message:Null<String> = null, title:Null<String> = null):Void
	{
		#if !linux
		lime.app.Application.current.window.alert(message, title);
		#else
		trace(title + " - " + message, ERROR);

		final text:FlxText = new FlxText(8, 0, 1280, title + " - " + message, 24);
		text.color = FlxColor.RED;
		text.borderSize = 1.5;
		text.borderColor = FlxColor.BLACK;
		text.scrollFactor.set();
		text.cameras = [FlxG.cameras.list[FlxG.cameras.list.length - 1]];

		FlxG.state.add(text);

		FlxTween.tween(text, {alpha: 0, y: 8}, 5, {
			onComplete: function(_)
			{
				FlxG.state.remove(text);
				text.destroy();
			}
		});
		#end
	}

	public static function numberArray(max:Int, ?min = 0):Array<Int>
	{
		return [for (i in min...max) i];
	}

	public static function browserLoad(site:String)
	{
		#if linux
		Sys.command('/usr/bin/xdg-open', [site]);
		#else
		FlxG.openURL(site);
		#end
	}

	public static function getNoteAmount(song:SwagSong):Int
	{
		var total:Int = 0;
		for (section in song.notes) total += section.sectionNotes.length;

		return total;
	}

	static final attachedEffects:haxe.ds.ObjectMap<{}, Array<Effect>> = new haxe.ds.ObjectMap();

	static function trackEffect(target:Dynamic, effect:Dynamic):Void
	{
		if (!Std.isOfType(effect, Effect)) return;
		var list = attachedEffects.get(target);
		if (list == null)
		{
			list = [];
			attachedEffects.set(target, list);
		}
		if (!list.contains(effect)) list.push(effect);
		(cast effect : Effect).resumeUpdates();
	}

	static function replaceTracked(target:Dynamic, effect:Dynamic):Void
	{
		final previous = attachedEffects.get(target);
		attachedEffects.remove(target);
		trackEffect(target, effect);
		if (previous != null)
			for (old in previous) suspendIfUnused(old);
	}

	static function untrackEffect(target:Dynamic, effect:Dynamic):Void
	{
		final list = attachedEffects.get(target);
		if (list != null)
		{
			list.remove(effect);
			if (list.length == 0) attachedEffects.remove(target);
		}
		suspendIfUnused(effect);
	}

	static function untrackAll(target:Dynamic):Void
	{
		final list = attachedEffects.get(target);
		if (list == null) return;
		attachedEffects.remove(target);
		for (effect in list) suspendIfUnused(effect);
	}

	static function suspendIfUnused(effect:Dynamic):Void
	{
		if (!Std.isOfType(effect, Effect)) return;
		for (list in attachedEffects)
			if (list.contains(effect)) return;
		(cast effect : Effect).suspendUpdates();
	}

	public static function clearShaderTracking():Void
		attachedEffects.clear();
	
	public static function addShaderToCamera(cam:String, effect:Dynamic):Bool
	{
		if (cam == null)    { trace('[addShader] cam is null, ignoring'); return false; }
		if (effect == null) { trace('[addShader] effect is null for cam "$cam", ignoring'); return false; }

		final shaderObj:Dynamic = Reflect.getProperty(effect, 'shader');
		if (!Std.isOfType(shaderObj, FlxShader))
		{
			trace('[addShader] cam "$cam": ${ShaderUtil.describe(effect)} has no usable "shader" field');
			return false;
		}

		if (ShaderUtil.isCameraAlias(cam))
		{
			final camera = ShaderUtil.getCamera(cam);
			final added = ShaderUtil.addToCamera(camera, cast shaderObj);
			if (added) trackEffect(camera, effect);
			return added;
		}

		final target:Dynamic = resolveShaderTarget(cam);
		if (!Std.isOfType(target, FlxSprite))
		{
			trace('[addShader] "$cam" is not a camera alias or a sprite, ignoring');
			return false;
		}

		(cast target : FlxSprite).shader = cast shaderObj;
		replaceTracked(target, effect);
		return true;
	}

	// shared by add + clear so unknown names behave the same way in both
	static function resolveCamera(cam:String, tag:String):FlxCamera
	{
		if (ShaderUtil.isCameraAlias(cam)) return ShaderUtil.getCamera(cam);

		final game = PlayState.instance;
		if (game == null)
		{
			trace('[$tag] PlayState.instance is null, using first camera in the list.');
			return FlxG.cameras.list[0];
		}

		trace('[$tag] unknown cam "$cam", falling back to camGame');
		return game.camGame;
	}

	public static function removeShaderFromCamera(cam:String, ?effect:Dynamic):Bool
	{
		if (cam == null) { trace('[removeShader] cam is null, ignoring'); return false; }

		if (effect == null)
		{
			final msg = '[removeShader] no effect given for cam "$cam", falling back to clearing ALL shaders from it';
			trace(msg);
			#if LUA_ALLOWED
			if (PlayState.instance != null) PlayState.instance.addTextToDebug(msg, FlxColor.YELLOW);
			#end
			return clearShaderFromCamera(cam);
		}

		final effectName = ShaderUtil.describe(effect);
		final shaderObj:Dynamic = Reflect.getProperty(effect, 'shader');

		if (ShaderUtil.isCameraAlias(cam))
		{
			final camera = ShaderUtil.getCamera(cam);
			final removed = ShaderUtil.removeFromCamera(camera, shaderObj, cam, effectName);
			if (removed) untrackEffect(camera, effect);
			return removed;
		}

		final target = resolveShaderTarget(cam);
		final cleared = ShaderUtil.clearObjectShader(target, cam, effectName);
		if (cleared) untrackAll(target);
		return cleared;
	}

	public static function clearShaderFromCamera(cam:String):Bool
	{
		if (cam == null) { trace('[clearShaders] cam is null, ignoring'); return false; }
		final camera = resolveCamera(cam, 'clearShaders');
		final cleared = ShaderUtil.clearCamera(camera);
		if (cleared) untrackAll(camera);
		return cleared;
	}

	static function resolveShaderTarget(name:String):Dynamic
	{
		final game = PlayState.instance;
		if (game == null) return null;
		return game.getLuaObject(name) ?? Reflect.getProperty(game, name);
	}

	/** Quick Function to Fix Save Files for Flixel 5
		if you are making a mod, you are gonna wanna change "ShadowMario" to something else
		so Base Psych saves won't conflict with yours
		@BeastlyGabi
	**/
	@:access(flixel.util.FlxSave.validate)
	inline public static function getSavePath():String
	{
		final company:String = FlxG.stage.application.meta.get('company');
		return '$company/${flixel.util.FlxSave.validate(FlxG.stage.application.meta.get('file'))}';
	}

	public static function setTextBorderFromString(text:FlxText, border:String)
	{
		switch (border.toLowerCase().trim())
		{
			case 'shadow':
				text.borderStyle = SHADOW;
			case 'outline':
				text.borderStyle = OUTLINE;
			case 'outline_fast', 'outlinefast':
				text.borderStyle = OUTLINE_FAST;
			default:
				text.borderStyle = NONE;
		}
	}

	public static function showPopUp(message:String, title:String):Void
	{
		#if (!ios || !iphonesim)
		try
		{
			lime.app.Application.current.window.alert(message, title);
		}
		catch (e:Dynamic)
			trace('$title - $message');
		#else
		trace('$title - $message');
		#end
	}
}
