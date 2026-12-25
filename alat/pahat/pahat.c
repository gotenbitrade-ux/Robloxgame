// Pemahat: mengubah kumpulan bentuk dasar menjadi permukaan halus berukir (SDF + surface nets).
// gcc -O3 -march=native -ffast-math -fopenmp -shared -fPIC -o pahat.so pahat.c -lm
#include <math.h>
#include <stdlib.h>
#include <string.h>
typedef struct { float p[3], r[9], h[3]; int shape, style; float seed, round, blend; } Prim; // h = setengah ukuran; r = baris-baris matriks putar
enum { KOTAK, BOLA, TABUNG };
enum { HALUS, KAYU, PAPAN, BATU, LOGAM, DAUN, SALJU, MARMER, TALI, CANGKANG, KARANG, PASIR, BATA, KAIN, TERITIP, ES, TIKAR, SPIRAL, DAGING, JELI, HANTU, KARAT, SISIK, DURI, KERANG_ATAS, KERANG_BAWAH };
static inline float mx(float a,float b){return a>b?a:b;} static inline float mn(float a,float b){return a<b?a:b;}
static inline float cl(float x,float a,float b){return x<a?a:x>b?b:x;}
static inline unsigned hs(int x,int y,int z){unsigned h=x*374761393u+y*668265263u+z*2147483647u;h=(h^(h>>13))*1274126177u;return h^(h>>16);}
static inline float hf(int x,int y,int z){return (hs(x,y,z)&0xffff)/65535.f;}
static float noise(float x,float y,float z){int i=floorf(x),j=floorf(y),k=floorf(z);x-=i;y-=j;z-=k;x=x*x*(3-2*x);y=y*y*(3-2*y);z=z*z*(3-2*z);
#define L(a,b,t) ((a)+((b)-(a))*(t))
 return L(L(L(hf(i,j,k),hf(i+1,j,k),x),L(hf(i,j+1,k),hf(i+1,j+1,k),x),y),L(L(hf(i,j,k+1),hf(i+1,j,k+1),x),L(hf(i,j+1,k+1),hf(i+1,j+1,k+1),x),y),z)*2-1;}
static float fbm(float x,float y,float z){return noise(x,y,z)*.55f+noise(x*2.03f,y*2.03f,z*2.03f)*.28f+noise(x*4.1f,y*4.1f,z*4.1f)*.14f;}
static void cell(float x,float y,float z,float*a,float*b){int i=floorf(x),j=floorf(y),k=floorf(z);float d1=9,d2=9;for(int u=-1;u<2;u++)for(int v=-1;v<2;v++)for(int w=-1;w<2;w++){float dx=i+u+hf(i+u,j+v,k+w)-x,dy=j+v+hf(i+u+57,j+v,k+w)-y,dz=k+w+hf(i+u,j+v+91,k+w)-z,d=dx*dx+dy*dy+dz*dz;if(d<d1){d2=d1;d1=d;}else if(d<d2)d2=d;}*a=sqrtf(d1);*b=sqrtf(d2);}
static inline float groove(float x,float w){x=fabsf(x-roundf(x));return x<w?(1-x/w):0;} // 1 tepat di garis bilangan bulat
static float base(const Prim*P,const float*q){const float*h=P->h;
 if(P->shape==BOLA){float a=q[0]/h[0],b=q[1]/h[1],c=q[2]/h[2],k0=sqrtf(a*a+b*b+c*c);a/=h[0];b/=h[1];c/=h[2];float k1=sqrtf(a*a+b*b+c*c);return k1>1e-6f?k0*(k0-1)/k1:-mn(h[0],mn(h[1],h[2]));}
 if(P->shape==TABUNG){float r=mn(P->round,mn(h[0],h[1])*.9f),a=fabsf(q[0])-h[0]+r,b=sqrtf(q[1]*q[1]+q[2]*q[2])-h[1]+r;return mn(mx(a,b),0)+sqrtf(mx(a,0)*mx(a,0)+mx(b,0)*mx(b,0))-r;}
 float r=mn(P->round,mn(h[0],mn(h[1],h[2]))*.9f),a=fabsf(q[0])-h[0]+r,b=fabsf(q[1])-h[1]+r,c=fabsf(q[2])-h[2]+r;
 return mn(mx(a,mx(b,c)),0)+sqrtf(mx(a,0)*mx(a,0)+mx(b,0)*mx(b,0)+mx(c,0)*mx(c,0))-r;}
