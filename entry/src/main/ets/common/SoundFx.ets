import { media } from '@kit.MediaKit';
import { audio } from '@kit.AudioKit';
import { common } from '@kit.AbilityKit';

export class SoundFx {
  private static pool: media.SoundPool | undefined = undefined;
  private static ids: number[] = [-1, -1, -1, -1];
  private static files: string[] = ['exit.mp3', 'open.mp3', 'click.mp3', 'upgrade.mp3'];

  static async init(context: common.Context): Promise<void> {
    if (SoundFx.pool !== undefined) {
      return;
    }
    try {
      const info: audio.AudioRendererInfo = {
        usage: audio.StreamUsage.STREAM_USAGE_MUSIC,
        rendererFlags: 0
      };
      const pool: media.SoundPool = await media.createSoundPool(4, info);
      for (let i = 0; i < SoundFx.files.length; i++) {
        const raw = await context.resourceManager.getRawFd(SoundFx.files[i]);
        SoundFx.ids[i] = await pool.load(raw.fd, raw.offset, raw.length);
      }
      SoundFx.pool = pool;
    } catch (e) {
      console.error('SoundFx.init failed: ' + JSON.stringify(e));
    }
  }

  static play(effect: number): void {
    const pool = SoundFx.pool;
    if (pool === undefined || effect < 1 || effect > 4) {
      return;
    }
    const id: number = SoundFx.ids[effect - 1];
    if (id < 0) {
      return;
    }
    pool.play(id).catch((e: Error) => console.error('SoundFx.play failed: ' + e.message));
  }

  static release(): void {
    SoundFx.pool?.release();
    SoundFx.pool = undefined;
  }
}