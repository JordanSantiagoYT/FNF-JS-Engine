package backend.ui;

import flixel.util.FlxDestroyUtil;

// A Simple Prompt with "OK" and "Cancel" that covers most case usages
class Prompt extends BasePrompt
{
	var yesFunction:Void->Void;
	var noFunction:Void->Void;
	var _yesTxt:String = 'OK';
	var _noTxt:String = 'Cancel';
	var accepted:Bool = false;
	public function new(title:String, yesFunction:Void->Void, ?noFunction:Void->Void, ?acceptByDefault:Bool, ?_yesTxt:String, ?_noTxt:String)
	{
		if(_yesTxt != null) this._yesTxt = _yesTxt;
		if(_noTxt != null) this._noTxt = _noTxt;
		this.yesFunction = yesFunction;
		this.noFunction = noFunction;
		if (acceptByDefault) {
			accepted = true;
			yesFunction();
		}
		super(title, promptCreate);
	}

	function promptCreate(_)
	{
		var btnY = 390;
		var btn:PsychUIButton = new PsychUIButton(0, btnY, _yesTxt, function() {
			accepted = true;
			yesFunction();
			close();
		});
		btn.normalStyle.bgColor = FlxColor.RED;
		btn.normalStyle.textColor = FlxColor.WHITE;
		btn.screenCenter(X);
		btn.x -= 100;
		btn.cameras = cameras;
		btn.scrollFactor.set();
		add(btn);

		var btn:PsychUIButton = new PsychUIButton(0, btnY, _noTxt, close);
		btn.screenCenter(X);
		btn.x += 100;
		btn.cameras = cameras;
		btn.scrollFactor.set();
		add(btn);
	}

	override function create()
	{
		if (accepted) {
			close();
			return;
		}
		super.create();
	}

	override function close()
	{
		if(noFunction != null && !accepted) noFunction();
		super.close();
	}
}

class BasePrompt extends MusicBeatSubstate
{
	var _sizeX:Float = 0;
	var _sizeY:Float = 0;
	var _title:String;

	public var onCreate:BasePrompt->Void;
	public var onUpdate:BasePrompt->Float->Void;
	public function new(?sizeX:Float = 420, ?sizeY:Float = 160, title:String, ?onCreate:BasePrompt->Void, ?onUpdate:BasePrompt->Float->Void)
	{
		this._sizeX = sizeX;
		this._sizeY = sizeY;
		this._title = title;
		this.onCreate = onCreate;
		this.onUpdate = onUpdate;
		super();
	}

	public var bg:FlxSprite;
	public var titleText:FlxText;
	override function create()
	{
		cameras = [FlxG.cameras.list[FlxG.cameras.list.length - 1]];
		bg = new FlxSprite().makeGraphic(1, 1, FlxColor.BLACK);
		bg.alpha = 0.8;
		bg.scale.set(_sizeX, _sizeY);
		bg.updateHitbox();
		bg.screenCenter();
		bg.cameras = cameras;
		bg.scrollFactor.set();
		add(bg);
		
		titleText = new FlxText(0, bg.y + 30, 400, _title, 16);
		titleText.screenCenter(X);
		titleText.alignment = CENTER;
		titleText.cameras = cameras;
		titleText.scrollFactor.set();
		add(titleText);
		
		if(onCreate != null)
			onCreate(this);
		super.create();

		playIntro();
	}

	var _introTween:FlxTween;

	function playIntro(duration:Float = 0.5, offset:Float = 40)
	{
		var sprites:Array<FlxSprite> = [for (member in members) if (member is FlxSprite) cast member];
		var baseYs:Array<Float> = [for (sprite in sprites) sprite.y];
		var alphas:Array<Float> = [for (sprite in sprites) sprite.alpha];

		function apply(progress:Float)
		{
			for (i => sprite in sprites)
			{
				sprite.y = baseYs[i] + offset * (1 - progress);
				sprite.alpha = alphas[i] * Math.max(progress, 0.001);
			}
		}

		apply(0);
		_introTween = FlxTween.num(0, 1, duration, {ease: FlxEase.expoOut}, apply);
	}

	var _blockInput:Float = 0.1;
	override function update(elapsed:Float)
	{
		super.update(elapsed);

		_blockInput = Math.max(0, _blockInput - elapsed);
		if(_blockInput <= 0 && FlxG.keys.justPressed.ESCAPE)
		{
			close();
			return;
		}

		if(onUpdate != null)
			onUpdate(this, elapsed);
	}

	override function destroy()
	{
		if(_introTween != null) _introTween.cancel();
		for (member in members) FlxDestroyUtil.destroy(member);
		super.destroy();
	}
}