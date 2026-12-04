function comicPage(n) {
  const layouts = [
    [[8,8,184,90],[8,104,88,90],[104,104,88,90],[8,200,184,92]],
    [[8,8,88,140],[104,8,88,66],[104,82,88,66],[8,156,184,136]],
    [[8,8,184,60],[8,74,120,110],[134,74,58,110],[8,190,58,102],[72,190,120,102]],
    [[8,8,120,120],[134,8,58,120],[8,134,184,158]],
  ];
  const tones = ['#E9EEF5','#F3EBDD','#E5F0E6','#F1E4E8','#ECE8F4'];
  let s = `<svg viewBox="0 0 200 300" xmlns="http://www.w3.org/2000/svg" style="display:block;width:100%;height:100%"><rect width="200" height="300" fill="#FFFFFF"/>`;
  layouts[n % layouts.length].forEach(([x,y,w,h], i) => {
    s += `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${tones[(n+i)%tones.length]}" stroke="#111" stroke-width="2"/>`;
    const cx = x + w*0.6, cy = y + h*0.62, r = Math.min(w,h)*0.16;
    s += `<circle cx="${cx}" cy="${cy}" r="${r}" fill="#C9CDD3" stroke="#111" stroke-width="1.2"/>`;
    s += `<path d="M${cx-r*1.4} ${y+h} Q${cx} ${cy+r*0.6} ${cx+r*1.4} ${y+h}" fill="#B5BAC2" stroke="#111" stroke-width="1.2"/>`;
    if ((n+i) % 2 === 0) {
      const bx = x + w*0.3, by = y + h*0.24, bw = Math.min(w*0.42, 46), bh = Math.min(h*0.2, 20);
      s += `<ellipse cx="${bx}" cy="${by}" rx="${bw/2}" ry="${bh/2}" fill="#fff" stroke="#111" stroke-width="1.1"/>`;
      s += `<path d="M${bx+bw*0.1} ${by+bh/2-1} L${bx+bw*0.25} ${by+bh} L${bx+bw*0.22} ${by+bh/2-1}" fill="#fff" stroke="#111" stroke-width="1.1"/>`;
      s += `<line x1="${bx-bw*0.3}" y1="${by-2}" x2="${bx+bw*0.3}" y2="${by-2}" stroke="#555" stroke-width="1.2"/><line x1="${bx-bw*0.22}" y1="${by+3}" x2="${bx+bw*0.22}" y2="${by+3}" stroke="#555" stroke-width="1.2"/>`;
    }
  });
  s += `<text x="100" y="298" font-size="6" text-anchor="middle" fill="#888" font-family="Inter">${n}</text></svg>`;
  return s;
}
