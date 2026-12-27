import { fileIo, fileUri, picker } from '@kit.CoreFileKit';

@Entry
@Component
struct Index {
  @State status: string = '尚未选择文件';
  @State selectedName: string = '';
  @State preview: string = '';
  @State busy: boolean = false;

  private decodeUtf8(bytes: Uint8Array): string {
    let result: string = '';
    let i: number = 0;
    while (i < bytes.length) {
      const first: number = bytes[i];
      let codePoint: number = 0;
      let count: number = 0;
      if (first < 0x80) {
        codePoint = first;
        count = 1;
      } else if ((first & 0xE0) === 0xC0 && i + 1 < bytes.length) {
        codePoint = ((first & 0x1F) << 6) | (bytes[i + 1] & 0x3F);
        count = 2;
      } else if ((first & 0xF0) === 0xE0 && i + 2 < bytes.length) {
        codePoint = ((first & 0x0F) << 12) | ((bytes[i + 1] & 0x3F) << 6) | (bytes[i + 2] & 0x3F);
        count = 3;
      } else if ((first & 0xF8) === 0xF0 && i + 3 < bytes.length) {
        codePoint = ((first & 0x07) << 18) | ((bytes[i + 1] & 0x3F) << 12) |
          ((bytes[i + 2] & 0x3F) << 6) | (bytes[i + 3] & 0x3F);
        count = 4;
      } else {
        result += '\uFFFD';
        i++;
        continue;
      }

      if (count === 4) {
        const adjusted: number = codePoint - 0x10000;
        result += String.fromCharCode(0xD800 + (adjusted >> 10));
        result += String.fromCharCode(0xDC00 + (adjusted & 0x3FF));
      } else {
        result += String.fromCharCode(codePoint);
      }
      i += count;
    }
    return result;
  }

  private async chooseAndRead(): Promise<void> {
    if (this.busy) {
      return;
    }
    this.busy = true;
    this.status = '正在打开系统文件选择器…';
    this.preview = '';
    try {
      const options = new picker.DocumentSelectOptions();
      options.maxSelectNumber = 1;
      options.fileSuffixFilters = ['.txt', '.md', '.json', '.log', '.csv', '.xml', '.yaml', '.yml'];
      const documentPicker = new picker.DocumentViewPicker();
      const uris: Array<string> = await documentPicker.select(options);
      if (uris.length === 0) {
        this.status = '已取消选择';
        return;
      }

      const uri: string = uris[0];
      const path: string = new fileUri.FileUri(uri).path;
      const descriptor = fileIo.openSync(path, fileIo.OpenMode.READ_ONLY);
      let bytesRead: number = 0;
      try {
        const buffer: ArrayBuffer = new ArrayBuffer(64 * 1024);
        bytesRead = fileIo.readSync(descriptor.fd, buffer);
        const bytes: Uint8Array = new Uint8Array(buffer, 0, bytesRead);
        this.preview = this.decodeUtf8(bytes);
      } finally {
        fileIo.closeSync(descriptor.fd);
      }

      const slash: number = path.lastIndexOf('/');
      this.selectedName = slash >= 0 ? path.substring(slash + 1) : path;
      this.status = `读取成功：${bytesRead} 字节；最多预览 64 KiB。`;
    } catch (error) {
      this.status = '读取失败。请确认所选文件仍可访问后重试。';
    } finally {
      this.busy = false;
    }
  }

  build() {
    Column({ space: 14 }) {
      Text('HarmonyPhoneBridge')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
      Text('第一版 · 本机文件授权读取')
        .fontSize(14)
        .fontColor('#667085')
      Button(this.busy ? '处理中…' : '选择文件并读取')
        .width('100%')
        .enabled(!this.busy)
        .onClick(() => {
          this.chooseAndRead();
        })
      Text(this.status)
        .fontSize(13)
        .width('100%')
      if (this.selectedName.length > 0) {
        Text(`文件：${this.selectedName}`)
          .fontSize(14)
          .width('100%')
      }
      Scroll() {
        Text(this.preview.length > 0 ? this.preview : '选择文本文件后，将在这里显示前 64 KiB 内容。')
          .fontSize(12)
          .width('100%')
          .textAlign(TextAlign.Start)
      }
      .layoutWeight(1)
      .width('100%')
      .backgroundColor('#F2F4F7')
      .padding(12)
      Text('隐私保护：仅读取你通过系统选择器主动选中的文件；不扫描全盘，不上传文件，不修改或删除文件。')
        .fontSize(11)
        .fontColor('#667085')
        .width('100%')
    }
    .padding(20)
    .width('100%')
    .height('100%')
  }
}
