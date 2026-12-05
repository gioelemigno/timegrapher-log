const G='#5fbf9f',I='#e6ebe8',M='#8f9a95',F='#1e2623';
const info={DD:['Dial down','face toward the table'],DU:['Dial up','face up'],CD:['Crown down','crown touches the table'],CU:['Crown up','crown at the top'],CL:['Crown left','crown to the left, 12 at the bottom'],CR:['Crown right','crown to the right, 12 at the top']};
function ground(y){return `<line x1="10" y1="${y}" x2="110" y2="${y}" stroke="${M}" stroke-width="2.5" stroke-linecap="round"/>`}
function inner(p){
 let h='';
 if(p==='DU'){
  h=ground(106)+`<rect x="28" y="88" width="60" height="18" rx="4" fill="${F}" stroke="${I}" stroke-width="2.5"/><rect x="88" y="94" width="7" height="8" rx="2" fill="${G}"/>
  <line x1="58" y1="88" x2="58" y2="79" stroke="${I}" stroke-width="2"/><line x1="64" y1="79" x2="44" y2="79" stroke="${I}" stroke-width="3" stroke-linecap="round"/><line x1="54" y1="84" x2="84" y2="84" stroke="${I}" stroke-width="2.2" stroke-linecap="round"/><circle cx="58" cy="79" r="2.8" fill="${I}"/>`;
 } else if(p==='DD'){
  h=ground(106)+`<rect x="28" y="78" width="60" height="18" rx="4" fill="${F}" stroke="${I}" stroke-width="2.5"/><rect x="88" y="84" width="7" height="8" rx="2" fill="${G}"/>
  <line x1="58" y1="96" x2="58" y2="103" stroke="${I}" stroke-width="2"/><line x1="64" y1="103" x2="44" y2="103" stroke="${I}" stroke-width="3" stroke-linecap="round"/><line x1="54" y1="99" x2="84" y2="99" stroke="${I}" stroke-width="2.2" stroke-linecap="round"/><circle cx="58" cy="103" r="2.8" fill="${I}"/>`;
 } else {
  const rot={CR:0,CD:90,CL:180,CU:270}[p], cy=p==='CD'?68:74, cx=60, r=32, gy=106;
  h=ground(gy)+`<g transform="rotate(${rot} ${cx} ${cy})"><circle cx="${cx}" cy="${cy}" r="${r}" fill="${F}" stroke="${I}" stroke-width="3"/>
  <rect x="${cx+r}" y="${cy-5}" width="8" height="10" rx="2" fill="${G}"/>
  <path d="M${cx} ${cy-r+5} l-4.5 8 h9z" fill="${I}"/>
  <line x1="${cx}" y1="${cy}" x2="${cx-12}" y2="${cy-13}" stroke="${I}" stroke-width="3" stroke-linecap="round"/><line x1="${cx}" y1="${cy}" x2="${cx+6}" y2="${cy-18}" stroke="${I}" stroke-width="2.2" stroke-linecap="round"/><circle cx="${cx}" cy="${cy}" r="2.5" fill="${I}"/></g>`;
 }
 return h;}
function icon(p,sz){return `<svg width="${sz}" height="${sz}" viewBox="0 0 120 120">${inner(p)}</svg>`}
