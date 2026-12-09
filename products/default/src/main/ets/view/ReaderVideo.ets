export const READER_VIDEO_ORIGIN: string = 'https://reader-video.zhihupura.invalid/';

export const READER_VIDEO_STYLE: string = `
  .reader-video {display:block;position:relative;margin:12px 0;min-height:120px;
    border-radius:10px;overflow:hidden;background:#edf0f3;text-align:center;}
  .reader-video img {display:block;width:100%;height:auto;margin:0;}
  .reader-video-label {position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);
    padding:9px 18px;border-radius:24px;background:rgba(0,0,0,.65);color:white;font-size:15px;white-space:nowrap;}
  video {max-width:100%;}
`;

export const READER_VIDEO_SCRIPT: string = `
  function prepareReaderVideos(container) {
    for (const node of container.querySelectorAll('a,iframe')) {
      if (node.classList.contains('reader-video')) continue;
      let id = node.getAttribute('data-lens-id') || '';
      let href = node.getAttribute('href') || node.getAttribute('src') || '';
      try {
        const url = new URL(href, 'https://www.zhihu.com');
        if (url.hostname === 'link.zhihu.com') href = url.searchParams.get('target') || href;
      } catch (_) {}
      if (!/^[0-9]+$/.test(id)) {
        id = '';
        try {
          const url = new URL(href, 'https://www.zhihu.com');
          const match = url.pathname.match(new RegExp('^/(?:video|zvideo)/([0-9]+)(?:/|$)'));
          if (['www.zhihu.com', 'lens.zhihu.com'].includes(url.hostname) && match) id = match[1];
        } catch (_) {}
      }
      if (!id) continue;
      const section = container.closest?.('.reader-answer') || node.closest('.reader-answer');
      const contentId = section?.dataset.answer || readerVideoContentId;
      const link = node.tagName === 'A' ? node : document.createElement('a');
      link.href = '${READER_VIDEO_ORIGIN}' + contentId + '/' + id;
      link.removeAttribute('target');
      link.classList.add('reader-video');
      link.setAttribute('aria-label', '播放视频');
      const label = document.createElement('span');
      label.className = 'reader-video-label';
      label.textContent = '▶ 播放视频';
      link.append(label);
      if (link !== node) node.replaceWith(link);
    }
    for (const video of container.querySelectorAll('video')) {
      video.controls = true;
      video.preload = 'none';
      video.playsInline = true;
    }
  }
`;
