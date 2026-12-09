import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { SAVEMEM } from './SAVEMEM';

export class SaveSys {
  private static store: preferences.Preferences | undefined = undefined;
  static lastSlot: number = 1;

  static async init(context: common.Context): Promise<void> {
    if (SaveSys.store !== undefined) {
      return;
    }
    try {
      SaveSys.store = await preferences.getPreferences(context, 'ZasterPrefs');
    } catch (e) {
      console.error('SaveSys.init failed: ' + JSON.stringify(e));
    }
  }

  // 1234567 -> "1.2M"
  static formatBigInt(value: bigint): string {
    const s: string = value.toString();
    const len: number = s.length;
    if (len <= 3) {
      return s;
    }
    const suffixes: string[] = ['', 'K', 'M', 'B', 'T', 'Qa', 'Qi', 'Sx', 'Sp', 'Oc', 'No', 'Dc'];
    const idx: number = Math.min(Math.ceil(len / 3) - 1, suffixes.length - 1);
    const cut: number = idx * 3;
    return s.substring(0, len - cut) + '.' + s.substring(len - cut, len - cut + 1) + suffixes[idx];
  }

  private static parseBig(text: string, fallback: bigint): bigint {
    try {
      return BigInt(text);
    } catch (e) {
      return fallback;
    }
  }

  static async saveGame(slot: number): Promise<void> {
    const store = SaveSys.store;
    if (store === undefined) {
      return;
    }
    SaveSys.lastSlot = slot;
    const s: string = '_slot' + slot;

    await store.put('score' + s, SAVEMEM.SCORE.toString());
    await store.put('phoneupg' + s, SAVEMEM.phonesupg.toString());
    await store.put('techs' + s, SAVEMEM.Techzasters.toString());
    await store.put('mods' + s, SAVEMEM.Mods.toString());
    await store.put('unbrick' + s, SAVEMEM.Unbricked.toString());
    await store.put('romdown' + s, SAVEMEM.Romdown.toString());
    await store.put('sdcard' + s, SAVEMEM.hasSDCard);
    await store.put('twrp' + s, SAVEMEM.hasTWRP);
    await store.put('roms' + s, SAVEMEM.hasROMs);
    await store.put('fasint' + s, SAVEMEM.hasFasInt);
    await store.put('phonepar' + s, SAVEMEM.hasPhonePar);
    await store.put('skin' + s, SAVEMEM.SkinPath);
    await store.put('lastslot', slot);

    await store.flush();
  }

  static saveCurrent(): Promise<void> {
    return SaveSys.saveGame(SaveSys.lastSlot);
  }

  static async loadGame(): Promise<string> {
    const store = SaveSys.store;
    if (store === undefined) {
      return SaveSys.formatBigInt(SAVEMEM.SCORE);
    }

    const slot: number = (await store.get('lastslot', 1)) as number;
    SaveSys.lastSlot = slot;
    const s: string = '_slot' + slot;

    SAVEMEM.SCORE = SaveSys.parseBig((await store.get('score' + s, '0')) as string, BigInt(0));
    SAVEMEM.phonesupg = SaveSys.parseBig((await store.get('phoneupg' + s, '0')) as string, BigInt(0));
    SAVEMEM.Techzasters = SaveSys.parseBig((await store.get('techs' + s, '1')) as string, BigInt(1));
    SAVEMEM.Mods = SaveSys.parseBig((await store.get('mods' + s, '1')) as string, BigInt(1));
    SAVEMEM.Unbricked = SaveSys.parseBig((await store.get('unbrick' + s, '1')) as string, BigInt(1));
    SAVEMEM.Romdown = SaveSys.parseBig((await store.get('romdown' + s, '1')) as string, BigInt(1));

    SAVEMEM.hasSDCard = (await store.get('sdcard' + s, 0)) as number;
    SAVEMEM.hasTWRP = (await store.get('twrp' + s, 0)) as number;
    SAVEMEM.hasROMs = (await store.get('roms' + s, 0)) as number;
    SAVEMEM.hasFasInt = (await store.get('fasint' + s, 0)) as number;
    SAVEMEM.hasPhonePar = (await store.get('phonepar' + s, 0)) as number;

    SAVEMEM.phones = SAVEMEM.phonesupg;
    SAVEMEM.SkinPath = (await store.get('skin' + s, '')) as string;

    if (SAVEMEM.hasPhonePar === 1) {
      SAVEMEM.SuperUpgradeFinal = 2000;
    } else if (SAVEMEM.hasSDCard === 1) {
      SAVEMEM.SuperUpgradeFinal = 200;
    } else {
      SAVEMEM.SuperUpgradeFinal = 20;
    }

    return SaveSys.formatBigInt(SAVEMEM.SCORE);
  }

  static async setLastSlot(slot: number): Promise<void> {
    SaveSys.lastSlot = slot;
    const store = SaveSys.store;
    if (store === undefined) {
      return;
    }
    await store.put('lastslot', slot);
    await store.flush();
  }

  static async saveMute(): Promise<void> {
    const store = SaveSys.store;
    if (store === undefined) {
      return;
    }
    await store.put('MuteMusic', SAVEMEM.MuteMjusic);
    await store.flush();
  }

  static async loadMute(): Promise<void> {
    const store = SaveSys.store;
    if (store === undefined) {
      return;
    }
    SAVEMEM.MuteMjusic = (await store.get('MuteMusic', 0)) as number;
  }

  static async resetAll(): Promise<void> {
    const store = SaveSys.store;
    if (store !== undefined) {
      await store.clear();
      await store.put('lastslot', 1);
      await store.flush();
    }
    SaveSys.lastSlot = 1;
    SAVEMEM.MuteMjusic = 0;
  }
}