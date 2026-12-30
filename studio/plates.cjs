const {createCanvas}=require('canvas')
const sharp=require('sharp')
const path=require('path')
/** @typedef {[number, number, number]} RGB */
/** @type {[RGB, RGB][]} */
const colors=[
 [[194,152,97],[255,244,211]],
 [[0,13,11],[2,119,84]],
 [[1,7,17],[8,78,131]],
 [[4,5,7],[78,84,91]],
 [[20,1,9],[151,17,53]],
 [[1,6,23],[12,89,200]],
 [[53,59,66],[167,175,178]],
 [[178,130,69],[255,241,199]],
 [[0,22,16],[7,112,73]],
 [[89,134,156],[222,250,255]],
 [[2,2,5],[37,37,42]],
 [[187,184,176],[255,252,241]],
 [[5,7,8],[47,52,56]]
]
const scale=4
/**
 * @param {number} theme
 * @param {boolean} rim
 * @returns {Promise<void>}
 */
async function plate(theme,rim){
 const canvas=createCanvas(454*scale,454*scale), c=canvas.getContext('2d')
 const light=[7,9,11].includes(theme)
 const edge=rim?206:227, ink=light?'#152331':theme?'#fff0d1':'#141c23'
 const [dark,bright]=colors[theme]
 const raster=c.createImageData(canvas.width,canvas.height)
 let seed=93
 const random=()=> (seed=seed*16807%2147483647)/2147483647
 const rays=Array.from({length:2500},()=>random()-.5)
 for(let y=0,k=0;y<canvas.height;y++)for(let x=0;x<canvas.width;x++,k+=4){
   const u=(x+.5)/scale-227,v=(y+.5)/scale-227
   const r=Math.sqrt(u*u+v*v),t=r/edge,a=Math.atan2(v,u)
   const gloss=(.5+.5*Math.cos(2*a+1.52))**2
   const brush=rays[Math.floor((a/Math.PI+1)*1250)%2500]
   const sheen=(.51*gloss+.065*Math.cos(4*a-.6)+.055*brush)*Math.min(1,3*t)
   let intensity=theme?(.56+sheen-.35*t*t-.10*t**9):(.89+.27*sheen-.29*t*t)
   if(theme===6)intensity=.64-.22*t*t+.19*Math.cos(3*v/220)+.055*Math.sin(5*v)
   if(theme===7||theme===9)intensity=.34+.68*intensity
   if(theme>=11)intensity=.89-.42*t*t-.12*t**12-.12*v/227
   const grain=(random()-.5)*5
   for(let i=0;i<3;i++){
     raster.data[k+i]=r>edge?(rim&&r<227?12+16*(1-t/2)+5*Math.sin(a):0):dark[i]+(bright[i]-dark[i])*intensity+grain
   }
   raster.data[k+3]=255
 }
 c.putImageData(raster,0,0)
 c.scale(scale,scale); c.translate(227,227)
 /** @param {number} i @param {() => void} draw */
 function rotate(i,draw){c.save();c.rotate(i*Math.PI/30);draw();c.restore()}
 /**
  * @param {number} x
  * @param {number} y
  * @param {number} w
  * @param {number} h
  * @param {string | import('canvas').CanvasGradient} color
  */
 function rect(x,y,w,h,color){c.fillStyle=color;c.fillRect(x,y,w,h)}
 c.textAlign='center';c.textBaseline='middle'
 if(rim)for(const radius of [206,226]){
   c.beginPath();c.arc(0,0,radius,0,Math.PI*2);c.lineWidth=1.4;c.strokeStyle='#989692';c.stroke()
 }
 for(let i=0;i<60;i++)rotate(i,()=>{
   if(rim){
     if(i%5)rect(-.85,-219,1.7,7,'#e3dcc9')
     else{c.font='bold 13px Arial';c.fillStyle='#fff6de';c.fillText(String(i||60).padStart(2,'0'),0,-215)}
   }
   if(i%5)rect(-1,5-edge,2,7,ink)
   else for(const center of i?[0]:[-7.5,7.5]){
     const x=center-6.5,y=6-edge
     c.save();c.shadowBlur=scale*2;c.shadowOffsetY=scale*2;c.shadowColor='#000a'
     rect(x,y,13,24,'#111318');c.restore()
     const metal=c.createLinearGradient(x,0,x+13,0)
     const stops=theme===10?['#421e17','#ffcca3','#a0543c','#ffdebc','#ffd0bc','#5f2e29']:
       theme===7||theme===8?['#674221','#fff3c6','#ba8a3a','#ffdc81','#ffe499','#704720']:
       ['#40444b','#fff','#97999b','#fff','#474c54','#c0c1bf']
     stops.forEach((v,j)=>metal.addColorStop(j/5,v))
     rect(x+.6,y+.6,11.8,22.8,metal)
     rect(x+3,y+3,7,18,light?'#1e262c':theme===10?'#ffdaad':'#ffedc6')
   }
 })
 const name=theme?'palette'+((theme-1)*2+Number(rim)):rim?'rim':'ivory'
 await sharp(canvas.toBuffer()).resize(454,454).png({palette:true,colours:256,dither:0.75,effort:5}).toFile(path.join(__dirname,'../resources',name+'.png'))
}

/** @param {number} theme */
async function counter(theme){
 const canvas=createCanvas(128*scale,128*scale),c=canvas.getContext('2d')
 const light=[7,9,12].includes(theme)
 const surface=['#25282c','#f4dba0','#07241d','#cae8f3','#140f12','#131518','#f1ecd8'][theme-6]
 c.scale(scale,scale);c.translate(64,64)
 const bevel=c.createLinearGradient(-36,-50,36,50)
 const warm=theme===7||theme===8||theme===10
 ;[warm?'#8b532b':'#464b51',warm?'#ffdda9':'#fcfcff','#514943',warm?'#f6c588':'#dbdad6','#424448'].forEach((v,i)=>bevel.addColorStop(i/4,v))
 c.beginPath();c.arc(0,0,63,0,Math.PI*2);c.fillStyle=bevel;c.fill()
 c.beginPath();c.arc(0,0,61,0,Math.PI*2);c.fillStyle=surface;c.fill()
 c.lineWidth=.55;c.strokeStyle=light?'#291a121c':'#ffffff15'
 for(let r=1;r<60;r+=1.6){c.beginPath();c.arc(0,0,r,0,Math.PI*2);c.stroke()}
 const shadow=c.createRadialGradient(-7,-12,1,0,0,61)
 shadow.addColorStop(0,'#ffffff15');shadow.addColorStop(.7,'#00000008');shadow.addColorStop(1,'#0007')
 c.beginPath();c.arc(0,0,61,0,Math.PI*2);c.fillStyle=shadow;c.fill()
 c.fillStyle=light?'#16191e':'#fff2d9'
 for(let j=-12;j<=12;j++){
   c.save();c.rotate(j*Math.PI/18);c.fillRect(j%3?-1:-1.5,-56,j%3?2:3,j%3?5:9);c.restore()
 }
 await sharp(canvas.toBuffer()).resize(128,128).png({palette:true,colours:128}).toFile(path.join(__dirname,'../resources','counter'+theme+'.png'))
}
;(async()=>{
 for(let i=process.argv.includes('--new-only')?6:0;i<colors.length;i++){
   for(const rim of [false,true])await plate(i,rim)
   if(i>=6)await counter(i)
 }
})()
