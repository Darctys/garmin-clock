const sharp=require('sharp')
const path=require('path')
const {sin,cos,abs,imul,floor}=Math
function hash(x,y){let a=imul(x,374761393)+imul(y,668265263);a=imul(a^(a>>>13),1274126177);return ((a^(a>>>16))>>>0)/4294967296}
function noise(x,y){let i=floor(x),j=floor(y);x-=i;y-=j;x*=x*(3-2*x);y*=y*(3-2*y);return (1-y)*((1-x)*hash(i,j)+x*hash(i+1,j))+y*((1-x)*hash(i,j+1)+x*hash(i+1,j+1))}
function material(k,size){
 const d=new Uint8ClampedArray(size*size*4)
 for(let j=0,b=0;j<size;j++)for(let i=0;i<size;i++,b+=4){
 let x=(i/size-.5)*454,y=(j/size-.5)*454,n=noise(x/58,y/56),h=noise(x/14,y/16),v=noise(x/4,y/4),grain=hash(i,j),z=.5*n+.27*h+.16*v+.07*grain,r,gc,bl

 let a=Math.atan2(y,x),rad=Math.sqrt(x*x+y*y),f=16*n+14*h+9*v+grain*9,flake=Math.max(0,grain+.34*v-1.21)*1620
 if(k<2){let l=f*(k?.65:1.35)+9*sin(z*16)+flake;r=l*.36+flake*.66;gc=k?l*.65:20+l*1.45;bl=k?22+l*1.9:14+l*1.15}
 if(k===2){let u=noise((x+y)/5,(x-y)/117),l=f+36*n+29*u+18*sin(n*6+h)+65*Math.pow(u,6);r=28+l*1.55;gc=l*.13;bl=12+l*.42}
 if(k===3||k===4){let t=.023*x+.014*y+n*4+h*.62+v*.17+grain*.03,l=abs(sin(t)),b=Math.exp(-l*17)
 if(k===3){r=180+f-90*b;gc=r+11;bl=r+15}
 else{let u=sin(t*11),j=f+24*u+105*Math.pow(.5+.5*u,8)+63*b;r=29+j*1.18;gc=20+j*.84;bl=13+j*.41}}
 if(k===5){let t=n*12+h*1.5+v*.4+y*.05,j=f+36+27*sin(t*5);r=j+52*cos(t);gc=j+34+48*sin(t);bl=j+40+48*cos(t-2.6)}
 if(k===6){let l=12+f*.42;for(let p=0;p<5;p++){let t=p*.77,u=(x*cos(t)+y*sin(t)),d=(y*cos(t)-x*sin(t)),j=hash(floor(u/9),floor(d/34)+p);if(j>.71)l=14+(j-.7)*190*noise(u*1.9,d/25)+f*.28}r=l;gc=l+2;bl=l+6}
 if(k===7){let t=rad*1.28+4*sin(24*a+rad*.066),l=23+24*cos(t)+49*Math.pow(.5+.5*sin(t),4)+29*cos(2*a+1)+grain*6;r=5+l*.38;gc=34+l*.75;bl=63+l}
 d[b]=r;d[b+1]=gc;d[b+2]=bl;d[b+3]=255
 }
 return Buffer.from(d.buffer)
}

;(async()=>{
 for(let i=0;i<8;i++){
  const name='resources/texture'+(26+i)+'.png'
  const size=4096
  await sharp(material(i,size),{raw:{width:size,height:size,channels:4}}).resize(454,454).png({palette:true,colours:256,dither:0}).toFile(path.join(__dirname,'..',name))
  console.log(name)
 }
})()