static float leaf(const Prim*P,const float*q){const float*h=P->h;float t=cl(q[0]/h[0],-1,1),s=P->seed*6.28f,w=h[2]*powf(mx(1-t*t,0),.55f)*(1+.13f*sinf(t*9+s)),yc=h[0]*.10f*sinf(t*3.4f+s)+h[2]*.16f*(q[2]/h[2])*(q[2]/h[2]);
 yc+=h[2]*.10f*sinf(t*13+s*2)*cl(fabsf(q[2])/mx(w,.01f),0,1);float z=fabsf(q[2]),th=mx(h[1]*.55f,.035f)*(1-.55f*cl(z/mx(w,.01f),0,1))+h[1]*.35f*expf(-z*z/(h[2]*h[2]*.012f+1e-4f));
 float a=z-w,b=fabsf(q[1]-yc)-th,c=fabsf(q[0])-h[0];float d=mx(a,mx(b,c));if(d>0){float x=mx(a,0),y=mx(b,0),v=mx(c,0);d=sqrtf(x*x+y*y+v*v);}return d*.8f-.02f;}
// belahan cangkang: lembaran tipis yang memancar dari engsel (-2.1, 1.8, 0) dengan rusuk bergelombang makin dalam ke bibir
static float tinggiKerang(int atas,float r,float f){float g=cosf(f*7.4f)*powf(mx(r,0)/4,1.15f);
 if(atas){float k=(r-2.9f)/2.9f;return 1.9f+3.25f*sqrtf(mx(1-k*k,0))+.34f*g;}
 float k=(r-1.9f)/1.9f;return (r<1.9f?1.85f-1.f*sqrtf(mx(1-k*k,0)):.85f+(r-1.9f)*(r-1.9f)*.30f)+.27f*g;}
static float kerang(int atas,const float*w){float x=w[0]+2.1f,z=w[2]*1.06f,r=sqrtf(x*x+z*z)+1e-4f,f=atan2f(z,x),e=.04f;float y=tinggiKerang(atas,r,f),a=(tinggiKerang(atas,r+e,f)-y)/e,b=(tinggiKerang(atas,r,f+e)-y)/(e*mx(r,.4f));
 float tebal=.17f+.05f*r*.5f,d=fabsf(w[1]-y)/sqrtf(1+a*a+b*b)-tebal;float bibir=(atas?4.35f:4.15f)+.16f*cosf(f*7.4f);float g2=mx(r-bibir,(fabsf(f)-1.55f)*mx(r,.3f)),hh=mx(.42f-fabsf(d-g2),0)/.42f;d=mx(d,g2)+hh*hh*.105f;d=mx(d,.02f-r);return d*.75f;}
