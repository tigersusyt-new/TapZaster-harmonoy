import { media } from '@kit.MediaKit';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { SAVEMEM } from './SAVEMEM';
import { SaveSys } from './SaveSys';

export class MusicPlayer {
  private static files: string[] = [
    'music/music1.mp3',
    'music/music2.mp3',
    'music/music3.mp3',
    'music/music5.mp3',
    'music/music6.mp3',
    'music/music7.mp3'
  ];

  private static context: common.Context | undefined = undefined;
  private static player: media.AVPlayer | undefined = undefined;
  private static state: string = 'idle';
  private static gen: number = 0;
  private static muteLoaded: boolean = false;

  static async start(context: common.Context): Promise<void> {
    MusicPlayer.context = context;
    if (!MusicPlayer.muteLoaded) {
      await SaveSys.loadMute();
      MusicPlayer.muteLoaded = true;
    }
    MusicPlayer.resume();
  }

  static pause(): void {
    const p = MusicPlayer.player;
    if (p !== undefined && MusicPlayer.state === 'playing') {
      p.pause();
    }
  }

  static resume(): void {
    if (SAVEMEM.MuteMjusic === 1) {
      return;
    }
    const p = MusicPlayer.player;
    if (p === undefined) {
      MusicPlayer.playNext();
    } else if (MusicPlayer.state === 'paused') {
      p.play();
    }
  }

  static reload(): void {
    MusicPlayer.playNext();
  }

  static async stop(): Promise<void> {
    MusicPlayer.gen++;
    await MusicPlayer.releasePlayer();
  }

  private static async releasePlayer(): Promise<void> {
    const p = MusicPlayer.player;
    MusicPlayer.player = undefined;
    MusicPlayer.state = 'idle';
    if (p !== undefined) {
      try {
        await p.release();
      } catch (e) {
        console.error('MusicPlayer release failed: ' + JSON.stringify(e));
      }
    }
  }

  private static async playNext(): Promise<void> {
    const ctx = MusicPlayer.context;
    if (ctx === undefined || SAVEMEM.MuteMjusic === 1 || MusicPlayer.files.length === 0) {
      return;
    }
    MusicPlayer.gen++;
    const myGen: number = MusicPlayer.gen;
    await MusicPlayer.releasePlayer();

    try {
      const idx: number = Math.floor(Math.random() * MusicPlayer.files.length);
      SAVEMEM.NowPlaying = idx;

      const raw = await ctx.resourceManager.getRawFd(MusicPlayer.files[idx]);
      if (myGen !== MusicPlayer.gen) {
        return;
      }
      const p: media.AVPlayer = await media.createAVPlayer();
      if (myGen !== MusicPlayer.gen) {
        p.release();
        return;
      }

      p.on('stateChange', (state: string) => {
        if (myGen !== MusicPlayer.gen) {
          return;
        }
        MusicPlayer.state = state;
        if (state === 'initialized') {
          p.prepare();
        } else if (state === 'prepared') {
          p.play();
        } else if (state === 'completed') {
          MusicPlayer.playNext();
        }
      });
      p.on('error', (err: BusinessError) => {
        console.error('MusicPlayer error: ' + err.code + ' ' + err.message);
      });

      MusicPlayer.player = p;
      p.fdSrc = { fd: raw.fd, offset: raw.offset, length: raw.length };
    } catch (e) {
      console.error('MusicPlayer.playNext failed: ' + JSON.stringify(e));
    }
  }
}