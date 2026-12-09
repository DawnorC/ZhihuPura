import { ContentPageParam, DailyStoryPageParam, PeoplePageParam, QuestionPageParam, WebPageParam } from './NavHelper';
import { showToast } from './NavHelper';
import { common } from '@kit.AbilityKit';
import { UIContext } from '@kit.ArkUI';

export interface ZhihuLink {
  page: string;
  id: string;
  questionId?: string;
}

export function parseZhihuLink(input: string): ZhihuLink | null {
  let link = input.trim();
  // Zhihu shares sometimes wrap the actual destination in link.zhihu.com.
  for (let depth = 0; depth < 3; depth++) {
    if (!/^https?:\/\/link\.zhihu\.com\//i.test(link)) {
      break;
    }
    const target = /[?&]target=([^&#]+)/.exec(link);
    if (!target) {
      return null;
    }
    try {
      link = decodeURIComponent(target[1]);
    } catch (error) {
      return null;
    }
  }
  const match = /^(https?|zhihu|zhihupura):\/\/([^/?#]+)([^?#]*)(?:[?#].*)?$/i.exec(link);
  if (!match) {
    return null;
  }
  const scheme = match[1].toLowerCase();
  const host = match[2].toLowerCase();
  let path = match[3].replace(/\/$/, '');
  if (scheme === 'zhihu' || scheme === 'zhihupura') {
    path = '/' + host + path;
  } else if (host === 'zhuanlan.zhihu.com') {
    const article = /^\/p\/(\d+)$/.exec(path);
    return article ? { page: 'article', id: article[1] } : null;
  } else if (host === 'daily.zhihu.com' || host === 'daily.zhihu.com.cn') {
    const story = /^\/story\/(\d+)$/.exec(path);
    return story ? { page: 'daily', id: story[1] } : null;
  } else if (!['www.zhihu.com', 'zhihu.com', 'www.zhihu.com.cn'].includes(host)) {
    return null;
  }
  const answer = /^\/questions?\/(\d+)\/answers?\/(\d+)$/.exec(path);
  if (answer) {
    return { page: 'answer', id: answer[2], questionId: answer[1] };
  }
  const content = /^\/(answers?|questions?|articles?|p|pins?|zvideos?|people|org|story|daily)\/([^/]+)$/.exec(path);
  if (!content) {
    return null;
  }
  const kind = content[1];
  if (kind === 'people' || kind === 'org') {
    try {
      const token = decodeURIComponent(content[2]);
      return /^[\w-]+$/.test(token) ? { page: 'people', id: token } : null;
    } catch (error) {
      return null;
    }
  }
  if (!/^\d+$/.test(content[2])) {
    return null;
  }
  const page = kind === 'p' ? 'article' : kind === 'story' ? 'daily' : kind.replace(/s$/, '');
  return { page: page, id: content[2] };
}

export function openZhihuLink(stack: NavPathStack, uri: string): boolean {
  const link = parseZhihuLink(uri);
  if (!link) {
    return false;
  }
  switch (link.page) {
    case 'question': {
      const param: QuestionPageParam = { id: link.id };
      stack.pushPathByName('question', param);
      break;
    }
    case 'people': {
      const param: PeoplePageParam = { urlToken: link.id };
      stack.pushPathByName('people', param);
      break;
    }
    case 'daily': {
      const param: DailyStoryPageParam = { id: link.id };
      stack.pushPathByName('dailystory', param);
      break;
    }
    case 'zvideo': {
      const param: WebPageParam = { url: 'https://www.zhihu.com/zvideo/' + link.id, title: '视频' };
      stack.pushPathByName('web', param);
      break;
    }
    default: {
      const param: ContentPageParam = { kind: link.page, id: link.id, questionId: link.questionId,
        title: link.page === 'answer' ? '回答' : link.page === 'article' ? '文章' : '想法' };
      stack.pushPathByName('content', param);
    }
  }
  return true;
}

export function interceptAppLink(context: UIContext, stack: NavPathStack, request: WebResourceRequest): boolean {
  if (!request.isMainFrame() || !request.isRequestGesture()) {
    return false;
  }
  const uri = request.getRequestUrl();
  if (openZhihuLink(stack, uri)) {
    return true;
  }
  const scheme = /^([a-z][a-z0-9+.-]*):/i.exec(uri)?.[1].toLowerCase();
  if (!scheme || ['http', 'https', 'about', 'data', 'blob', 'file', 'javascript'].includes(scheme)) {
    return false;
  }
  if (scheme === 'zhihu' || scheme === 'zhihupura') {
    showToast(context, '暂不支持此知乎链接');
    return true;
  }
  try {
    const ability = context.getHostContext() as common.UIAbilityContext;
    ability.openLink(uri, { appLinkingOnly: false }).catch((): void => {
      showToast(context, '无法打开链接，请确认已安装对应应用');
    });
  } catch (error) {
    showToast(context, '无法打开链接');
  }
  return true;
}
