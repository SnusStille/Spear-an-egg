// All processing stays on this device. The page has no network access.
const $=id=>document.getElementById(id);
const art=$('art'), cut=$('cut'), preview=$('final'), progress=$('progress');
const ctx=cut.getContext('2d',{alpha:false});
const share=$('share'), choose=$('choose'), stop=$('stop'), save=$('save'), raw=$('raw');
const W=1080,H=1920,FPS=30,frames=450,B=60/128;
const wait=ms=>new Promise(r=>setTimeout(r,ms));
function report(message,error=false){
  $('status').textContent=message;
  $('status').dataset.error=String(error);
}
function display(which){
  for(const node of [art,cut,preview])node.hidden=node!==which;
}
function busy(state){
  share.hidden=choose.hidden=state;
  save.hidden=stop.hidden=progress.hidden=true;
}
function clear(){
  preview.pause();
  for(const el of [save,raw]){
    if(el.href.startsWith('blob:')) URL.revokeObjectURL(el.href);
    el.removeAttribute('href');
    el.hidden=true;
  }
  display(art);
  busy(true);
}
function failed(err){
  busy(false);
  display(art);
  report(err.name==='NotAllowedError'?'Ingen delning startade. Tillåt skärminspelning i macOS eller öppna ett klipp från ⌘⇧5.':String(err.message||err),true);
}
function until(node,event){
  return new Promise((ok,fail)=>{
    const timer=setTimeout(()=>end(new Error('Videon svarar inte. Prova en MP4 med H.264 i Chrome.')),12000);
    function end(err){
      clearTimeout(timer);
      node.removeEventListener(event,on); node.removeEventListener('error',bad);
      if(err)fail(err);else ok();
    }
    function on(){end();}
    function bad(){end(new Error('Chrome kunde inte läsa filmen. Prova H.264 eller välj Studio-fönstret här.'));}
    node.addEventListener(event,on); node.addEventListener('error',bad);
  });
}
async function seek(video,t){
  const done=until(video,'seeked');
  video.currentTime=t;
  await done;
}
const sample=document.createElement('canvas'), sampleCtx=sample.getContext('2d',{willReadFrequently:true});
function slate(video){
  if(!video.videoWidth || video.readyState<2)return null;
  let w=sample.width=400, h=sample.height=Math.round(w*video.videoHeight/video.videoWidth);
  sampleCtx.drawImage(video,0,0,w,h);
  const a=sampleCtx.getImageData(0,0,w,h).data;
  const col=new Uint16Array(w),row=new Uint16Array(h);
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){
    let i=(y*w+x)*4;
    if(a[i]<58 && a[i+1]>208 && a[i+2]>146 && a[i+2]<244){
      col[x]++;row[y]++;
    }
  }
  const extent=t=>{
    const limit=Math.max(...t)*.80;
    return [t.findIndex(m=>m>limit),t.findLastIndex(m=>m>limit)+1];
  };
  let [x0,x1]=extent(col),[y0,y1]=extent(row),dx=x1-x0,dy=y1-y0;
  if(dx<.09*w||dy<.20*h||Math.abs(dx/dy-9/16)>.052||Math.max(...row)<dx*.91||Math.max(...col)<dy*.91)return null;
  // Crop inside the actual 9:16 Studio slate, even if the recording includes window chrome.
  const height=Math.min(dy*video.videoHeight/h,dx*video.videoWidth/w*16/9)*.974;
  return {x:(x0+x1)*video.videoWidth/(2*w),y:(y0+y1)*video.videoHeight/(2*h),h:height};
}
async function locate(video){
  if(!Number.isFinite(video.duration))await seek(video,1e7);
  const end=video.duration;
  if(!Number.isFinite(end)||end<15)throw Error('Klippet är för kort. Ta med den turkosa rutan och vänta tills KLAR visas.');
  let box,lo;
  for(let i=0;i<Math.min(end-14.9,100);i+=.65){
    await seek(video,i+.006);
    box=slate(video);
    if(box){lo=i+.006;break;}
  }
  if(!box)throw Error('Hittar ingen turkos startbild. Spela in hela spelytan i FILM 02, från innan du trycker R till KLAR.');
  let hi=Math.min(lo+2.6,end);
  await seek(video,hi);
  if(slate(video))throw Error('Startbilden ligger kvar. Kontrollera att filmen spelades färdigt.');
  for(let i=0;i<9;i++){
    let mid=(lo+hi)/2;
    await seek(video,mid);
    if(slate(video))lo=mid;else hi=mid;
  }
  if(hi+14.99>end)throw Error('Slutet saknas. Låt Studio visa KLAR innan du stoppar inspelningen.');
  return {...box,start:hi+.02};
}
function write(text,x,y,size,fill,max=852,rot=0){
  ctx.save();
  ctx.translate(x,y);
  ctx.rotate(rot);
  ctx.textBaseline='middle';
  ctx.textAlign='center';
  ctx.font=size+'px Lilita, sans-serif';
  const width=ctx.measureText(text).width;
  if(width>max){let k=max/width;ctx.scale(k,k);}
  ctx.lineJoin='round';
  ctx.lineWidth=size*.135;
  ctx.strokeStyle='#120e24';
  ctx.strokeText(text,0,size*.05);
  ctx.strokeText(text,0,0);
  ctx.fillStyle=fill;ctx.fillText(text,0,0);
  ctx.restore();
}
const mint='#89ffda',gold='#ffdc4c';
const accent=[0,1.6,3.25,5.85,10,14,16,20,24,28];
const snip=(v,min=0,max=1)=>Math.max(min,Math.min(max,v));
function draw(video,box,t){
  const b=t/B,hit=accent.findLast(n=>n<=b), since=b-hit;
  const z=1+.046*Math.exp(-since*4.8);
  const h=box.h/z,w=h*9/16;
  ctx.drawImage(video,box.x-w/2,box.y-h/2,w,h,0,0,W,H);
  const fade=ctx.createLinearGradient(0,0,0,H);
  fade.addColorStop(0,'rgba(8,3,28,.50)');fade.addColorStop(.32,'rgba(12,5,37,0)');
  fade.addColorStop(.56,'rgba(12,5,37,0)');fade.addColorStop(1,'rgba(5,2,18,.66)');
  ctx.fillStyle=fade;ctx.fillRect(0,0,W,H);
  if(b>28){ctx.fillStyle='rgba(16,5,38,.22)';ctx.fillRect(0,0,W,H);}
  const enter=snip(since/.36),bounce=1-.17*(1-enter)**3+.04*Math.sin(enter*Math.PI);
  const pop=(a,y,size,c='#fff',max,angle)=>write(a,507,y+(1-enter)**3*45,size*bounce,c,max,angle);
  if(b<3.25){
    pop("WAIT...",311,119,'#fff',824,-.05);
    if(b>.74)pop("THAT’S AN EGG?!",455,126,gold,842,-.05);
  }else if(b<5.85){
    pop("ONE THROW",340,148,gold,840,-.035);
  }else if(b<10.5){
    pop("16 WORLDS",335,142,mint,813,-.035);
  }else if(b>=13.3&&b<16){
    pop("PICK YOUR PET",361,126,gold,830,-.04);
  }else if(b>=16&&b<28){
    const idx=Math.floor((b-16)/4);
    const [a,c,color]=[['ETERNAL','WINTER','#8feeff'],['OCEAN','SOVEREIGN','#80ffd3'],['THE ASTRAL','EMPEROR','#ffdf61']][idx];
    const x=500;
    for(let i=0;i<3;i++){
      const here=x+105*(i-1), r=i===idx?51:37;
      ctx.fillStyle=i===idx?color:'#140f27aa';ctx.beginPath();ctx.arc(here,257,r,0,Math.PI*2);ctx.fill();
      ctx.strokeStyle=i===idx?'#141229':'#ffffff77';ctx.lineWidth=7;ctx.stroke();
      ctx.font=(i===idx?69:45)+'px Lilita';ctx.fillStyle=i===idx?'#19142d':'white';ctx.textBaseline='middle';ctx.textAlign='center';
      ctx.fillText(i+1,here,260);
    }
    pop(a,1316,101,'white',790,-.043);
    pop(c,1438,143,color,820,-.043);
  }else if(b>=28){
    pop("SPEAR",686,205,'white',790,-.07);
    pop("AN EGG!",886,240,gold,850,-.07);
    if(b>28.48)pop("PLAY ON ROBLOX",1190,86,mint,762,-.024);
  }
  if(since<.16 && b>1){
    ctx.fillStyle='rgba(255,244,204,'+(.21*(1-since/.16))+')';ctx.fillRect(0,0,W,H);
  }
}
function addSound(mux){
  const bytes=Uint8Array.from(atob(sound),c=>c.charCodeAt(0));
  const us=n=>Math.round(n*1024*1e6/48000);
  const meta={decoderConfig:{codec:'mp4a.40.2',sampleRate:48000,numberOfChannels:2,description:new Uint8Array([0x11,0x90])}};
  let frame=-1;
  for(let i=0;i<bytes.length;frame++){
    if(bytes[i]!==255||(bytes[i+1]&0xf0)!==0xf0)throw Error('Ljudfilen är skadad.');
    const len=((bytes[i+3]&3)<<11)+(bytes[i+4]<<3)+(bytes[i+5]>>5);
    if(len<7 || i+len>bytes.length)throw Error('Ljudfilen är ofullständig.');
    // Skip AAC encoder delay and trim the final sample duration to the video edit.
    if(frame>=0&&us(frame)<15e6){
      const dur=Math.min(us(frame+1),15e6)-us(frame);
      mux.addAudioChunkRaw(bytes.subarray(i+7,i+len),'key',us(frame),dur,frame===0?meta:undefined);
    }
    i+=len;
  }
  if(us(frame)<15e6)throw Error('Ljudspåret är för kort.');
}
async function encode(video,box){
  if(typeof VideoEncoder==='undefined')throw Error('Öppna filen i en aktuell version av Chrome på Mac.');
  const config={codec:'avc1.4d002a',width:W,height:H,bitrate:12500000,framerate:FPS,latencyMode:'realtime',avc:{format:'avc'}};
  if(!(await VideoEncoder.isConfigSupported(config)).supported)throw Error('H.264 stöds inte här. Öppna sidan i Chrome på Mac.');
  const mux=new Mp4Muxer.Muxer({target:new Mp4Muxer.ArrayBufferTarget(),
      video:{codec:'avc',width:W,height:H,frameRate:FPS},audio:{codec:'aac',sampleRate:48000,numberOfChannels:2},fastStart:'in-memory'});
  let fatal,outputCount=0;
  const encoder=new VideoEncoder({output:(chunk,meta)=>{
    try{mux.addVideoChunk(chunk,meta);outputCount++;}catch(e){fatal=e;}
  },error:e=>{fatal=e;}});
  encoder.configure(config);
  await document.fonts.load('120px Lilita');
  display(cut);
  progress.hidden=false;
  progress.value=0;
  const stamp=i=>Math.round(i*1e6/FPS);
  try{
    for(let i=0;i<frames;i++){
      if(fatal)throw fatal;
      if(encoder.encodeQueueSize>8)await encoder.flush();
      await seek(video,box.start+i/FPS);
      if(i%30===0){
        report('Klipper och synkar musiken … '+Math.round(i/frames*100)+' %');
        // If Studio stopped early, never export a dark error screen as a completed trailer.
        sample.width=36;sample.height=64;
        sampleCtx.drawImage(video,box.x-box.h*9/32,box.y-box.h/2,box.h*9/16,box.h,0,0,36,64);
        const px=sampleCtx.getImageData(0,0,36,64).data;
        let n=0;
        for(let j=0;j<px.length;j+=4)if(px[j]<18&&px[j+1]<22&&px[j+2]<36)n++;
        if(n>2180) throw Error('Tagningen verkar ha avbrutits i Studio. Spela in FILM 02 igen och vänta på KLAR.');
      }
      draw(video,box,i/FPS);
      const frame=new VideoFrame(cut,{timestamp:stamp(i),duration:stamp(i+1)-stamp(i)});
      encoder.encode(frame,{keyFrame:i%60===0});
      frame.close();
      progress.value=i+1;
    }
    await encoder.flush();
    if(fatal)throw fatal;
    if(outputCount!==frames)throw Error('Kunde inte koda alla bildrutor.');
    addSound(mux);
    mux.finalize();
    return new Blob([mux.target.buffer],{type:'video/mp4'});
  }finally{if(encoder.state!=='closed')encoder.close();}
}
async function edit(source){
  busy(true);
  const clip=document.createElement('video');
  clip.muted=true;clip.playsInline=true;clip.preload='auto';
  const url=URL.createObjectURL(source);
  try{
    report('Letar efter den turkosa startsignalen …');
    const loaded=until(clip,'loadeddata');
    clip.src=url;
    await loaded;
    const box=await locate(clip);
    const mp4=await encode(clip,box);
    preview.src=save.href=URL.createObjectURL(mp4);
    display(preview);
    busy(false);
    share.hidden=true;
    save.hidden=false;
    report('Filmen är klar. Granska den med ljud och välj Spara MP4. Ingenting publiceras automatiskt.');
  }finally{
    clip.removeAttribute('src');clip.load();URL.revokeObjectURL(url);
  }
}
async function capture(){
  clear();
  if(!navigator.mediaDevices?.getDisplayMedia)throw Error('Välj Öppna inspelning och använd en skärminspelning från Mac.');
  const stream=await navigator.mediaDevices.getDisplayMedia({video:{displaySurface:'window',width:{ideal:2560},height:{ideal:1600},frameRate:{ideal:60,max:60}},audio:false,selfBrowserSurface:'exclude',monitorTypeSurfaces:'exclude',surfaceSwitching:'exclude'});
  const [track]=stream.getVideoTracks();
  const close=()=>stream.getTracks().forEach(t=>t.stop());
  try{
    if(track.getSettings().displaySurface!=='window')throw Error('Välj bara Roblox Studio under Fönster så att resten av skrivbordet hålls privat.');
    const clip=document.createElement('video');
    clip.muted=true;clip.playsInline=true;clip.srcObject=stream;
    await clip.play();
    const mime=['video/webm;codecs=vp8','video/webm'].find(x=>MediaRecorder.isTypeSupported(x));
    if(!mime)throw Error('Öppna ett MOV-klipp från Mac eller prova Chrome.');
    const rec=new MediaRecorder(stream,{mimeType:mime,videoBitsPerSecond:23000000});
    const chunks=[];
    let seen=0,endAt=0,stopped=false,pulse,limit;
    rec.ondataavailable=ev=>{if(ev.data.size)chunks.push(ev.data);};
    function done(){
      if(stopped)return;
      stopped=true;
      clearTimeout(limit);clearInterval(pulse);
      stop.hidden=true;
      if(rec.state!=='inactive')rec.stop();
      close();
    }
    rec.onstop=()=>{
      done();clip.srcObject=null;
      const blob=new Blob(chunks,{type:'video/webm'});
      raw.href=URL.createObjectURL(blob);raw.hidden=false;
      edit(blob).catch(failed);
    };
    rec.onerror=()=>done();
    track.onended=done;
    stop.onclick=done;
    stop.hidden=false;
    report('Inspelning pågår. Tryck R i Studio. Om du ser KLAR och inspelningen pågår, välj Avsluta och klipp här.');
    rec.start(500);
    pulse=setInterval(()=>{
      if(stopped)return;
      if(!endAt){
        if(slate(clip))seen++;
        else if(seen>=2)endAt=performance.now()+16100;
      }else if(performance.now()>endAt)done();
    },150);
    limit=setTimeout(done,75000);
  }catch(err){close();throw err;}
}
share.onclick=()=>capture().catch(failed);
choose.onclick=()=>$('file').click();
$('file').onchange=()=>{
  const f=$('file').files[0];
  if(!f)return;
  clear();
  $('file').value='';
  edit(f).catch(failed);
};
