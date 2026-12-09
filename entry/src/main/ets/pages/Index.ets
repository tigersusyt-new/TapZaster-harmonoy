import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { SAVEMEM } from '../common/SAVEMEM';
import { SaveSys } from '../common/SaveSys';
import { SoundFx } from '../common/SoundFx';
import { MusicLib } from '../common/MusicLib';
import { MusicPlayer } from '../common/MusicPlayer';

const BI_ONE: bigint = BigInt(1);
const BI_FIVE: bigint = BigInt(5);
const BI_TEN: bigint = BigInt(10);

@Extend(Image)
function zasterStyle() {
  .width('65%')
  .height('65%')
  .objectFit(ImageFit.Contain)
}

@Entry
@Component
struct Index {

  @State scoreText: string = '0';
  @State nowPlaying: string = '';
  @State skinPath: string = '';
  @State showShop: boolean = false;

  @State phoneLabel: string = '';
  @State techLabel: string = '';
  @State modLabel: string = '';
  @State unbrickLabel: string = '';
  @State romLabel: string = '';
  @State sdLabel: string = '';
  @State twrpLabel: string = '';
  @State romsLabel: string = '';
  @State fasLabel: string = '';
  @State partsLabel: string = '';

  private f: bigint = BigInt(0);
  private f2: bigint = BigInt(0);
  private f3: bigint = BigInt(0);
  private f4: bigint = BigInt(0);
  private f5: bigint = BigInt(0);

  private autoTimer: number = -1;
  private saveTimer: number = -1;
  private isSwitching: boolean = false;

  aboutToAppear(): void {
    if (SAVEMEM.MusicItems.length === 0) {
      MusicLib.scan();
    }
    const ctx = this.getUIContext().getHostContext() as common.Context;
    SoundFx.init(ctx);
  }

  onPageShow(): void {
    this.resume();
  }

  private async resume(): Promise<void> {
    const ctx = this.getUIContext().getHostContext() as common.Context;
    await SaveSys.init(ctx);
    this.scoreText = await SaveSys.loadGame();
    this.skinPath = SAVEMEM.SkinPath;
    this.refresh();
    await MusicPlayer.start(ctx);
    this.startTimers();
  }

  onPageHide(): void {
    SaveSys.saveCurrent();
    if (!this.isSwitching) {
      MusicPlayer.pause();
    }
    this.isSwitching = false;
    this.stopTimers();
  }

  aboutToDisappear(): void {
    SaveSys.saveCurrent();
    this.stopTimers();
    SoundFx.release();
    MusicPlayer.stop();
  }

  // ---------- timers ----------
  private startTimers(): void {
    this.stopTimers(); // never run two copies
    this.autoTimer = setInterval(() => this.autoTick(), 750);
    this.saveTimer = setInterval(() => { SaveSys.saveCurrent(); }, 5000);
  }

  private stopTimers(): void {
    if (this.autoTimer !== -1) {
      clearInterval(this.autoTimer);
      this.autoTimer = -1;
    }
    if (this.saveTimer !== -1) {
      clearInterval(this.saveTimer);
      this.saveTimer = -1;
    }
  }

  private autoTick(): void {
    if (SAVEMEM.Techzasters > BI_ONE) {
      const gain: bigint =
        ((SAVEMEM.Techzasters - BI_ONE) * BI_FIVE * SAVEMEM.Mods + SAVEMEM.Unbricked) * SAVEMEM.Romdown;
      SAVEMEM.SCORE = SAVEMEM.SCORE + gain;
      this.scoreText = SaveSys.formatBigInt(SAVEMEM.SCORE);
    }
    if (SAVEMEM.NowPlaying < SAVEMEM.MusicItems.length) {
      const cs: string = SAVEMEM.MusicItems[SAVEMEM.NowPlaying];
      if (cs !== this.nowPlaying) {
        this.nowPlaying = cs;
      }
    }
  }

  private calcrice(): void {
    this.f = SAVEMEM.phonesupg * BigInt(15) / BI_TEN * BI_TEN;
    this.f2 = SAVEMEM.Techzasters * BigInt(200);
    this.f3 = SAVEMEM.Mods * BigInt(35) / BI_TEN * BigInt(500);
    this.f4 = SAVEMEM.Unbricked * BigInt(387) / BI_TEN * BigInt(10000);
    this.f5 = SAVEMEM.Romdown * BigInt(1000) * BigInt(35000);
  }

