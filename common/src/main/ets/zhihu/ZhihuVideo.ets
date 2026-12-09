import { ZhihuHttp } from './ZhihuHttp';

interface VideoStream {
  bitrate?: number;
  url?: string[];
}

interface VideoPlaylist {
  mp4?: VideoStream[];
}

interface VideoPlay {
  playlist?: VideoPlaylist;
}

interface VideoPlayResponse {
  video_play?: VideoPlay;
}

export function selectZhihuVideoUrl(text: string): string {
  const response = JSON.parse(text) as VideoPlayResponse;
  const streams = response.video_play?.playlist?.mp4 ?? [];
  let bestUrl = '';
  let bestBitrate = -1;
  for (const stream of streams) {
    const url = stream.url?.find((candidate: string): boolean => /^https?:\/\//.test(candidate));
    const bitrate = Number(stream.bitrate) || 0;
    if (url && bitrate > bestBitrate) {
      bestUrl = url.replace(/^http:\/\//, 'https://');
      bestBitrate = bitrate;
    }
  }
  if (!bestUrl) {
    throw new Error('该视频暂无可播放地址');
  }
  return bestUrl;
}

export async function fetchZhihuVideoUrl(videoId: string, contentId: string, contentType: string): Promise<string> {
  const response = await ZhihuHttp.getInstance().videoPlayInfo(videoId, contentId, contentType);
  return selectZhihuVideoUrl(response);
}
