package debug;

import debug.mem.GetTotalMemory;
import lime.system.System as LimeSystem;
import openfl.events.Event;
import openfl.filters.DropShadowFilter;
import openfl.text.TextField;
import openfl.text.TextFormat;
import openfl.text.TextFormatAlign;

class FPSCounter extends TextField
{
  public var currentFPS(default, null):Float;
  
  /*
   * The current memory usage (WARNING: This might NOT your total memory usage, rather it might show the garbage collector memory if you aren't running on a C++ platform.)
   */
  public var memory(get, never):Float;

  inline function get_memory():Float
    return GetTotalMemory.getCurrentRSS();

  var mempeak(get, never):Float;

  inline function get_mempeak():Float
    return GetTotalMemory.getPeakRSS();

  @:noCompletion private var times:Array<Float>;
  private var deltaTimeout:Float = 0;
  private var _previousTime:Float = 0;

  public var align(default, set):TextFormatAlign;

  var outlineFilters:Array<openfl.filters.BitmapFilter> = [for (i in 0...4) new DropShadowFilter(1, i * 90, 0x000000, 1, 0, 0, 1, 1)];

  public function new(x:Float = 10, y:Float = 10, color:Int = 0x00000000)
  {
    super();

    this.x = x;
    this.y = y;

    currentFPS = 0;
    selectable = false;
    mouseEnabled = false;
    defaultTextFormat = new TextFormat(OpenFlAssets.getFont("assets/fonts/vcr.ttf").fontName, 14, color);
    autoSize = LEFT;
    multiline = true;
    text = "FPS: 0";

    _previousTime = Main.getTime();
    times = [];

    applyOutline(ClientPrefs.fpsOutline);

    FlxG.signals.gameResized.add(function(w, h) {
      align = align;
    });

    addEventListener(Event.ADDED_TO_STAGE, (e:Event) -> {
      if (align == null) align = #if mobile CENTER #else LEFT #end;
    });

    addEventListener(Event.ENTER_FRAME, onEnterFrame);
  }

  var timeColor:Float = 0.0;
  var _lastRainbowPhase:Float = -1.0;

  // Event Handlers
  private function onEnterFrame(e:Event):Void
  {
    if (!ClientPrefs.showFPS) return;

    final now = Main.getTime();
    final deltaTime = Math.max(now - _previousTime, 0);
    _previousTime = now;
    times.push(now);
		// shift() is a memmove, at something like 5k fps that's a lot of them per second
		var old = 0;
		while(old < times.length && times[old] < now - 1000) old++;
		if(old > 0) times.splice(0, old);

    if (deltaTimeout >= 1000 / ClientPrefs.fpsRate)
    {
      currentFPS = times.length;
      currentFPS = Math.min(currentFPS, FlxG.drawFramerate);

      updateText();
      deltaTimeout = 0;
    } else deltaTimeout += deltaTime;

    updateColors();
  }

  public dynamic function updateColors():Void
  {
    if (ClientPrefs.ffmpegMode) return;

    if (ClientPrefs.rainbowFPS)
    {
      timeColor = (timeColor % 360.0) + (1.0 / (ClientPrefs.framerate / 120));
      if (timeColor != _lastRainbowPhase)
      {
        _lastRainbowPhase = timeColor;
        var newColor:Int = FlxColor.fromHSB(timeColor, 1, 1);
        if (newColor != textColor) textColor = newColor;
      }
    } else if (!ClientPrefs.uncappedFPS)
    {
      var newColor:Int = textColor;
      if (currentFPS <= ClientPrefs.framerate / 4) newColor = 0xFFFF0000;
      else if (currentFPS <= ClientPrefs.framerate / 3) newColor = 0xFFFF8000;
      else if (currentFPS <= ClientPrefs.framerate / 2) newColor = 0xFFFFFF00;
      else newColor = 0xFFFFFFFF;

      if (newColor != textColor) textColor = newColor;
    }
  }

  public dynamic function updateText():Void // so people can override it in hscript
  {
    text = "FPS: " + (ClientPrefs.ffmpegMode ? ClientPrefs.targetFPS : Math.round(currentFPS));
    if (ClientPrefs.ffmpegMode) text += " (Rendering Mode)";

    if (ClientPrefs.showRamUsage) text += "\nMemory: "
      + MemoryUtil.formatMemory(memory)
      + (ClientPrefs.showMaxRamUsage ? " / " + MemoryUtil.formatMemory(mempeak) : "");
    if (ClientPrefs.debugInfo)
    {
      text += '\nCurrent state: ${Type.getClassName(Type.getClass(FlxG.state))}';
      if (FlxG.state.subState != null) text += '\nCurrent substate: ${Type.getClassName(Type.getClass(FlxG.state.subState))}';
      if (LimeSystem.platformName == LimeSystem.platformVersion
        || LimeSystem.platformVersion == null) text += '\nOS: ${LimeSystem.platformName}' #if cpp + ' ${PlatformUtil.getArch()}' #end;
    else
      text += '\nOS: ${LimeSystem.platformName}' #if cpp + ' ${PlatformUtil.getArch()}' #end + ' - ${LimeSystem.platformVersion}';

      text += '\nVersion: ${MainMenuState.psychEngineJSVersion}' #if commit + '(Commit ${MainMenuState.gitCommit})' #end;
    }
  }

  @:noCompletion
  private function set_align(val)
  {
    return align = defaultTextFormat.align = switch (val)
    {
      default:
        this.x = 10;
        autoSize = LEFT;
        LEFT;

      case CENTER:
        this.x = (this.stage.stageWidth - this.textWidth) * 0.5;
        autoSize = CENTER;
        CENTER;

      case RIGHT:
        this.x = (this.stage.stageWidth - this.textWidth) - 10;
        autoSize = RIGHT;
        RIGHT;
    }
  }

  public function applyOutline(enabled:Bool = false)
  {
    filters = enabled ? outlineFilters : [];
  }
}
