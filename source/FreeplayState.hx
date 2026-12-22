package;

import WeekData;
import editors.ChartingState;
import flixel.addons.ui.FlxUIInputText;
import flixel.ui.FlxButton; // for formatting the note count
import music.MusicPlayer;

class FreeplayState extends MusicBeatState
{
  var songs:Array<SongMetadata> = [];

  private static var curSelected:Int = 0;

  var curDifficulty:Int = -1;

  private static var lastDifficultyName:String = '';

  var scoreBG:FlxSprite;
  var scoreText:FlxText;
  var searchText:FlxText;
  var diffText:FlxText;
  var lerpScore:Float = 0;
  var lerpRating:Float = 0;
  var intendedScore:Float = 0;
  var intendedRating:Float = 0;

  var bottomString:String;
  var bottomText:FlxText;
  var bottomBG:FlxSprite;

  private var grpSongs:FlxTypedGroup<Alphabet>;
  private var grpIcons:FlxTypedGroup<HealthIcon>;

  public static var curPlaying:Bool = false;

  var lerpSelected:Float = 0;

  var bg:FlxSprite;
  var intendedColor:Int;
  var colorTween:FlxTween;
  var missingTextBG:FlxSprite;
  var missingText:FlxText;
  var songSearchText:FlxUIInputText;
  var buttonTop:FlxButton;

  var player:MusicPlayer;

  var allSongs:Array<SongMetadata> = [];
  var allTexts:Array<Alphabet> = [];
  var allIcons:Array<HealthIcon> = [];
  var visibleStart:Int = 0;
  var visibleEnd:Int = 0;
  var layoutDirty:Bool = true;

