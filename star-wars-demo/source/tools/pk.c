// optimal packer for the loader's Bitnax variant: pk IN START_HEX OUT
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef unsigned char u8; typedef unsigned u32;
static u8 TAB[8]={0,0xDF,0xFB,0x80,0xEF,0xFD,0x80,0xF0};
static u8 s[70000]; static int N; static u32 CM[70000],CL[70000]; 
static int cM_n[70000],cM_d[70000],cL_n[70000],cL_d[70000]; static unsigned short run[33000];
static int ocost[2][33000]; static int oy[2][33000];
static int lg(int n){int k=0;while(n>1){n>>=1;k++;}return k;}
static u8 o[90000]; static int op,bp=-1,bc=0;
static void bit(int b){ if(bc==0){bp=op;o[op++]=0;bc=8;} bc--; o[bp]|=b<<bc; }
int main(int c,char**v){ FILE*f=fopen(v[1],"rb"); N=fread(s,1,70000,f); fclose(f); int st=strtol(v[2],0,16); int K=c>4?atoi(v[4]):0;
 int nb[8]; for(int y=1;y<8;y++){int a=TAB[y],k=0,h;do{h=a>>7;a=(a<<1)&255;k++;}while(h);nb[y]=k;}
 for(int k=0;k<2;k++)for(int d=1;d<33000;d++){ocost[k][d]=9999; for(int j=0;j<4;j++){int y=k*4+j,co=9999; if(y==0){if(d<=256)co=10;}
   else{ int base=(TAB[y]<<nb[y])&255,m=(1<<nb[y])-1; if(base&0x80){int a=256-d; if(a>=128&&(a&~m)==base)co=2+nb[y];}
     else{int a=(d-1)>>8; if(a<128&&(a&~m)==base)co=10+nb[y];}} if(co<ocost[k][d]){ocost[k][d]=co;oy[k][d]=y;} }}
 int maxd=32768; CM[N]=0; CL[N]=1u<<29;
 for(int i=N-1;i>=0;i--){ int best[2][24]; int bd[2][24]; memset(best,0,sizeof best);
   int md=i<maxd?i:maxd; 
   for(int d=1;d<=md;d++){ if(s[i]==s[i-d]){ if(run[d]<256)run[d]++; int r=run[d]; if(r>=2){ int k1=ocost[1][d]; if(k1<24&&r>best[1][k1]){best[1][k1]=r;bd[1][k1]=d;} int k0=ocost[0][d]; if(k0<24&&best[0][k0]<2){best[0][k0]=2;bd[0][k0]=d;} } } else run[d]=0; }
   u32 m=1u<<29; int mn=0,mdist=0;
   for(int k=0;k<24;k++){ if(best[0][k]>=2){u32 t=1+k+CM[i+2]; if(t<m){m=t;mn=2;mdist=bd[0][k];}}
     int r=best[1][k]; if(r>N-i)r=N-i; for(int L=3;L<=r;L++){ u32 t=1+2*lg(L-1)+k+CM[i+L]; if(t<m){m=t;mn=L;mdist=bd[1][k];} } }
   if(i<K)m=1u<<29;
   CL[i]=m; cL_n[i]=mn; cL_d[i]=mdist; u32 b=m+1; int bn=mn,bdd=mdist;
   for(int n=1;n<=256&&i+n<=N;n++){ u32 nx=n<256?CL[i+n]:(i+n==N?1u<<29:CM[i+n]); u32 t=1+2*lg(n)+1+8*n+nx; if(t<b){b=t;bn=n;bdd=0;} }
   CM[i]=b; cM_n[i]=bn; cM_d[i]=bdd; }
 if(CM[0]>=1u<<29){fprintf(stderr,"no parse\n");return 1;}
 o[0]=st;o[1]=st>>8;o[2]=st+N;o[3]=(st+N)>>8;op=4; int i=0,al=0;
 while(i<N){ int n,d; if(al){n=cL_n[i];d=cL_d[i];}else{n=cM_n[i];d=cM_d[i];bit(d==0);}
   if(d==0){ for(int k=lg(n)-1;k>=0;k--){bit(1);bit(n>>k&1);} bit(0); memcpy(o+op,s+i,n);op+=n; al=n<256; }
   else{ int q=n-1; if(q==1)bit(0); else{bit(1); for(int k=lg(q)-1;k>=0;k--){bit(q>>k&1);bit(k==0);}}
     int z=q!=1,y=oy[z][d]; bit(y>>1&1);bit(y&1); int sh=0; if(y){ int a; if(((TAB[y]<<nb[y])&0x80))a=256-d,sh=1; else a=(d-1)>>8; for(int k=nb[y]-1;k>=0;k--)bit(a>>k&1); }
     if(!sh){ int a=(d-1)>>8; o[op++]=a*256+256-d; } al=0; }
   i+=n; }
 f=fopen(v[3],"wb"); fwrite(o,1,op,f); fclose(f); printf("%d\n",op); }
