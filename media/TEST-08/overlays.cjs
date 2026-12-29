const {createCanvas,GlobalFonts}=require('@napi-rs/canvas');
const {spring,interpolate}=require('remotion');
const {once}=require('node:events');
GlobalFonts.registerFromPath(require.resolve('@fontsource/lilita-one/files/lilita-one-latin-400-normal.woff2'),'Lilita');
const surface=createCanvas(1080,1920),ctx=surface.getContext('2d');
const cut=[
 ['SKY DRAGON','LEGENDARY','#ffdc35','#ff8a00'],
 ['INFERNO PHOENIX','LEGENDARY','#ffde27','#ff6504'],
 ['VERDANT WORLD','MYTHIC','#7aff91','#00e6c6'],
 ['THE ASTRAL','COSMIC','#ffb3ff','#ce59ff']
];
const black='#090834';
function line(string,x,y,size,width,top,bottom,rot=0,edge=10){
  ctx.save();ctx.translate(x,y);ctx.rotate(rot);
  ctx.font=size+'px Lilita';ctx.lineJoin='round';ctx.textAlign='center';
  let ratio=Math.min(1,width/ctx.measureText(string).width);
  ctx.scale(ratio,1);
  ctx.strokeStyle=black;ctx.lineWidth=edge*2.35;ctx.strokeText(string,0,edge*.67);ctx.strokeText(string,0,0);
  let fill=ctx.createLinearGradient(0,-size*.72,0,0);
  fill.addColorStop(0,'#ffffff');fill.addColorStop(.24,top);fill.addColorStop(.89,bottom);fill.addColorStop(1,top);
  ctx.fillStyle=fill;ctx.fillText(string,0,0);ctx.restore();
}
const clamp={extrapolateLeft:'clamp',extrapolateRight:'clamp'};
function overlay(f){
  ctx.clearRect(0,0,1080,1920);
  const i=Math.min(3,Math.floor(f/72)),frame=f-i*72,step=frame%12;
  const [name,tier,c,d]=cut[i],end=frame>=72;
  const scale=spring({frame:frame%72,fps:30,config:{mass:.73,stiffness:173,damping:13}});
  const impact=interpolate(step,[0,8],[.039,0],clamp);
  ctx.save();
  ctx.translate(540,249+9*Math.sin(f/9));ctx.rotate(-.048);
  if(!end){
    line('SPEAR AN EGG!',0,0,74,758,'#fff','#b7edff',0,7);
    for(let n=0;n<4;n++){
      ctx.save();ctx.translate((n-1.5)*55,46);ctx.rotate(Math.PI/4);
      ctx.fillStyle=n===i?c:black;
      ctx.strokeStyle=n===i?black:'#ddd8ff';ctx.lineWidth=4;
      let s=n===i?29:19;
      ctx.fillRect(-s/2,-s/2,s,s);ctx.strokeRect(-s/2,-s/2,s,s);ctx.restore();
    }
  } else line('STILLEDEV',0,30,77,690,'#fff','#bce9ff',0,8);
  ctx.restore();
  ctx.save();
  ctx.translate(515,1375+Math.sin(f/9)*10);
  let shrink=interpolate(frame%72,[65,71],[1,.73],clamp);
  let s=(.55+.45*scale+impact)*shrink;
  ctx.scale(s,s);ctx.rotate(-.055+.065*(1-scale));
  ctx.globalAlpha=interpolate(frame%72,[0,4,66,71],[.38,1,1,0],clamp);
  if(end){
    line('SPEAR AN',0,-45,162,730,'#fff','#a8f3ff',0,15);
    line('EGG!',0,130,247,685,'#fff562','#ff8300',0,19);
  } else {
    let extra=i>=2;
    line(tier,0,extra?-113:-40,83,660,c,d,0,8);
    line(name,0,extra?14:107,extra?146:174,860,'#ffffff','#ebf8ff',0,12);
    if(extra) line(i===2?'SERPENT':'EMPEROR',0,162,188,810,c,d,0,14);
  }
  ctx.restore();
}
(async()=>{for(let f=0;f<360;f++){
  overlay(f);
  if(!process.stdout.write(surface.data()))await once(process.stdout,'drain');
}})();
