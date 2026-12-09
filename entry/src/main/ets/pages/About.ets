import { router } from '@kit.ArkUI';

interface AboutSection {
  heading: string;
  lines: string[];
}

@Entry
@Component
struct About {
  private sections: AboutSection[] = [
    {
      heading: 'HarmonyOS NEXT port',
      lines: ['Lilly (Discord @tigersusyt)']
    },
    {
      heading: 'Main Dev',
      lines: ['VukiDev (YT @vukichannel)']
    },
    {
      heading: 'Helped fixing bugs',
      lines: ['ParaMattKoopa Lolking (YT https://www.youtube.com/@ParaMattYT)']
    },
    {
      heading: 'a game for',
      lines: ['Techzaster (YT @Techzaster)']
    },
    {
      heading: 'Music Guys',
      lines: [
        'VukiDev (hi again) (YT @vukichannel)',
        'Y0Y0lox (YT @Y0Y0lox-alt)',
        'ParaMattKoopa Lolking (YT https://www.youtube.com/@ParaMattYT)'
      ]
    },
    {
      heading: 'Playtesters (Android version)',
      lines: [
        'Techzaster (YT @Techzaster)',
        'Lilly (Discord @tigersusyt, neocities https://tigersusyt.neocities.org/)',
        'Dice (YT https://www.youtube.com/channel/UCtIQwsKsx6E1G1F_EA18YnA)',
        'twrpguy (YT https://www.youtube.com/channel/UCGmbt4yk7q-C7BEkwEM8bIw)',
        'NurGamingYT (https://www.youtube.com/channel/UCLAQR5Ru4FfiSMWuPZBG_Sg)',
        'akivec (YT https://www.youtube.com/channel/UCT4eEWrrrT3FR08StvG9rag)',
        'binsifir0 (YT https://www.youtube.com/channel/UCnEJ-zplTylm41DLCAUcp7A)',
        'duyhaofun (Discord @duyhaofun.1)',
        'cat (Discord @lazy.ass.cat, YT https://www.youtube.com/@Cat12302)',
        'vocaloid.01 (YT https://www.youtube.com/channel/UCl132QSNZIFdlOxr4irBE3w)',
        'Chungus_linus (YT https://www.youtube.com/channel/UC6aHyTsOdXshgTo5e63J9cw)'
      ]
    },
    {
      heading: 'Special Thanks to',
      lines: [
        'VukiDev for the original Android version',
        'Techzaster Discord Community',
        'My Friends',
        'sonic.exe (no reason)',
        'and you for playing my game ;3'
      ]
    }
  ];

  build() {
    Column() {
      Scroll() {
        Column() {
          Text('About TapZaster')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding(15)

          ForEach(this.sections, (section: AboutSection) => {
            Text(section.heading)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding(10)

            ForEach(section.lines, (line: string) => {
              Text(line)
                .fontSize(10)
                .width('100%')
                .textAlign(TextAlign.Center)
                .padding(8)
            }, (line: string, index: number) => index.toString() + line)
          }, (section: AboutSection) => section.heading)

          Button('Close')
            .width('100%')
            .margin({ top: 10 })
            .onClick(() => router.back())
        }
        .width('100%')
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.On)
    }
    .width('100%')
    .height('100%')
    .padding(10)
  }
}