  private refresh(): void {
    this.calcrice();
    this.scoreText = SaveSys.formatBigInt(SAVEMEM.SCORE);

    this.phoneLabel = 'Buy a Phone: ' + SAVEMEM.phonesupg.toString() + ' (Cost: ' + SaveSys.formatBigInt(this.f) + ')';
    this.techLabel = 'Hire Techclickers: ' + SAVEMEM.Techzasters.toString() + ' (Cost: ' + SaveSys.formatBigInt(this.f2) + ')';
    this.modLabel = 'Mod a Phone: ' + SAVEMEM.Mods.toString() + ' (Cost: ' + SaveSys.formatBigInt(this.f3) + ')';
    this.unbrickLabel = 'Unbrick a Phone: ' + SAVEMEM.Unbricked.toString() + ' (Cost: ' + SaveSys.formatBigInt(this.f4) + ')';
    this.romLabel = 'Download a Rom: ' + SAVEMEM.Romdown.toString() + ' (Cost: ' + SaveSys.formatBigInt(this.f5) + ')';

    this.sdLabel = SAVEMEM.hasSDCard === 1 ? 'SD Card OWNED' : 'SD Card (cost 2.5k)';
    this.twrpLabel = SAVEMEM.hasTWRP === 1 ? 'TWRP OWNED' : 'TWRP (cost 10.5k)';
    this.romsLabel = SAVEMEM.hasROMs === 1 ? '3000 ROMs OWNED' : '3000 Roms (cost 125.5k)';
    this.fasLabel = SAVEMEM.hasFasInt === 1 ? 'Fast Internet OWNED' : 'Fast Internet (cost 2.25M)';
    this.partsLabel = SAVEMEM.hasPhonePar === 1 ? 'Phone Parts OWNED' : 'Phone Parts (cost 3.55M)';
  }

  private tapZaster(): void {
    const basePlusPhones: bigint = (BI_ONE + SAVEMEM.phones) * SAVEMEM.Romdown;
    const gain: bigint = basePlusPhones * SAVEMEM.Mods + SAVEMEM.Unbricked;
    SAVEMEM.SCORE = SAVEMEM.SCORE + gain;
    this.scoreText = SaveSys.formatBigInt(SAVEMEM.SCORE);
    SoundFx.play(3);
  }

  private buyPhone(): void {
    if (SAVEMEM.SCORE >= this.f) {
      SAVEMEM.SCORE = SAVEMEM.SCORE - this.f;
      SAVEMEM.phones = SAVEMEM.phones + BI_ONE;
      SAVEMEM.phonesupg = SAVEMEM.phonesupg + BI_ONE;
      this.refresh();
      SoundFx.play(4);
    }
  }

  private buyTech(): void {
    if (SAVEMEM.SCORE >= this.f2) {
      SAVEMEM.SCORE = SAVEMEM.SCORE - this.f2;
      SAVEMEM.Techzasters = SAVEMEM.Techzasters + BI_ONE;
      this.refresh();
      SoundFx.play(4);
    }
  }

  private buyMod(): void {
    if (SAVEMEM.SCORE >= this.f3 && Number(SAVEMEM.Mods) < SAVEMEM.SuperUpgradeFinal) {
      SAVEMEM.SCORE = SAVEMEM.SCORE - this.f3;
      SAVEMEM.Mods = SAVEMEM.Mods + BI_ONE;
      this.refresh();
      SoundFx.play(4);
    }
  }

  private buyUnbrick(): void {
    if (SAVEMEM.SCORE >= this.f4 && SAVEMEM.hasTWRP === 1) {
      SAVEMEM.SCORE = SAVEMEM.SCORE - this.f4;
      SAVEMEM.Unbricked = SAVEMEM.Unbricked + BI_ONE;
      this.refresh();
      SoundFx.play(4);
    }
  }

  private buyRom(): void {
    if (SAVEMEM.SCORE >= this.f5 && SAVEMEM.hasFasInt === 1) {
      SAVEMEM.SCORE = SAVEMEM.SCORE - this.f5;
      SAVEMEM.Romdown = SAVEMEM.Romdown + BI_ONE;
      this.refresh();
      SoundFx.play(4);
    }
  }

  private buySD(): void {
    if (SAVEMEM.hasSDCard === 0 && SAVEMEM.SCORE >= SAVEMEM.costSD) {
      SAVEMEM.SCORE = SAVEMEM.SCORE - SAVEMEM.costSD;
      SAVEMEM.hasSDCard = 1;
      this.refresh();
      SoundFx.play(4);
    }
  }

  private buyTWRP(): void {
    if (SAVEMEM.hasTWRP === 0 && SAVEMEM.SCORE >= SAVEMEM.costTWRP) {
      SAVEMEM.SCORE = SAVEMEM.SCORE - SAVEMEM.costTWRP;
      SAVEMEM.hasTWRP = 1;
      this.refresh();
      SoundFx.play(4);
    }
  }