static float prim(const Prim*P,const float*w,int detail){if(P->style==KERANG_ATAS||P->style==KERANG_BAWAH)return kerang(P->style==KERANG_ATAS,w)+(detail?.02f*fbm(w[0]*2.2f,w[1]*2.2f,w[2]*2.2f):0);float d[3]={w[0]-P->p[0],w[1]-P->p[1],w[2]-P->p[2]},q[3];for(int i=0;i<3;i++)q[i]=P->r[i]*d[0]+P->r[3+i]*d[1]+P->r[6+i]*d[2];
 const float*h=P->h;if(P->style==DAUN&&P->shape==BOLA)return leaf(P,q);
 if(P->style==DURI){float rr=sqrtf(q[1]*q[1]+q[2]*q[2]),t=cl(q[0]/h[0]*.5f+.5f,0,1),R=h[1]*1.15f*powf(1-t,.8f)+.035f;return mx(rr-R,fabsf(q[0])-h[0])*.8f+(detail?.02f*fbm(w[0]*4,w[1]*4,w[2]*4):0);}
 if(P->style==TERITIP){float rr=sqrtf(q[1]*q[1]+q[2]*q[2]),t=cl(q[0]/h[0]*.5f+.5f,0,1),R=h[1]*(1.25f-.45f*t),an=atan2f(q[2],q[1]);R*=1+.06f*cosf(an*7);float o=mx(rr-R,fabsf(q[0])-h[0]),in=mx(rr-R*.55f,-(q[0]+h[0]*.1f));return mx(o,-in)*.85f;}
 float v=base(P,q);float m=mn(h[0],mn(h[1],h[2]));if(!detail||v>1.2f+m*.5f)return v;float s=P->seed*50;
 switch(P->style){
 case KAYU:case PAPAN:{ // serat memanjang mengikuti sisi terpanjang
  int l=h[0]>=h[1]&&h[0]>=h[2]?0:h[2]>=h[1]?2:1,a=(l+1)%3,b=(l+2)%3;float k=mn(1,m*1.6f),u=q[l]*.45f+s,g=noise(u,q[a]*2.6f/k+s,q[b]*2.6f/k),f=noise(u*2,q[a]*7/k,q[b]*7/k+s);v+=k*(.05f*g+.022f*fabsf(f));
  if(P->style==PAPAN){int t=h[1]<=h[0]&&h[1]<=h[2]?1:h[2]<=h[0]?2:0;int c=3-l-t;if(c>=0&&c<3&&c!=l){float wd=1.35f,x=q[c]/wd+.5f;v+=.13f*groove(x,.07f);int row=roundf(x);v+=.09f*groove(q[l]/9.f+hf(row,3,(int)s),.012f);}}
  break;}
 case BATU:{float k=cl(m*.55f,.12f,2.6f),a,b;cell(w[0]/k*.55f+s,w[1]/k*.55f,w[2]/k*.55f,&a,&b);v+=k*(.26f*fbm(w[0]/k*.6f+s,w[1]/k*.6f,w[2]/k*.6f)-.16f*cl(b-a,0,.6f)+.05f)+.05f*fbm(w[0]*2.4f,w[1]*2.4f+s,w[2]*2.4f)*mn(k,1);break;}
 case MARMER:{float k=cl(m,.1f,1);v+=k*(.05f*mx(fbm(w[0]*.9f+s,w[1]*.9f,w[2]*.9f),0)+.02f*fbm(w[0]*4,w[1]*4,w[2]*4+s));break;}
 case ES:{float k=cl(m*.6f,.2f,5),a,b;cell(w[0]/k*.42f+s,w[1]/k*.3f,w[2]/k*.42f,&a,&b);v+=k*(-.30f*cl(b-a,0,.8f)+.14f+.05f*fbm(w[0]/k*2,w[1]/k*2,w[2]/k*2));break;}
 case SALJU:{float k=cl(m*1.2f,.1f,1.6f);v+=k*.24f*fbm(w[0]/k*.5f+s,w[1]/k*.5f,w[2]/k*.5f);break;}
 case PASIR:{v+=.16f*fbm(w[0]*.35f,w[1]*.35f,w[2]*.35f+s)+.045f*sinf(w[0]*2.2f+3*noise(w[0]*.2f,0,w[2]*.2f))*(q[1]>-h[1]*.5f);break;}
 case TALI:{float an=atan2f(q[2],q[1]),k=h[1];if(P->shape==TABUNG&&h[0]>k*.8f)v+=k*.17f*(1-fabsf(sinf(an*1.5f+q[0]/k*1.35f)));else if(P->shape==TABUNG)v+=k*.05f*(1-fabsf(sinf(an*14+q[0]*9)));else v+=k*.1f*(1-fabsf(sinf(q[0]/k*5+q[2]/k*4)));break;}
 case KARANG:{float a,b,k=cl(m*1.1f,.09f,.6f);cell(w[0]/k*1.1f,w[1]/k*1.1f+s,w[2]/k*1.1f,&a,&b);v+=k*(.16f*a-.10f+.18f*fbm(w[0]/k*.5f,w[1]/k*.5f,w[2]/k*.5f));break;}
 case BATA:{float y=w[1]/1.05f,row=floorf(y),x=(w[0]+w[2])/2.3f+(((int)row)&1)*.5f;v+=.1f*mx(groove(y,.09f),groove(x,.05f))+.05f*fbm(w[0]*2,w[1]*2,w[2]*2);break;}
 case TIKAR:{float rr=sqrtf(q[0]*q[0]+q[2]*q[2]),R=rr/.72f,ri=floorf(R),an=atan2f(q[2],q[0])/6.28318f,ct=floorf(3+ri*5.2f);v+=.07f*mx(groove(R,.09f),groove(an*ct+hf((int)ri,1,1),.05f*ct/mx(ri+1,1)*.35f));break;}
 case KAIN:v+=.05f*sinf(q[1]*1.6f+s)*(m<.3f);break;
 case LOGAM:v+=mn(m,.6f)*(.018f*fbm(w[0]*1.6f+s,w[1]*1.6f,w[2]*1.6f));break;
 case CANGKANG:{float an=atan2f(q[2],q[0]);v+=m*.12f*(1-fabsf(sinf(an*7)));break;}
 case SPIRAL:{ // cangkang siput: alur spiral di kedua sisi
  float x=q[0]/h[0],y=q[1]/h[1],rr=sqrtf(x*x+y*y)+1e-4f,an=atan2f(y,x),z=q[2]/h[2];float t=logf(rr/.05f)/.42f-(an+3.14159f)/6.28318f;float g=groove(t,.17f);float side=cl((fabsf(z)-.12f)*3,0,1);v+=h[2]*.115f*g*g*side-h[2]*.05f*side*(1-rr);v+=.03f*fbm(w[0]*2,w[1]*2,w[2]*2)+.012f*sinf(rr*70);break;}
 case KARAT:{float a,b;cell(w[0]*.9f+s,w[1]*.9f,w[2]*.9f,&a,&b);v+=mn(m,.5f)*(.09f*fbm(w[0]*1.4f+s,w[1]*1.4f,w[2]*1.4f)+.05f*mx(fbm(w[0]*5,w[1]*5,w[2]*5+s),0)+.07f*(b-a<.06f));break;}
 case SISIK:{float a,b;cell(w[0]*2.1f,w[1]*2.1f,w[2]*2.1f,&a,&b);v+=mn(m,.8f)*(.05f*a-.02f);break;}
 case DAGING:v+=mn(m,1)*(.045f*fbm(w[0]*1.3f+s,w[1]*1.3f,w[2]*1.3f)+.012f*fbm(w[0]*6,w[1]*6,w[2]*6));break;
 }
 return v;}
