import { router } from '@kit.ArkUI';
import { SAVEMEM } from '../common/SAVEMEM';
import { SaveSys } from '../common/SaveSys';
import { MusicLib } from '../common/MusicLib';
import { MusicPlayer } from '../common/MusicPlayer';

@Entry
@Component
struct Music {
  @State items: string[] = [];
  @State muteLabel: string = 'Mute Music: No';

  aboutToAppear(): void {
    if (SAVEMEM.MusicItems.length === 0) {
      MusicLib.scan();
    }
    this.items = SAVEMEM.MusicItems.slice();
    this.updateMuteLabel();
  }

  private updateMuteLabel(): void {
    this.muteLabel = SAVEMEM.MuteMjusic === 1 ? 'Mute Music: Yes' : 'Mute Music: No';
  }

  private toggleMute(): void {
    SAVEMEM.MuteMjusic = SAVEMEM.MuteMjusic === 1 ? 0 : 1;
    this.updateMuteLabel();
    SaveSys.saveMute();
    if (SAVEMEM.MuteMjusic === 1) {
      MusicPlayer.pause();
    } else {
      MusicPlayer.resume();
    }
  }

  private reloadPlaylist(): void {
    MusicLib.scan();
    this.items = SAVEMEM.MusicItems.slice();
    MusicPlayer.reload();
  }

  build() {
    Column() {
      Text('Music')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .width('100%')
        .textAlign(TextAlign.Center)
        .padding(15)

      Scroll() {
        Column() {
          List() {
            ForEach(this.items, (name: string) => {
              ListItem() {
                Text(name)
                  .fontSize(16)
                  .width('100%')
                  .padding(12)
              }
            }, (name: string, index: number) => index.toString() + name)
          }
          .width('100%')
          .height(300)
          .divider({ strokeWidth: 1, color: '#22000000' })

          Button(this.muteLabel)
            .width('100%')
            .height(60)
            .onClick(() => this.toggleMute())

          Button('Reload Music_Player^tm')
            .width('100%')
            .height(60)
            .onClick(() => this.reloadPlaylist())
        }
        .width('100%')
        .padding(5)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.On)

      Button('Close')
        .width('100%')
        .margin({ top: 10 })
        .onClick(() => router.back())
    }
    .width('100%')
    .height('100%')
    .padding(10)
  }
}