  private buyROMs(): void {
    if (SAVEMEM.hasROMs === 0 && SAVEMEM.SCORE >= SAVEMEM.costROMs) {
      SAVEMEM.SCORE = SAVEMEM.SCORE - SAVEMEM.costROMs;
      SAVEMEM.hasROMs = 1;
      this.refresh();
      SoundFx.play(4);
    }
  }

  private buyFasInt(): void {
    if (SAVEMEM.hasFasInt === 0 && SAVEMEM.SCORE >= SAVEMEM.costFasInt) {
      SAVEMEM.SCORE = SAVEMEM.SCORE - SAVEMEM.costFasInt;
      SAVEMEM.hasFasInt = 1;
      this.refresh();
      SoundFx.play(4);
    }
  }

  private buyPhonePar(): void {
    if (SAVEMEM.hasPhonePar === 0 && SAVEMEM.SCORE >= SAVEMEM.costPhonePar) {
      SAVEMEM.SCORE = SAVEMEM.SCORE - SAVEMEM.costPhonePar;
      SAVEMEM.hasPhonePar = 1;
      this.refresh();
      SoundFx.play(4);
    }
  }

  private openShop(): void {
    this.refresh();
    this.showShop = true;
    SoundFx.play(2);
  }

  private closeShop(): void {
    SoundFx.play(1);
    SaveSys.saveCurrent();
    this.showShop = false;
  }

  private openOptions(): void {
    this.isSwitching = true;
    SoundFx.play(2);
    router.pushUrl({ url: 'pages/Options' }).catch((e: Error) => {
      console.error('Options page not available yet: ' + e.message);
      this.isSwitching = false;
    });
  }

  private importSkin(): void {
    // TODO: file picker, copy the image into the app sandbox, set SAVEMEM.SkinPath
    this.getUIContext().getPromptAction().showToast({ message: 'Custom skins are not ported yet' });
  }

  @Builder
  UpgradesTab() {
    Scroll() {
      Column() {
        Button(this.phoneLabel).width('100%').onClick(() => this.buyPhone())
        Button(this.techLabel).width('100%').onClick(() => this.buyTech())
        Button(this.modLabel).width('100%').onClick(() => this.buyMod())
        Button(this.unbrickLabel).width('100%').onClick(() => this.buyUnbrick())
        Button(this.romLabel).width('100%').onClick(() => this.buyRom())
      }
      .padding(10)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  ItemsTab() {
    Scroll() {
      Column() {
        Button(this.sdLabel).width('100%').onClick(() => this.buySD())
        Button(this.twrpLabel).width('100%').onClick(() => this.buyTWRP())
        Button(this.romsLabel).width('100%').onClick(() => this.buyROMs())
        Button(this.fasLabel).width('100%').onClick(() => this.buyFasInt())
        Button(this.partsLabel).width('100%').onClick(() => this.buyPhonePar())
      }
      .padding(10)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  OtherTab() {
    Scroll() {
      Column() {
        Button('Select Custom Asset (CZaster)').width('100%').onClick(() => this.importSkin())
      }
      .padding(10)
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Stack() {
      Column() {
        Stack({ alignContent: Alignment.Center }) {
          Column() {
            Text(this.nowPlaying)
              .fontSize(15)
              .width('100%')
              .textAlign(TextAlign.Center)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.MARQUEE })

            Text(this.scoreText)
              .fontSize(30)
              .maxLines(1)
          }
          .width('100%')
          .height('100%')
          .alignItems(HorizontalAlign.Center)
          .justifyContent(FlexAlign.Start)

          if (this.skinPath === '') {
            Image($r('app.media.techzasteri'))
              .zasterStyle()
              .onClick(() => this.tapZaster())
          } else {
            Image(this.skinPath)
              .zasterStyle()
              .onClick(() => this.tapZaster())
          }
        }
        .layoutWeight(1)
        .width('100%')

        // bottom row: two equal-width buttons, 10dp padding
        Row() {
          Button('Shop')
            .layoutWeight(1)
            .onClick(() => this.openShop())
          Button('Options')
            .layoutWeight(1)
            .onClick(() => this.openOptions())
        }
        .width('100%')
        .padding(10)
      }
      .width('100%')
      .height('100%')

      if (this.showShop) {
        Column() {
          Column() {
            Tabs() {
              TabContent() { this.UpgradesTab() }.tabBar('Upgrades')
              TabContent() { this.ItemsTab() }.tabBar('Items')
              TabContent() { this.OtherTab() }.tabBar('Other')
            }
            .layoutWeight(1)

            Button('Back to Game')
              .width('100%')
              .onClick(() => this.closeShop())
          }
          .width('92%')
          .height('80%')
          .padding(8)
          .backgroundColor(Color.White)
          .borderRadius(16)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#99000000')
      }
    }
    .width('100%')
    .height('100%')
  }
}