  override function create()
  {
    Paths.clearStoredMemory();

    persistentUpdate = true;
    PlayState.isStoryMode = false;
    WeekData.reloadWeekFiles(false);

    #if DISCORD_ALLOWED
    // Updating Discord Rich Presence
    DiscordClient.changePresence("In the Menus", null);
    #end

    final accept:String = "ACCEPT";
    final reject:String = "BACK";

    if (WeekData.weeksList.length < 1)
    {
      FlxTransitionableState.skipNextTransIn = true;
      persistentUpdate = false;
      final msg:String = "NO WEEKS ADDED FOR FREEPLAY\n\nPress "
        + accept
        + " to go to the Week Editor Menu.\nPress "
        + reject
        + " to return to Main Menu.";
      FlxG.switchState(new ErrorState(msg, function() FlxG.switchState(new editors.WeekEditorState()), function() FlxG.switchState(new MainMenuState())));
      return;
    }

    for (i in 0...WeekData.weeksList.length)
    {
      if (weekIsLocked(WeekData.weeksList[i])) continue;

      final leWeek:WeekData = WeekData.weeksLoaded.get(WeekData.weeksList[i]);
      WeekData.setDirectoryFromWeek(leWeek);
      for (song in leWeek.songs)
      {
        var colors:Array<Int> = song[2];
        if (colors == null || colors.length < 3)
        {
          colors = [146, 113, 253];
        }
        addSong(song[0], i, song[1], FlxColor.fromRGB(colors[0], colors[1], colors[2]));
      }
    }
    Mods.loadTopMod();
    allSongs = songs.copy();

    //PRECACHING THE SCROLL SOUND SINCE ITS FREQUENTLY USED
    FlxG.sound.load(Paths.sound('scrollMenu'));

    #if PRELOAD_ALL
    if (!curPlaying) Conductor.changeBPM(TitleState.titleJSON.bpm);
    #end

    bg = new FlxSprite().loadGraphic(Paths.image('menuDesat'));
    bg.antialiasing = ClientPrefs.globalAntialiasing;
    add(bg);
    bg.screenCenter();

    grpSongs = new FlxTypedGroup<Alphabet>();
    add(grpSongs);
    grpIcons = new FlxTypedGroup<HealthIcon>();
    add(grpIcons);

    buildItems();

    scoreText = new FlxText(0, 5, FlxG.width - 6, "", 32);
    scoreText.setFormat(Paths.font("vcr.ttf"), 32, FlxColor.WHITE, RIGHT);

    scoreBG = new FlxSprite(scoreText.x - 6, 0).makeSolid(1, 66, 0xFF000000);
    scoreBG.alpha = 0.6;
    add(scoreBG);

    diffText = new FlxText(scoreBG.x, scoreText.y + 36, 0, "", 24);
    diffText.font = scoreText.font;
    add(diffText);
    add(scoreText);

    missingTextBG = new FlxSprite().makeSolid(FlxG.width, FlxG.height, FlxColor.BLACK);
    missingTextBG.alpha = 0.6;
    missingTextBG.visible = false;
    add(missingTextBG);

    missingText = new FlxText(50, 0, FlxG.width - 100, '', 24);
    missingText.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
    missingText.scrollFactor.set();
    missingText.visible = false;
    add(missingText);

    if (curSelected >= songs.length) curSelected = 0;
    bg.color = songs[curSelected].color;
    intendedColor = bg.color;

    lerpSelected = curSelected;

    if (lastDifficultyName == '')
    {
      lastDifficultyName = CoolUtil.defaultDifficulty;
    }
    curDifficulty = Math.round(Math.max(0, CoolUtil.defaultDifficulties.indexOf(lastDifficultyName)));

    MusicBeatState.windowNameSuffix = " - Freeplay Menu";

    bottomBG = new FlxSprite(0, FlxG.height - 26).makeSolid(FlxG.width, 26, 0xFF000000);
    bottomBG.alpha = 0.6;
    add(bottomBG);

    #if PRELOAD_ALL
    var leText:String = "Press SPACE to listen to the Song / Press CTRL to open the Gameplay Changers Menu / Press RESET to Reset your Score and Accuracy.";
    var size:Int = 16;
    #else
    var leText:String = "Press C to open the Gameplay Changers Menu / Press Y to Reset your Score and Accuracy.";
    var size:Int = 18;
    #end
    bottomString = leText;
    bottomText = new FlxText(bottomBG.x, bottomBG.y + 4, FlxG.width, leText, size);
    bottomText.setFormat(Paths.font("vcr.ttf"), size, FlxColor.WHITE, CENTER);
    bottomText.scrollFactor.set();
    add(bottomText);

    songSearchText = new FlxUIInputText(0, scoreBG.y + scoreBG.height + 5, 500, '', 16);
    songSearchText.x = FlxG.width - songSearchText.width;
    add(songSearchText);

    buttonTop = new FlxButton(0, songSearchText.y + songSearchText.height + 5, "", function() {
      checkForSongsThatMatch(songSearchText.text);
    });
    buttonTop.setGraphicSize(Std.int(songSearchText.width), 50);
    buttonTop.updateHitbox();
    buttonTop.label.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.BLACK, RIGHT);
    buttonTop.x = FlxG.width - buttonTop.width;
    add(buttonTop);

