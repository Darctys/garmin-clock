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
 [[1,6,23],[12,89,200]]
]
const scale=4
/**
 * @param {number} theme
 * @param {boolean} rim
 * @returns {Promise<void>}
 */
async function plate(theme,rim){
 const canvas=createCanvas(454*scale,454*scale), c=canvas.getContext('2d')
 const edge=rim?206:227, ink=theme?'#fff0d1':'#141c23'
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
   const intensity=theme?(.56+sheen-.35*t*t-.10*t**9):(.89+.27*sheen-.29*t*t)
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
     ;['#40444b','#fff','#97999b','#fff','#474c54','#c0c1bf'].forEach((v,j)=>metal.addColorStop(j/5,v))
     rect(x+.6,y+.6,11.8,22.8,metal)
     rect(x+3,y+3,7,18,'#ffedc6')
   }
 })
 const name=theme?'palette'+((theme-1)*2+Number(rim)):rim?'rim':'ivory'
 await sharp(canvas.toBuffer()).resize(454,454).png({palette:true,colours:256,dither:0.75,effort:5}).toFile(path.join(__dirname,'../resources',name+'.png'))
}
;(async()=>{for(let i=0;i<6;i++)for(const rim of [false,true])await plate(i,rim)})()
