import { HdsNavDestination, HdsNavDestinationTitleMode } from '@kit.UIDesignKit';
import { fetchZhihuVideoUrl } from '@ohos/common';
import { VideoPageParam } from '../view/NavHelper';
import { pageTitleBar } from '../view/NavigationChrome';
import { ErrorView, LoadingView } from '../view/Widgets';

@Component
struct VideoPage {
  @State private source: string = '';
  @State private loading: boolean = true;
  @State private errorMessage: string = '';
  private params?: VideoPageParam;
  private controller: VideoController = new VideoController();
  private requestId: number = 0;

  private async load(): Promise<void> {
    const params = this.params;
    if (!params) {
      return;
    }
    const requestId = ++this.requestId;
    this.source = '';
    this.loading = true;
    this.errorMessage = '';
    try {
      const url = await fetchZhihuVideoUrl(params.videoId, params.contentId, params.contentType);
      if (requestId === this.requestId) {
        this.source = url;
      }
    } catch (error) {
      if (requestId === this.requestId) {
        this.loading = false;
        this.errorMessage = (error as Error).message || '视频加载失败，请重试';
      }
    }
  }

  aboutToDisappear(): void {
    this.requestId++;
    this.controller.pause();
  }

  build() {
    HdsNavDestination() {
      Stack() {
        if (this.source && !this.errorMessage) {
          Video({ src: this.source, controller: this.controller })
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Contain)
            .controls(true)
            .autoPlay(true)
            .onPrepared((): void => { this.loading = false; })
            .onError((): void => {
              this.loading = false;
              this.errorMessage = '视频播放失败，请重试';
            })
        }
        if (this.loading) {
          LoadingView({ label: '视频加载中…' })
        } else if (this.errorMessage) {
          ErrorView({ message: this.errorMessage, onRetry: (): void => { this.load(); } })
        }
      }
      .width('100%')
      .height('100%')
    }
    .titleMode(HdsNavDestinationTitleMode.MINI)
    .titleBar(pageTitleBar('视频'))
    .backgroundColor('#FFFFFF')
    .onHidden((): void => { this.controller.pause(); })
    .onReady((context: NavDestinationContext): void => {
      this.params = context.pathInfo.param as VideoPageParam;
      this.load();
    })
  }
}

@Builder
export function VideoBuilder() {
  VideoPage()
}
