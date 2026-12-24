// Render caption-only overlays (alpha) for the three AI-cut slots of the 90s cut.
const {chromium}=require('playwright');const {spawn}=require('child_process');
const out=process.argv[2]||'.';const slots=[[0,6,'ov1'],[38,44,'ov2'],[66,72,'ov3']];
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1920,height:1080}});
await p.goto('file://'+require('path').resolve(__dirname,'../index.html')+'#h');await p.evaluate(()=>document.fonts.ready);await p.waitForTimeout(1000);
await p.evaluate(()=>{motion.render();motion.overlay()});
for(const [s,e,name] of slots){const n=Math.round((e-s)*30);
 const ff=spawn('ffmpeg',['-loglevel','error','-y','-f','image2pipe','-framerate','30','-c:v','png','-i','-','-c:v','qtrle','-pix_fmt','argb',`${out}/${name}.mov`],{stdio:['pipe','inherit','inherit']});
 for(let i=0;i<n;i++){await p.evaluate(t=>motion.seek(t),s+i/30+0.0001);const buf=await p.screenshot({type:'png',omitBackground:true});if(!ff.stdin.write(buf))await new Promise(r=>ff.stdin.once('drain',r));}
 ff.stdin.end();await new Promise(r=>ff.on('close',r));console.log('overlay',name);}
await b.close();})();