    searchText = new FlxText(975, 110, 100, "Search", 24);
    searchText.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.BLACK);
    add(searchText);

    player = new MusicPlayer(this);
    add(player);

    changeSelection();
    updateTexts();
    changeDiff();

    FlxG.mouse.visible = true;
    
    Paths.clearUnusedMemory();
    super.create();
  }

  var noResultsText:FlxText;
  var noResultsTimer:FlxTimer;
  function showNoResults()
  {
    if (noResultsText == null)
    {
      noResultsText = new FlxText(0, 0, 0, 'No songs found matching your query', 16);
      noResultsText.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
      noResultsText.scrollFactor.set();
      noResultsText.screenCenter(XY);
    }
    add(noResultsText);

    if (noResultsTimer == null) noResultsTimer = new FlxTimer();
    noResultsTimer.start(5, _ -> remove(noResultsText));
  }

  function filterSongs(query:String):Array<SongMetadata>
  {
    if (query == null || query.length == 0) return allSongs.copy();

    final lowered:String = query.toLowerCase();
    final matches:Array<SongMetadata> = [];
    for (song in allSongs)
      if (song.searchName.indexOf(lowered) != -1) matches.push(song);
    return matches;
  }

  function checkForSongsThatMatch(?start:String = '')
  {
    if (player.playingMusic) return;

    final matches:Array<SongMetadata> = filterSongs(start);
    if (matches.length == 0)
    {
      showNoResults();
      return;
    }

    noResultsTimer?.cancel();
    if (noResultsText != null) remove(noResultsText);
    applySongs(matches, songs[curSelected]);
  }

  function applySongs(newSongs:Array<SongMetadata>, keep:SongMetadata)
  {
    curPlaying = false;

    songs = newSongs;
    final keptIndex:Int = songs.indexOf(keep);
    curSelected = keptIndex != -1 ? keptIndex : 0;
    lerpSelected = curSelected;

    regenList();
  }

  override function closeSubState()
  {
    changeSelection(0, false);
    persistentUpdate = true;
    super.closeSubState();
  }

  override function destroy()
  {
    removeOldItems();
    noResultsTimer?.cancel();
    noResultsTimer = FlxDestroyUtil.destroy(noResultsTimer);
    if (noResultsText != null) remove(noResultsText);
    noResultsText = FlxDestroyUtil.destroy(noResultsText);

    super.destroy();
  }

  public function addSong(songName:String, weekNum:Int, songCharacter:String, color:Int)
  {
    songs.push(new SongMetadata(songName, weekNum, songCharacter, color));
  }

  function weekIsLocked(name:String):Bool
  {
    final leWeek:WeekData = WeekData.weeksLoaded.get(name);
    return (!leWeek.startUnlocked
      && leWeek.weekBefore.length > 0
      && (!StoryMenuState.weekCompleted.exists(leWeek.weekBefore) || !StoryMenuState.weekCompleted.get(leWeek.weekBefore)));
  }

  function removeOldItems()
  {
    grpSongs?.clear();
    grpIcons?.clear();

    for (song in allTexts) song?.destroy();
    for (icon in allIcons) icon?.destroy();

    allTexts.resize(0);
    allIcons.resize(0);
  }

  function regenList()
  {
    removeOldItems();
    visibleStart = visibleEnd = 0;
    highlightedIndex = -1;
    layoutDirty = true;

    buildItems();

    changeSelection(0, false);
    updateTexts();
    changeDiff();
  }

  function buildItems()
  {
    allTexts.resize(songs.length);
    allIcons.resize(songs.length);
  }

  function createItem(i:Int)
  {
    final songText:Alphabet = new Alphabet(90, 320, songs[i].songName, true);
    songText.targetY = i;
    songText.scaleX = Math.min(1, 980 / songText.width);
    songText.snapToPosition();
    songText.isMenuItem = false;
    songText.alpha = i == curSelected ? 1 : 0.6;
    allTexts[i] = songText;

    final previousDirectory:String = Mods.currentModDirectory;
    Mods.currentModDirectory = songs[i].folder;
    final icon:HealthIcon = new HealthIcon(songs[i].songCharacter);
    Mods.currentModDirectory = previousDirectory;
    icon.sprTracker = songText;
    icon.ID = i;
    icon.alpha = songText.alpha;
    allIcons[i] = icon;
  }

  function releaseItem(i:Int)
  {
    grpSongs.remove(allTexts[i], true);
    grpIcons.remove(allIcons[i], true);
    allTexts[i].destroy();
    allIcons[i].destroy();
    allTexts[i] = null;
    allIcons[i] = null;
  }

  public static var instPlaying:Int = -1;
  public static var vocals:FlxSound = null;
  public static var opponentVocals:FlxSound = null;

  var holdTime:Float = 0;
  var lastQuery:String = '';
  var lastShownScore:Int = -1;
  var lastShownRating:Int = -1;

  function refreshScoreText():Void
  {
    final ratingSplit:Array<String> = Std.string(Highscore.floorDecimal(lerpRating * 100, 2)).split('.');
    if (ratingSplit.length < 2) ratingSplit.push('');
    while (ratingSplit[1].length < 2) ratingSplit[1] += '0';

    scoreText.text = 'PERSONAL BEST: ' + Math.round(lerpScore) + ' (' + ratingSplit.join('.') + '%)';
    positionHighscore();
  }

  override function update(elapsed:Float)
  {
    if (FlxG.sound.music != null) Conductor.songPosition = FlxG.sound.music.time;

    if (FlxG.sound.music.volume < 0.7)
      FlxG.sound.music.volume += 0.5 * FlxG.elapsed;

    if (lerpScore != intendedScore || lerpRating != intendedRating)
    {
      lerpScore = FlxMath.lerp(intendedScore, lerpScore, Math.exp(-elapsed * 24));
      lerpRating = FlxMath.lerp(intendedRating, lerpRating, Math.exp(-elapsed * 12));

      if (Math.abs(lerpScore - intendedScore) <= 10) lerpScore = intendedScore;
      if (Math.abs(lerpRating - intendedRating) <= 0.01) lerpRating = intendedRating;
    }

    final shownScore:Int = Math.round(lerpScore);
    final shownRating:Int = Math.floor(lerpRating * 10000);
    if (shownScore != lastShownScore || shownRating != lastShownRating)
    {
      lastShownScore = shownScore;
      lastShownRating = shownRating;
      refreshScoreText();
    }

    var upP = controls.UI_UP_P;
    var downP = controls.UI_DOWN_P;
    var accepted = controls.ACCEPT;
    var space = FlxG.keys.justPressed.SPACE;
    var ctrl = FlxG.keys.justPressed.CONTROL;

    var shiftMult:Int = 1;
    if (FlxG.keys.pressed.SHIFT) shiftMult = 3;

    if (songSearchText != null && songSearchText.hasFocus && songSearchText.text != lastQuery)
    {
      lastQuery = songSearchText.text;
      checkForSongsThatMatch(lastQuery);
    }
    try
    {
      if (!songSearchText?.hasFocus)
      {
        if (!player.playingMusic)
        {
          if (songs.length > 1)
          {
            if (upP || downP)
            {
              changeSelection(upP ? -shiftMult : shiftMult);
              holdTime = 0;
            }
            if(FlxG.keys.justPressed.HOME || FlxG.keys.justPressed.END)
            {
              var newSelected = FlxG.keys.justPressed.END ? songs.length - 1 : 0;
              if (curSelected != newSelected) {
                curSelected = newSelected;
                changeSelection();
                holdTime = 0;
              }
            }
            if(FlxG.keys.justPressed.PAGEUP || FlxG.keys.justPressed.PAGEDOWN)
            {
              changeSelection(FlxG.keys.justPressed.PAGEDOWN ? 30 : -30);
              holdTime = 0;
            }

            if (controls.UI_DOWN || controls.UI_UP)
            {
              var checkLastHold:Int = Math.floor((holdTime - 0.5) * 10);
              holdTime += elapsed;
              var checkNewHold:Int = Math.floor((holdTime - 0.5) * 10);
              if (holdTime > 0.5 && checkNewHold - checkLastHold > 0)
              {
                changeSelection((checkNewHold - checkLastHold) * (controls.UI_UP ? -shiftMult : shiftMult));
                changeDiff();
              }
            }

            if (FlxG.mouse.wheel != 0)
            {
              FlxG.sound.play(Paths.sound('scrollMenu'), 0.2);
              changeSelection(-shiftMult * FlxG.mouse.wheel, false);
              changeDiff();
            }
          }

          if (controls.UI_LEFT_P) changeDiff(-1);
          else if (controls.UI_RIGHT_P) changeDiff(1);
          else if (upP || downP) changeDiff();
        }

        if (controls.BACK)
        {
          curPlaying = false;
          if (player.playingMusic)
          {
            FlxG.sound.music.stop();
            destroyFreeplayVocals();
            FlxG.sound.music.volume = 0;
            instPlaying = -1;

            player.playingMusic = false;
            player.switchPlayMusic();

            Paths.playMenuMusic(true);
            FlxTween.tween(FlxG.sound.music, {volume: 1}, 1);
          } else
          {
            persistentUpdate = false;
            if (colorTween != null)
            {
              colorTween.cancel();
            }
            FlxG.sound.play(Paths.sound('cancelMenu'));
            FlxG.switchState(MainMenuState.new);
            FlxG.mouse.visible = false;
          }
        }

        if (ctrl && !player.playingMusic)
        {
          persistentUpdate = false;
          openSubState(new GameplayChangersSubstate());
        } 
		else if (space)
        {
          function playSong()
          {
            #if PRELOAD_ALL
            destroyFreeplayVocals();
            FlxG.sound.music.volume = 0;
            Mods.currentModDirectory = songs[curSelected].folder;
            final poop:String = Highscore.formatSong(songs[curSelected].songName.toLowerCase(), curDifficulty);
            PlayState.SONG = Song.loadFromJson(poop, songs[curSelected].songName.toLowerCase());

            final diff:String = (PlayState.SONG.specialAudioName.length > 1 ? PlayState.SONG.specialAudioName : CoolUtil.difficulties[curDifficulty]).toLowerCase();

            if (PlayState.SONG.needsVoices)
            {
              vocals = new FlxSound();
              try
              {
                final playerVocals:String = getVocalFromCharacter(PlayState.SONG.player1);
                var loadedVocals:openfl.media.Sound = Paths.voices(PlayState.SONG.song, diff,
                  (playerVocals != null && playerVocals.length > 0) ? playerVocals : 'Player');
                if (loadedVocals == null) loadedVocals = Paths.voices(PlayState.SONG.song, diff);

                if (loadedVocals != null && loadedVocals.length > 0)
                {
                  vocals.loadEmbedded(loadedVocals);
                  FlxG.sound.list.add(vocals);
                  vocals.persist = vocals.looped = true;
                  vocals.volume = 0.8;
                  vocals.play();
                  vocals.pause();
                } else
                  vocals = FlxDestroyUtil.destroy(vocals);
              }
              catch (e:Dynamic)
              {
                vocals = FlxDestroyUtil.destroy(vocals);
              }

              opponentVocals = new FlxSound();
              try
              {
                // trace('please work...');
                final oppVocals:String = getVocalFromCharacter(PlayState.SONG.player2);
                final loadedVocals:openfl.media.Sound = Paths.voices(PlayState.SONG.song, diff,
                  (oppVocals != null && oppVocals.length > 0) ? oppVocals : 'Opponent');

                if (loadedVocals != null && loadedVocals.length > 0)
                {
                  opponentVocals.loadEmbedded(loadedVocals);
                  FlxG.sound.list.add(opponentVocals);
                  opponentVocals.persist = opponentVocals.looped = true;
                  opponentVocals.volume = 0.8;
                  opponentVocals.play();
                  opponentVocals.pause();
                  // trace('it worked yaaay!!');
                } 
				else
                  opponentVocals = FlxDestroyUtil.destroy(opponentVocals);
              }
              catch (e:Dynamic)
              {
                // trace('FUUUCK');
                opponentVocals = FlxDestroyUtil.destroy(opponentVocals);
              }
            }
            FlxG.sound.playMusic(Paths.inst(PlayState.SONG.song, diff), 0.7);
            if (vocals != null)
            {
              vocals.play();
              vocals.persist = true;
              vocals.looped = true;
              vocals.volume = 0.7;
            }
            instPlaying = curSelected;
            curPlaying = true;
            #end

            player.playingMusic = true;
            player.curTime = 0;
            player.switchPlayMusic();
            player.pauseOrResume(true);
          }
          function songJsonPopup()
          { // you pressed space, but the song's ogg files don't exist
            final poop:String = Highscore.formatSong(songs[curSelected].songName.toLowerCase(), curDifficulty);
            trace(poop + '\'s .ogg does not exist!');
            FlxG.sound.play(Paths.sound('invalidJSON'));
            FlxG.camera.shake(0.05, 0.05);
            final funnyText = new FlxText(12, FlxG.height - 24, 0, "Invalid Song!");
            funnyText.scrollFactor.set();
            funnyText.screenCenter();
            funnyText.x = 5;
            funnyText.y = FlxG.height / 2 - 64;
            funnyText.setFormat("vcr.ttf", 64, FlxColor.RED, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
            add(funnyText);
            FlxTween.tween(funnyText, {alpha: 0}, 0.9,
              {
                onComplete: _ -> {
                  remove(funnyText, true);
                  funnyText.destroy();
                }
              });
          }
          final poop:String = Highscore.formatSong(songs[curSelected].songName.toLowerCase(), curDifficulty);
          final songLowercase:String = Paths.formatToSongPath(songs[curSelected].songName);
          #if MODS_ALLOWED
          if (instPlaying != curSelected && !player.playingMusic)
          {
            if (sys.FileSystem.exists(Paths.inst(songLowercase, CoolUtil.difficulties[curDifficulty].toLowerCase()))
              || sys.FileSystem.exists(Paths.json(songLowercase + '/' + poop))
              || sys.FileSystem.exists(Paths.modsJson(songLowercase + '/' + poop))) playSong();
            else
              songJsonPopup();
          }
          #else
          if (instPlaying != curSelected && !player.playingMusic)
          {
            if (OpenFlAssets.exists(Paths.inst(songLowercase + '/' + poop, CoolUtil.difficulties[curDifficulty].toLowerCase()))
              || OpenFlAssets.exists(Paths.json(songLowercase + '/' + poop))) playSong();
            else
              songJsonPopup();
          }
          #end else if (instPlaying == curSelected && player.playingMusic)
        {
          player.pauseOrResume(!player.playing);
        }
        } else if (accepted && !player.playingMusic)
        {
          persistentUpdate = false;

          var songLowercase:String = Paths.formatToSongPath(songs[curSelected].songName);
          var poop:String = Highscore.formatSong(songLowercase, curDifficulty);
          var songDifficulty:String = CoolUtil.difficulties[curDifficulty].toLowerCase();
          var jsonPath:String = songLowercase + '/' + poop;

          CoolUtil.currentDifficulty = CoolUtil.difficultyString();

          final jsonExists =
            sys.FileSystem.exists(Paths.modsJson(jsonPath))
            || sys.FileSystem.exists(Paths.json(jsonPath));

          final instExists = sys.FileSystem.exists(Paths.inst(songLowercase, songDifficulty, true));

          switch ([jsonExists, instExists])
          {
            case [true, true]: // Both exist
              PlayState.SONG = Song.loadFromJson(poop, songLowercase);
              PlayState.storyDifficulty = curDifficulty;
              PlayState.isStoryMode = PlayState.wasOriginallyFreeplay = ClientPrefs.alwaysTriggerCutscene;

			  #if (debug || !LESS_NOISE)
              trace('CURRENT WEEK: ' + WeekData.getWeekFileName());
			  #end

              colorTween?.cancel();

              curPlaying = false;

              @:privateAccess
              if(PlayState._lastLoadedModDirectory != Mods.currentModDirectory)
              {
                trace('CHANGED MOD DIRECTORY, RELOADING STUFF');
                Paths.freeGraphicsFromMemory();
              }
              
              LoadingState.loadAndSwitchState(FlxG.keys.pressed.SHIFT ? ChartingState.new : PlayState.new);

              FlxG.sound.music.volume = 0;
              FlxG.mouse.visible = false;
              destroyFreeplayVocals();

            case [false, true]: // Inst exists, JSON doesn't
              CoolUtil.coolError(
                "You're missing " + poop + ".json!\n"
                + "Maybe you misspelled the folder by accident.\nTry making them match.",
                "JS Engine Anti-Crash Tool"
              );

            case [true, false]: // JSON exists, Inst doesn't
              CoolUtil.coolError(
                "Your song doesn't have an Inst.ogg, check the folder name in 'songs'!",
                "JS Engine Anti-Crash Tool"
              );

            case [false, false]: // Neither exists
              CoolUtil.coolError(
                "You're missing the JSON and Inst files for " + poop + "!\n"
                + "Maybe try fixing its name in weeks/" + WeekData.getWeekFileName() + "?",
                "JS Engine Anti-Crash Tool"
              );
          }
        } 
		else if (controls.RESET && !player.playingMusic)
        {
          persistentUpdate = false;
          openSubState(new ResetScoreSubState(songs[curSelected].songName, curDifficulty, songs[curSelected].songCharacter));
          FlxG.sound.play(Paths.sound('scrollMenu'));
        }
      }
    }
    catch (e) {}

    updateTexts(elapsed);
    super.update(elapsed);
  }

  function getVocalFromCharacter(char:String)
  {
    try
    {
      var path:String = Paths.getPath('characters/$char.json', TEXT);
      #if MODS_ALLOWED
      var character:Dynamic = Json.parse(File.getContent(path));
      #else
      var character:Dynamic = Json.parse(Assets.getText(path));
      #end
      return character.vocals_file;
    }
    catch (e:Dynamic) {}
    return null;
  }

  public static function destroyFreeplayVocals()
  {
    if (vocals != null) vocals.stop();
    vocals = FlxDestroyUtil.destroy(vocals);

    if (opponentVocals != null) opponentVocals.stop();
    opponentVocals = FlxDestroyUtil.destroy(opponentVocals);
  }

  function changeDiff(change:Int = 0)
  {
    if (player.playingMusic) return;

    curDifficulty += change;

    if (curDifficulty < 0) curDifficulty = CoolUtil.difficulties.length - 1;
    if (curDifficulty >= CoolUtil.difficulties.length) curDifficulty = 0;

    lastDifficultyName = CoolUtil.difficulties[curDifficulty];

    intendedScore = Highscore.getScore(songs[curSelected].songName, curDifficulty);
    intendedRating = Highscore.getRating(songs[curSelected].songName, curDifficulty);

    PlayState.storyDifficulty = curDifficulty;
    diffText.text = '< ' + CoolUtil.difficultyString() + ' >';
    positionHighscore();
  }

  var highlightedIndex:Int = -1;

  function setItemAlpha(i:Int, alpha:Float)
  {
    if (i < 0 || i >= allTexts.length || allTexts[i] == null) return;
    allTexts[i].alpha = allIcons[i].alpha = alpha;
  }

  function highlight(index:Int)
  {
    if (highlightedIndex == index) return;
    setItemAlpha(highlightedIndex, 0.6);
    setItemAlpha(index, 1);
    highlightedIndex = index;
  }

  var difficultyCache:Map<String, Array<String>> = [];

  function buildDifficultiesFor(index:Int):Array<String>
  {
    var result:Array<String> = CoolUtil.defaultDifficulties.copy();

    final diffStr:String = WeekData.getCurrentWeek().difficulties;
    if (diffStr != null && diffStr.trim().length > 0)
    {
      final parsed:Array<String> = [for (d in diffStr.split(',')) d.trim()].filter(d -> d.length > 0);
      if (parsed.length > 0) result = parsed;
    }

    final name:String = songs[index].songName.toLowerCase();
    if (ClientPrefs.JSEngineRecharts && Song.hasDifficulty(name, 'jshard')) result.push('jshard');

    if (CoolUtil.defaultSongs.contains(name) && Song.hasDifficulty(name, 'erect'))
    {
      result.push('erect');
      result.push('nightmare');
    }

    if (name == 'darnell')
    {
      result.push('bf');
      if (ClientPrefs.JSEngineRecharts) result.push('jsbf');
    }

    return result;
  }

  function getDifficultiesFor(index:Int):Array<String>
  {
    final key:String = songs[index].songName.toLowerCase() + '|' + songs[index].week;
    var cached:Array<String> = difficultyCache.get(key);
    if (cached == null)
    {
      cached = buildDifficultiesFor(index);
      difficultyCache.set(key, cached);
    }
    return cached;
  }

  var prevSelectedDirectory:String = '';
  function changeSelection(change:Int = 0, playSound:Bool = true)
  {
    if (player.playingMusic) return;

    curSelected += change;

    if (curSelected < 0) curSelected = songs.length - 1;
    if (curSelected >= songs.length) curSelected = 0;

    final newColor:Int = songs[curSelected].color;
    if (newColor != intendedColor)
    {
      if (colorTween != null)
      {
        colorTween.cancel();
      }
      intendedColor = newColor;
      colorTween = FlxTween.color(bg, 1, bg.color, intendedColor,
      {
        onComplete: function(twn:FlxTween) {
          colorTween = null;
        }
      });
    }

    intendedScore = Highscore.getScore(songs[curSelected].songName, curDifficulty);
    intendedRating = Highscore.getRating(songs[curSelected].songName, curDifficulty);

		highlight(curSelected);

    Mods.currentModDirectory = songs[curSelected].folder;
    PlayState.storyWeek = songs[curSelected].week;
    if (prevSelectedDirectory != Mods.currentModDirectory)
    {
      prevSelectedDirectory = Mods.currentModDirectory;
    }
    if (playSound) FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);

    CoolUtil.difficulties = getDifficultiesFor(curSelected);

    curDifficulty = CoolUtil.difficulties.contains(CoolUtil.defaultDifficulty)
      ? Math.round(Math.max(0, CoolUtil.defaultDifficulties.indexOf(CoolUtil.defaultDifficulty)))
      : 0;

    final newPos:Int = CoolUtil.difficulties.indexOf(lastDifficultyName);
    if (newPos > -1) curDifficulty = newPos;
  }

  private function positionHighscore()
  {
    final backgroundWidth:Float = scoreText.textField.textWidth + 4 + 12;
    scoreBG.scale.x = backgroundWidth;
    scoreBG.x = FlxG.width - (backgroundWidth / 2);
    diffText.x = Std.int(scoreBG.x + (scoreBG.width / 2));
    diffText.x -= diffText.width / 2;
  }

  function setVisibleRange(newStart:Int, newEnd:Int)
  {
    for (i in visibleStart...visibleEnd)
    {
      if (i >= newStart && i < newEnd) continue;
      releaseItem(i);
    }
    for (i in newStart...newEnd)
    {
      if (i >= visibleStart && i < visibleEnd) continue;
      createItem(i);
      grpSongs.add(allTexts[i]);
      grpIcons.add(allIcons[i]);
    }
    visibleStart = newStart;
    visibleEnd = newEnd;
  }

  final _drawDistance:Int = 5;
  final _snapDistance:Float = 50;
  public function updateTexts(elapsed:Float = 0.0)
  {
    if (lerpSelected == curSelected && !layoutDirty) return;

    if (Math.abs(curSelected - lerpSelected) > _snapDistance)
      lerpSelected = curSelected;
    else
      lerpSelected = FlxMath.lerp(curSelected, lerpSelected, Math.exp(-elapsed * 9.6));
    if (Math.abs(lerpSelected - curSelected) < 0.001) lerpSelected = curSelected;
    
    layoutDirty = false;

    final min:Int = Std.int(Math.max(0, Math.floor(lerpSelected - _drawDistance)));
    final max:Int = Std.int(Math.min(songs.length, Math.ceil(lerpSelected + _drawDistance) + 1));
    setVisibleRange(min, max);

    for (i in min...max)
    {
      final item:Alphabet = allTexts[i];
      item.x = ((item.targetY - lerpSelected) * item.distancePerItem.x) + item.startPosition.x;
      item.y = ((item.targetY - lerpSelected) * 1.3 * item.distancePerItem.y) + item.startPosition.y;
    }
  }
}

class SongMetadata
{
  public var songName:String = "";
  public var searchName:String = "";
  public var week:Int = 0;
  public var songCharacter:String = "";
  public var color:Int = -7179779;
  public var folder:String = "";

  public function new(song:String, week:Int, songCharacter:String, color:Int)
  {
    this.songName = song;
    this.searchName = song.toLowerCase();
    this.week = week;
    this.songCharacter = songCharacter;
    this.color = color;
    this.folder = Mods.currentModDirectory;
    if (this.folder == null) this.folder = '';
  }
}