static inline float smin(float a,float b,float k){if(k<=0)return mn(a,b);float h=mx(k-fabsf(a-b),0)/k;return mn(a,b)-h*h*k*.25f;}
static float field(const Prim*P,int n,const float*w,int detail,int*who){float f=1e9,bd=1e9;for(int i=0;i<n;i++){const float*h=P[i].h;float R=sqrtf(h[0]*h[0]+h[1]*h[1]+h[2]*h[2])+1.2f,dx=w[0]-P[i].p[0],dy=w[1]-P[i].p[1],dz=w[2]-P[i].p[2];float dd=dx*dx+dy*dy+dz*dz;if(dd>R*R){float l=sqrtf(dd)-R+1.f;if(l>=f)continue;if(l>2.5f){f=mn(f,l);continue;}}float v=prim(P+i,w,detail);if(v<bd){bd=v;if(who)*who=i;}f=f>1e8?v:smin(f,v,P[i].blend);}return f;}
// permukaan: mengembalikan jumlah titik dan segitiga
int sculpt(const Prim*P,int n,float c,float**V,int**F,int*nf){float lo[3]={1e9,1e9,1e9},hi[3]={-1e9,-1e9,-1e9};
 for(int i=0;i<n;i++)for(int a=0;a<3;a++){float e=0;for(int k=0;k<3;k++)e+=fabsf(P[i].r[a*3+k])*P[i].h[k]*(P[i].style==DAUN?1.35f:1.12f);e+=.25f+2*c;lo[a]=mn(lo[a],P[i].p[a]-e);hi[a]=mx(hi[a],P[i].p[a]+e);}
 int N[3];for(int a=0;a<3;a++)N[a]=ceilf((hi[a]-lo[a])/c)+2;size_t T=(size_t)N[0]*N[1]*N[2];float*g=malloc(T*4);for(size_t i=0;i<T;i++)g[i]=1e3f;
#define ID(x,y,z) (((size_t)(x)*N[1]+(y))*N[2]+(z))
 for(int i=0;i<n;i++){int a0[3],a1[3];for(int a=0;a<3;a++){float e=0;for(int k=0;k<3;k++)e+=fabsf(P[i].r[a*3+k])*P[i].h[k]*(P[i].style==DAUN?1.35f:1.12f);e+=.2f+2*c+P[i].blend;a0[a]=mx(0,floorf((P[i].p[a]-e-lo[a])/c));a1[a]=mn(N[a]-1,ceilf((P[i].p[a]+e-lo[a])/c));}
 #pragma omp parallel for schedule(dynamic,4)
  for(int x=a0[0];x<=a1[0];x++)for(int y=a0[1];y<=a1[1];y++)for(int z=a0[2];z<=a1[2];z++){float w[3]={lo[0]+x*c,lo[1]+y*c,lo[2]+z*c};float*G=g+ID(x,y,z),v=prim(P+i,w,1);*G=*G>900?v:smin(*G,v,P[i].blend);}}
 int*vi=malloc(T*4);memset(vi,255,T*4);size_t cap=1<<16,nv=0;float*v=malloc(cap*12);
 for(int x=0;x<N[0]-1;x++)for(int y=0;y<N[1]-1;y++)for(int z=0;z<N[2]-1;z++){float s[8];int m=0;for(int k=0;k<8;k++){s[k]=g[ID(x+(k&1),y+((k>>1)&1),z+(k>>2))];if(s[k]<0)m|=1<<k;}if(m==0||m==255)continue;float o[3]={0,0,0};int ct=0;
  for(int a=0;a<8;a++)for(int b=0;b<3;b++){int e=a|(1<<b);if(e==a)continue;if((s[a]<0)==(s[e]<0))continue;float t=s[a]/(s[a]-s[e]);float q[3]={a&1,(a>>1)&1,a>>2};q[b]+=t;for(int k=0;k<3;k++)o[k]+=q[k];ct++;}
  if(nv==cap){cap*=2;v=realloc(v,cap*12);}vi[ID(x,y,z)]=nv;v[nv*3]=lo[0]+(x+o[0]/ct)*c;v[nv*3+1]=lo[1]+(y+o[1]/ct)*c;v[nv*3+2]=lo[2]+(z+o[2]/ct)*c;nv++;}
 size_t fc=1<<17,f=0;int*t=malloc(fc*12);
 for(int x=1;x<N[0]-1;x++)for(int y=1;y<N[1]-1;y++)for(int z=1;z<N[2]-1;z++)for(int a=0;a<3;a++){int d[3]={a==0,a==1,a==2};int in=g[ID(x,y,z)]<0,ou=g[ID(x+d[0],y+d[1],z+d[2])]<0;if(in==ou)continue;int b=(a+1)%3,e=(a+2)%3;int o[4];for(int k=0;k<4;k++){int q[3]={x,y,z};if(k==1||k==2)q[b]-=1;if(k>=2)q[e]-=1;o[k]=vi[ID(q[0],q[1],q[2])];}if(o[0]<0||o[1]<0||o[2]<0||o[3]<0)continue;if(f+2>fc){fc*=2;t=realloc(t,fc*12);}
  int*A=t+f*3;if(!in){A[0]=o[0];A[1]=o[2];A[2]=o[1];A[3]=o[0];A[4]=o[3];A[5]=o[2];}else{A[0]=o[0];A[1]=o[1];A[2]=o[2];A[3]=o[0];A[4]=o[2];A[5]=o[3];}f+=2;}
 free(g);free(vi);*V=v;*F=t;*nf=f;return nv;}
void bebas(void*p){free(p);}
// normal halus dari medan, bentuk asal tiap titik, dan bayangan celah (AO) dari seluruh adegan
void shade(const Prim*P,int n,const Prim*S,int ns,float e,float reach,const float*v,int nv,float*nm,float*ao,int*who){
 #pragma omp parallel for schedule(dynamic,64)
 for(int i=0;i<nv;i++){const float*p=v+i*3;float w[3],a[3],l=0;who[i]=0;field(P,n,p,0,who+i);for(int k=0;k<3;k++){memcpy(w,p,12);w[k]+=e;float x=field(P,n,w,1,0);w[k]-=2*e;a[k]=x-field(P,n,w,1,0);l+=a[k]*a[k];}l=sqrtf(l)+1e-9f;for(int k=0;k<3;k++)nm[i*3+k]=a[k]/=l;
  float o=0,g=1;for(int k=1;k<=5;k++){float t=reach*k*k/25+.03f;for(int j=0;j<3;j++)w[j]=p[j]+a[j]*t;float d=field(S,ns,w,0,0);o+=g*mx(t-d,0)/reach;g*=.8f;}ao[i]=cl(1-o*1.05f,.22f,1);}}
