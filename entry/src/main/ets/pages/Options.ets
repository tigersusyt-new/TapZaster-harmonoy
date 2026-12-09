import { router } from '@kit.ArkUI';
import { SaveSys } from '../common/SaveSys';

@Entry
@Component
struct Options {
  private async showSaveDialog(slot: number): Promise<void> {
    const name: string = 'Slot ' + slot;
    const prompt = this.getUIContext().getPromptAction();
    try {
      const result = await prompt.showDialog({
        title: 'Manage ' + name,
        message: 'What would you like to do with this save?',
        buttons: [
          { text: 'Save Current', color: '#007DFF' },
          { text: 'Load This', color: '#007DFF' },
          { text: 'Cancel', color: '#666666' }
        ]
      });
      if (result.index === 0) {
        await SaveSys.saveGame(slot);
        prompt.showToast({ message: 'Saved to ' + name });
      } else if (result.index === 1) {
        await SaveSys.setLastSlot(slot);
        await SaveSys.loadGame();
        prompt.showToast({ message: 'Loaded ' + name });
      }
    } catch (e) {
      console.error('showSaveDialog failed: ' + JSON.stringify(e));
    }
  }

  private async confirmReset(): Promise<void> {
    const prompt = this.getUIContext().getPromptAction();
    try {
      const result = await prompt.showDialog({
        title: '!!! WARNING !!!',
        message: 'This will wipe all save slots and settings This cannot be undone!',
        buttons: [
          { text: 'DELETE EVERYTHING', color: '#E53935' },
          { text: 'Cancel', color: '#666666' }
        ]
      });
      if (result.index === 0) {
        await SaveSys.resetAll();
        prompt.showToast({ message: 'All Data Purged. (insert techzaster revenue going down for more scary)' });
        router.back();
      }
    } catch (e) {
      console.error('confirmReset failed: ' + JSON.stringify(e));
    }
  }

  build() {
    Column() {
      Text('SETTINGS')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .width('100%')
        .textAlign(TextAlign.Center)
        .padding(15)

      Scroll() {
        Column() {
          Button('About TapZaster...')
            .width('100%')
            .height(60)
            .onClick(() => { router.pushUrl({ url: 'pages/About' }); })

          Button('Saves: Slot 1')
            .width('100%')
            .height(60)
            .onClick(() => { this.showSaveDialog(1); })

          Button('Saves: Slot 2')
            .width('100%')
            .height(60)
            .onClick(() => { this.showSaveDialog(2); })

          Button('Change Music')
            .width('100%')
            .height(60)
            .onClick(() => { router.pushUrl({ url: 'pages/Music' }); })

          Button('DELETE ALL GAME DATA (do not click unless if you know what you are doing)')
            .width('100%')
            .constraintSize({ minHeight: 60 })
            .onClick(() => { this.confirmReset(); })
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
        .onClick(() => { router.back(); })
    }
    .width('100%')
    .height('100%')
    .padding(10)
  }
}